-----------------------------------
-- Area: Leujaoam Sanctum (Escort Professor Chanoix)
--  Mob: Frozen Bones
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_STANDBACK, 1)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onMobRoam = function(mob)
    xi.assault.contents[xi.assault.mission.ESCORT_PROFESSOR_CHANOIX].onHunterRoam(mob)
end

return entity
