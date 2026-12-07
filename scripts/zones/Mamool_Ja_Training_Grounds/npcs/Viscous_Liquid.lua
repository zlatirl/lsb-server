-----------------------------------
-- Area: Mamool Ja Training Grounds
--  NPC: Viscous Liquid (Breaking Morale)
-----------------------------------
---@type TNpcEntity
local entity = {}

local function breakingMorale()
    return xi.assault.contents[xi.assault.mission.BREAKING_MORALE]
end

entity.onTrigger = function(player, npc)
    breakingMorale().onViscousLiquidTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    breakingMorale().onViscousLiquidEventFinish(player, csid, option)
end

return entity
