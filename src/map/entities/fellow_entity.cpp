/*
===========================================================================

  Copyright (c) 2024 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#include "fellow_entity.h"

#include "action/action.h"
#include "action/interrupts.h"
#include "ai/ai_container.h"
#include "ai/controllers/fellow_controller.h"
#include "ai/helpers/pathfind.h"
#include "ai/helpers/targetfind.h"
#include "ai/states/weaponskill_state.h"
#include "char_entity.h"
#include "data/enums/msg_basic.h"
#include "enmity_container.h"
#include "lua/luautils.h"
#include "utils/battleutils.h"
#include "weapon_skill.h"
#include "zone.h"

#include <map>
#include <vector>

namespace
{

const std::map<CharRace, std::vector<std::string>> fellowNames = {
    { CharRace::HumeMale, { "Feliz", "Ferdinand", "Gunnar", "Massimo", "Oldrich", "Siegward", "Theobald", "Zenji" } },
    { CharRace::HumeFemale, { "Amerita", "Beatrice", "Henrietta", "Jesimae", "Karyn", "Nanako", "Sharlene", "Sieghilde" } },
    { CharRace::ElvaanMale, { "Chanandit", "Deulmaeux", "Demresinaux", "Ephealgaux", "Gauldeval", "Grauffemart", "Migaifongut", "Romidiant" } },
    { CharRace::ElvaanFemale, { "Armittie", "Cadepure", "Clearite", "Epilleve", "Liabelle", "Nauthima", "Radille", "Vimechue" } },
    { CharRace::TarutaruMale, { "Balu-Falu", "Burg-Ladarg", "Ehgo-Ryuhgo", "Kolui-Pelui", "Nokum-Akkum", "Savul-Kivul", "Vinja-Kanja", "Yarga-Umiga" } },
    { CharRace::TarutaruFemale, { "Cupapa", "Jajuju", "Kalokoko", "Mahoyaya", "Pakurara", "Ripokeke", "Yawawa", "Yufafa" } },
    { CharRace::Mithra, { "Fhig Lahrv", "Khuma Tagyawhan", "Pimy Kettihl", "Raka Maimhov", "Sahyu Banjyao", "Sufhi Uchnouma", "Tsuim Nhomango", "Yoli Kohlpaka" } },
    { CharRace::Galka, { "Durib", "Dzapiwa", "Jugowa", "Mugido", "Voldai", "Wagwei", "Zayag", "Zoldof" } },
};

} // namespace

CFellowEntity::CFellowEntity(CCharEntity* PChar)
: CMobEntity()
{
    objtype                     = TYPE_FELLOW;
    m_EcoSystem                 = xi::Ecosystem::Unclassified;
    allegiance                  = xi::Allegiance::Player;
    m_MobSkillList              = 0;
    PMaster                     = PChar;
    m_bReleaseTargIDOnDisappear = true;

    PAI = std::make_unique<CAIContainer>(this,
                                         std::make_unique<CPathFind>(this),
                                         std::make_unique<CFellowController>(PChar, this),
                                         std::make_unique<CTargetFind>(this));
}

CFellowEntity::~CFellowEntity() = default;

auto CFellowEntity::GetFellowName(const uint8 race, const uint8 nameId) -> std::string
{
    const auto names = fellowNames.find(static_cast<CharRace>(race + 1));
    if (names == fellowNames.end() || nameId >= names->second.size())
    {
        return "Fellow";
    }

    return names->second[nameId];
}

void CFellowEntity::FadeOut()
{
    CBaseEntity::FadeOut();
    loc.zone->UpdateEntityPacket(this, ENTITY_DESPAWN, UPDATE_NONE);
}

void CFellowEntity::Die()
{
    luautils::OnMobDeath(this, nullptr);
    PEnmityContainer->Clear();
    PAI->ClearStateStack();
    PAI->Internal_Die(0s);
    releaseFromMaster();
    m_OwnerID.clean();

    // NOTE: This is purposefully calling CBattleEntity's impl, like CTrustEntity, to skip mob death handling.
    CBattleEntity::Die();
}

void CFellowEntity::Spawn()
{
    // NOTE: Skips CMobEntity::Spawn, which recalculates stats. Fellow stats are set before spawning.
    CBattleEntity::Spawn();
    luautils::OnMobSpawn(this);

    UpdateHealth();
    health.hp = GetMaxHP();
    health.mp = GetMaxMP();
    updatemask |= UPDATE_HP;
}

void CFellowEntity::OnDespawn(CDespawnState& /*unused*/)
{
    if (GetHPP() > 0)
    {
        luautils::OnMobDespawn(this);
    }

    releaseFromMaster();
    FadeOut();
    PAI->EventHandler.triggerListener("DESPAWN", this);
}

void CFellowEntity::releaseFromMaster()
{
    if (auto* PChar = dynamic_cast<CCharEntity*>(PMaster); PChar && PChar->PFellow == this)
    {
        PChar->PFellow = nullptr;
    }
}

void CFellowEntity::OnWeaponSkillFinished(CWeaponSkillState& state, action_t& action)
{
    CBattleEntity::OnWeaponSkillFinished(state, action);

    auto* PWeaponSkill  = state.GetSkill();
    auto* PBattleTarget = state.target().resolve<CBattleEntity>();
    if (!PBattleTarget)
    {
        return;
    }

    int16 tp = state.GetSpentTP();
    tp       = battleutils::CalculateWeaponSkillTP(this, PWeaponSkill, tp);

    if (distance(loc.p, PBattleTarget->loc.p) <= PWeaponSkill->getRange() + PBattleTarget->modelHitboxSize + modelHitboxSize)
    {
        PAI->TargetFind->reset();
        if (PWeaponSkill->isAoE())
        {
            PAI->TargetFind->findWithinArea(PBattleTarget, AOE_RADIUS::TARGET, PWeaponSkill->getRadius(), FINDFLAGS_NONE, xi::TargetType::None);
        }
        else
        {
            PAI->TargetFind->findSingleTarget(PBattleTarget, FINDFLAGS_NONE, xi::TargetType::None);
        }

        if (PAI->TargetFind->m_targets.empty())
        {
            // There used to be an assumed interrupt handler
            // Add a test and capture before reintroducing.
            return;
        }

        for (auto&& PTarget : PAI->TargetFind->m_targets)
        {
            bool             primary      = PTarget == PBattleTarget;
            action_target_t& actionTarget = action.addTarget(PTarget->id);
            action_result_t& actionResult = actionTarget.addResult();

            uint16         tpHitsLanded    = 0;
            uint16         extraHitsLanded = 0;
            int32          damage          = 0;
            CBattleEntity* taChar          = battleutils::getAvailableTrickAttackChar(this, PTarget);

            actionResult.resolution                         = ActionResolution::Hit;
            actionResult.animation                          = PWeaponSkill->getAnimationId();
            std::tie(damage, tpHitsLanded, extraHitsLanded) = luautils::OnUseWeaponSkill(this, PTarget, PWeaponSkill, tp, primary, action, taChar);

            if (!battleutils::isValidSelfTargetWeaponskill(PWeaponSkill->getID()))
            {
                if (primary && PBattleTarget->objtype == TYPE_MOB)
                {
                    luautils::OnWeaponskillHit(PBattleTarget, this, PWeaponSkill->getID());
                }
            }
            else // Self-targetting WS restoring MP
            {
                actionResult.messageID  = primary ? xi::MsgBasic::SkillRecoversMp : xi::MsgBasic::TargetRecoversMp;
                actionResult.resolution = ActionResolution::Hit;
                damage                  = std::max(damage, 0);
                actionResult.param      = addMP(damage);
            }

            if (primary)
            {
                if (actionResult.resolution == ActionResolution::Hit)
                {
                    if (PBattleTarget->health.hp > 0 && PWeaponSkill->getPrimarySkillchain() != 0)
                    {
                        // NOTE: GetSkillChainEffect is INSIDE this if statement because it
                        //  ALTERS the state of the resonance, which misses and non-elemental skills should NOT do.
                        const auto effect = battleutils::GetSkillChainEffect(
                            PBattleTarget,
                            PWeaponSkill->getPrimarySkillchain(),
                            PWeaponSkill->getSecondarySkillchain(),
                            PWeaponSkill->getTertiarySkillchain());
                        if (effect != ActionProcSkillChain::None)
                        {
                            actionResult.recordSkillchain(effect, battleutils::TakeSkillchainDamage(this, PBattleTarget, damage, taChar));
                        }
                    }
                }
            }
        }
    }
    else
    {
        ActionInterrupts::WeaponSkillOutOfRange(this, PBattleTarget);
    }

    this->processActionEffectFlags(action);
}
