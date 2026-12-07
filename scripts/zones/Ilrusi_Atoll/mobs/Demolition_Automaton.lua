-----------------------------------
-- Area: Ilrusi Atoll (Demolition Duty)
--  Mob: Demolition Automaton
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setMobMod(xi.mobMod.NO_REST, 1)
    mob:setMobMod(xi.mobMod.NO_STANDBACK, 1)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    mob:setMod(xi.mod.ATTP, 100)
    mob:setAggressive(false)
    xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onAutomatonSpawn(mob)
end

entity.onMobRoam = function(mob)
    xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onAutomatonRoam(mob)
end

entity.onMobFight = function(mob, target)
    xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onAutomatonFight(mob, target)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onAutomatonDeath(mob)
    end
end

return entity
