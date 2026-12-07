-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Mulwahah (Orichalcum Survey)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.ORICHALCUM_SURVEY].onMulwahahTrigger(player, npc)
end

return entity
