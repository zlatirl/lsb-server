-----------------------------------
-- Area: Ilrusi Atoll
--  Mob: Imp
-----------------------------------
mixins = { require('scripts/mixins/families/imp') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setMobMod(xi.mobMod.NO_STANDBACK, 1)
    mob:setMobMod(xi.mobMod.DETECTION, bit.bor(xi.detects.SIGHT, xi.detects.HEARING, xi.detects.MAGIC))
end

entity.onMobRoam = function(mob)
    if mob:getInstance():getID() == xi.assault.instance.DEMOLITION_DUTY then
        xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onImpRoam(mob)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    if
        (optParams.isKiller or optParams.noKiller) and
        mob:getInstance():getID() == xi.assault.instance.DEMOLITION_DUTY
    then
        xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onImpDeath(mob)
    end
end

return entity
