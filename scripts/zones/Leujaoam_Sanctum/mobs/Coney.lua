-----------------------------------
-- Area: Leujaoam Sanctum (Shanarha Grass Conservation)
--  Mob: Coney
-----------------------------------
---@type TMobEntity
local entity = {}

local function grassConservation()
    return xi.assault.contents[xi.assault.mission.SHANARHA_GRASS_CONSERVATION]
end

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_WIDESCAN, 1)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    grassConservation().onConeySpawn(mob)
end

entity.onMobRoam = function(mob)
    grassConservation().onConeyRoam(mob)
end

entity.onMobEngage = function(mob, target)
    grassConservation().onConeyEngage(mob)
end

entity.onMobDisengage = function(mob)
    grassConservation().onConeyDisengage(mob)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        local instance = mob:getInstance()
        if instance then
            instance:setProgress(instance:getProgress() + 1)
        end
    end
end

return entity
