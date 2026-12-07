-----------------------------------
-- Area: Leujaoam Sanctum (Orichalcum Survey)
--  Mob: Mineral Eater
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        xi.assault.contents[xi.assault.mission.ORICHALCUM_SURVEY].onMineralEaterDeath(mob)
    end
end

return entity
