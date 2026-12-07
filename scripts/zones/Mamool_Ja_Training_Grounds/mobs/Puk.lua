-----------------------------------
-- Area: Mamool Ja Training Grounds (The Double Agent)
--  Mob: Puk
-----------------------------------
mixins = { require('scripts/mixins/families/puk') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        mob:timer(180000, function(mobArg)
            local instance = mobArg:getInstance()
            if instance and not instance:completed() then
                SpawnMob(mobArg:getID(), instance)
            end
        end)
    end
end

return entity
