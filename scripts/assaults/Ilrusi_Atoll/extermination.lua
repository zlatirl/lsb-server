-----------------------------------
-- Assault: Extermination
-- Instance 5502
-- Objective: Defeat 20 of the undead
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.ILRUSI_ATOLL,
    assaultID        = xi.assault.mission.EXTERMINATION,
    instanceID       = xi.assault.instance.EXTERMINATION,
    assaultArea      = xi.assault.assaultArea.ILRUSI_ATOLL,
    requiredOrders   = xi.keyItem.ILRUSI_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 290.857, y = -3.424, z = 132.339, rot = 148 },
    ancientBoxPos    = { x = 293.637, y = -3.376, z = 130.364, rot = 148 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1100,
    requiredProgress = 20,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.EXTERMINATION,
        entryEvent   = { 219, 43, -4, 0, 70, 4, 1 },
        confirmEvent = { 219, 4 },
        memberEvent  = { 222, 4 },
    },
})

content.mobs =
{
    { baseID = ID.mob.CARRION_CRAB, offset = 19 },
}

content.wallNPCs =
{
    ID.npc._1jo,
    ID.npc._jj3,
    ID.npc._jj5,
    ID.npc._jjc,
}

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_FOOTWEAR, weight = 3500 },
            { itemId = xi.item.UNAPPRAISED_POLEARM,  weight = 3500 },
            { itemId = xi.item.UNAPPRAISED_AXE,      weight = 1500 },
            { itemId = xi.item.UNAPPRAISED_BOX,      weight = 1500 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,       weight = 10000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK,     weight =  2900 },
            { itemId = xi.item.NONE,               weight =  7100 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,      weight =  2900 },
            { itemId = xi.item.NONE,               weight =  7100 },
        },

        {
            { itemId = xi.item.HI_RERAISER,        weight =  2900 },
            { itemId = xi.item.NONE,               weight =  7100 },
        },

        {
            { itemId = xi.item.WILLOW_FISHING_ROD, weight =  2900 },
            { itemId = xi.item.NONE,               weight =  7100 },
        },
    },
}

local undeadChance = 12

local undeadSpawnPoints =
{
    { 189.410,  -3.663, 102.417, 145 },
    { 323.574,  -6.361, 261.256,   0 },
    { 111.220, -10.232, -26.560, 188 },
    { 491.285,  -5.183, 303.974,  90 },
}

content.onCarrionDeath = function(mob, undeadID)
    local instance    = mob:getInstance()
    local undead      = GetMobByID(undeadID, instance)
    local appearedVar = 'undeadAppeared' .. undeadID

    if
        undead and
        instance:getLocalVar(appearedVar) == 0 and
        math.randomInt(1, 100) <= undeadChance
    then
        local pos = undeadSpawnPoints[math.random(1, #undeadSpawnPoints)]

        instance:setLocalVar(appearedVar, 1)
        undead:setSpawn(pos[1], pos[2], pos[3], pos[4])
        SpawnMob(undeadID, instance)

        return
    end

    instance:setProgress(instance:getProgress() + 1)
end

return content:register()
