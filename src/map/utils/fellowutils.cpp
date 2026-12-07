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

#include "fellowutils.h"

#include "common/database.h"
#include "common/earth_time.h"
#include "common/logging.h"
#include "common/utils.h"
#include "data/datasets/fellows/dataset.h"
#include "utils/dataset_loader.h"

#include "ai/ai_container.h"
#include "ai/controllers/fellow_controller.h"
#include "entities/char_entity.h"
#include "entities/fellow_entity.h"
#include "enums/msg_basic.h"
#include "items/item_weapon.h"
#include "itemutils.h"
#include "lua/luautils.h"
#include "mobutils.h"
#include "packets/char_status.h"
#include "packets/char_sync.h"
#include "packets/entity_update.h"
#include "packets/s2c/0x02d_battle_message2.h"
#include "party.h"
#include "status_effect_container.h"
#include "zone.h"

#include <algorithm>
#include <functional>
#include <iterator>
#include <limits>
#include <utility>

namespace
{

xi::data::Fellows gFellowData{};

constexpr std::size_t kMaxPartySize = 6;

auto styleJobs(const xi::FellowStyle style) -> std::pair<xi::Job, xi::Job>
{
    switch (style)
    {
        case xi::FellowStyle::Attacker:
        case xi::FellowStyle::Fierce:
            return { xi::Job::WAR, xi::Job::MNK };
        case xi::FellowStyle::Healer:
        case xi::FellowStyle::Soothing:
            return { xi::Job::WHM, xi::Job::WAR };
        default:
            return { xi::Job::PLD, xi::Job::WAR };
    }
}

auto headModel(const fellowutils::FellowData_t& data) -> uint16
{
    const auto style = gFellowData.Headgear.find(data.Head);
    if (style == gFellowData.Headgear.end())
    {
        return 0;
    }

    const auto model = style->second.find(data.Personality);
    return model == style->second.end() ? 0 : model->second;
}

auto armorFor(const uint16 value) -> xi::data::FellowArmor
{
    const auto nation = gFellowData.Armor.find(value / 100);
    if (nation == gFellowData.Armor.end())
    {
        return {};
    }

    const auto tier = nation->second.find(value % 100);
    return tier == nation->second.end() ? xi::data::FellowArmor{} : tier->second;
}

void applyLook(CFellowEntity* PFellow, const fellowutils::FellowData_t& data)
{
    PFellow->look.size  = MODEL_EQUIPPED;
    PFellow->look.race  = static_cast<uint8>(data.Race + 1);
    PFellow->look.face  = data.Face;
    PFellow->look.head  = headModel(data) + 0x1000;
    PFellow->look.body  = armorFor(data.Body).Body + 0x2000;
    PFellow->look.hands = armorFor(data.Hands).Hands + 0x3000;
    PFellow->look.legs  = armorFor(data.Legs).Legs + 0x4000;
    PFellow->look.feet  = armorFor(data.Feet).Feet + 0x5000;
    PFellow->look.main  = 0x6000;
    PFellow->look.sub   = 0x7000;

    const auto* PMain = xi::items::lookup<CItemWeapon>(data.Main);
    if (PMain != nullptr)
    {
        PFellow->look.main = PMain->getModelId() + 0x6000;

        if (PMain->isHandToHand())
        {
            PFellow->look.sub = PMain->getModelId() + 0x7000;
        }
        else if (!PMain->isTwoHanded())
        {
            if (const auto* PSub = xi::items::lookup<CItemEquipment>(data.Sub); PSub != nullptr)
            {
                PFellow->look.sub = PSub->getModelId() + 0x7000;
            }
        }
    }

    PFellow->modelSize = data.Size > 0 ? static_cast<uint8>(data.Size - 1) : 1;
}

void applyWeapon(CFellowEntity* PFellow, const fellowutils::FellowData_t& data)
{
    const auto* PMain   = xi::items::lookup<CItemWeapon>(data.Main);
    auto*       PWeapon = dynamic_cast<CItemWeapon*>(PFellow->m_Weapons[SLOT_MAIN]);
    if (PMain == nullptr || PWeapon == nullptr)
    {
        return;
    }

    const uint8  level    = PFellow->GetMLevel();
    const uint16 rawDelay = static_cast<uint16>(PMain->getDelay() * 60 / 1000);
    const uint16 bonus    = level >= 75 ? 3 : level >= 60 ? 2
                                          : level >= 50   ? 1
                                                          : 0;

    PWeapon->setSkillType(PMain->getSkillType());
    PWeapon->setMaxHit(PMain->getHitCount());
    PWeapon->setDelay(rawDelay);
    PWeapon->setBaseDelay(rawDelay);
    PWeapon->setDamage(PMain->getDamage() + level / 2 + bonus);
}

void forEachSameZoneMember(CCharEntity* PChar, const std::function<void(CCharEntity*)>& func)
{
    if (PChar->PParty == nullptr)
    {
        func(PChar);
        return;
    }

    for (auto* PMember : PChar->PParty->members)
    {
        if (auto* PCharMember = dynamic_cast<CCharEntity*>(PMember); PCharMember && PCharMember->getZone() == PChar->getZone())
        {
            func(PCharMember);
        }
    }
}

auto sameZoneSlotCount(CCharEntity* PChar) -> std::size_t
{
    std::size_t count = 0;
    forEachSameZoneMember(PChar,
                          [&count](CCharEntity* PMember)
                          {
                              count += 1 + PMember->PTrusts.size() + (PMember->PFellow != nullptr ? 1 : 0);
                          });
    return count;
}

auto oldestSameZoneFellowOwner(CCharEntity* PChar) -> CCharEntity*
{
    CCharEntity* POldest = nullptr;
    forEachSameZoneMember(PChar,
                          [&POldest](CCharEntity* PMember)
                          {
                              if (PMember->PFellow == nullptr || PMember->m_PFellowData == nullptr)
                              {
                                  return;
                              }

                              if (POldest == nullptr || PMember->m_PFellowData->SummonedAt < POldest->m_PFellowData->SummonedAt)
                              {
                                  POldest = PMember;
                              }
                          });
    return POldest;
}

void sendOwnerUpdate(CCharEntity* PChar)
{
    PChar->pushPacket<CCharStatusPacket>(PChar);
    PChar->pushPacket<CCharSyncPacket>(PChar);
}

auto canSummonHere(CCharEntity* PChar) -> bool
{
    return PChar->loc.zone != nullptr && PChar->loc.zone->CanUseMisc(xi::ZoneMisc::Fellow) && !PChar->inMogHouse();
}

auto buildFellow(CCharEntity* PChar, const fellowutils::FellowData_t& data) -> CFellowEntity*
{
    auto* PFellow = new CFellowEntity(PChar);

    PFellow->loc       = PChar->loc;
    PFellow->loc.p     = nearPosition(PChar->loc.p, CFellowController::SpawnDistance, static_cast<float>(M_PI));
    PFellow->m_OwnerID = EntityId(PChar);

    PFellow->name       = CFellowEntity::GetFellowName(data.Race, data.NameId);
    PFellow->packetName = PFellow->name;
    PFellow->isRenamed  = true;

    applyLook(PFellow, data);

    if (data.Race < xi::data::kFellowRaces)
    {
        PFellow->m_Species = static_cast<uint16>(gFellowData.RaceSpecies[data.Race]);
        mobutils::ApplySpecies(PFellow);
    }

    const auto [mainJob, subJob] = styleJobs(data.Style);
    PFellow->SetMJob(static_cast<uint8>(mainJob));
    PFellow->SetSJob(static_cast<uint8>(subJob));
    PFellow->SetMLevel(data.Level);
    PFellow->SetSLevel(data.Level / 2);

    mobutils::CalculateMobStats(PFellow);
    applyWeapon(PFellow, data);

    PFellow->status = xi::Status::Normal;

    return PFellow;
}

void notifyLeave(CCharEntity* PChar)
{
    if (PChar->PFellow != nullptr && PChar->PFellow->isAlive())
    {
        luautils::OnFellowLeave(PChar->PFellow, PChar);
    }
}

auto placeFellow(CCharEntity* PChar) -> CFellowEntity*
{
    if (PChar->PFellow != nullptr)
    {
        return nullptr;
    }

    if (sameZoneSlotCount(PChar) >= kMaxPartySize)
    {
        auto* POldest = oldestSameZoneFellowOwner(PChar);
        if (POldest == nullptr)
        {
            return nullptr;
        }

        notifyLeave(POldest);
        POldest->RemoveFellow();
        sendOwnerUpdate(POldest);
    }

    auto* PFellow = buildFellow(PChar, *PChar->m_PFellowData);

    PFellow->setBattleID(PChar->getBattleID());
    PChar->StatusEffectContainer->CopyConfrontationEffect(PFellow);

    if (PChar->PBattlefield)
    {
        PFellow->PBattlefield = PChar->PBattlefield;
    }

    if (PChar->PInstance)
    {
        PFellow->PInstance = PChar->PInstance;
    }

    PChar->PFellow = PFellow;
    PChar->loc.zone->InsertFELLOW(PFellow);
    PFellow->Spawn();

    return PFellow;
}

auto expNextLevel(const uint8 level) -> uint32
{
    const auto entry = gFellowData.ExpNextLevel.find(level);
    return entry == gFellowData.ExpNextLevel.end() ? 0 : entry->second;
}

auto killExp(const uint8 level, const uint8 mobLevel) -> uint32
{
    const auto band = gFellowData.KillExp.upper_bound(level);
    if (band == gFellowData.KillExp.begin())
    {
        return 0;
    }

    const auto& exps       = std::prev(band)->second;
    const int32 difference = static_cast<int32>(mobLevel) - static_cast<int32>(level);
    if (difference < 0)
    {
        return static_cast<uint32>(std::clamp(200 + difference * 25, 20, 175));
    }

    return exps[std::min<std::size_t>(static_cast<std::size_t>(difference), exps.size() - 1)];
}

void applyLevel(CFellowEntity* PFellow, const fellowutils::FellowData_t& data)
{
    PFellow->SetMLevel(data.Level);
    PFellow->SetSLevel(data.Level / 2);

    mobutils::CalculateMobStats(PFellow);
    applyWeapon(PFellow, data);

    PFellow->health.hp = PFellow->GetMaxHP();
    PFellow->health.mp = PFellow->GetMaxMP();
    PFellow->updatemask |= UPDATE_HP;
}

void addExperience(CCharEntity* PChar, CMobEntity* PMob, const uint32 exp)
{
    auto&        data   = *PChar->m_PFellowData;
    const uint32 needed = expNextLevel(data.Level);
    uint32       total  = data.Exp + exp;

    if (needed == 0 || total < needed)
    {
        data.Exp = static_cast<uint16>(std::min<uint32>(total, std::numeric_limits<uint16>::max()));
        return;
    }

    if (data.Level >= data.LevelCap)
    {
        data.Exp = static_cast<uint16>(needed - 1);
        return;
    }

    total -= needed;
    data.Level += 1;

    if (const uint32 next = expNextLevel(data.Level); next > 0 && total >= next)
    {
        total = next - 1;
    }

    data.Exp = static_cast<uint16>(std::min<uint32>(total, std::numeric_limits<uint16>::max()));

    auto* PFellow = PChar->PFellow;
    applyLevel(PFellow, data);
    PFellow->loc.zone->PushPacket(PFellow, CHAR_INRANGE_SELF, std::make_unique<GP_SERV_COMMAND_BATTLE_MESSAGE2>(PFellow, PMob, data.Level, 0, xi::MsgBasic::LevelUp));
}

} // namespace

namespace fellowutils
{

void LoadStaticData()
{
    ShowInfo("Loading Fellow data");

    gFellowData = xi::data::loadDataset<xi::data::datasets::fellows::Dataset>();
}

auto GetStaticData() -> const xi::data::Fellows&
{
    return gFellowData;
}

auto LoadFellowData(const uint32 charId) -> std::unique_ptr<FellowData_t>
{
    const auto rset = db::preparedStmt("SELECT "
                                       "race, "
                                       "name_id, "
                                       "face, "
                                       "size, "
                                       "personality, "
                                       "style, "
                                       "level, "
                                       "level_cap, "
                                       "exp, "
                                       "bond, "
                                       "bond_cap, "
                                       "options, "
                                       "armor_locks, "
                                       "head, "
                                       "body, "
                                       "hands, "
                                       "legs, "
                                       "feet, "
                                       "main, "
                                       "sub, "
                                       "kills, "
                                       "summon_time_limit, "
                                       "summoned_at, "
                                       "next_pearl, "
                                       "next_tactics, "
                                       "next_rendezvous, "
                                       "zone_hp, "
                                       "zone_mp "
                                       "FROM char_fellow WHERE charid = ? LIMIT 1",
                                       charId);

    if (!rset || !rset->rowsCount() || !rset->next())
    {
        return nullptr;
    }

    auto data = std::make_unique<FellowData_t>();

    data->Race            = rset->get<uint8>("race");
    data->NameId          = rset->get<uint8>("name_id");
    data->Face            = rset->get<uint8>("face");
    data->Size            = rset->get<uint8>("size");
    data->Personality     = rset->get<uint8>("personality");
    data->Style           = static_cast<xi::FellowStyle>(rset->get<uint8>("style"));
    data->Level           = rset->get<uint8>("level");
    data->LevelCap        = rset->get<uint8>("level_cap");
    data->Exp             = rset->get<uint16>("exp");
    data->Bond            = rset->get<uint8>("bond");
    data->BondCap         = rset->get<uint8>("bond_cap");
    data->Options         = static_cast<xi::FellowOption>(rset->get<uint32>("options"));
    data->ArmorLocks      = static_cast<xi::FellowArmorLock>(rset->get<uint8>("armor_locks"));
    data->Head            = rset->get<uint8>("head");
    data->Body            = rset->get<uint16>("body");
    data->Hands           = rset->get<uint16>("hands");
    data->Legs            = rset->get<uint16>("legs");
    data->Feet            = rset->get<uint16>("feet");
    data->Main            = rset->get<uint16>("main");
    data->Sub             = rset->get<uint16>("sub");
    data->Kills           = rset->get<uint16>("kills");
    data->SummonTimeLimit = rset->get<uint16>("summon_time_limit");
    data->SummonedAt      = rset->get<uint32>("summoned_at");
    data->NextPearl       = rset->get<uint32>("next_pearl");
    data->NextTactics     = rset->get<uint32>("next_tactics");
    data->NextRendezvous  = rset->get<uint32>("next_rendezvous");
    data->ZoneHP          = rset->get<uint16>("zone_hp");
    data->ZoneMP          = rset->get<uint16>("zone_mp");

    return data;
}

void SaveFellowData(const uint32 charId, const FellowData_t& data)
{
    constexpr auto query =
        "INSERT INTO char_fellow SET "
        "charid = ?, "
        "race = ?, "
        "name_id = ?, "
        "face = ?, "
        "size = ?, "
        "personality = ?, "
        "style = ?, "
        "level = ?, "
        "level_cap = ?, "
        "exp = ?, "
        "bond = ?, "
        "bond_cap = ?, "
        "options = ?, "
        "armor_locks = ?, "
        "head = ?, "
        "body = ?, "
        "hands = ?, "
        "legs = ?, "
        "feet = ?, "
        "main = ?, "
        "sub = ?, "
        "kills = ?, "
        "summon_time_limit = ?, "
        "summoned_at = ?, "
        "next_pearl = ?, "
        "next_tactics = ?, "
        "next_rendezvous = ?, "
        "zone_hp = ?, "
        "zone_mp = ? "
        "ON DUPLICATE KEY UPDATE "
        "race = VALUES(race), "
        "name_id = VALUES(name_id), "
        "face = VALUES(face), "
        "size = VALUES(size), "
        "personality = VALUES(personality), "
        "style = VALUES(style), "
        "level = VALUES(level), "
        "level_cap = VALUES(level_cap), "
        "exp = VALUES(exp), "
        "bond = VALUES(bond), "
        "bond_cap = VALUES(bond_cap), "
        "options = VALUES(options), "
        "armor_locks = VALUES(armor_locks), "
        "head = VALUES(head), "
        "body = VALUES(body), "
        "hands = VALUES(hands), "
        "legs = VALUES(legs), "
        "feet = VALUES(feet), "
        "main = VALUES(main), "
        "sub = VALUES(sub), "
        "kills = VALUES(kills), "
        "summon_time_limit = VALUES(summon_time_limit), "
        "summoned_at = VALUES(summoned_at), "
        "next_pearl = VALUES(next_pearl), "
        "next_tactics = VALUES(next_tactics), "
        "next_rendezvous = VALUES(next_rendezvous), "
        "zone_hp = VALUES(zone_hp), "
        "zone_mp = VALUES(zone_mp)";

    db::preparedStmt(
        query,
        charId,
        data.Race,
        data.NameId,
        data.Face,
        data.Size,
        data.Personality,
        std::to_underlying(data.Style),
        data.Level,
        data.LevelCap,
        data.Exp,
        data.Bond,
        data.BondCap,
        std::to_underlying(data.Options),
        std::to_underlying(data.ArmorLocks),
        data.Head,
        data.Body,
        data.Hands,
        data.Legs,
        data.Feet,
        data.Main,
        data.Sub,
        data.Kills,
        data.SummonTimeLimit,
        data.SummonedAt,
        data.NextPearl,
        data.NextTactics,
        data.NextRendezvous,
        data.ZoneHP,
        data.ZoneMP);
}

void DeleteFellowData(const uint32 charId)
{
    db::preparedStmt("DELETE FROM char_fellow WHERE charid = ?", charId);
}

auto CreateFellowData(CCharEntity* PChar) -> FellowData_t*
{
    if (PChar == nullptr)
    {
        return nullptr;
    }

    if (PChar->m_PFellowData == nullptr)
    {
        PChar->m_PFellowData = std::make_unique<FellowData_t>();
        SaveFellowData(PChar->id, *PChar->m_PFellowData);
    }

    return PChar->m_PFellowData.get();
}

void WriteFellowData(CCharEntity* PChar)
{
    if (PChar == nullptr || PChar->m_PFellowData == nullptr)
    {
        return;
    }

    SaveFellowData(PChar->id, *PChar->m_PFellowData);
}

void RemoveFellowData(CCharEntity* PChar)
{
    if (PChar == nullptr)
    {
        return;
    }

    DespawnFellow(PChar);
    PChar->m_PFellowData.reset();
    DeleteFellowData(PChar->id);
}

auto GetSummonTimeLimit(const FellowData_t& data) -> uint16
{
    uint16 minutes = 0;
    for (const auto& [familiarity, value] : gFellowData.SummonMinutes)
    {
        if (data.Bond >= familiarity)
        {
            minutes = value;
        }
    }

    return static_cast<uint16>(minutes * 60);
}

auto IsSummonExpired(const FellowData_t& data, const uint32 grace) -> bool
{
    return data.SummonTimeLimit > 0 && earth_time::timestamp() >= data.SummonedAt + data.SummonTimeLimit + grace;
}

auto GetExpNextLevel(const uint8 level) -> uint32
{
    return expNextLevel(level);
}

auto GetKillLimit(const FellowData_t& data) -> uint16
{
    uint16 kills = 0;
    for (const auto& [familiarity, value] : gFellowData.KillLimit)
    {
        if (data.Bond >= familiarity)
        {
            kills = value;
        }
    }

    return kills;
}

auto SpawnFellow(CCharEntity* PChar, const bool ignoreZone) -> CFellowEntity*
{
    if (PChar == nullptr || PChar->m_PFellowData == nullptr || (!ignoreZone && !canSummonHere(PChar)))
    {
        return nullptr;
    }

    auto* PFellow = placeFellow(PChar);
    if (PFellow == nullptr)
    {
        return nullptr;
    }

    auto& data           = *PChar->m_PFellowData;
    data.SummonedAt      = earth_time::timestamp();
    data.SummonTimeLimit = GetSummonTimeLimit(data);
    data.Kills           = 0;
    data.ZoneHP          = 0;
    data.ZoneMP          = 0;
    SaveFellowData(PChar->id, data);

    sendOwnerUpdate(PChar);

    return PFellow;
}

void DespawnFellow(CCharEntity* PChar)
{
    if (PChar == nullptr || PChar->PFellow == nullptr)
    {
        return;
    }

    notifyLeave(PChar);
    PChar->RemoveFellow();
    sendOwnerUpdate(PChar);
}

void RefreshFellow(CCharEntity* PChar)
{
    if (PChar == nullptr || PChar->PFellow == nullptr || PChar->m_PFellowData == nullptr)
    {
        return;
    }

    auto* PFellow = PChar->PFellow;

    applyLook(PFellow, *PChar->m_PFellowData);

    if (PFellow->GetMLevel() != PChar->m_PFellowData->Level)
    {
        applyLevel(PFellow, *PChar->m_PFellowData);
    }
    else
    {
        applyWeapon(PFellow, *PChar->m_PFellowData);
    }

    if (PFellow->loc.zone != nullptr)
    {
        PFellow->loc.zone->UpdateEntityPacket(PFellow, ENTITY_SPAWN, UPDATE_ALL_MOB);
    }
}

auto GetPartyFellowCount(CCharEntity* PChar) -> uint8
{
    if (PChar == nullptr)
    {
        return 0;
    }

    uint8 count = 0;
    forEachSameZoneMember(PChar,
                          [&count](CCharEntity* PMember)
                          {
                              if (PMember->PFellow != nullptr)
                              {
                                  ++count;
                              }
                          });
    return count;
}

void EnforcePartyLimit(CCharEntity* PChar)
{
    if (PChar == nullptr)
    {
        return;
    }

    while (sameZoneSlotCount(PChar) > kMaxPartySize)
    {
        auto* POldest = oldestSameZoneFellowOwner(PChar);
        if (POldest == nullptr)
        {
            return;
        }

        DespawnFellow(POldest);
    }
}

void SaveZoningState(CCharEntity* PChar)
{
    if (PChar == nullptr || PChar->m_PFellowData == nullptr)
    {
        return;
    }

    auto& data = *PChar->m_PFellowData;

    if (PChar->PFellow != nullptr && PChar->PFellow->isAlive())
    {
        notifyLeave(PChar);
        data.ZoneHP = static_cast<uint16>(PChar->PFellow->health.hp);
        data.ZoneMP = static_cast<uint16>(PChar->PFellow->health.mp);
    }
    else
    {
        data.ZoneHP = 0;
        data.ZoneMP = 0;
    }

    SaveFellowData(PChar->id, data);
}

void RespawnAfterZoning(CCharEntity* PChar)
{
    if (PChar == nullptr || PChar->m_PFellowData == nullptr || PChar->m_PFellowData->ZoneHP == 0)
    {
        return;
    }

    auto&        data = *PChar->m_PFellowData;
    const uint16 hp   = data.ZoneHP;
    const uint16 mp   = data.ZoneMP;

    data.ZoneHP = 0;
    data.ZoneMP = 0;
    SaveFellowData(PChar->id, data);

    if (!canSummonHere(PChar) || IsSummonExpired(data))
    {
        return;
    }

    auto* PFellow = placeFellow(PChar);
    if (PFellow == nullptr)
    {
        return;
    }

    PFellow->health.hp = std::min<int32>(hp, PFellow->GetMaxHP());
    PFellow->health.mp = std::min<int32>(mp, PFellow->GetMaxMP());
    PFellow->updatemask |= UPDATE_HP;

    sendOwnerUpdate(PChar);
}

void OnMobKilled(CCharEntity* PChar, CMobEntity* PMob)
{
    if (PChar == nullptr || PMob == nullptr || PChar->PFellow == nullptr || PChar->m_PFellowData == nullptr)
    {
        return;
    }

    auto* PFellow = PChar->PFellow;
    if (PFellow->isDead() || PFellow->getZone() != PMob->getZone() || distance(PChar->loc.p, PMob->loc.p) > 100)
    {
        return;
    }

    auto& data = *PChar->m_PFellowData;
    addExperience(PChar, PMob, killExp(data.Level, PMob->GetMLevel()));
    data.Kills = static_cast<uint16>(std::min<uint32>(data.Kills + 1, std::numeric_limits<uint16>::max()));
    SaveFellowData(PChar->id, data);

    luautils::OnFellowKill(PFellow, PChar, data.Kills, GetKillLimit(data));
}

} // namespace fellowutils
