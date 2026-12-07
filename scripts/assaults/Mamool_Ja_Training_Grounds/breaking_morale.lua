-----------------------------------
-- Assault: Breaking Morale
-- Instance 6603
-- Objective: Steal back the supplies and bring them to Quhaaja
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
    assaultID        = xi.assault.mission.BREAKING_MORALE,
    instanceID       = xi.assault.instance.BREAKING_MORALE,
    assaultArea      = xi.assault.assaultArea.MAMOOL_JA_TRAINING_GROUNDS,
    requiredOrders   = xi.keyItem.MAMOOL_JA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 18.000, y = 2.017, z = -136.000, rot = 65 },
    ancientBoxPos    = { x = 20.000, y = 2.030, z = -136.000, rot = 65 },
    releasePos       = { x = 7, z = 6 },

    suggestedLevel   = 60,
    basePoints       = 1333,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.BREAKING_MORALE,
        entryEvent   = { 505, 14, -4, 0, 60, 0, 1 },
        confirmEvent = { 505, 4 },
        memberEvent  = { 511, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.MAMOOL_JA_RECRUIT, offset = 17 },
}

content.wallNPCs = ID.npc.MORALE_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_SWORD,   weight = 4100 },
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 3200 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 2700 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P2,   weight = 8200 },
            { itemId = xi.item.NONE,           weight = 1800 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight = 3200 },
            { itemId = xi.item.NONE,           weight = 6800 },
        },

        {
            { itemId = xi.item.RERAISER,       weight = 2700 },
            { itemId = xi.item.NONE,           weight = 7300 },
        },
    },
}

local disguiseCutscene  = 103
local caughtCutscene    = 104
local turnInCutscene    = 105
local finishCutscene    = 106
local mamoolJaDisguise  = 1600
local quhaajaReadyAfter = 50

local supplies =
{
    xi.item.FIGHTING_FISH_TANK,
    xi.item.WILD_RABBIT_TAIL,
    xi.item.DIVINATION_SPHERE,
    xi.item.GOBLIN_DIE,
    xi.item.GILT_GLASSES,
    xi.item.TORN_EPISTLE,
    xi.item.PIECE_OF_ATTOHWA_GINSENG,
    xi.item.MAMOOL_JA_COLLAR,
}

local function hasStolenSupplies(player)
    for _, itemId in ipairs(supplies) do
        if player:hasItem(itemId, xi.inv.TEMP_ITEMS) then
            return true
        end
    end

    return false
end

local function returnSupplies(player, turnedIn)
    local instance  = player:getInstance()
    local recovered = instance:getLocalVar('recoveredSupplies')

    for crateNumber, itemId in ipairs(supplies) do
        if player:hasItem(itemId, xi.inv.TEMP_ITEMS) then
            player:delItem(itemId, 1, xi.inv.TEMP_ITEMS)

            local crate = GetNPCByID(ID.npc.SUPPLIES_CRATES[crateNumber], instance)

            if turnedIn then
                if not utils.mask.getBit(recovered, crateNumber) then
                    recovered = utils.mask.setBit(recovered, crateNumber, true)
                    instance:setProgress(instance:getProgress() + 1)
                end

                if crate then
                    crate:setStatus(xi.status.DISAPPEAR)
                end
            elseif crate then
                crate:resetLocalVars()
                crate:setAnimationSub(0)
            end
        end
    end

    instance:setLocalVar('recoveredSupplies', recovered)
end

local function isDisguised(player)
    local costume = player:getStatusEffect(xi.effect.COSTUME)

    return costume ~= nil and costume:getPower() == mamoolJaDisguise
end

local function dropPlayerFromMamools(instance, player)
    for _, mamool in pairs(instance:getMobs()) do
        mamool:clearEnmityForEntity(player)

        local target = mamool:getTarget()
        if target and target:getID() == player:getID() then
            mamool:updateTarget()

            target = mamool:getTarget()
            if target and target:getID() == player:getID() then
                mamool:disengage()
            end
        end
    end
end

function content:onInstanceTimeUpdate(instance, elapsed)
    InstanceAssault.onInstanceTimeUpdate(self, instance, elapsed)

    if elapsed > quhaajaReadyAfter then
        instance:setLocalVar('quhaajaReady', 1)
    end
end

function content:getPerformanceMultiplier(instance)
    return 0.6 + instance:getProgress() * 0.05
end

content.onMamoolRoam = function(mob, sightRange)
    for _, player in pairs(mob:getInstance():getChars()) do
        if
            mob:isFacing(player) and
            mob:checkDistance(player) <= sightRange and
            not isDisguised(player)
        then
            mob:updateEnmity(player)
        end
    end
end

content.onTrainerFight = function(mob, target)
    if not target:isPC() then
        if not xi.combat.behavior.isEntityBusy(mob) then
            mob:castSpell(xi.magic.spell.DEATH, target)
        end

        return
    end

    if
        target:isInEvent() or
        target:getLocalVar('openingCrate') == 1 or
        target:getLocalVar('sentToJail') == 1
    then
        return
    end

    local instance = mob:getInstance()

    target:setLocalVar('sentToJail', 1)

    for _, mamool in pairs(instance:getMobs()) do
        local mamoolTarget = mamool:getTarget()
        if mamoolTarget and mamoolTarget:getID() == target:getID() then
            mamool:disengage()
            mamool:stun(5000)
        end
    end

    mob:showText(mob, ID.text.SCALELESS_HEATHEN)
    dropPlayerFromMamools(instance, target)
    target:startEvent(caughtCutscene)
end

content.onCaughtFinish = function(player)
    player:messageSpecial(ID.text.BROUGHT_BY_STRANGE_MAGIC)
    dropPlayerFromMamools(player:getInstance(), player)

    if hasStolenSupplies(player) then
        player:messageSpecial(ID.text.SUPPLIES_ARE_MISSING)
        returnSupplies(player, false)
    end

    player:setLocalVar('sentToJail', 0)
end

content.onCrateTrigger = function(player, npc)
    local crateNumber = 0
    for i, crateID in ipairs(ID.npc.SUPPLIES_CRATES) do
        if crateID == npc:getID() then
            crateNumber = i
        end
    end

    player:delStatusEffect(xi.effect.COSTUME)

    player:setLocalVar('openingCrate', 1)
    player:timer(5000, function(playerArg)
        playerArg:setLocalVar('openingCrate', 0)
    end)

    if npc:getLocalVar('opened') == 1 then
        return
    end

    local itemId = supplies[crateNumber]
    if itemId and not player:hasItem(itemId, xi.inv.TEMP_ITEMS) then
        player:addTempItem(itemId)
        player:messageSpecial(ID.text.TEMP_ITEM, itemId)
    end

    npc:setAnimationSub(13)
    npc:entityAnimationPacket(xi.animationString.OPEN_CRATE_GLOW)
    npc:setLocalVar('opened', 1)
end

content.onViscousLiquidTrigger = function(player, npc)
    if hasStolenSupplies(player) then
        player:messageSpecial(ID.text.NOTHING_HAPPENS)
    else
        player:startEvent(disguiseCutscene)
    end
end

content.onViscousLiquidEventFinish = function(player, csid, option)
    if csid == disguiseCutscene and option == 1 then
        player:addStatusEffect(xi.effect.COSTUME, { power = mamoolJaDisguise, tick = 3, duration = 900, origin = player })
        player:messageSpecial(ID.text.PECULIAR_SENSATION)
    end
end

content.onQuhaajaTrigger = function(player, npc)
    local instance = npc:getInstance()
    local rune     = GetNPCByID(ID.npc.RUNE_OF_RELEASE, instance)

    if instance:getLocalVar('quhaajaReady') == 0 then
        npc:showText(npc, ID.text.GIVE_EM_HELL)
    elseif rune and rune:getStatus() ~= xi.status.DISAPPEAR then
        npc:showText(npc, ID.text.OUR_WORK_HERE_IS_DONE)
    elseif hasStolenSupplies(player) then
        player:startEvent(turnInCutscene)
    else
        player:startEvent(finishCutscene)
    end
end

content.onQuhaajaEventFinish = function(player, csid, option, npc)
    local instance = player:getInstance()

    if csid == turnInCutscene then
        npc:showText(npc, ID.text.YOU_FOUND_SOME_SUPPLIES)
        returnSupplies(player, true)
    elseif csid == finishCutscene then
        local recovered = instance:getProgress()

        if option == 1 then
            local enough = recovered >= math.min(#instance:getChars(), 2)

            npc:timer(5000, function()
                if enough then
                    instance:complete()
                else
                    instance:fail()
                end
            end)
        end

        if recovered ~= 0 then
            npc:showText(npc, ID.text.YOU_MANAGED_TO_SEIZE, recovered)
        end
    end
end

return content:register()
