-----------------------------------
-- Era Absolute Virtue
--   Area: Al'Taieu
-- Despawns after 10 minutes idle (LSB: 3), and 2 hours after it is first engaged.
-- On kill: Killed_AV counter and the Tulfaire Companion key item.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_absolute_virtue')

local mobPath     = 'xi.zones.AlTaieu.mobs.Absolute_Virtue'
local idleTime    = 600
local fightLength = 7200

local function checkDespawn(mob)
    local fightEnd = mob:getLocalVar('fightEnd')

    if fightEnd > 0 and GetSystemTime() > fightEnd then
        DespawnMob(mob:getID())
    end
end

m:addOverride(mobPath .. '.onMobSpawn', function(mob)
    super(mob)

    mob:setMobMod(xi.mobMod.IDLE_DESPAWN, idleTime)
    mob:setLocalVar('fightEnd', 0)
end)

m:addOverride(mobPath .. '.onMobEngage', function(mob, target)
    super(mob, target)

    if mob:getLocalVar('fightEnd') == 0 then
        mob:setLocalVar('fightEnd', GetSystemTime() + fightLength)
    end
end)

m:addOverride(mobPath .. '.onMobRoam', function(mob)
    super(mob)

    checkDespawn(mob)
end)

m:addOverride(mobPath .. '.onMobFight', function(mob, target)
    super(mob, target)

    checkDespawn(mob)
end)

m:addOverride(mobPath .. '.onMobDeath', function(mob, player, optParams)
    super(mob, player, optParams)

    if not player then
        return
    end

    player:incrementCharVar('Killed_AV', 1)

    if not player:hasKeyItem(xi.keyItem.TULFAIRE_COMPANION) then
        npcUtil.giveKeyItem(player, xi.keyItem.TULFAIRE_COMPANION)
    end
end)

return m
