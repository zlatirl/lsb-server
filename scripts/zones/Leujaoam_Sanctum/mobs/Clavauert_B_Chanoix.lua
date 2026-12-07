-----------------------------------
-- Area: Leujaoam Sanctum (Escort Professor Chanoix)
--  Mob: Clavauert B Chanoix
-----------------------------------
---@type TMobEntity
local entity = {}

local function escort()
    return xi.assault.contents[xi.assault.mission.ESCORT_PROFESSOR_CHANOIX]
end

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    mob:setMobMod(xi.mobMod.NO_REST, 1)
end

entity.onMobSpawn = function(mob)
    escort().onChanoixSpawn(mob)
end

entity.onMobRoam = function(mob)
    escort().onChanoixRoam(mob)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        escort().onChanoixDeath(mob)
    end
end

return entity
