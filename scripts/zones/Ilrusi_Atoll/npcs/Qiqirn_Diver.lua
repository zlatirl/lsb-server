-----------------------------------
-- Area: Ilrusi Atoll (Searat Salvation)
--  NPC: Qiqirn Diver
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.SEARAT_SALVATION].onDiverTrigger(player, npc)
end

entity.onPath = function(npc)
    xi.assault.contents[xi.assault.mission.SEARAT_SALVATION].onDiverPath(npc)
end

return entity
