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

#include "common/cbasetypes.h"
#include "common/types/hash_map.h"
#include "data/enums/species.h"

#include <array>
#include <cstddef>
#include <map>
#include <string_view>
#include <vector>

namespace xi::data
{

inline constexpr std::size_t kFellowRaces = 8;

struct FellowArmor
{
    uint16 Body{ 0 };
    uint16 Hands{ 0 };
    uint16 Legs{ 0 };
    uint16 Feet{ 0 };
};

struct Fellows
{
    std::array<xi::Species, kFellowRaces>         RaceSpecies{};
    HashMap<uint16, HashMap<uint16, uint16>>      Headgear;
    HashMap<uint16, HashMap<uint16, FellowArmor>> Armor;
    std::map<uint8, uint16>                       SummonMinutes;
    std::map<uint8, uint16>                       KillLimit;
    std::map<uint8, uint32>                       ExpNextLevel;
    std::map<uint8, std::vector<uint16>>          KillExp;

    auto size() const -> std::size_t
    {
        return RaceSpecies.size() + Headgear.size() + Armor.size() + SummonMinutes.size() + KillLimit.size() + ExpNextLevel.size() + KillExp.size();
    }
};

} // namespace xi::data

namespace xi::data::datasets::fellows::wire
{

struct Document;

}

namespace xi::data::datasets::fellows
{

struct Dataset
{
    using Records      = xi::data::Fellows;
    using YamlDocument = wire::Document;

    static constexpr std::string_view kDataPath{ "fellows" };
    static constexpr std::string_view kTitle{ "Fellows" };
    static constexpr std::string_view kDescription{ "Adventuring Fellow races, headgear and armor models." };

    static auto decode(std::string_view text) -> Records;
};

} // namespace xi::data::datasets::fellows
