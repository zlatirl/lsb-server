-----------------------------------
-- Area: Aht Urhgan Whitegate
--  NPC: Zasshal
-- Type: Salvage Key Item giver
-- !pos 101.468 -1 -20.088 50
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.salvage.onZasshalTrigger(player, npc)
end

entity.onEventUpdate = function(player, csid, option, npc)
    xi.salvage.onZasshalEventUpdate(player, csid, option, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    xi.salvage.onZasshalEventFinish(player, csid, option, npc)
end

return entity
