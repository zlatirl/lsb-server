/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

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

#include "fellow_controller.h"

#include "ai/ai_container.h"
#include "ai/controllers/player_controller.h"
#include "ai/helpers/pathfind.h"
#include "common/settings.h"
#include "entities/char_entity.h"
#include "entities/fellow_entity.h"
#include "lua/luautils.h"
#include "status_effect_container.h"
#include "utils/fellowutils.h"

CFellowController::CFellowController(CCharEntity* PChar, CFellowEntity* PFellow)
: CMobController(PFellow)
{
}

CFellowController::~CFellowController()
{
    if (POwner->PAI)
    {
        if (POwner->PAI->IsEngaged())
        {
            POwner->PAI->Internal_Disengage();
        }
        POwner->PAI->PathFind.reset();
    }

    POwner->allegiance = xi::Allegiance::Player;
    POwner->status     = xi::Status::Disappear;
}

void CFellowController::Despawn()
{
    if (auto* PChar = dynamic_cast<CCharEntity*>(POwner->PMaster); PChar && PChar->PFellow == POwner)
    {
        PChar->PFellow = nullptr;
    }

    POwner->PMaster   = nullptr;
    POwner->animation = xi::Animation::Despawn;
    CMobController::Despawn();
}

auto CFellowController::Tick(timer::time_point tick) -> Task<void>
{
    TracyZoneScoped;
    TracyZoneString(POwner->getName());

    m_Tick = tick;

    if (!POwner->PMaster)
    {
        co_return;
    }

    if (POwner->PMaster->isCharmed)
    {
        this->Despawn();
        co_return;
    }

    if (auto* PChar = dynamic_cast<CCharEntity*>(POwner->PMaster);
        PChar &&
        (PChar->isDead() || PChar->isMounted() || (PChar->m_PFellowData && fellowutils::IsSummonExpired(*PChar->m_PFellowData, ExpiryGrace))))
    {
        fellowutils::DespawnFellow(PChar);
        co_return;
    }

    if (POwner->PAI->IsEngaged())
    {
        co_await DoCombatTick(tick);
    }
    else if (!POwner->isDead())
    {
        co_await DoRoamTick(tick);
    }

    co_return;
}

auto CFellowController::DoCombatTick(timer::time_point tick) -> Task<void>
{
    TracyZoneScoped;

    auto*      PMaster     = POwner->PMaster;
    const bool independent = POwner->GetLocalVar("independent") != 0;

    if (!independent && !PMaster->PAI->IsEngaged())
    {
        POwner->PAI->Internal_Disengage();
        co_return;
    }

    if (!independent && POwner->battleTarget() != PMaster->battleTarget())
    {
        POwner->PAI->Internal_ChangeTarget(PMaster->battleTarget());
    }

    setTarget(POwner->GetBattleTarget());
    auto* PTarget = target().resolve<CBattleEntity>();

    if (PTarget == nullptr || PTarget->isDead())
    {
        POwner->PAI->Internal_Disengage();
        co_return;
    }

    luautils::OnMobFight(POwner, PTarget);

    if (POwner->PAI->CanFollowPath() && POwner->GetSpeed() > 0)
    {
        const float distanceToTarget = distance(POwner->loc.p, PTarget->loc.p);

        POwner->PAI->PathFind->LookAt(PTarget->loc.p);

        std::unique_ptr<CBasicPacket> err;
        if (!POwner->CanAttack(PTarget, err) && distanceToTarget > RoamDistance)
        {
            if (!POwner->PAI->PathFind->IsFollowingPath() ||
                distance(POwner->PAI->PathFind->GetDestination(), PTarget->loc.p) > RoamDistance)
            {
                if (!POwner->PAI->PathFind->PathAround(PTarget->loc.p, RoamDistance, PATHFLAG_RUN) &&
                    !POwner->PAI->PathFind->PathInRange(PTarget->loc.p, RoamDistance, PATHFLAG_RUN))
                {
                    POwner->PAI->PathFind->StepTo(PTarget->loc.p, true);
                }
            }
        }
    }

    POwner->PAI->PathFind->FollowPath(m_Tick);

    co_return;
}

auto CFellowController::DoRoamTick(timer::time_point tick) -> Task<void>
{
    TracyZoneScoped;

    auto* PMaster = POwner->PMaster;

    if (auto* PPlayerController = dynamic_cast<CPlayerController*>(PMaster->PAI->GetController());
        PPlayerController && PMaster->PAI->IsEngaged() && PMaster->GetBattleTarget() &&
        PPlayerController->getLastAttackTime() > timer::now() - 1s)
    {
        POwner->PAI->Internal_Engage(PMaster->battleTarget());
        co_return;
    }

    if (!SyncRest())
    {
        FollowMaster();
    }

    if (m_Tick >= m_LastRoamTick + 3s)
    {
        luautils::OnMobRoam(POwner);
        m_LastRoamTick = m_Tick;
    }

    co_return;
}

auto CFellowController::SyncRest() -> bool
{
    const auto masterAnimation = POwner->PMaster->animation;
    const bool masterResting   = masterAnimation == xi::Animation::Healing || masterAnimation == xi::Animation::Sit;

    if (masterResting)
    {
        if (POwner->animation != masterAnimation && !POwner->StatusEffectContainer->HasPreventActionEffect())
        {
            POwner->PAI->PathFind->Clear();
            POwner->StatusEffectContainer->DelStatusEffect(xi::StatusEffect::Healing);
            POwner->animation = masterAnimation;

            if (masterAnimation == xi::Animation::Healing)
            {
                POwner->StatusEffectContainer->AddStatusEffect(xi::StatusEffect::Healing, 0, 0, std::chrono::seconds(settings::get<uint8>("map.HEALING_TICK_DELAY")), 0s);
            }

            POwner->updatemask |= UPDATE_HP;
        }

        return true;
    }

    if (POwner->animation == xi::Animation::Healing || POwner->animation == xi::Animation::Sit)
    {
        POwner->animation = xi::Animation::None;
        POwner->StatusEffectContainer->DelStatusEffect(xi::StatusEffect::Healing);
        POwner->updatemask |= UPDATE_HP;
    }

    return false;
}

void CFellowController::FollowMaster()
{
    auto*       PMaster         = POwner->PMaster;
    const float currentDistance = distance(POwner->loc.p, PMaster->loc.p);

    if (currentDistance < DeclumpDistance)
    {
        position_t awayFromMaster = PMaster->loc.p;
        awayFromMaster.rotation   = worldAngle(PMaster->loc.p, POwner->loc.p);
        const auto spacedPos      = nearPosition(awayFromMaster, FollowTarget + 0.5f, 0.0f);

        if (POwner->PAI->PathFind->ValidPosition(spacedPos) &&
            POwner->PAI->PathFind->PathTo(spacedPos, PATHFLAG_RUN))
        {
            POwner->PAI->PathFind->FollowPath(m_Tick);
        }
    }
    else if (currentDistance > FollowMax)
    {
        if (currentDistance > WarpDistance)
        {
            POwner->PAI->PathFind->WarpTo(PMaster->loc.p);
        }
        else if (!POwner->PAI->PathFind->IsFollowingPath() ||
                 distance(POwner->PAI->PathFind->GetDestination(), PMaster->loc.p) > FollowMax)
        {
            if (!POwner->PAI->PathFind->PathAround(PMaster->loc.p, FollowTarget, PATHFLAG_RUN) &&
                !POwner->PAI->PathFind->PathInRange(PMaster->loc.p, FollowTarget, PATHFLAG_RUN) &&
                POwner->GetSpeed() > 0)
            {
                POwner->PAI->PathFind->StepTo(PMaster->loc.p, true);
            }
        }

        if (POwner->PAI->PathFind->IsFollowingPath())
        {
            POwner->PAI->PathFind->FollowPath(m_Tick);
        }
    }
    else if (POwner->PAI->PathFind->IsFollowingPath())
    {
        POwner->PAI->PathFind->Clear();
    }
}
