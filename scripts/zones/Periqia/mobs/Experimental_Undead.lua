-----------------------------------
-- Area: Periqia (Saving Private Ryaaf)
--  Mob: Experimental Undead
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    xi.assault.contents[xi.assault.mission.SAVING_PRIVATE_RYAAF].onExperimentalUndeadSpawn(mob)
end

entity.onMobFight = function(mob, target)
    if mob:checkDistance(target) >= 45 then
        mob:disengage()
    end
end

entity.onMobDisengage = function(mob)
    xi.assault.contents[xi.assault.mission.SAVING_PRIVATE_RYAAF].onExperimentalUndeadDisengage(mob)
end

return entity
