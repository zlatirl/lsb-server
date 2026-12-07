-----------------------------------
-- Area: Periqia (Saving Private Ryaaf)
--  Mob: Cursed Chigoe
-----------------------------------
mixins = { require('scripts/mixins/families/chigoe') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.ADD_EFFECT, 1)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onAdditionalEffect = function(mob, target, damage)
    return xi.mob.onAddEffect(mob, target, damage, xi.mob.ae.CURSE)
end

return entity
