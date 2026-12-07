-----------------------------------
-- Area: Ilrusi Atoll (Demolition Duty)
--  NPC: Uzhahn
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.DEMOLITION_DUTY].onUzhahnTrigger(player, npc)
end

return entity
