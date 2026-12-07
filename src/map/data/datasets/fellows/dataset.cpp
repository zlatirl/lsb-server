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

#include "data/datasets/fellows/dataset.h"

#include "data/datasets/fellows/yaml.h"
#include "data/yaml/enum_token.h"
#include "data/yaml/read.h"

#include <fmt/format.h>

#include <array>
#include <stdexcept>
#include <string_view>

namespace xi::data::datasets::fellows
{

namespace
{

constexpr uint16 kArmorTiers = 12;

} // namespace

auto Dataset::decode(const std::string_view text) -> Records
{
    const auto source = yaml::read<YamlDocument>(text).fellows;

    Fellows fellows{};

    const auto races = std::array{
        &source.races.hume_male,
        &source.races.hume_female,
        &source.races.elvaan_male,
        &source.races.elvaan_female,
        &source.races.tarutaru_male,
        &source.races.tarutaru_female,
        &source.races.mithra,
        &source.races.galka,
    };

    for (std::size_t race = 0; race < kFellowRaces; ++race)
    {
        fellows.RaceSpecies[race] = yaml::resolveEnum(*races[race]);
    }

    fellows.Headgear = source.headgear;

    for (const auto& [nation, tiers] : source.armor)
    {
        for (uint16 tier = 0; tier < kArmorTiers; ++tier)
        {
            if (!tiers.contains(tier))
            {
                throw std::runtime_error(fmt::format("armor nation {} is missing tier {}", nation, tier));
            }
        }

        auto& slots = fellows.Armor[nation];
        for (const auto& [tier, armor] : tiers)
        {
            slots[tier] = FellowArmor{
                .Body  = armor.body,
                .Hands = armor.hands,
                .Legs  = armor.legs,
                .Feet  = armor.feet,
            };
        }
    }

    if (!source.summon_minutes.contains(0))
    {
        throw std::runtime_error("summon_minutes is missing familiarity 0");
    }

    for (const auto& [familiarity, minutes] : source.summon_minutes)
    {
        fellows.SummonMinutes[static_cast<uint8>(familiarity)] = minutes;
    }

    if (!source.kill_limit.contains(0))
    {
        throw std::runtime_error("kill_limit is missing familiarity 0");
    }

    for (const auto& [familiarity, kills] : source.kill_limit)
    {
        fellows.KillLimit[static_cast<uint8>(familiarity)] = kills;
    }

    for (const auto& [level, exp] : source.exp_next_level)
    {
        fellows.ExpNextLevel[static_cast<uint8>(level)] = exp;
    }

    for (const auto& [level, exps] : source.kill_exp)
    {
        if (exps.empty())
        {
            throw std::runtime_error(fmt::format("kill_exp level {} has no values", level));
        }

        fellows.KillExp[static_cast<uint8>(level)] = exps;
    }

    return fellows;
}

} // namespace xi::data::datasets::fellows
