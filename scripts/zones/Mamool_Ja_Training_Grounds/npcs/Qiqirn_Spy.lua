-----------------------------------
-- Area: Mamool Ja Training Grounds
--  NPC: Qiqirn Spy (The Double Agent)
-----------------------------------
---@type TNpcEntity
local entity = {}

local function doubleAgent()
    return xi.assault.contents[xi.assault.mission.THE_DOUBLE_AGENT]
end

entity.onPath = function(npc)
    doubleAgent().onSpyPath(npc)
end

entity.onTrigger = function(player, npc)
    doubleAgent().onSpyTrigger(player, npc)
end

entity.onEventFinish = function(player, csid, option, npc)
    doubleAgent().onSpyEventFinish(player, csid, option, npc)
end

return entity
