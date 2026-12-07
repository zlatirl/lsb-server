-----------------------------------
-- Area: Leujaoam Sanctum (Orichalcum Survey)
--  Mob: Qiqirn Miner
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

return entity
