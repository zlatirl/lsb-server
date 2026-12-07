-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Qiqirn Mine Baron (Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onMineBaronTrigger(player, npc)
end

return entity
