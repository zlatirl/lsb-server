-----------------------------------
-- Assault: Orichalcum Survey
-- Instance 6901
-- Objective: Mine some orichalcum ore and bring it to Mulwahah
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEUJAOAM_SANCTUM,
    assaultID        = xi.assault.mission.ORICHALCUM_SURVEY,
    instanceID       = xi.assault.instance.ORICHALCUM_SURVEY,
    assaultArea      = xi.assault.assaultArea.LEUJAOAM_SANCTUM,
    requiredOrders   = xi.keyItem.LEUJAOAM_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -432.000, y = -27.627, z = 169.000, rot = 129 },
    ancientBoxPos    = { x = -432.000, y = -27.588, z = 167.000, rot = 129 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 50,
    basePoints       = 1200,
    requiredProgress = 1,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.ORICHALCUM_SURVEY,
        entryEvent   = { 140, 2, -4, 0, 50, 0, 1 },
        confirmEvent = { 140, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.QIQIRN_MINER, offset = 7 },
}

content.wallNPCs = ID.npc.SURVEY_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOX,      weight = 5000 },
            { itemId = xi.item.UNAPPRAISED_NECKLACE, weight = 3500 },
            { itemId = xi.item.UNAPPRAISED_GLOVES,   weight = 1500 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3, weight = 10000 },
        },

        {
            { itemId = xi.item.REMEDY,       weight =  5300 },
            { itemId = xi.item.NONE,         weight =  4700 },
        },
    },
}

local miningPointCount  = 10
local activeMiningPoint = 4

local function miningPointIndex(npc)
    return npc:getID() - ID.npc.MINING_POINTS
end

local function revealMiningPoint(instance)
    local hidden = {}

    for i = 0, miningPointCount - 1 do
        local point = GetNPCByID(ID.npc.MINING_POINTS + i, instance)
        if point and point:getStatus() == xi.status.DISAPPEAR then
            table.insert(hidden, point)
        end
    end

    if #hidden == 0 then
        return
    end

    local point = hidden[math.random(1, #hidden)]

    point:setStatus(xi.status.NORMAL)
    point:setLocalVar('digsLeft', math.random(8, 12))
end

local function useUpMiningPoint(npc)
    npc:setLocalVar('digsLeft', npc:getLocalVar('digsLeft') - 1)

    if npc:getLocalVar('digsLeft') <= 0 then
        revealMiningPoint(npc:getInstance())
        npc:setStatus(xi.status.DISAPPEAR)
    end
end

local function disturbMineralEater(player, npc)
    local instance = npc:getInstance()
    local eater    = GetMobByID(ID.mob.MINERAL_EATER + miningPointIndex(npc), instance)

    if not eater or eater:isSpawned() then
        return
    end

    local pos = npc:getPos()

    npc:setUntargetable(true)
    eater:setSpawn(pos.x, pos.y, pos.z, pos.rot)

    player:timer(3000, function(playerArg)
        playerArg:messageSpecial(ID.text.MINE_FAIL)
        SpawnMob(eater:getID(), instance)
        eater:updateEnmity(playerArg)
    end)
end

local function findOrichalcum(player, instance)
    player:timer(3000, function(playerArg)
        playerArg:addTempItem(xi.item.CHUNK_OF_ORICHALCUM_ORE)
        playerArg:messageSpecial(ID.text.GATHER_SUCCESS, xi.item.CHUNK_OF_ORICHALCUM_ORE)
        instance:setStage(1)
    end)

    for mobID = ID.mob.QIQIRN_MINER, ID.mob.QIQIRN_MINER + 7 do
        local miner = GetMobByID(mobID, instance)
        if miner then
            miner:setAggressive(true)
        end
    end
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local mulwahah = GetNPCByID(ID.npc.MULWAHAH, instance)
    if mulwahah then
        mulwahah:setStatus(xi.status.NORMAL)
    end

    for i = 0, miningPointCount - 1 do
        local point = GetNPCByID(ID.npc.MINING_POINTS + i, instance)
        if point then
            point:setStatus(xi.status.DISAPPEAR)
        end
    end

    for _ = 1, activeMiningPoint do
        revealMiningPoint(instance)
    end
end

content.onMiningPointTrigger = function(player, npc)
    local instance = npc:getInstance()
    local now      = GetSystemTime()

    if npc:checkDistance(player) > 3 then
        player:messageSpecial(ID.text.MUST_MOVE_CLOSER)
        return
    elseif not player:hasItem(xi.item.PICKAXE, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(ID.text.MINE_NO_PICK, xi.item.PICKAXE)
        return
    elseif npc:getLocalVar('nextDig') >= now then
        player:messageSpecial(ID.text.CANT_MINE)
        return
    end

    local roll = math.random(1, 1000)

    if roll < 30 then
        disturbMineralEater(player, npc)
    else
        player:sendEmote(npc, xi.emote.EXCAVATION, xi.emoteMode.MOTION, false)
        npc:setLocalVar('nextDig', now + 3)

        if roll > 960 then
            findOrichalcum(player, instance)
        elseif roll > 860 then
            player:timer(3000, function(playerArg)
                playerArg:messageSpecial(ID.text.GATHER_SUCCESS, xi.item.PEBBLE)
                playerArg:addTreasure(xi.item.PEBBLE)
            end)
        elseif roll < 100 then
            disturbMineralEater(player, npc)
        else
            player:timer(3000, function(playerArg)
                playerArg:messageSpecial(ID.text.MINE_FAIL)
            end)
        end

        if math.random(1, 100) >= 97 then
            player:timer(3000, function(playerArg)
                playerArg:messageSpecial(ID.text.BREAK_PICKAXE, xi.item.PICKAXE)
                playerArg:delItem(xi.item.PICKAXE, 1, xi.inv.TEMP_ITEMS)
            end)
        end
    end

    useUpMiningPoint(npc)
end

content.onMineralEaterDeath = function(mob)
    local point = GetNPCByID(ID.npc.MINING_POINTS + (mob:getID() - ID.mob.MINERAL_EATER), mob:getInstance())
    if point then
        point:setUntargetable(false)
    end
end

content.onMulwahahTrigger = function(player, npc)
    local instance = npc:getInstance()
    local foundOre = instance:getStage() == 1

    if
        foundOre and
        instance:getProgress() == 0 and
        player:hasItem(xi.item.CHUNK_OF_ORICHALCUM_ORE, xi.inv.TEMP_ITEMS)
    then
        player:messageSpecial(ID.text.MULWAHAH_FINISH)
        player:delItem(xi.item.CHUNK_OF_ORICHALCUM_ORE, 1, xi.inv.TEMP_ITEMS)

        player:timer(3000, function(playerArg)
            playerArg:messageSpecial(ID.text.MULWAHAH_FINISH + 1, xi.item.CHUNK_OF_ORICHALCUM_ORE)
        end)

        player:timer(6000, function(playerArg)
            playerArg:messageSpecial(ID.text.MULWAHAH_FINISH + 2)
        end)

        player:timer(7000, function()
            instance:setProgress(1)
        end)
    elseif not player:hasItem(xi.item.PICKAXE, xi.inv.TEMP_ITEMS) then
        player:messageSpecial(ID.text.MULWAHAH_TAKE_THIS, xi.item.CHUNK_OF_ORICHALCUM_ORE)
        player:addTempItem(xi.item.PICKAXE)
        player:messageSpecial(ID.text.TEMP_ITEM, xi.item.PICKAXE)
    elseif foundOre and instance:getProgress() == 1 then
        player:messageSpecial(ID.text.MULWAHAH_TAKE_THIS + 2)
    else
        player:messageSpecial(ID.text.MULWAHAH_TAKE_THIS - 1, xi.item.PICKAXE)
    end
end

return content:register()
