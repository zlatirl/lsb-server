-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Vegetation (Shanarha Grass Conservation)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    xi.assault.contents[xi.assault.mission.SHANARHA_GRASS_CONSERVATION].onVegetationTrigger(player, npc)
end

return entity
