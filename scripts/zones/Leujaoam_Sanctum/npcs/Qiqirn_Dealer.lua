-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Qiqirn Dealer (Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onDealerTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onDealerEventFinish(player, csid, option)
end

return entity
