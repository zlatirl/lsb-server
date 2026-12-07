-----------------------------------
-- Area: Upper Jeuno
--  NPC: Luto Mewrilah
-- !pos -52 0 46 244
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrade = function(player, npc, trade)
    xi.fellow.luto.onTrade(player, npc, trade)
end

entity.onTrigger = function(player, npc)
    xi.fellow.luto.onTrigger(player, npc)
end

return entity
