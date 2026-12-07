-----------------------------------
-- Assault: Lamia No.13
-- Instance 5501
-- Objective: Defeat Lamia No.13
-----------------------------------
local ID = zones[xi.zone.ILRUSI_ATOLL]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.ILRUSI_ATOLL,
    assaultID        = xi.assault.mission.LAMIA_NO_13,
    instanceID       = xi.assault.instance.LAMIA_NO_13,
    assaultArea      = xi.assault.assaultArea.ILRUSI_ATOLL,
    requiredOrders   = xi.keyItem.ILRUSI_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 60.000, y = -3.969, z = -145.000, rot = 64 },
    ancientBoxPos    = { x = 63.000, y = -3.925, z = -144.999, rot = 64 },
    releasePos       = { x = 7, z = 8 },

    suggestedLevel   = 70,
    basePoints       = 1200,
    requiredProgress = 1,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.LAMIA_NO_13,
        entryEvent   = { 219, 42, -4, 0, 70, 4, 1 },
        confirmEvent = { 219, 4 },
        memberEvent  = { 222, 4 },
    },
})

content.mobs =
{
    { baseID = ID.mob.LAMIA_NO13, offset = 3 },
}

content.wallNPCs = ID.npc.LAMIA_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_FOOTWEAR, weight = 5260 },
            { itemId = xi.item.UNAPPRAISED_BOW,      weight = 2370 },
            { itemId = xi.item.UNAPPRAISED_BOX,      weight = 2370 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  3150 },
            { itemId = xi.item.NONE,           weight =  6850 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  3000 },
            { itemId = xi.item.NONE,           weight =  7000 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight =  3700 },
            { itemId = xi.item.NONE,           weight =  6300 },
        },
    },
}

local fallenCount = 3
local charmRange  = 35

local function fallenSoldiers(instance)
    local soldiers = {}

    for i = 1, fallenCount do
        local soldier = GetMobByID(ID.mob.LAMIA_NO13 + i, instance)
        if soldier then
            table.insert(soldiers, soldier)
        end
    end

    return soldiers
end

local function charmSoldier(lamia)
    for _, soldier in ipairs(fallenSoldiers(lamia:getInstance())) do
        if soldier:isAlive() and lamia:checkDistance(soldier) <= charmRange then
            soldier:addStatusEffect(xi.effect.CHARM_I, { power = 1, duration = 1800, origin = lamia })

            local charm = soldier:getStatusEffect(xi.effect.CHARM_I)
            if charm then
                charm:addEffectFlag(xi.effectFlag.DISPELABLE)
            end

            return
        end
    end
end

content.onLamiaEngage = function(mob)
    if mob:getLocalVar('danced') == 1 then
        return
    end

    mob:setLocalVar('danced', 1)
    mob:useMobAbility(xi.mobSkill.BELLY_DANCE_1950)
    charmSoldier(mob)
end

content.onLamiaDeath = function(mob)
    local instance = mob:getInstance()

    instance:setProgress(instance:getProgress() + 1)

    for _, soldier in ipairs(fallenSoldiers(instance)) do
        if soldier:isAlive() then
            soldier:delStatusEffect(xi.effect.CHARM_I)
        end
    end
end

content.updateFallenSide = function(mob)
    local charmed = mob:hasStatusEffect(xi.effect.CHARM_I)

    if charmed and mob:getAllegiance() ~= xi.allegiance.MOB then
        mob:setAllegiance(xi.allegiance.MOB)
        mob:setMobMod(xi.mobMod.SUPERLINK, 1)
    elseif not charmed and mob:getAllegiance() ~= xi.allegiance.PLAYER then
        mob:setAllegiance(xi.allegiance.PLAYER)
        mob:setMobMod(xi.mobMod.SUPERLINK, 2)
        xi.ally.startAssist(mob, xi.ally.ASSIST_PLAYER)
    end
end

return content:register()
