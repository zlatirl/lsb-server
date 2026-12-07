-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Harvesting Point (Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onHarvestPointTrigger(player, npc)
end

return entity
