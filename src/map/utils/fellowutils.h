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

#pragma once

#include "common/cbasetypes.h"
#include "data/enums/fellow_armor_lock.h"
#include "data/enums/fellow_option.h"
#include "data/enums/fellow_style.h"

#include <memory>

class CCharEntity;
class CFellowEntity;
class CMobEntity;

namespace xi::data
{

struct Fellows;

}

namespace fellowutils
{

struct FellowData_t
{
    uint8               Race{ 0 };
    uint8               NameId{ 0 };
    uint8               Face{ 0 };
    uint8               Size{ 0 };
    uint8               Personality{ 0 };
    xi::FellowStyle     Style{ xi::FellowStyle::Shield };
    uint8               Level{ 30 };
    uint8               LevelCap{ 50 };
    uint16              Exp{ 0 };
    uint8               Bond{ 0 };
    uint8               BondCap{ 30 };
    xi::FellowOption    Options{ xi::FellowOption::SignalLowHp | xi::FellowOption::SignalOther };
    xi::FellowArmorLock ArmorLocks{ xi::FellowArmorLock::None };
    uint8               Head{ 0 };
    uint16              Body{ 0 };
    uint16              Hands{ 0 };
    uint16              Legs{ 0 };
    uint16              Feet{ 0 };
    uint16              Main{ 16530 };
    uint16              Sub{ 12289 };
    uint16              Kills{ 0 };
    uint16              SummonTimeLimit{ 0 };
    uint32              SummonedAt{ 0 };
    uint32              NextPearl{ 0 };
    uint32              NextTactics{ 0 };
    uint32              NextRendezvous{ 0 };
    uint16              ZoneHP{ 0 };
    uint16              ZoneMP{ 0 };
};

void LoadStaticData();
auto GetStaticData() -> const xi::data::Fellows&;

auto LoadFellowData(uint32 charId) -> std::unique_ptr<FellowData_t>;
void SaveFellowData(uint32 charId, const FellowData_t& data);
void DeleteFellowData(uint32 charId);

auto CreateFellowData(CCharEntity* PChar) -> FellowData_t*;
void WriteFellowData(CCharEntity* PChar);
void RemoveFellowData(CCharEntity* PChar);

auto GetSummonTimeLimit(const FellowData_t& data) -> uint16;
auto IsSummonExpired(const FellowData_t& data, uint32 grace = 0) -> bool;
auto GetKillLimit(const FellowData_t& data) -> uint16;
auto GetExpNextLevel(uint8 level) -> uint32;

auto SpawnFellow(CCharEntity* PChar, bool ignoreZone = false) -> CFellowEntity*;
void DespawnFellow(CCharEntity* PChar);
void RefreshFellow(CCharEntity* PChar);

auto GetPartyFellowCount(CCharEntity* PChar) -> uint8;
void EnforcePartyLimit(CCharEntity* PChar);

void SaveZoningState(CCharEntity* PChar);
void RespawnAfterZoning(CCharEntity* PChar);

void OnMobKilled(CCharEntity* PChar, CMobEntity* PMob);

} // namespace fellowutils
