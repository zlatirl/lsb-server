-----------------------------------
-- Area: Leujaoam Sanctum
--  NPC: Mining Point (Orichalcum Survey, Counting Sheep)
-----------------------------------
---@type TNpcEntity
local entity = {}

entity.onTrigger = function(player, npc)
    local instance = npc:getInstance()
    if not instance then
        return
    end

    if instance:getID() == xi.assault.instance.ORICHALCUM_SURVEY then
        xi.assault.contents[xi.assault.mission.ORICHALCUM_SURVEY].onMiningPointTrigger(player, npc)
    elseif instance:getID() == xi.assault.instance.COUNTING_SHEEP then
        xi.assault.contents[xi.assault.mission.COUNTING_SHEEP].onMiningPointTrigger(player, npc)
    end
end

return entity
