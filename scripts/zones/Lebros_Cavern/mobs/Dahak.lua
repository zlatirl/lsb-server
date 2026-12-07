-----------------------------------
-- Area: Lebros Cavern (Evade and Escape)
--  Mob: Dahak
-----------------------------------
mixins = { require('scripts/mixins/draw_in') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    mob:setMobMod(xi.mobMod.DETECTION, xi.detects.SIGHT)
    mob:setTrueDetection(true)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setRoamFlags(xi.roamFlag.SCRIPTED)
    mob:setBaseSpeed(45)
    mob:setLocalVar('pathPoint', 1)
end

entity.onMobRoam = function(mob)
    xi.assault.contents[xi.assault.mission.EVADE_AND_ESCAPE].dahakPatrol(mob)
end

entity.onMobFight = function(mob, target)
    if mob:checkDistance(target) > 40 then
        mob:disengage()
        mob:resetEnmity()
    end
end

entity.onMobDisengage = function(mob)
    xi.assault.contents[xi.assault.mission.EVADE_AND_ESCAPE].dahakPatrol(mob)
end

return entity
