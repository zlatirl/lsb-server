-----------------------------------
-- Assault: Preemptive Strike
-- Instance 6601
-- Objective: Defeat the 13 Mamool Ja Executioners
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
    assaultID        = xi.assault.mission.PREEMPTIVE_STRIKE,
    instanceID       = xi.assault.instance.PREEMPTIVE_STRIKE,
    assaultArea      = xi.assault.assaultArea.MAMOOL_JA_TRAINING_GROUNDS,
    requiredOrders   = xi.keyItem.MAMOOL_JA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -57.000, y = 1.000, z = -101.000, rot = 49 },
    ancientBoxPos    = { x = -57.000, y = 1.000, z = -104.000, rot = 49 },
    releasePos       = { x = 8, z = 7 },

    suggestedLevel   = 60,
    basePoints       = 1000,
    requiredProgress = 13,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.PREEMPTIVE_STRIKE,
        entryEvent   = { 505, 12, -4, 0, 60, 0, 1 },
        confirmEvent = { 505, 4 },
        memberEvent  = { 511, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.PUK_EXECUTIONER, offset = 19 },
}

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_NECKLACE, weight = 7000 },
            { itemId = xi.item.UNAPPRAISED_BOX,      weight = 3000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_TANK, weight = 1000 },
            { itemId = xi.item.NONE,           weight = 9000 },
        },

        {
            { itemId = xi.item.RERAISER,       weight = 3000 },
            { itemId = xi.item.NONE,           weight = 7000 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight = 5000 },
            { itemId = xi.item.NONE,           weight = 5000 },
        },
    },
}

return content:register()
