-----------------------------------
-- Area: Lebros Cavern
--  NPC: Yazuhma (Lebros Supplies)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.LEBROS_SUPPLIES].onYazuhmaTrigger(player, npc)
end

return entity
