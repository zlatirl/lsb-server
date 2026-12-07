-----------------------------------
-- Area: Lebros Cavern
--  NPC: Switch (Evade and Escape)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.EVADE_AND_ESCAPE].onSwitchTrigger(player, npc)
end

return entity
