-----------------------------------
-- Area: Ilrusi Atoll (Extermination and Demolition Duty)
--  Mob: Carrion Crab
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setMod(xi.mod.DMG, 2000)

    if mob:getInstance():getID() == xi.assault.instance.DEMOLITION_DUTY then
        xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onCrabSpawn(mob)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    if
        (optParams.isKiller or optParams.noKiller) and
        mob:getInstance():getID() == xi.assault.instance.EXTERMINATION
    then
        xi.assault.contents[xi.assault.mission.EXTERMINATION].onCarrionDeath(mob, ID.mob.UNDEAD_CRAB)
    end
end

return entity
