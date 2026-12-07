-----------------------------------
-- Assault: The Double Agent
-- Instance 6604
-- Objective: Question the Qiqirn Spies and capture the double agent
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
    assaultID        = xi.assault.mission.THE_DOUBLE_AGENT,
    instanceID       = xi.assault.instance.THE_DOUBLE_AGENT,
    assaultArea      = xi.assault.assaultArea.MAMOOL_JA_TRAINING_GROUNDS,
    requiredOrders   = xi.keyItem.MAMOOL_JA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -222.000, y = 1.973, z = -384.999, rot = 192 },
    ancientBoxPos    = { x = -220.000, y = 2.002, z = -385.000, rot = 192 },
    releasePos       = { x = 8, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1200,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.THE_DOUBLE_AGENT,
        entryEvent   = { 505, 15, -4, 0, 70, 0, 1 },
        confirmEvent = { 505, 4 },
        memberEvent  = { 511, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.PUK, offset = 8 },
}

content.wallNPCs = ID.npc.AGENT_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_SWORD,   weight = 4000 },
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 3700 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 2300 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  2800 },
            { itemId = xi.item.NONE,           weight =  7200 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  3100 },
            { itemId = xi.item.NONE,           weight =  6900 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight =  2900 },
            { itemId = xi.item.NONE,           weight =  7100 },
        },
    },
}

local spyCutsceneOffset = 106

local captureOption  = 1
local questionOption = 2

local hint =
{
    EXACT_DISTANCE    = 1,
    DIRECTION         = 2,
    AREA              = 3,
    RELATIVE_DISTANCE = 4,
    NO_HELP           = 5,
}

local noHelpText =
{
    ID.text.AGENT_I_KNOW_NOTHING,
    ID.text.AGENT_JUST_COME_FOR_FUN,
    ID.text.AGENT_NO_REMEMBER,
    ID.text.AGENT_NO_QIQIRN_LIKE_THAT,
    ID.text.NO_LISTEN_LAAA_LAAA,
    ID.text.YOU_VERY_VERY_ROOD,
    ID.text.QIQIRN_NETWORK,
}

local areas =
{
    { first = 1,  last = 4,  text = ID.text.AGENT_MAYBE_WEST,  lie = 3 },
    { first = 5,  last = 15, text = ID.text.AGENT_MAYBE_SOUTH, lie = 4 },
    { first = 16, last = 19, text = ID.text.AGENT_MAYBE_EAST,  lie = 1 },
    { first = 20, last = 26, text = ID.text.AGENT_MAYBE_NORTH, lie = 2 },
}

local roamBoxes =
{
    { first = 1,  last = 4,  minX = -445, maxX = -431, minZ = -365, maxZ = -311 },
    { first = 5,  last = 8,  minX = -365, maxX = -309, minZ = -402, maxZ = -395 },
    { first = 9,  last = 15, minX = -320, maxX = -230, minZ = -454, maxZ = -432 },
    { first = 16, last = 19, minX = -164, maxX = -154, minZ = -417, maxZ = -345 },
    { first = 20, last = 21, minX = -377, maxX = -375, minZ = -338, maxZ = -306 },
    { first = 22, last = 23, minX = -240, maxX = -200, minZ = -382, maxZ = -378 },
    { first = 24, last = 26, minX = -214, maxX = -149, minZ = -301, maxZ = -299 },
}

local directionText =
{
    { min = 0,   max = 16,  text = ID.text.AGENT_TO_EAST },
    { min = 17,  max = 48,  text = ID.text.AGENT_TO_SOUTH_AND_EAST },
    { min = 49,  max = 80,  text = ID.text.AGENT_TO_SOUTH },
    { min = 81,  max = 112, text = ID.text.AGENT_TO_SOUTH_AND_WEST },
    { min = 113, max = 144, text = ID.text.AGENT_TO_WEST },
    { min = 145, max = 176, text = ID.text.AGENT_TO_NORTH_AND_WEST },
    { min = 177, max = 208, text = ID.text.AGENT_TO_NORTH },
    { min = 209, max = 240, text = ID.text.AGENT_TO_NORTH_AND_EAST },
    { min = 241, max = 255, text = ID.text.AGENT_TO_EAST },
}

local distanceText =
{
    { min = 0,   max = 20,  text = ID.text.AGENT_REALLY_REALLY_CLOSE },
    { min = 21,  max = 65,  text = ID.text.AGENT_CLOSE },
    { min = 66,  max = 150, text = ID.text.AGENT_FAR },
    { min = 151, max = 999, text = ID.text.AGENT_REALLY_REALLY_FAR },
}

local function spyIndex(npc)
    for i, spyID in ipairs(ID.npc.QIQIRN_SPIES) do
        if spyID == npc:getID() then
            return i
        end
    end

    return 0
end

local function textInRange(ranges, value)
    for _, range in ipairs(ranges) do
        if value >= range.min and value <= range.max then
            return range.text
        end
    end
end

local function pickNoHelp(spy)
    spy:setLocalVar('hint', hint.NO_HELP)
    spy:setLocalVar('noHelpText', math.random(1, #noHelpText))
end

local function assignHints(instance, agentIndex)
    local agent = GetNPCByID(ID.npc.QIQIRN_SPIES[agentIndex], instance)

    agent:setLocalVar('hint', math.random(hint.AREA, hint.NO_HELP))

    for areaIndex, area in ipairs(areas) do
        local honest = {}

        for i = area.first, area.last do
            if i ~= agentIndex then
                table.insert(honest, i)
            end
        end

        local helpful = math.min(#honest, math.random(4, 6))

        for n, i in ipairs(utils.shuffle(honest)) do
            local spy = GetNPCByID(ID.npc.QIQIRN_SPIES[i], instance)

            if n <= helpful then
                spy:setLocalVar('hint', math.random(hint.EXACT_DISTANCE, hint.RELATIVE_DISTANCE))
            else
                pickNoHelp(spy)
            end
        end

        if agentIndex >= area.first and agentIndex <= area.last then
            agent:setLocalVar('area', areaIndex)
            agent:setLocalVar('lie', area.lie)

            if agent:getLocalVar('hint') == hint.NO_HELP then
                pickNoHelp(agent)
            end
        end
    end
end

local function agentAnswer(spy)
    local spyHint = spy:getLocalVar('hint')

    if spyHint == hint.AREA then
        return areas[spy:getLocalVar('lie')].text
    elseif spyHint == hint.RELATIVE_DISTANCE then
        return ID.text.AGENT_REALLY_REALLY_FAR
    end

    return noHelpText[spy:getLocalVar('noHelpText')]
end

local function honestAnswer(player, spy, agent)
    local spyHint  = spy:getLocalVar('hint')
    local distance = math.floor(spy:checkDistance(agent))

    if spyHint == hint.EXACT_DISTANCE then
        return ID.text.AGENT_JUST_X_YALMS, distance
    elseif spyHint == hint.DIRECTION then
        return textInRange(directionText, player:getWorldAngle(agent))
    elseif spyHint == hint.AREA then
        return areas[agent:getLocalVar('area')].text
    elseif spyHint == hint.RELATIVE_DISTANCE then
        return textInRange(distanceText, distance)
    end

    return noHelpText[spy:getLocalVar('noHelpText')]
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    for boxIndex, box in ipairs(roamBoxes) do
        for i = box.first, box.last do
            local spy = GetNPCByID(ID.npc.QIQIRN_SPIES[i], instance)

            if spy then
                spy:initNpcAi()
                spy:setStatus(xi.status.NORMAL)
                spy:setLocalVar('roamBox', boxIndex)
                content.onSpyPath(spy)
            end
        end
    end

    local agentIndex = math.random(1, #ID.npc.QIQIRN_SPIES)

    instance:setLocalVar('doubleAgent', agentIndex)
    assignHints(instance, agentIndex)
end

function content:getPerformanceMultiplier(instance)
    return math.max(0, 1 - instance:getLocalVar('failedCaptures') * 0.055)
end

content.onSpyPath = function(npc)
    if npc:getLocalVar('nextWander') >= GetSystemTime() then
        return
    end

    local box = roamBoxes[npc:getLocalVar('roamBox')]
    local pos = npc:getPos()

    npc:setLocalVar('nextWander', GetSystemTime() + math.random(12, 17))
    npc:pathTo(math.random(box.minX, box.maxX), pos.y, math.random(box.minZ, box.maxZ))

    npc:timer(math.random(5000, 7000), function(npcArg)
        npcArg:clearPath()
    end)
end

content.onSpyTrigger = function(player, npc)
    local instance = npc:getInstance()

    npc:clearPath()

    if instance:completed() then
        player:messageSpecial(ID.text.YOU_CATCHED_DOUBLE_AGENT_NO)
    elseif npc:getLocalVar('wronglyCaptured') == 1 then
        player:messageSpecial(ID.text.HAVE_NO_SECRET_INFO_SHOCK)
    else
        player:startEvent(spyCutsceneOffset + spyIndex(npc))
    end
end

content.onSpyEventFinish = function(player, csid, option, npc)
    local instance   = player:getInstance()
    local agentIndex = instance:getLocalVar('doubleAgent')
    local isAgent    = spyIndex(npc) == agentIndex

    if option == captureOption then
        if isAgent then
            player:messageSpecial(ID.text.DOUBLE_AGENT_CAUGHT)
            instance:complete()
        else
            player:messageSpecial(ID.text.HAVE_NO_SECRET_INFO_CRY)
            npc:setLocalVar('wronglyCaptured', 1)
            instance:setLocalVar('failedCaptures', instance:getLocalVar('failedCaptures') + 1)
        end
    elseif option == questionOption then
        if isAgent then
            player:messageSpecial(agentAnswer(npc))
        else
            local agent = GetNPCByID(ID.npc.QIQIRN_SPIES[agentIndex], instance)

            player:messageSpecial(honestAnswer(player, npc, agent))
        end
    end
end

return content:register()
