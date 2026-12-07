-----------------------------------
-- Assault: Counting Sheep
-- Instance 6904
-- Objective: Free the Karakul sheep from their ice cages
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEUJAOAM_SANCTUM,
    assaultID        = xi.assault.mission.COUNTING_SHEEP,
    instanceID       = xi.assault.instance.COUNTING_SHEEP,
    assaultArea      = xi.assault.assaultArea.LEUJAOAM_SANCTUM,
    requiredOrders   = xi.keyItem.LEUJAOAM_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -59.543, y = -3.499, z = 197.311, rot = 193 },
    ancientBoxPos    = { x = -56.188, y = -3.500, z = 190.055, rot = 75 },
    releasePos       = { x = 8, z = 9 },

    suggestedLevel   = 60,
    basePoints       = 1166,
    requiredProgress = 1,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.COUNTING_SHEEP,
        entryEvent   = { 140, 5, -4, 0, 60, 0, 1 },
        confirmEvent = { 140, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.ICE_CAGE, offset = 4 },
}

content.wallNPCs = ID.npc.SHEEP_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_DAGGER, weight = 7000 },
            { itemId = xi.item.UNAPPRAISED_BOX,    weight = 3000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P2,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  3150 },
            { itemId = xi.item.NONE,           weight =  6850 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  3000 },
            { itemId = xi.item.NONE,           weight =  7000 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight =  3700 },
            { itemId = xi.item.NONE,           weight =  6300 },
        },
    },
}

local dealerCutscene = 103
local sheepCount     = 5

local miningFirst  = ID.npc.MINING_POINTS + 42
local harvestFirst = ID.npc.HARVEST_POINTS

local regularOffsets = { 12, 13, 14, 18, 19, 20 }
local cageOffsets    = { 0, 3, 6, 9, 15 }

local oreFinds =
{
    { min = 2,  max = 3,  item = xi.item.CHUNK_OF_GOLD_ORE   },
    { min = 4,  max = 10, item = xi.item.CHUNK_OF_SILVER_ORE },
    { min = 11, max = 25, item = xi.item.CHUNK_OF_COPPER_ORE },
}

local cropFinds =
{
    { min = 2,  max = 15, item = xi.item.SNOW_LILY           },
    { min = 16, max = 35, item = xi.item.CLUMP_OF_BEAUGREENS },
    { min = 36, max = 60, item = xi.item.FROST_TURNIP        },
}

local mineBaronTrades =
{
    { xi.item.CHUNK_OF_GOLD_ORE,   xi.item.IMPERIAL_GOLD_PIECE   },
    { xi.item.CHUNK_OF_SILVER_ORE, xi.item.IMPERIAL_SILVER_PIECE },
    { xi.item.CHUNK_OF_COPPER_ORE, xi.item.IMPERIAL_BRONZE_PIECE },
}

local greengrocerTrades =
{
    { xi.item.SNOW_LILY,           xi.item.FLASK_OF_PAMAMA_AU_LAIT },
    { xi.item.CLUMP_OF_BEAUGREENS, xi.item.BUNCH_OF_PAMAMAS        },
    { xi.item.FROST_TURNIP,        xi.item.DATE                    },
}

local dealerBets =
{
    { item = xi.item.IMPERIAL_SILVER_PIECE, quantity = 1 },
    { item = xi.item.IMPERIAL_BRONZE_PIECE, quantity = 5 },
}

local shepherdPrices =
{
    { item = xi.item.IMPERIAL_GOLD_PIECE,   quantity = 1  },
    { item = xi.item.IMPERIAL_SILVER_PIECE, quantity = 4  },
    { item = xi.item.IMPERIAL_BRONZE_PIECE, quantity = 20 },
}

local shepherdRequests =
{
    { item = xi.item.FLASK_OF_PAMAMA_AU_LAIT, need = 'thirsty', value = 1, text = ID.text.SHEPHERD_GULP,  remind = ID.text.SHEPHERD_THIRSTY },
    { item = xi.item.BUNCH_OF_PAMAMAS,        need = 'hungry',  value = 2, text = ID.text.SHEPHERD_MUNCH, remind = ID.text.SHEPHERD_HUNGRY  },
    { item = xi.item.DATE,                    need = 'hungry',  value = 1, text = ID.text.SHEPHERD_MUNCH, remind = ID.text.SHEPHERD_HUNGRY  },
}

local shepherdHomes =
{
    { x = -276.000, y = -3.000, z = 318.000 },
    { x = -159.000, y = -4.000, z = 359.000 },
    { x = -100.000, y = -4.000, z = 315.000 },
    { x = -82.000,  y = -4.000, z = 261.000 },
    { x = -79.000,  y = -4.000, z = 183.000 },
    { x = 0.000,    y = -4.000, z = 200.000 },
}

local cageWaitSpots =
{
    { x = -221.000, y = -3.500, z = 300.000 },
    { x = -180.000, y = -3.500, z = 300.000 },
    { x = -142.000, y = -3.500, z = 262.000 },
    { x = -101.000, y = -3.500, z = 221.000 },
    { x = -58.000,  y = -3.500, z = 220.000 },
}

local cageShepherd = { 1, 2, 3, 4, 6 }

local function chars(npc)
    return npc:getInstance():getChars()
end

local function hasReached(npc, pos)
    local npcPos = npc:getPos()

    return math.abs(npcPos.x - pos.x) <= 1 and math.abs(npcPos.z - pos.z) <= 1
end

local function getTempItemCount(player, itemID)
    local count = 0

    for _, item in ipairs(player:findItems(itemID, xi.inv.TEMP_ITEMS)) do
        count = count + item:getQuantity()
    end

    return count
end

local function tellEveryone(npc, textID, ...)
    for _, player in pairs(chars(npc)) do
        player:messageSpecial(textID, ...)
    end
end

local function rollFind(finds)
    local roll = math.randomInt(1, 100)

    for _, find in ipairs(finds) do
        if roll >= find.min and roll <= find.max then
            return find.item
        end
    end
end

local function isCagePoint(npc, first)
    local offset = npc:getID() - first

    for _, cageOffset in ipairs(cageOffsets) do
        if offset == cageOffset then
            return true
        end
    end

    return false
end

local function revealPoint(instance, first, usesVar)
    local hidden = {}

    for _, offset in ipairs(regularOffsets) do
        local point = GetNPCByID(first + offset, instance)
        if point and point:getStatus() == xi.status.DISAPPEAR then
            table.insert(hidden, point)
        end
    end

    if #hidden == 0 then
        return
    end

    local point = hidden[math.random(1, #hidden)]

    point:setStatus(xi.status.NORMAL)
    point:setLocalVar(usesVar, math.random(8, 12))
end

local function setUpPoints(instance, first, usesVar)
    for _, offset in ipairs(regularOffsets) do
        local point = GetNPCByID(first + offset, instance)
        if point then
            point:setStatus(xi.status.DISAPPEAR)
        end
    end

    for _ = 1, math.random(4, 6) do
        revealPoint(instance, first, usesVar)
    end

    for _, offset in ipairs(cageOffsets) do
        local point = GetNPCByID(first + offset, instance)
        if point then
            point:setStatus(xi.status.NORMAL)
            point:setLocalVar(usesVar, math.random(8, 12))
        end
    end
end

local function usePoint(npc, first, usesVar)
    npc:setLocalVar(usesVar, npc:getLocalVar(usesVar) - 1)

    if npc:getLocalVar(usesVar) > 0 then
        return
    end

    npc:setStatus(xi.status.DISAPPEAR)

    if isCagePoint(npc, first) then
        npc:timer(20000, function(npcArg)
            npcArg:setStatus(xi.status.NORMAL)
            npcArg:setLocalVar(usesVar, math.random(8, 12))
        end)
    else
        revealPoint(npc:getInstance(), first, usesVar)
    end
end

local function gather(player, npc, tool, emote, finds, failText, breakText)
    player:sendEmote(npc, emote, xi.emoteMode.MOTION, false)
    player:setLocalVar('nextGather', GetSystemTime() + 3)

    local found = rollFind(finds)

    player:timer(3000, function(playerArg)
        if found and not playerArg:hasItem(found, xi.inv.TEMP_ITEMS) then
            playerArg:addTempItem(found)
            playerArg:messageSpecial(ID.text.GATHER_SUCCESS, found)
        else
            playerArg:messageSpecial(failText)
        end
    end)

    if math.randomInt(1, 100) <= 2 then
        player:timer(4000, function(playerArg)
            playerArg:messageSpecial(breakText, tool)
            playerArg:delItem(tool, 1, xi.inv.TEMP_ITEMS)
        end)
    end
end

local function exchange(player, trades)
    for _, trade in ipairs(trades) do
        if player:hasItem(trade[1], xi.inv.TEMP_ITEMS) then
            player:messageSpecial(ID.text.QIQIRN_EXCHANGE_ITEMS, trade[1], trade[2])
            player:delItem(trade[1], 1, xi.inv.TEMP_ITEMS)
            player:addTempItem(trade[2])
            player:messageSpecial(ID.text.TEMP_ITEM, trade[2])

            return true
        end
    end

    return false
end

local function handOutTool(player, tool, alreadyText)
    if player:hasItem(tool, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(alreadyText, tool)
    else
        player:messageSpecial(ID.text.QIQIRN_GIVE_TOOL, tool)
        player:addTempItem(tool)
        player:messageSpecial(ID.text.TEMP_ITEM, tool)
    end
end

local function shepherdIndex(npc)
    for i, shepherdID in ipairs(ID.npc.SHEPHERDS) do
        if shepherdID == npc:getID() then
            return i
        end
    end

    return 0
end

local function resetShepherd(npc)
    for _, var in ipairs({ 'cage', 'wait', 'master', 'hungry', 'thirsty' }) do
        npc:setLocalVar(var, 0)
    end
end

local function shepherdWaitsAtCage(npc, cage)
    npc:setLocalVar('wait', 3)

    npc:timer(5000, function(npcArg)
        if not cage:isAlive() then
            resetShepherd(npcArg)
            return
        end

        tellEveryone(npcArg, ID.text.SHEPHERD_ICE_NOT_CRACKITY)

        npcArg:timer(2000, function(shepherd)
            local roll = math.randomInt(1, 100)

            if roll <= 6 then
                tellEveryone(shepherd, ID.text.SHEPHERD_HUNGRY, xi.item.DATE)
                shepherd:setLocalVar('hungry', 1)
            elseif roll <= 15 then
                tellEveryone(shepherd, ID.text.SHEPHERD_HUNGRY, xi.item.BUNCH_OF_PAMAMAS)
                shepherd:setLocalVar('hungry', 2)
            elseif roll <= 25 then
                tellEveryone(shepherd, ID.text.SHEPHERD_THIRSTY, xi.item.FLASK_OF_PAMAMA_AU_LAIT)
                shepherd:setLocalVar('thirsty', 1)
            else
                shepherd:setLocalVar('wait', 1)
            end
        end)
    end)
end

local function shepherdBlastsCage(npc)
    local instance  = npc:getInstance()
    local cageIndex = npc:getLocalVar('cage')
    local cage      = GetMobByID(ID.mob.ICE_CAGE + cageIndex - 1, instance)
    local mine      = GetMobByID(npc:getID() + 1, instance)
    local waitSpot  = cageWaitSpots[cageIndex]
    local wait      = npc:getLocalVar('wait')

    if not cage or not mine then
        return
    end

    local cagePos = cage:getPos()

    if
        wait < 2 and
        npc:getLocalVar('hungry') == 0 and
        npc:getLocalVar('thirsty') == 0
    then
        if wait == 0 then
            tellEveryone(npc, ID.text.SHEPHERD_BUST_AND_BREAK_NOW)
        end

        npc:pathTo(cagePos.x, cagePos.y, cagePos.z)
        npc:setLocalVar('wait', 1)

        if hasReached(npc, cagePos) then
            npc:timer(1000, function(npcArg)
                if mine:isSpawned() then
                    return
                end

                tellEveryone(npcArg, ID.text.SHEPHERD_SET_DANGER_THING)
                mine:setSpawn(cagePos.x, cagePos.y, cagePos.z)
                SpawnMob(mine:getID(), instance)
                mine:updateEnmity(cage)
                npcArg:pathTo(waitSpot.x, waitSpot.y, waitSpot.z)
                npcArg:setLocalVar('wait', 2)
            end)
        end
    end

    if
        npc:getLocalVar('wait') == 2 and
        hasReached(npc, waitSpot)
    then
        shepherdWaitsAtCage(npc, cage)
    end
end

local function shepherdFollowsMaster(npc)
    local instance = npc:getInstance()

    for _, player in pairs(chars(npc)) do
        if player:getID() == npc:getLocalVar('master') then
            local distance = npc:checkDistance(player)

            if distance > 2 and distance <= 25 then
                local pos = player:getPos()
                npc:pathTo(pos.x + math.randomFloat(0, 1), pos.y, pos.z + math.randomFloat(0, 1), bit.bor(xi.path.flag.RUN, xi.path.flag.WALLHACK))
            end

            for cageIndex = 1, sheepCount do
                local cage = GetMobByID(ID.mob.ICE_CAGE + cageIndex - 1, instance)

                if cage and cage:isAlive() and player:checkDistance(cage) <= 5 then
                    npc:setLocalVar('cage', cageIndex)
                end
            end
        end
    end
end

local function shepherdWanders(npc)
    if npc:isFollowingPath() or npc:getLocalVar('nextWander') >= GetSystemTime() then
        return
    end

    if npc:getLocalVar('freed') == 0 then
        local home = shepherdHomes[shepherdIndex(npc)]

        if hasReached(npc, home) then
            return
        end

        npc:pathTo(home.x, home.y, home.z)
    else
        npc:pathTo(-80.000 + math.random(-10, 10), -3.500, 179.000 + math.random(-10, 10))
    end

    npc:timer(math.random(5000, 10000), function(npcArg)
        npcArg:clearPath()
        npcArg:setLocalVar('nextWander', GetSystemTime() + math.random(7, 14))
    end)
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    setUpPoints(instance, miningFirst, 'digsLeft')
    setUpPoints(instance, harvestFirst, 'harvestsLeft')

    for _, npcID in ipairs({ ID.npc.MINE_BARON, ID.npc.GREENGROCER, ID.npc.DEALER }) do
        local npc = GetNPCByID(npcID, instance)
        if npc then
            npc:setStatus(xi.status.NORMAL)
        end
    end

    for _, karakulID in ipairs(ID.npc.KARAKUL) do
        local karakul = GetNPCByID(karakulID, instance)
        if karakul then
            karakul:setStatus(xi.status.NORMAL)
        end
    end

    for _, shepherdID in ipairs(ID.npc.SHEPHERDS) do
        local shepherd = GetNPCByID(shepherdID, instance)
        if shepherd then
            shepherd:initNpcAi()
            shepherd:setStatus(xi.status.NORMAL)
            content.onShepherdPath(shepherd)
        end
    end
end

function content:getPerformanceMultiplier(instance)
    return 1 - (sheepCount - instance:getProgress()) * 0.14
end

content.onMiningPointTrigger = function(player, npc)
    if npc:checkDistance(player) > 3 then
        player:messageSpecial(ID.text.MUST_MOVE_CLOSER)
        return
    elseif not player:hasItem(xi.item.PICKAXE, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(ID.text.MINE_NO_PICK, xi.item.PICKAXE)
        return
    elseif player:getLocalVar('nextGather') >= GetSystemTime() then
        player:messageSpecial(ID.text.CANT_MINE)
        return
    end

    gather(player, npc, xi.item.PICKAXE, xi.emote.EXCAVATION, oreFinds, ID.text.MINE_FAIL, ID.text.BREAK_PICKAXE)
    usePoint(npc, miningFirst, 'digsLeft')
end

content.onHarvestPointTrigger = function(player, npc)
    if npc:checkDistance(player) > 3 then
        player:messageSpecial(ID.text.MUST_MOVE_CLOSER)
        return
    elseif not player:hasItem(xi.item.SICKLE, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(ID.text.HARVEST_NO_SICKLE, xi.item.SICKLE)
        return
    elseif player:getLocalVar('nextGather') >= GetSystemTime() then
        return
    end

    gather(player, npc, xi.item.SICKLE, xi.emote.HARVESTING, cropFinds, ID.text.HARVEST_FAIL, ID.text.BREAK_SICKLE)
    usePoint(npc, harvestFirst, 'harvestsLeft')
end

content.onMineBaronTrigger = function(player, npc)
    if not exchange(player, mineBaronTrades) then
        handOutTool(player, xi.item.PICKAXE, ID.text.QIQIRN_ALREADY_HAVE_PICKAXE)
    end
end

content.onGreengrocerTrigger = function(player, npc)
    if not exchange(player, greengrocerTrades) then
        handOutTool(player, xi.item.SICKLE, ID.text.QIQIRN_ALREADY_HAVE_SICKLE)
    end
end

content.onDealerTrigger = function(player, npc)
    for _, bet in ipairs(dealerBets) do
        if getTempItemCount(player, bet.item) >= bet.quantity then
            for _ = 1, bet.quantity do
                player:delItem(bet.item, 1, xi.inv.TEMP_ITEMS)
            end

            player:startEvent(dealerCutscene)
            return
        end
    end

    player:messageSpecial(ID.text.DEALER_EXPLAIN, xi.item.IMPERIAL_BRONZE_PIECE, xi.item.IMPERIAL_SILVER_PIECE, xi.item.IMPERIAL_GOLD_PIECE)
end

content.onDealerEventFinish = function(player, csid, option)
    if csid == dealerCutscene and option == 1 then
        player:addTempItem(xi.item.IMPERIAL_GOLD_PIECE)
        player:messageSpecial(ID.text.TEMP_ITEM, xi.item.IMPERIAL_GOLD_PIECE)
    end
end

content.onShepherdPath = function(npc)
    if npc:getLocalVar('master') == 0 then
        shepherdWanders(npc)
        return
    end

    if npc:getLocalVar('cage') == 0 then
        shepherdFollowsMaster(npc)
    end

    if npc:getLocalVar('cage') ~= 0 then
        shepherdBlastsCage(npc)
    end
end

content.onShepherdTrigger = function(player, npc)
    if npc:getLocalVar('cage') ~= 0 and npc:getLocalVar('wait') ~= 0 then
        for _, request in ipairs(shepherdRequests) do
            if npc:getLocalVar(request.need) == request.value then
                if not player:hasItem(request.item, xi.inv.TEMP_ITEMS) then
                    player:messageSpecial(request.remind, request.item)
                    return
                end

                player:messageSpecial(ID.text.SHEPHERD_TAKE_FOOD, request.item)
                player:messageSpecial(request.text)
                player:delItem(request.item, 1, xi.inv.TEMP_ITEMS)
                npc:setLocalVar('wait', 1)
                npc:setLocalVar(request.need, 0)

                player:timer(2000, function(playerArg)
                    playerArg:messageSpecial(ID.text.SHEPHERD_VERY_HAPPY)
                end)

                return
            end
        end
    elseif npc:getLocalVar('master') == 0 then
        for _, price in ipairs(shepherdPrices) do
            local count = getTempItemCount(player, price.item)

            if count > 0 then
                if count < price.quantity then
                    player:messageSpecial(ID.text.SHEPHERD_NOT_ENOUGH)
                    return
                end

                for _ = 1, price.quantity do
                    player:delItem(price.item, 1, xi.inv.TEMP_ITEMS)
                end

                player:messageSpecial(ID.text.SHEPHERD_BUY_SHEEP)
                player:timer(1000, function(playerArg)
                    playerArg:messageSpecial(ID.text.SHEPHERD_BRING_SHEEP_HERE)
                end)

                npc:setLocalVar('master', player:getID())
                content.onShepherdPath(npc)

                return
            end
        end
    end

    player:messageSpecial(ID.text.SHEPHERD_EXPLAIN, xi.item.IMPERIAL_GOLD_PIECE, xi.item.IMPERIAL_SILVER_PIECE, xi.item.IMPERIAL_BRONZE_PIECE)
end

content.onKarakulTrigger = function(player, npc)
    if npc:getLocalVar('freed') == 1 then
        return
    end

    local instance = npc:getInstance()

    npc:setLocalVar('freed', 1)
    instance:setProgress(instance:getProgress() + 1)
    npc:entityAnimationPacket(xi.animationString.STATUS_DISAPPEAR)

    npc:timer(1500, function(npcArg)
        npcArg:setStatus(xi.status.DISAPPEAR)
    end)
end

content.onIceCageDeath = function(mob)
    local instance  = mob:getInstance()
    local cageIndex = mob:getID() - ID.mob.ICE_CAGE + 1
    local door      = GetNPCByID(ID.npc.CAGE_DOORS[cageIndex], instance)
    local shepherd  = GetNPCByID(ID.npc.SHEPHERDS[cageShepherd[cageIndex]], instance)

    if door then
        door:setAnimation(xi.animation.OPEN_DOOR)
    end

    if shepherd then
        shepherd:setLocalVar('freed', 1)
    end
end

return content:register()
