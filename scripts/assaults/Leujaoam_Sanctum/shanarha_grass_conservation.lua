-----------------------------------
-- Assault: Shanarha Grass Conservation
-- Instance 6903
-- Objective: Defeat the Coneys before they eat all the shanarha grass
-----------------------------------
local ID = zones[xi.zone.LEUJAOAM_SANCTUM]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEUJAOAM_SANCTUM,
    assaultID        = xi.assault.mission.SHANARHA_GRASS_CONSERVATION,
    instanceID       = xi.assault.instance.SHANARHA_GRASS_CONSERVATION,
    assaultArea      = xi.assault.assaultArea.LEUJAOAM_SANCTUM,
    requiredOrders   = xi.keyItem.LEUJAOAM_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 258.776, y = -3.499, z = -239.379, rot = 4 },
    ancientBoxPos    = { x = 260.789, y = -2.785, z = -233.754, rot = 235 },
    releasePos       = { x = 8, z = 9 },

    suggestedLevel   = 50,
    basePoints       = 1333,
    requiredProgress = 20,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.SHANARHA_GRASS_CONSERVATION,
        entryEvent   = { 140, 4, -4, 0, 50, 0, 1 },
        confirmEvent = { 140, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.CONEY, offset = 19 },
}

content.wallNPCs = ID.npc.GRASS_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_SASH, weight = 7000 },
            { itemId = xi.item.UNAPPRAISED_BOX,  weight = 3000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.REMEDY,       weight = 10000 },
        },

        {
            { itemId = xi.item.HI_POTION_P3, weight =  7300 },
            { itemId = xi.item.NONE,         weight =  2700 },
        },

        {
            { itemId = xi.item.HI_RERAISER,  weight =  2300 },
            { itemId = xi.item.NONE,         weight =  7700 },
        },

        {
            { itemId = xi.item.RERAISER,     weight =  5300 },
            { itemId = xi.item.NONE,         weight =  4700 },
        },
    },
}

local vegetationCount = 31
local southVegetation = 12
local visiblePatches  = 10
local eatenAt         = 400
local widescanAfter   = 1200

local function vegetationPatches(instance, first, last)
    local patches = {}

    for i = first, last do
        local patch = GetNPCByID(ID.npc.VEGETATION + i, instance)
        if patch then
            table.insert(patches, patch)
        end
    end

    return patches
end

local function visibleIn(patches)
    local visible = {}

    for _, patch in ipairs(patches) do
        if patch:getStatus() == xi.status.NORMAL then
            table.insert(visible, patch)
        end
    end

    return visible
end

local function allPatches(instance)
    return vegetationPatches(instance, 0, vegetationCount - 1)
end

local function patchesFor(mob)
    local instance = mob:getInstance()

    if mob:getLocalVar('north') == 1 then
        return vegetationPatches(instance, southVegetation, vegetationCount - 1)
    end

    return vegetationPatches(instance, 0, southVegetation - 1)
end

local function chooseTarget(mob)
    local instance = mob:getInstance()

    if #visibleIn(allPatches(instance)) == 0 then
        if instance:getLocalVar('grassGone') == 0 then
            instance:setLocalVar('grassGone', 1)
            instance:fail()
        end

        return
    end

    local choices = visibleIn(patchesFor(mob))

    if #choices == 0 then
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        return
    end

    mob:setLocalVar('targetPatch', choices[math.random(1, #choices)]:getID())
end

local function headForGrass(mob)
    local targetID = mob:getLocalVar('targetPatch')
    if targetID == 0 then
        return
    end

    local patch = GetNPCByID(targetID, mob:getInstance())
    if not patch then
        return
    end

    local now = GetSystemTime()
    local pos = patch:getPos()

    if
        not mob:isFollowingPath() and
        mob:getLocalVar('nextDash') < now and
        mob:checkDistance(patch) > 3
    then
        mob:setMobMod(xi.mobMod.NO_MOVE, 0)
        mob:setBaseSpeed(50)
        mob:pathTo(pos.x - math.randomFloat(0, 1), pos.y, pos.z - math.randomFloat(0, 1), bit.bor(xi.path.flag.RUN, xi.path.flag.SCRIPT))

        mob:timer(math.random(3000, 8000), function(mobArg)
            mobArg:clearPath()
            mobArg:setMobMod(xi.mobMod.NO_MOVE, 1)
            mobArg:setBaseSpeed(40)
            mobArg:setLocalVar('nextDash', GetSystemTime() + math.random(7, 14))
        end)
    end

    if mob:checkDistance(patch) < 3 then
        mob:lookAt(pos, patch:getRotPos())
        patch:setLocalVar('chewing', patch:getLocalVar('chewing') + 3)

        if patch:getLocalVar('chewing') >= eatenAt then
            patch:setStatus(xi.status.DISAPPEAR)
            mob:setLocalVar('targetPatch', 0)
            chooseTarget(mob)
        end
    end
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local patches = allPatches(instance)

    for _, patch in ipairs(patches) do
        patch:setStatus(xi.status.DISAPPEAR)
    end

    for i, patch in ipairs(utils.shuffle(patches)) do
        if i > visiblePatches then
            break
        end

        patch:setStatus(xi.status.NORMAL)
    end
end

function content:onInstanceTimeUpdate(instance, elapsed)
    InstanceAssault.onInstanceTimeUpdate(self, instance, elapsed)

    if elapsed > widescanAfter and instance:getLocalVar('widescan') == 0 then
        instance:setLocalVar('widescan', 1)

        for _, mob in pairs(instance:getMobs()) do
            mob:setMobMod(xi.mobMod.NO_WIDESCAN, 0)
        end
    end
end

function content:getPerformanceMultiplier(instance)
    local stagesEaten = 0

    for _, patch in ipairs(allPatches(instance)) do
        stagesEaten = stagesEaten + math.floor(patch:getLocalVar('chewing') / 100)
    end

    return 1.6 - stagesEaten / 50
end

content.onConeySpawn = function(mob)
    mob:setLocalVar('startEating', GetSystemTime() + math.random(90, 210))
    mob:setLocalVar('north', math.random(0, 1))
end

content.onConeyRoam = function(mob)
    if GetSystemTime() <= mob:getLocalVar('startEating') then
        return
    end

    local targetID = mob:getLocalVar('targetPatch')

    if targetID == 0 then
        chooseTarget(mob)
    else
        local patch = GetNPCByID(targetID, mob:getInstance())
        if not patch or patch:getLocalVar('chewing') >= eatenAt then
            mob:setLocalVar('targetPatch', 0)
        end
    end

    headForGrass(mob)
end

content.onConeyEngage = function(mob)
    local fleeAfter = mob:getLocalVar('targetPatch') ~= 0 and math.random(20, 40) or 90

    mob:setMobMod(xi.mobMod.NO_MOVE, 0)

    mob:timer(fleeAfter * 1000, function(mobArg)
        mobArg:setBaseSpeed(50)
        mobArg:disengage()

        for _, player in pairs(mobArg:getInstance():getChars()) do
            mobArg:resetEnmity(player)
        end
    end)
end

content.onConeyDisengage = function(mob)
    headForGrass(mob)
end

content.onVegetationTrigger = function(player, npc)
    npc:showText(npc, ID.text.VEGETATION_OFFSET + math.floor(npc:getLocalVar('chewing') / 100))
end

return content:register()
