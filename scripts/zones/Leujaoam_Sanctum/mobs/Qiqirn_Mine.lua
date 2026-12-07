-----------------------------------
-- Area: Leujaoam Sanctum (Counting Sheep)
--  Mob: Qiqirn Mine
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    local instance = mob:getInstance()

    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    mob:setAutoAttackEnabled(false)
    mob:hideHP(true)
    mob:hideName(true)

    mob:timer(2000, function(mobArg)
        local cage = mobArg:getTarget()

        if cage then
            cage:setUntargetable(false)
        end

        mobArg:useMobAbility(xi.mobSkill.MINE_BLAST)
    end)

    mob:timer(20000, function(mobArg)
        DespawnMob(mobArg:getID(), instance)
    end)
end

return entity
