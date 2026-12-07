-----------------------------------
-- Area: Mamool Ja Training Grounds
--  NPC: Quhaaja (Breaking Morale)
-----------------------------------
---@type TNpcEntity
local entity = {}

local function breakingMorale()
    return xi.assault.contents[xi.assault.mission.BREAKING_MORALE]
end

entity.onTrigger = function(player, npc)
    breakingMorale().onQuhaajaTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    breakingMorale().onQuhaajaEventFinish(player, csid, option, npc)
end

return entity
