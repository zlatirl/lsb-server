-----------------------------------
-- Area: Mamool Ja Training Grounds
--  NPC: Supplies Crate (Breaking Morale)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.BREAKING_MORALE].onCrateTrigger(player, npc)
end

return entity
