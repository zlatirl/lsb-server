-----------------------------------
-- Area: Periqia (Shooting Down the Baron)
--  Mob: Black Baron
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_WIDESCAN, 1)
    mob:setMobMod(xi.mobMod.NO_REST, 1)
    mob:setMobMod(xi.mobMod.NO_STANDBACK, 1)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    mob:setMobMod(xi.mobMod.DETECTION, xi.detects.SIGHT)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    xi.assault.contents[xi.assault.mission.SHOOTING_DOWN_THE_BARON].onBaronSpawn(mob)
end

entity.onMobFight = function(mob, target)
    xi.assault.contents[xi.assault.mission.SHOOTING_DOWN_THE_BARON].onBaronFight(mob)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        local instance = mob:getInstance()
        if instance then
            instance:setProgress(1)
        end
    end
end

return entity
