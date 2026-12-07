-----------------------------------
-- Assault: Troll Fugitives
-- Instance 6302
-- Objective: Defeat the 15 Broken Troll Soldiers
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEBROS_CAVERN,
    assaultID        = xi.assault.mission.TROLL_FUGITIVES,
    instanceID       = xi.assault.instance.TROLL_FUGITIVES,
    assaultArea      = xi.assault.assaultArea.LEBROS_CAVERN,
    requiredOrders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -376.272, y = -9.893, z = 89.189, rot = 0 },
    ancientBoxPos    = { x = -384.097, y = -10.000, z = 84.954, rot = 49 },
    releasePos       = { x = 7, z = 9 },

    suggestedLevel   = 70,
    basePoints       = 1000,
    requiredProgress = 15,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.TROLL_FUGITIVES,
        entryEvent   = { 203, 23, -4, 0, 70, 0, 1 },
        confirmEvent = { 205, 4 },
        memberEvent  = { 208, 2 },
    },
})

content.mobs =
{
    { baseID = ID.mob.BROKEN_TROLL_SOLDIER, offset = 14 },
}

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOX,       weight = 4000 },
            { itemId = xi.item.UNAPPRAISED_AXE,       weight = 3000 },
            { itemId = xi.item.UNAPPRAISED_POLEARM,   weight = 2000 },
            { itemId = xi.item.UNAPPRAISED_HEADPIECE, weight = 1000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,   weight = 8000 },
            { itemId = xi.item.NONE,           weight = 2000 },
        },

        {
            { itemId = xi.item.RERAISER,       weight = 2000 },
            { itemId = xi.item.NONE,           weight = 8000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight = 1000 },
            { itemId = xi.item.NONE,           weight = 9000 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight = 1000 },
            { itemId = xi.item.NONE,           weight = 9000 },
        },
    },
}

return content:register()
