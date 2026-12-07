-----------------------------------
-- Area: Mamool Ja Training Grounds (Breaking Morale)
--  Mob: Mamool Ja Trainer
-----------------------------------
mixins = { require('scripts/mixins/weapon_break') }
-----------------------------------
---@type TMobEntity
local entity = {}

local function breakingMorale()
    return xi.assault.contents[xi.assault.mission.BREAKING_MORALE]
end

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setAggressive(false)
    mob:setSpellList(0)
end

entity.onMobRoam = function(mob)
    breakingMorale().onMamoolRoam(mob, 10)
end

entity.onMobFight = function(mob, target)
    breakingMorale().onTrainerFight(mob, target)
end

return entity
