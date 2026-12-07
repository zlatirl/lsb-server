-----------------------------------
-- Era Einherjar Entry Gate (Hazhalm Testing Grounds)
-- Touching the gate hands a Glowing Lamp to anyone in the same party or alliance as a chamber's reserving leader,
-- as long as the chamber hasn't been locked by combat yet.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_einherjar_entry_gate')

local function isInAlliance(player, playerId)
    for _, member in ipairs(player:getAlliance()) do
        if member:getID() == playerId then
            return true
        end
    end

    return false
end

m:addOverride('xi.zones.Hazhalm_Testing_Grounds.npcs._260.onTrigger', function(player, npc)
    local ID = zones[xi.zone.HAZHALM_TESTING_GROUNDS]

    for chamberId = xi.einherjar.chamber.ROSSWEISSE, xi.einherjar.chamber.ODIN do
        local chamberData = xi.einherjar.getChamber(chamberId)

        if
            chamberData and
            not chamberData.locked and
            GetSystemTime() < chamberData.endTime and
            isInAlliance(player, chamberData.leaderId)
        then
            if #xi.einherjar.getMatchingLamps(player, chamberId, chamberData.startTime) > 0 then
                break
            end

            if player:getFreeSlotsCount() == 0 then
                player:messageSpecial(ID.text.ITEM_CANNOT_BE_OBTAINED, xi.item.GLOWING_LAMP)
            else
                xi.einherjar.makeLamp(player, chamberId, chamberData.startTime, chamberData.endTime)
                player:messageSpecial(ID.text.ITEM_OBTAINED, xi.item.GLOWING_LAMP)
            end

            return
        end
    end

    super(player, npc)
end)

return m
