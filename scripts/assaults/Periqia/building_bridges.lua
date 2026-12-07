-----------------------------------
-- Assault: Building Bridges
-- Instance 5605
-- Objective: Lift all four bridge switches without being caught by the Lamiae
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.PERIQIA,
    assaultID        = xi.assault.mission.BUILDING_BRIDGES,
    instanceID       = xi.assault.instance.BUILDING_BRIDGES,
    assaultArea      = xi.assault.assaultArea.PERIQIA,
    requiredOrders   = xi.keyItem.PERIQIA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -60.047, y = -15.282, z = 415.192, rot = 91 },
    ancientBoxPos    = { x = -61.961, y = -15.250, z = 422.430, rot = 88 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1200,
    requiredProgress = 4,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.BUILDING_BRIDGES,
        entryEvent   = { 143, 35, -4, 0, 70, 0, 1 },
        confirmEvent = { 143, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.LAMIA_NECROMANCER, offset = 14 },
}

content.wallNPCs = ID.npc.BRIDGES_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_AXE,     weight = 7500 },
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 1500 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 1000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  3000 },
            { itemId = xi.item.NONE,           weight =  7000 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  3000 },
            { itemId = xi.item.NONE,           weight =  7000 },
        },

        {
            { itemId = xi.item.RERAISER,       weight =  2500 },
            { itemId = xi.item.NONE,           weight =  7500 },
        },
    },
}

local sentBackCutscene = 103

local lookDirections = { 0, 64, 128, 192 }

local function firstPoint(path)
    return { path[1], path[2], path[3] }
end

local function afterFirstPoint(path)
    return { unpack(path, 4) }
end

local function routeIndex(mob)
    return math.floor((mob:getID() - ID.mob.LAMIA_NECROMANCER) / 4) + 1
end

local function dropPlayerFromLamiae(instance, player)
    for _, lamia in pairs(instance:getMobs()) do
        lamia:clearEnmityForEntity(player)

        local target = lamia:getTarget()
        if target and target:getID() == player:getID() then
            lamia:updateTarget()

            target = lamia:getTarget()
            if target and target:getID() == player:getID() then
                lamia:disengage()
            end
        end
    end
end

local function lookAround(mob)
    if not mob:getTarget() then
        local pos = mob:getPos()

        mob:setPos(pos.x, pos.y, pos.z, lookDirections[math.random(1, #lookDirections)])
    end
end

local function sendBackToStart(mob, player)
    local instance = mob:getInstance()

    for _, lamia in pairs(instance:getMobs()) do
        local target = lamia:getTarget()
        if target and target:getID() == player:getID() then
            lamia:disengage()
            lamia:stun(6000)
        end
    end

    player:setLocalVar('sentToStart', 1)
    player:stun(3000)
    player:messageSpecial(ID.text.YOUVE_BEEN_FOUND)

    player:timer(1000, function(playerArg)
        playerArg:startEvent(sentBackCutscene)
        dropPlayerFromLamiae(instance, playerArg)
    end)
end

content.onLamiaInitialize = function(mob)
    mob:setMobMod(xi.mobMod.DONT_ROAM_HOME, 1)
    mob:setMobMod(xi.mobMod.SIGHT_RANGE, 13)
    mob:setMobMod(xi.mobMod.NO_LINK, 1)
    mob:setMobMod(xi.mobMod.NO_WIDESCAN, 1)
    mob:setMobMod(xi.mobMod.NO_STANDBACK, 1)
end

content.onLamiaSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setAutoAttackEnabled(false)
    mob:setMagicCastingEnabled(false)
    mob:setMobAbilityEnabled(false)
    mob:setBaseSpeed(75)
    mob:setRoamFlags(xi.roamFlag.SCRIPTED)
    mob:setLocalVar('currentSection', 1)
end

content.onLamiaRoam = function(mob, paths)
    if mob:getLocalVar('pause') == 1 then
        return
    end

    local route          = paths[routeIndex(mob)]
    local currentSection = mob:getLocalVar('currentSection')
    local section        = route[currentSection]
    local sectionStart   = firstPoint(section)

    if not mob:atPoint(sectionStart) then
        if not mob:isFollowingPath() then
            mob:pathTo(sectionStart[1], sectionStart[2], sectionStart[3])
        end

        return
    end

    mob:setLocalVar('pause', 1)

    mob:timer(math.random(1000, 2000), lookAround)
    mob:timer(math.random(3000, 4000), lookAround)
    mob:timer(math.random(5000, 6000), lookAround)

    mob:timer(math.random(7000, 8000), function(mobArg)
        mobArg:pathThrough(afterFirstPoint(section))
        mobArg:setLocalVar('currentSection', currentSection % #route + 1)
        mobArg:setLocalVar('pause', 0)
    end)
end

content.onLamiaEngage = function(mob, target)
    if target:isPC() then
        target:messageSpecial(ID.text.MONSTER_LOOKED_THIS_WAY)
    end
end

content.onLamiaFight = function(mob, target)
    if not target:isPC() then
        return
    end

    local distance = mob:checkDistance(target)

    if
        distance <= 3 and
        not target:isInEvent() and
        target:getLocalVar('sentToStart') == 0
    then
        sendBackToStart(mob, target)
    elseif distance > 35 then
        dropPlayerFromLamiae(mob:getInstance(), target)
    end
end

content.onBridgeSwitchTrigger = function(player, npc)
    local instance = npc:getInstance()
    local progress = instance:getProgress()

    if npc:getLocalVar('triggered') == 1 then
        player:messageSpecial(ID.text.SWITCH_IS_ALREADY_ON)
        return
    end

    if progress >= 3 then
        player:messageSpecial(ID.text.MACHINERY_COMING_TO_LIFE)
    else
        player:messageSpecial(ID.text.YOU_LIFT_THE_SWITCH)
    end

    npc:setLocalVar('triggered', 1)
    npc:setAnimationSub(5)
    npc:setStatus(xi.status.UPDATE)
    instance:setProgress(progress + 1)
end

content.onSentBackFinish = function(player)
    dropPlayerFromLamiae(player:getInstance(), player)
    player:setLocalVar('sentToStart', 0)
end

return content:register()
