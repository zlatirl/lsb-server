-----------------------------------
-- Area: Ilrusi Atoll (Searat Salvation)
--  NPC: Giant Orobon
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.SEARAT_SALVATION].onOrobonTrigger(player, npc)
end

entity.onPath = function(npc)
    xi.assault.contents[xi.assault.mission.SEARAT_SALVATION].onOrobonPath(npc)
end

return entity
