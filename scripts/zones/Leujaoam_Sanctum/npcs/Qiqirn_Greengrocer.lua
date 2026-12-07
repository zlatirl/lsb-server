-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Qiqirn Greengrocer (Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onGreengrocerTrigger(player, npc)
end

return entity
