-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Karakul (Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onKarakulTrigger(player, npc)
end

return entity
