-----------------------------------
-- Assault: Shooting Down the Baron
-- Instance 5604
-- Objective: Defeat the Black Baron
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.PERIQIA,
    assaultID        = xi.assault.mission.SHOOTING_DOWN_THE_BARON,
    instanceID       = xi.assault.instance.SHOOTING_DOWN_THE_BARON,
    assaultArea      = xi.assault.assaultArea.PERIQIA,
    requiredOrders   = xi.keyItem.PERIQIA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -143.905, y = -15.257, z = -65.603, rot = 138 },
    ancientBoxPos    = { x = -147.803, y = -15.370, z = -67.707, rot = 144 },
    releasePos       = { x = 8, z = 8 },

    suggestedLevel   = 60,
    basePoints       = 1100,
    requiredProgress = 1,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.SHOOTING_DOWN_THE_BARON,
        entryEvent   = { 143, 34, -4, 0, 60, 0, 1 },
        confirmEvent = { 143, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.BLACK_BARON, offset = 5 },
}

content.wallNPCs = ID.npc.BARON_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOW, weight = 6000 },
            { itemId = xi.item.UNAPPRAISED_BOX, weight = 4000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P2,   weight = 8600 },
            { itemId = xi.item.HI_POTION_P3,   weight = 1400 },
        },

        {
            { itemId = xi.item.RERAISER,       weight = 2000 },
            { itemId = xi.item.NONE,           weight = 8000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight = 2200 },
            { itemId = xi.item.NONE,           weight = 7800 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight = 1000 },
            { itemId = xi.item.NONE,           weight = 9000 },
        },
    },
}

local baronPositions =
{
    { -215.000, -15.432,  -62.000,   0 },
    { -185.000, -15.912,  -63.000, 234 },
    { -172.000, -11.897,   26.000, 252 },
    { -140.000, -15.539,   20.000,  62 },
    { -139.000, -15.269,   60.000,  58 },
    { -229.000,  -4.289,  -15.000, 208 },
    { -253.000,  -3.701,   13.000, 111 },
    { -254.000,  -9.864,   54.000,  48 },
    { -344.000, -15.952,   21.000, 252 },
    { -340.000, -15.255,   61.000,  59 },
    { -266.000,  -6.359,  -51.000,  37 },
    { -222.000,  -7.158,  -99.000, 130 },
    { -222.000, -12.742, -151.000, 213 },
    { -171.000, -15.659, -137.000, 107 },
    { -167.000, -15.733,  -99.000, 142 },
    { -142.000, -15.330, -140.000, 127 },
    { -301.000, -12.051, -106.000, 215 },
    { -340.000, -15.531, -100.000, 178 },
    { -340.000, -15.290, -144.000, 190 },
}

local function moveBaron(mob)
    local pos = baronPositions[math.random(1, #baronPositions)]

    mob:setPos(pos[1], pos[2], pos[3], pos[4])
end

local function setActionsEnabled(mob, enabled)
    mob:setAutoAttackEnabled(enabled)
    mob:setMagicCastingEnabled(enabled)
    mob:setMobAbilityEnabled(enabled)
end

content.onBaronSpawn = function(mob)
    mob:setLocalVar('fleeHPP', 100)
    moveBaron(mob)
end

content.onBaronFight = function(mob)
    if xi.combat.behavior.isEntityBusy(mob) then
        return
    end

    local fleeHPP = mob:getLocalVar('fleeHPP')
    if mob:getHPP() > fleeHPP - math.random(15, 35) then
        return
    end

    mob:setLocalVar('fleeHPP', mob:getHPP())
    setActionsEnabled(mob, false)
    mob:disengage()

    for _, player in pairs(mob:getInstance():getChars()) do
        mob:resetEnmity(player)
    end

    moveBaron(mob)

    mob:timer(3000, function(mobArg)
        setActionsEnabled(mobArg, true)
    end)
end

return content:register()
