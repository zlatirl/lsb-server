-----------------------------------
-- Zone: Hazhalm_Testing_Grounds (78)
-----------------------------------
---@type TZone
local zoneObject = {}

local function isPastGate(player)
    return player:getXPos() < 486
end

zoneObject.onInitialize = function(zone)
end

zoneObject.onZoneOut = function(player)
    local inEinherjar = player:getCharVar('[ein]chamber')
    if inEinherjar then
        local chamberData = xi.einherjar.getChamber(inEinherjar)
        if chamberData then
            xi.einherjar.onZoneOut(chamberData, player)
        end
    end
end

zoneObject.onZoneIn = function(player, prevZone)
    local cs = -1

    if
        player:getXPos() == 0 and
        player:getYPos() == 0 and
        player:getZPos() == 0
    then
        player:setPos(652.174, -272.632, -104.92, 148)
    end

    -- Eject players past the gate if they no longer have a valid reservation
    -- TODO: Will likely conflict with The Rider Cometh
    local inEinherjar = player:getCharVar('[ein]chamber')
    if inEinherjar and isPastGate(player) then
        local chamberData = xi.einherjar.getChamber(inEinherjar)
        if chamberData then
            local validForChamber = xi.einherjar.onReconnection(chamberData, player)
            if validForChamber then
                return -1
            end
        end
    end

    if isPastGate(player) then
        -- Cutscene warps them back to entrance
        cs = 4
    end

    return cs
end

local function expelInvalidPlayers(zone)
    for _, player in pairs(zone:getPlayers()) do
        if isPastGate(player) and not player:isInEvent() then
            local chamberData = xi.einherjar.getChamber(player:getCharVar('[ein]chamber'))
            if not chamberData or not chamberData.players[player:getID()] then
                player:startEvent(4)
            elseif #xi.einherjar.getMatchingLamps(player, chamberData.id, chamberData.startTime) == 0 then
                xi.einherjar.onChamberExit(chamberData, player, false)
            end
        end
    end
end

zoneObject.onZoneTick = function(zone)
    xi.einherjar.onZoneTick(zone)

    local now = GetSystemTime()
    if now > zone:getLocalVar('nextChamberCheck') then
        zone:setLocalVar('nextChamberCheck', now)
        expelInvalidPlayers(zone)
    end
end

zoneObject.onTriggerAreaEnter = function(player, triggerArea)
end

zoneObject.onEventUpdate = function(player, csid, option, npc)
end

zoneObject.onEventFinish = function(player, csid, option, npc)
    if csid == 4 then
        xi.einherjar.clearPlayerEnmity(player)
    end
end

return zoneObject
