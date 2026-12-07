-----------------------------------
-- Assault: Evade and Escape
-- Instance 6303
-- Objective: Light all three switches while avoiding the Dahaks
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEBROS_CAVERN,
    assaultID        = xi.assault.mission.EVADE_AND_ESCAPE,
    instanceID       = xi.assault.instance.EVADE_AND_ESCAPE,
    assaultArea      = xi.assault.assaultArea.LEBROS_CAVERN,
    requiredOrders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 301.000, y = -29.978, z = -62.000, rot = 192 },
    ancientBoxPos    = { x = 299.000, y = -30.010, z = -62.000, rot = 192 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1000,
    requiredProgress = 1,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.EVADE_AND_ESCAPE,
        entryEvent   = { 203, 24, -4, 0, 70, 0, 1 },
        confirmEvent = { 203, 4 },
        memberEvent  = { 208, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.DAHAK, offset = 2 },
}

content.wallNPCs = ID.npc.ESCAPE_OPEN_DOORS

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
            { itemId = xi.item.HI_POTION_P3,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight =  2300 },
            { itemId = xi.item.NONE,           weight =  7700 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  2400 },
            { itemId = xi.item.NONE,           weight =  7600 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  2700 },
            { itemId = xi.item.NONE,           weight =  7300 },
        },
    },
}

local switchPositions =
{
    { 262.999, -29.799,  133.000, 0 },
    {  91.999, -39.977,   19.999, 0 },
    { 107.999, -39.977,  -59.999, 0 },
    { 466.999, -49.818,   60.999, 0 },
    { 457.999, -29.989,  -99.999, 0 },
    { 268.999, -39.885, -180.999, 0 },
    { 523.999, -30.000, -279.999, 0 },
}

local function allSwitchesLit(instance)
    for _, switchID in ipairs(ID.npc.SWITCHES) do
        local switch = GetNPCByID(switchID, instance)
        if switch and switch:getLocalVar('triggered') == 0 then
            return false
        end
    end

    return true
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local positions = { unpack(switchPositions) }

    for _, switchID in ipairs(ID.npc.SWITCHES) do
        local switch = GetNPCByID(switchID, instance)
        local pos    = table.remove(positions, math.random(1, #positions))

        if switch then
            switch:setPos(pos[1], pos[2], pos[3], pos[4])
        end
    end
end

content.onSwitchTrigger = function(player, npc)
    local instance = npc:getInstance()

    if npc:getAnimationSub() ~= 0 then
        player:messageSpecial(ID.text.SWITCHES_GLOWING)
        return
    end

    if npc:getLocalVar('triggered') == 1 then
        player:messageSpecial(ID.text.SWITCH_WARNING)
        return
    end

    npc:setLocalVar('triggered', 1)
    npc:timer(3 * 60 * 1000, function(npcArg)
        if npcArg:getAnimationSub() == 0 then
            npcArg:setLocalVar('triggered', 0)
        end
    end)

    if not allSwitchesLit(instance) then
        player:messageSpecial(ID.text.SWITCH_LIGHTS_UP)
        return
    end

    for _, switchID in ipairs(ID.npc.SWITCHES) do
        local switch = GetNPCByID(switchID, instance)
        if switch then
            switch:setAnimationSub(1)
            switch:resetLocalVars()
        end
    end

    player:messageSpecial(ID.text.SWITCHES_GLOWING)
    instance:setProgress(1)
end

local dahakPaths =
{
    [1] = -- East
    {
        { 411.000, -51.000,   21.000, },
        { 384.000, -50.000,   19.000, },
        { 377.000, -51.000,   -8.000, },
        { 370.000, -50.000,  -13.370, },
        { 365.000, -49.000,  -12.000, },
        { 360.000, -48.000,  -10.000, },
        { 355.000, -46.000,  -10.000, },
        { 353.000, -46.000,  -15.000, },
        { 352.000, -44.000,  -19.000, },
        { 351.000, -42.000,  -22.000, },
        { 348.000, -41.000,  -27.000, },
        { 346.000, -40.000,  -30.000, },
        { 345.000, -37.000,  -35.000, },
        { 342.000, -36.000,  -43.000, },
        { 338.000, -34.000,  -52.000, },
        { 338.000, -32.000,  -56.000, },
        { 337.000, -30.000,  -61.000, },
        { 336.000, -28.000,  -65.000, },
        { 332.000, -27.000,  -80.000, },
        { 334.000, -27.000,  -90.000, },
        { 335.000, -26.000,  -92.000, },
        { 334.000, -26.000,  -95.000, },
        { 333.000, -27.000,  -98.000, },
        { 329.000, -29.000,  -98.000, },
        { 323.000, -30.000,  -99.000, },
        { 307.000, -31.000, -101.000, },
        { 321.000, -31.000,  -99.000, },
        { 326.000, -29.000,  -98.000, },
        { 331.000, -27.000,  -98.000, },
        { 337.000, -27.000,  -99.000, },
        { 356.000, -27.000, -100.000, },
        { 355.000, -27.000, -110.000, },
        { 371.000, -29.000, -115.000, },
        { 375.000, -30.000, -109.000, },
        { 378.000, -30.000, -101.000, },
        { 386.000, -30.000,  -97.000, },
        { 399.000, -31.000, -100.000, },
        { 406.000, -30.000,  -99.000, },
        { 419.000, -29.000,  -83.000, },
        { 422.000, -29.000,  -73.000, },
        { 421.000, -29.000,  -76.000, },
        { 422.000, -29.000,  -73.000, },
        { 425.000, -31.000,  -63.000, },
        { 435.000, -30.000,  -59.000, },
        { 451.000, -31.000,  -58.000, },
        { 460.000, -31.000,  -59.000, },
        { 482.000, -30.000,  -61.000, },
    },
    [2] = -- NorthWest
    {
        { 239.000, -30.000, 100.000, },
        { 285.000, -30.156, 102.000, },
        { 300.000, -30.202, 102.000, },
        { 321.000, -30.000, 100.000, },
        { 325.000, -29.009, 102.000, },
        { 330.000, -27.000, 102.000, },
        { 346.000, -26.000, 100.000, },
        { 344.000, -26.000, 100.000, },
        { 346.000, -26.000, 100.000, },
        { 356.000, -25.971,  98.000, },
        { 352.000, -26.039,  80.000, },
        { 355.000, -25.945,  60.000, },
        { 337.000, -26.105,  60.000, },
        { 335.000, -25.893,  50.000, },
        { 332.000, -26.000,  40.000, },
        { 337.000, -26.000,  16.000, },
        { 331.000, -26.867,  17.000, },
        { 325.000, -28.685,  17.000, },
        { 322.000, -30.000,  18.000, },
        { 301.000, -29.459,  18.000, },
        { 298.000, -30.811, -29.000, },
        { 301.000, -29.459,  18.000, },
        { 322.000, -30.000,  18.000, },
        { 325.000, -28.685,  17.000, },
        { 331.000, -26.867,  17.000, },
        { 337.000, -26.000,  16.000, },
        { 332.000, -26.000,  40.000, },
        { 335.000, -25.893,  50.000, },
        { 333.000, -26.026,  56.000, },
        { 330.000, -27.126,  57.000, },
        { 326.000, -28.334,  59.000, },
        { 322.000, -29.829,  59.000, },
        { 299.000, -30.039,  61.000, },
        { 266.000, -30.031,  59.000, },
        { 271.000, -30.024,  61.000, },
        { 266.000, -30.031,  59.000, },
        { 258.000, -28.228,  25.000, },
        { 241.000, -28.000,  20.000, },
        { 228.000, -30.475,  11.000, },
        { 220.000, -30.000,  -1.000, },
        { 220.000, -29.282, -13.000, },
        { 218.000, -30.354, -23.000, },
        { 218.000, -30.000, -42.000, },
        { 219.000, -30.828, -58.000, },
        { 212.000, -28.897, -61.000, },
        { 197.000, -28.000, -61.000, },
        { 218.000, -30.000, -23.000, },
        { 220.000, -30.000, -42.000, },
        { 219.000, -30.000, -60.000, },
        { 204.000, -38.000, -59.000, },
    },
    [3] = -- SouthWest
    {
        { 193.000, -28.000,  -58.000, },
        { 217.000, -28.258,  -67.000, },
        { 220.000, -28.000,  -82.000, },
        { 237.000, -30.000, -100.000, },
        { 252.000, -30.823,  -98.000, },
        { 271.000, -29.336, -101.000, },
        { 298.000, -29.566, -102.000, },
        { 299.000, -29.965, -141.000, },
        { 301.000, -29.334, -176.000, },
        { 322.000, -30.000, -181.000, },
        { 320.000, -30.000, -181.000, },
        { 322.000, -30.000, -181.000, },
        { 326.000, -28.738, -181.000, },
        { 327.000, -27.917, -182.000, },
        { 332.000, -26.661, -183.000, },
        { 339.000, -26.100, -180.000, },
        { 355.000, -25.919, -180.000, },
        { 356.000, -25.900, -184.000, },
        { 351.000, -26.000, -200.000, },
        { 357.000, -26.105, -221.000, },
        { 356.000, -26.146, -230.000, },
        { 360.000, -27.061, -231.000, },
        { 364.000, -28.206, -228.000, },
        { 367.000, -29.090, -227.000, },
        { 371.000, -29.839, -227.000, },
        { 379.000, -30.000, -238.000, },
        { 382.000, -29.482, -258.000, },
        { 399.000, -30.000, -259.000, },
        { 414.000, -30.656, -259.000, },
        { 435.000, -29.852, -262.000, },
        { 446.000, -29.888, -260.000, },
        { 463.000, -30.380, -266.000, },
    },
}

local function hasReached(mob, point)
    local pos = mob:getPos()

    return math.abs(pos.x - point[1]) <= 1 and math.abs(pos.z - point[3]) <= 1
end

content.dahakPatrol = function(mob)
    local path      = dahakPaths[mob:getID() - ID.mob.DAHAK + 1]
    local pathPoint = mob:getLocalVar('pathPoint')

    if hasReached(mob, path[1]) then
        mob:setLocalVar('pathDirection', 1)
    elseif hasReached(mob, path[#path]) then
        mob:setLocalVar('pathDirection', 2)
    end

    local direction = mob:getLocalVar('pathDirection')

    if direction ~= 0 and hasReached(mob, path[pathPoint]) then
        local step = direction == 1 and 1 or -1

        if pathPoint > 10 and pathPoint < 30 and math.randomInt(1, 100) <= 5 then
            step = -step
        end

        mob:setLocalVar('pathPoint', pathPoint + step)
    end

    local targetPoint = path[mob:getLocalVar('pathPoint')]
    mob:pathTo(targetPoint[1], targetPoint[2], targetPoint[3])
end

return content:register()
