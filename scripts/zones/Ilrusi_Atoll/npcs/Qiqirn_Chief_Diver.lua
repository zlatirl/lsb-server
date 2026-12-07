-----------------------------------
-- Area: Ilrusi Atoll (Searat Salvation)
--  NPC: Qiqirn Chief Diver
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.SEARAT_SALVATION].onChiefDiverTrigger(player, npc)
end

return entity
