-----------------------------------
-- Era Jailer of Love
--   Area: Al'Taieu
-- Absolute Virtue always spawns, unclaimed at its own spawn point, after Jailer of Love is killed.
-- LSB rolls 25% and spawns it claimed to the top enmity player; that roll lives in onMobDeath,
-- so it's replaced here.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_jailer_of_love')

local function cleanupPets(mob)
    local jolId = zones[xi.zone.ALTAIEU].mob.JAILER_OF_LOVE

    mob:clearTimerQueue()

    for i = jolId + 1, jolId + 27 do
        local pet = GetMobByID(i)
        if pet and pet:isSpawned() then
            DespawnMob(i)
        end
    end
end

m:addOverride('xi.zones.AlTaieu.mobs.Jailer_of_Love.onMobDeath', function(mob, player, optParams)
    cleanupPets(mob)
    mob:setLocalVar('killed', 1)
end)

m:addOverride('xi.zones.AlTaieu.mobs.Jailer_of_Love.onMobDespawn', function(mob)
    super(mob)

    if mob:getLocalVar('killed') == 0 then
        return
    end

    mob:setLocalVar('killed', 0)
    SpawnMob(zones[xi.zone.ALTAIEU].mob.ABSOLUTE_VIRTUE)
end)

return m
