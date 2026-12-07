-----------------------------------
-- Area: Mamool Ja Training Grounds (Sagelord Elimination)
--  Mob: Sagelord Molaal Ja
-----------------------------------
mixins = { require('scripts/mixins/weapon_break') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_REST, 1)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    mob:setMobMod(xi.mobMod.NO_LINK, 1)
    mob:setMod(xi.mod.UDMGPHYS, -5000)
    mob:setMod(xi.mod.UDMGMAGIC, -5000)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    xi.assault.contents[xi.assault.mission.SAGELORD_ELIMINATION].onSagelordSpawn(mob)
end

entity.onMobFight = function(mob, target)
    xi.assault.contents[xi.assault.mission.SAGELORD_ELIMINATION].onSagelordFight(mob)
end

return entity
