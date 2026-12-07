-----------------------------------
-- Area: Lebros Cavern
--  NPC: Imperial Stormer (Lebros Supplies)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.LEBROS_SUPPLIES].onStormerTrigger(player, npc)
end

return entity
