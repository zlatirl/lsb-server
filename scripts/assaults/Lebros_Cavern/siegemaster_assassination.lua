-----------------------------------
-- Assault: Siegemaster Assassination
-- Instance 6304
-- Objective: Find and defeat Borgerlur, hidden among the Old Trolls
-----------------------------------
local ID = zones[xi.zone.LEBROS_CAVERN]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.LEBROS_CAVERN,
    assaultID        = xi.assault.mission.SIEGEMASTER_ASSASSINATION,
    instanceID       = xi.assault.instance.SIEGEMASTER_ASSASSINATION,
    assaultArea      = xi.assault.assaultArea.LEBROS_CAVERN,
    requiredOrders   = xi.keyItem.LEBROS_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -1.000, y = -49.999, z = -320.999, rot = 0 },
    ancientBoxPos    = { x = -1.000, y = -49.999, z = -318.999, rot = 0 },
    releasePos       = { x = 6, z = 7 },

    suggestedLevel   = 70,
    basePoints       = 1100,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.SIEGEMASTER_ASSASSINATION,
        entryEvent   = { 203, 25, -4, 0, 70, 0, 1 },
        confirmEvent = { 203, 4 },
        memberEvent  = { 208, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.OLD_TROLL, offset = 7 },
}

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 6500 },
            { itemId = xi.item.UNAPPRAISED_AXE,     weight = 2000 },
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 1500 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight =  2000 },
            { itemId = xi.item.NONE,           weight =  8000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  3500 },
            { itemId = xi.item.NONE,           weight =  6500 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  3500 },
            { itemId = xi.item.NONE,           weight =  6500 },
        },
    },
}

local function isBorgerlur(mob)
    return mob:getID() == mob:getInstance():getLocalVar('borgerlur')
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    instance:setLocalVar('borgerlur', ID.mob.OLD_TROLL + math.random(0, 7))
end

function content:onInstanceComplete(instance)
    for _, mob in pairs(instance:getMobs()) do
        if mob:isSpawned() then
            DespawnMob(mob:getID(), instance)
        end
    end

    InstanceAssault.onInstanceComplete(self, instance)
end

content.onOldTrollFight = function(mob, target)
    if not isBorgerlur(mob) then
        return
    end

    for _, troll in pairs(mob:getInstance():getMobs()) do
        if troll:isEngaged() then
            troll:updateEnmity(target)
        end
    end
end

content.onOldTrollDeath = function(mob)
    local instance = mob:getInstance()

    if isBorgerlur(mob) then
        for _, char in pairs(instance:getChars()) do
            char:messageSpecial(ID.text.BORGERLUR_LOST)
        end

        mob:timer(3000, function(mobArg)
            local mobInstance = mobArg:getInstance()
            if mobInstance and not mobInstance:completed() then
                mobInstance:complete()
            end
        end)

        return
    end

    mob:timer(225000, function(mobArg)
        local mobInstance = mobArg:getInstance()
        if mobInstance and not mobInstance:completed() then
            SpawnMob(mobArg:getID(), mobInstance)
        end
    end)
end

return content:register()
