-----------------------------------
-- Assault: Demolition Duty
-- Instance 5503
-- Objective: Demolish the shipwrecks
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.ILRUSI_ATOLL,
    assaultID        = xi.assault.mission.DEMOLITION_DUTY,
    instanceID       = xi.assault.instance.DEMOLITION_DUTY,
    assaultArea      = xi.assault.assaultArea.ILRUSI_ATOLL,
    requiredOrders   = xi.keyItem.ILRUSI_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 371.799, y = -7.000, z = -468.000, rot = 144 },
    ancientBoxPos    = { x = 373.200, y = -7.000, z = -465.000, rot = 144 },
    releasePos       = { x = 7, z = 10 },

    suggestedLevel   = 50,
    basePoints       = 1000,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.DEMOLITION_DUTY,
        entryEvent   = { 219, 44, -4, 0, 50, 4, 1 },
        confirmEvent = { 219, 4 },
        memberEvent  = { 222, 4 },
    },
})

content.mobs =
{
    { baseID = ID.mob.WRECKAGE, offset = 4 },
    { baseID = ID.mob.IMP,      offset = 7 },
}

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_SASH, weight = 5300 },
            { itemId = xi.item.UNAPPRAISED_BOX,  weight = 4700 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3, weight = 5000 },
            { itemId = xi.item.NONE,         weight = 5000 },
        },

        {
            { itemId = xi.item.REMEDY,       weight = 8200 },
            { itemId = xi.item.NONE,         weight = 1800 },
        },

        {
            { itemId = xi.item.REMEDY,       weight = 8200 },
            { itemId = xi.item.NONE,         weight = 1800 },
        },
    },
}

local impCount         = 8
local impRespawnTime   = 360
local registerRange    = 10
local followRange      = 5
local leashRange       = 25
local demolitionRange  = 7
local impSightRange    = 12
local repairRange      = 20
local countdownStart   = 5
local maxScore         = 13

local function messageAll(instance, textID)
    for _, char in pairs(instance:getChars()) do
        char:messageSpecial(textID)
    end
end

local function getMaster(automaton)
    local masterID = automaton:getLocalVar('master')

    if masterID == 0 then
        return nil
    end

    for _, char in pairs(automaton:getInstance():getChars()) do
        if char:getID() == masterID then
            return char
        end
    end

    return nil
end

local function shutdown(automaton, textID)
    automaton:setLocalVar('master', 0)
    automaton:setLocalVar('shutdownText', textID)
    automaton:setMobMod(xi.mobMod.NO_MOVE, 1)
end

local function getNearbyWreckage(automaton)
    local instance = automaton:getInstance()

    for i = 0, #ID.npc.WRECKAGE_DOORS - 1 do
        local wreckage = GetMobByID(ID.mob.WRECKAGE + i, instance)

        if
            wreckage and
            wreckage:isAlive() and
            automaton:checkDistance(wreckage) <= demolitionRange
        then
            return wreckage
        end
    end

    return nil
end

function content:getPerformanceMultiplier(instance)
    local finalScore = math.max(maxScore - instance:getLocalVar('score'), 0)

    return math.max(finalScore * 0.1, 0.6)
end

function content:onInstanceTimeUpdate(instance, elapsed)
    InstanceAssault.onInstanceTimeUpdate(self, instance, elapsed)

    for i = 0, impCount - 1 do
        local respawnAt = instance:getLocalVar('impRespawn' .. i)

        if respawnAt ~= 0 and GetSystemTime() >= respawnAt then
            local imp = GetMobByID(ID.mob.IMP + i, instance)

            instance:setLocalVar('impRespawn' .. i, 0)

            if imp and not imp:isSpawned() then
                SpawnMob(imp:getID(), instance)
            end
        end
    end
end

content.onUzhahnTrigger = function(player, npc)
    local instance  = npc:getInstance()
    local automaton = GetMobByID(ID.mob.DEMOLITION_AUTO, instance)
    local score     = instance:getLocalVar('score')

    if not automaton then
        return
    end

    if instance:getProgress() >= #ID.npc.WRECKAGE_DOORS then
        if instance:getLocalVar('finishing') == 1 then
            return
        end

        instance:setLocalVar('finishing', 1)
        npc:showText(npc, ID.text.LOOKS_LIKE_YOURE_DONE, math.max(maxScore - score, 0))

        npc:timer(5000, function(npcArg)
            local currentInstance = npcArg:getInstance()
            local currentAutomaton = GetMobByID(ID.mob.DEMOLITION_AUTO, currentInstance)

            if currentAutomaton and currentAutomaton:isSpawned() then
                DespawnMob(currentAutomaton:getID(), currentInstance)
            end

            currentInstance:complete()
        end)

        return
    end

    if not automaton:isSpawned() then
        SpawnMob(automaton:getID(), instance)
        automaton:setLocalVar('master', player:getID())
        instance:setLocalVar('score', score + 2)

        if score == 0 then
            npc:showText(npc, ID.text.TAKE_THIS_AUTOMATON)
        else
            npc:showText(npc, ID.text.TAKE_THIS_REPLACEMENT)
        end
    elseif player:checkDistance(automaton) > repairRange then
        npc:showText(npc, ID.text.WHERES_THE_AUTOMATON)
    elseif automaton:getHPP() < 100 then
        instance:setLocalVar('score', score + 1)
        npc:showText(npc, ID.text.LEMME_FIX_ER_UP)
        automaton:setHP(automaton:getMaxHP())
    else
        npc:showText(npc, ID.text.GET_BACK_TO_YOUR_DEMOLITION)
    end
end

content.onAutomatonSpawn = function(mob)
    mob:setLocalVar('master', 0)
    mob:setLocalVar('shutdownText', 0)
    mob:setLocalVar('countdown', 0)
    mob:setRoamFlags(bit.bor(mob:getRoamFlags(), xi.roamFlag.IGNORE))
end

content.onAutomatonRoam = function(mob)
    local instance = mob:getInstance()
    local master   = getMaster(mob)

    if not master then
        local shutdownText = mob:getLocalVar('shutdownText')
        local countdown    = mob:getLocalVar('countdown')

        if shutdownText ~= 0 then
            messageAll(instance, shutdownText)
            messageAll(instance, ID.text.INITIATING_SAFETY_SHUTDOWN)
            mob:setLocalVar('shutdownText', 0)
            mob:setLocalVar('countdown', countdownStart)
        elseif countdown ~= 0 then
            messageAll(instance, ID.text.SHUTDOWN_COUNTDOWN_OFFSET + countdownStart - countdown)
            mob:setLocalVar('countdown', countdown - 1)
        else
            DespawnMob(mob:getID(), instance)

            return
        end

        for _, char in pairs(instance:getChars()) do
            if char:isAlive() and mob:checkDistance(char) <= registerRange then
                mob:setLocalVar('master', char:getID())
                mob:setLocalVar('countdown', 0)
                mob:setMobMod(xi.mobMod.NO_MOVE, 0)
                messageAll(instance, ID.text.NEW_MASTER_REGISTERED)

                return
            end
        end

        return
    end

    local distance = mob:checkDistance(master)

    if not master:isAlive() then
        shutdown(mob, ID.text.MASTER_DESTROYED)

        return
    elseif distance > leashRange then
        shutdown(mob, ID.text.MASTER_NOT_FOUND)

        return
    elseif distance > followRange then
        local pos = master:getPos()

        mob:setMobMod(xi.mobMod.NO_MOVE, 0)
        mob:pathTo(pos.x + math.randomFloat(0, 1), pos.y, pos.z + math.randomFloat(0, 1), bit.bor(xi.path.flag.RUN, xi.path.flag.WALLHACK))
    end

    local wreckage = getNearbyWreckage(mob)

    if wreckage then
        for _, entry in ipairs(mob:getEnmityList()) do
            mob:clearEnmityForEntity(entry.entity)
        end

        mob:setRoamFlags(xi.roamFlag.SCRIPTED)
        mob:updateEnmity(wreckage)
        messageAll(instance, ID.text.TARGET_AQUIRED)
    end
end

content.onAutomatonFight = function(mob, target)
    if mob:getTP() >= 1000 then
        mob:useMobAbility(xi.mobSkill.SLAPSTICK_AUTOMATON)
        mob:setTP(0)
    end

    local master = getMaster(mob)

    if not master then
        return
    end

    if mob:checkDistance(master) > leashRange then
        mob:setRoamFlags(bit.bor(mob:getRoamFlags(), xi.roamFlag.IGNORE))
        mob:disengage()
        shutdown(mob, ID.text.MASTER_PROFILE_LOST)

        return
    end

    local wreckage = getNearbyWreckage(mob)

    if wreckage then
        mob:addEnmity(wreckage, 900, 900)
    end
end

content.onAutomatonDeath = function(mob)
    mob:showText(mob, ID.text.DANGER_MALFUNCTION)
end

content.onWreckageWeaponskillTake = function(wreckage, attacker, skill)
    if skill:getID() ~= xi.mobSkill.SLAPSTICK_AUTOMATON then
        return
    end

    local instance = wreckage:getInstance()
    local crab     = GetMobByID(wreckage:getID() + #ID.npc.WRECKAGE_DOORS, instance)

    if crab and not crab:isSpawned() then
        SpawnMob(crab:getID(), instance)
        crab:updateEnmity(attacker)
    end
end

content.onWreckageDeath = function(mob)
    local instance = mob:getInstance()
    local doorID   = ID.npc.WRECKAGE_DOORS[mob:getID() - ID.mob.WRECKAGE + 1]
    local door     = doorID and GetNPCByID(doorID, instance)

    if door then
        door:setAnimation(xi.animation.OPEN_DOOR)
    end

    if mob:getLocalVar('killed') == 0 then
        mob:setLocalVar('killed', 1)
        instance:setProgress(instance:getProgress() + 1)
    end

    local automaton = GetMobByID(ID.mob.DEMOLITION_AUTO, instance)

    if automaton and automaton:isSpawned() then
        automaton:setRoamFlags(bit.bor(automaton:getRoamFlags(), xi.roamFlag.IGNORE))
        automaton:disengage()
    end
end

content.onCrabSpawn = function(mob)
    mob:setMobLevel(mob:getMainLvl() - 9)
    mob:setMobMod(xi.mobMod.DETECTION, bit.bor(xi.detects.HEARING, xi.detects.SIGHT))
end

content.onImpRoam = function(mob)
    local automaton = GetMobByID(ID.mob.DEMOLITION_AUTO, mob:getInstance())

    if
        automaton and
        automaton:isAlive() and
        mob:isFacing(automaton) and
        mob:checkDistance(automaton) <= impSightRange
    then
        mob:updateEnmity(automaton)
    end
end

content.onImpDeath = function(mob)
    local offset = mob:getID() - ID.mob.IMP

    mob:getInstance():setLocalVar('impRespawn' .. offset, GetSystemTime() + impRespawnTime)
end

return content:register()
