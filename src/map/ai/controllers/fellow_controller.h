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

#pragma once

#include "mob_controller.h"

class CCharEntity;
class CFellowEntity;

class CFellowController : public CMobController
{
public:
    CFellowController(CCharEntity* PChar, CFellowEntity* PFellow);
    ~CFellowController() override;

    auto Tick(timer::time_point tick) -> Task<void> override;
    void Despawn() override;

    static constexpr float  SpawnDistance   = { 2.0f };
    static constexpr float  RoamDistance    = { 3.0f };
    static constexpr float  WarpDistance    = { 30.0f };
    static constexpr float  DeclumpDistance = { 1.0f };
    static constexpr float  FollowMax       = { 2.0f };
    static constexpr float  FollowTarget    = { 1.5f };
    static constexpr uint32 ExpiryGrace     = { 10 };

private:
    auto DoCombatTick(timer::time_point tick) -> Task<void> override;
    auto DoRoamTick(timer::time_point tick) -> Task<void> override;
    auto SyncRest() -> bool;
    void FollowMaster();

    timer::time_point m_LastRoamTick{ timer::time_point::min() };
};
