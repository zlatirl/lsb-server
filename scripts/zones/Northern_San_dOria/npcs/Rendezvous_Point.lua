-----------------------------------
-- Area: Northern San d'Oria
--  NPC: Rendezvous Point
-----------------------------------
---@type TNpcEntity
local entity = {}

local events =
{
    menu   = 779,
    manual = 781,
}

entity.onTrigger = function(player, npc)
    xi.fellow.rendezvous.onTrigger(player, npc, events)
end

entity.onEventUpdate = function(player, csid, option, npc)
    xi.fellow.rendezvous.onEventUpdate(player, csid, option, npc, events)
end

entity.onEventFinish = function(player, csid, option, npc)
    xi.fellow.rendezvous.onEventFinish(player, csid, option, npc, events)
end

return entity
