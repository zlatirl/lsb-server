-----------------------------------
-- Area: Al'Taieu
--  Mob: Aern's Wynav
-- Note: Called by Absolute Virtue. Casts tier IV and -ga III spells of the current day (Banishga III on Lightsday, Sleepga II on Darksday).
-----------------------------------
---@type TMobEntity
local entity = {}

local daySpells =
{
    [xi.element.FIRE   ] = { xi.magic.spell.FIRE_IV,     xi.magic.spell.FIRAGA_III   },
    [xi.element.EARTH  ] = { xi.magic.spell.STONE_IV,    xi.magic.spell.STONEGA_III  },
    [xi.element.WATER  ] = { xi.magic.spell.WATER_IV,    xi.magic.spell.WATERGA_III  },
    [xi.element.WIND   ] = { xi.magic.spell.AERO_IV,     xi.magic.spell.AEROGA_III   },
    [xi.element.ICE    ] = { xi.magic.spell.BLIZZARD_IV, xi.magic.spell.BLIZZAGA_III },
    [xi.element.THUNDER] = { xi.magic.spell.THUNDER_IV,  xi.magic.spell.THUNDAGA_III },
    [xi.element.LIGHT  ] = { xi.magic.spell.BANISHGA_III                             },
    [xi.element.DARK   ] = { xi.magic.spell.SLEEPGA_II                               },
}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.MAGIC_COOL, 30)
end

entity.onMobSpawn = function(mob)
    mob:setMod(xi.mod.MOVE_SPEED_STACKABLE, 20)
end

entity.onMobSpellChoose = function(mob, target, spellId)
    return utils.randomEntry(daySpells[VanadielDayElement()])
end

return entity
