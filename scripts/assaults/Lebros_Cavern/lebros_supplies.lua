-----------------------------------
-- Assault: Lebros Supplies
-- Instance 6301
-- Objective: Deliver the provisions
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEBROS_CAVERN,
    assaultID        = xi.assault.mission.LEBROS_SUPPLIES,
    instanceID       = xi.assault.instance.LEBROS_SUPPLIES,
    assaultArea      = xi.assault.assaultArea.LEBROS_CAVERN,
    requiredOrders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -330.000, y = -10.000, z = -262.000, rot = 128 },
    ancientBoxPos    = { x = -330.000, y = -10.000, z = -265.000, rot = 128 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 60,
    basePoints       = 1200,
    requiredProgress = 12,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.LEBROS_SUPPLIES,
        entryEvent   = { 203, 22, -4, 0, 60, 0, 1 },
        confirmEvent = { 203, 4 },
        memberEvent  = { 208, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.CRIMSON_ERUCA, offset = 5 },
}

content.wallNPCs = ID.npc.SUPPLIES_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOX,  weight = 7000 },
            { itemId = xi.item.UNAPPRAISED_CAPE, weight = 3000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.REMEDY,         weight = 2000 },
            { itemId = xi.item.NONE,           weight = 8000 },
        },

        {
            { itemId = xi.item.RERAISER,       weight = 2000 },
            { itemId = xi.item.NONE,           weight = 8000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight = 1000 },
            { itemId = xi.item.NONE,           weight = 9000 },
        },
    },
}

local rations =
{
    { itemId = xi.item.SEAFOOD_STEWPOT,        points = 7 },
    { itemId = xi.item.SERVING_OF_BISON_STEAK, points = 5 },
    { itemId = xi.item.COEURL_SUB,             points = 4 },
    { itemId = xi.item.STRIP_OF_BISON_JERKY,   points = 3 },
    { itemId = xi.item.BOWL_OF_PEA_SOUP,       points = 2 },
    { itemId = xi.item.LOAF_OF_WHITE_BREAD,    points = 1 },
}

local function feedStormer(player, stormer)
    for _, ration in ipairs(rations) do
        if player:hasItem(ration.itemId, xi.inv.TEMP_ITEMS) then
            stormer:setLocalVar('foodEaten', stormer:getLocalVar('foodEaten') + ration.points)
            player:setLocalVar('foodGiven', 0)
            player:delItem(ration.itemId, 1, xi.inv.TEMP_ITEMS)

            return ration.points
        end
    end

    return 0
end

local function checkStormerFull(player, stormer, instance)
    if stormer:getLocalVar('complete') == 1 then
        player:showText(stormer, ID.text.FULL_FED)
    elseif stormer:getLocalVar('foodEaten') >= stormer:getLocalVar('Hunger') then
        stormer:setLocalVar('complete', 1)
        instance:setProgress(instance:getProgress() + 1)
        player:showText(stormer, ID.text.FULL_HUNGRY)
    else
        player:showText(stormer, ID.text.STILL_HUNGRY_FED)
    end
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    for _, stormerID in ipairs(ID.npc.IMPERIAL_STORMER) do
        local stormer = GetNPCByID(stormerID, instance)
        if stormer then
            stormer:setStatus(xi.status.NORMAL)
            stormer:setLocalVar('Hunger', math.random(6, 7))
        end
    end
end

content.onYazuhmaTrigger = function(player, npc)
    local instance      = npc:getInstance()
    local progress      = instance:getProgress()
    local messageOffset = ID.text.RATIONS

    if player:getLocalVar('foodGiven') == 0 then
        player:setLocalVar('foodGiven', math.random(1, #rations))
    end

    local food = rations[player:getLocalVar('foodGiven')].itemId

    if player:hasItem(food, xi.inv.TEMP_ITEMS) then
        player:messageText(npc, ID.text.HAVE_RATIONS)
        player:timer(3000, function(playerArg)
            playerArg:showText(npc, messageOffset)
        end)

        return
    end

    player:addTempItem(food)
    player:messageText(npc, ID.text.DEPENDING_ON)

    if food == xi.item.SEAFOOD_STEWPOT then
        player:timer(2000, function(playerArg)
            playerArg:showText(npc, ID.text.STEWPOT_TALK)
        end)
    end

    player:timer(3000, function(playerArg)
        playerArg:messageSpecial(ID.text.TEMP_ITEM, food)
    end)

    if progress > 5 and progress < 9 then
        messageOffset = messageOffset + 1
    elseif progress > 8 and progress < 10 then
        messageOffset = messageOffset + 2
    elseif progress == 11 then
        messageOffset = messageOffset + 3
    end

    player:timer(6000, function(playerArg)
        playerArg:showText(npc, messageOffset)
    end)
end

content.onStormerTrigger = function(player, npc)
    local instance = npc:getInstance()
    local points   = feedStormer(player, npc)

    if points == 7 then
        for _, stormerID in ipairs(ID.npc.IMPERIAL_STORMER) do
            local stormer = GetNPCByID(stormerID, instance)

            if stormer and player:checkDistance(stormer) <= 35 then
                if stormer:getID() ~= npc:getID() then
                    stormer:setLocalVar('foodEaten', stormer:getLocalVar('foodEaten') + points)
                end

                checkStormerFull(player, stormer, instance)
            end
        end
    elseif points > 0 then
        checkStormerFull(player, npc, instance)
    elseif npc:getLocalVar('foodEaten') >= npc:getLocalVar('Hunger') then
        player:showText(npc, ID.text.FULL_HUNGRY)
    else
        player:showText(npc, ID.text.STILL_HUNGRY_TRIGGER)
    end
end

return content:register()
