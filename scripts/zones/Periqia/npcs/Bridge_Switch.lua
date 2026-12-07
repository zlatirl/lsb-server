-----------------------------------
-- Area: Periqia
--  NPC: Bridge Switch (Building Bridges)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.BUILDING_BRIDGES].onBridgeSwitchTrigger(player, npc)
end

return entity
