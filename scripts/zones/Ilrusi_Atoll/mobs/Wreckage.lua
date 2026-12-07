-----------------------------------
-- Area: Ilrusi Atoll (Demolition Duty)
--  Mob: Wreckage
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    mob:setMobMod(xi.mobMod.NO_AGGRO, 1)
    mob:setAggressive(false)
    mob:setMod(xi.mod.DMG, -5000)
    mob:setMod(xi.mod.EVA, -999)
    mob:setAutoAttackEnabled(false)

    mob:addListener('WEAPONSKILL_TAKE', 'WRECKAGE_WEAPONSKILL_TAKE', function(attacker, target, skill)
        xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onWreckageWeaponskillTake(target, attacker, skill)
    end)
end

entity.onMobDeath = function(mob, player, optParams)
    xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onWreckageDeath(mob)
end

return entity
