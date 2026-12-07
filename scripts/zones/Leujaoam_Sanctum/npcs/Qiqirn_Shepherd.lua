-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Qiqirn Shepherd (Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

local function countingSheep()
    return xi.assault.contents[xi.assault.mission.COUNTING_SHEEP]
end

entity.onPath = function(npc)
    countingSheep().onShepherdPath(npc)
end

entity.onTrigger = function(player, npc)
    countingSheep().onShepherdTrigger(player, npc)
end

return entity
