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
#include "data/yaml/enum_token.h"
#include "data/yaml/schema_annotations.h"

#include <glaze/glaze.hpp>

#include <map>
#include <string_view>
#include <vector>

namespace xi::data::datasets::fellows::wire
{

using SpeciesToken = yaml::EnumToken<xi::Species>;

struct Races
{
    SpeciesToken hume_male;
    SpeciesToken hume_female;
    SpeciesToken elvaan_male;
    SpeciesToken elvaan_female;
    SpeciesToken tarutaru_male;
    SpeciesToken tarutaru_female;
    SpeciesToken mithra;
    SpeciesToken galka;
};

struct Armor
{
    uint16 body;
    uint16 hands;
    uint16 legs;
    uint16 feet;
};

struct Tables
{
    Races                                    races;
    HashMap<uint16, HashMap<uint16, uint16>> headgear;
    HashMap<uint16, HashMap<uint16, Armor>>  armor;
    std::map<uint16, uint16>                 summon_minutes;
    std::map<uint16, uint16>                 kill_limit;
    std::map<uint16, uint32>                 exp_next_level;
    std::map<uint16, std::vector<uint16>>    kill_exp;
};

struct Document
{
    Tables fellows;

    using YamlRoot = yaml::DatasetRoot<&Document::fellows>;
};

} // namespace xi::data::datasets::fellows::wire

template <>
struct glz::meta<xi::data::datasets::fellows::wire::Armor>
{
    static constexpr std::string_view name = "fellow_armor";
};

template <>
struct glz::json_schema<xi::data::datasets::fellows::wire::Tables>
{
    glz::schema races{ .description = "Species each fellow race uses for its base stats." };
    glz::schema headgear{ .description = "Head style, then personality (1-12), to head model." };
    glz::schema armor{ .description = "Nation that owns the region, then armor tier, to body, hands, legs and feet models." };
    glz::schema summon_minutes{ .description = "Familiarity threshold to summon duration in minutes. The highest threshold reached applies." };
    glz::schema kill_limit{ .description = "Familiarity threshold to kills before the fellow leaves. The highest threshold reached applies." };
    glz::schema exp_next_level{ .description = "Fellow level to experience needed for the next level." };
    glz::schema kill_exp{ .description = "Lowest level of a band to experience per kill, by how many levels the mob is above the fellow. The last value covers anything higher." };
};

template <>
struct glz::json_schema<xi::data::datasets::fellows::wire::Document>
{
    glz::schema fellows{ .description = "Adventuring Fellow races, headgear and armor models." };
};
