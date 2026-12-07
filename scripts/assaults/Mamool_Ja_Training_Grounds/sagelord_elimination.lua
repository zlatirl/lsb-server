-----------------------------------
-- Assault: Sagelord Elimination
-- Instance 6602
-- Objective: Drive off Sagelord Molaal Ja
-----------------------------------
local ID = zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.MAMOOL_JA_TRAINING_GROUNDS,
    assaultID        = xi.assault.mission.SAGELORD_ELIMINATION,
    instanceID       = xi.assault.instance.SAGELORD_ELIMINATION,
    assaultArea      = xi.assault.assaultArea.MAMOOL_JA_TRAINING_GROUNDS,
    requiredOrders   = xi.keyItem.MAMOOL_JA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = -300.000, y = -3.707, z = 285.000, rot = 192 },
    ancientBoxPos    = { x = -300.000, y = -3.941, z = 287.000, rot = 102 },
    releasePos       = { x = 8, z = 7 },

    suggestedLevel   = 70,
    basePoints       = 1200,
    requiredProgress = 1,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.SAGELORD_ELIMINATION,
        entryEvent   = { 505, 13, -4, 0, 70, 0, 1 },
        confirmEvent = { 505, 4 },
        memberEvent  = { 511, 0 },
    },
})

content.wallNPCs = ID.npc.SAGELORD_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_HEADPIECE, weight = 3000 },
            { itemId = xi.item.UNAPPRAISED_POLEARM,   weight = 3000 },
            { itemId = xi.item.UNAPPRAISED_SWORD,     weight = 3000 },
            { itemId = xi.item.UNAPPRAISED_BOX,       weight = 1000 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,  weight = 10000 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK, weight =  1400 },
            { itemId = xi.item.NONE,          weight =  8600 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK, weight =  1400 },
            { itemId = xi.item.NONE,          weight =  8600 },
        },

        {
            { itemId = xi.item.HI_RERAISER,   weight =  2000 },
            { itemId = xi.item.NONE,          weight =  8000 },
        },
    },
}

local sagelordRoutes =
{
    {
        -416.000,  -3.000, 317.000,
        -404.000,  -3.260, 320.000,
        -382.598,  -3.293, 314.081,
        -368.076,  -3.004, 308.310,
        -365.993,  -3.124, 296.309,
        -364.432,  -3.086, 286.072,
        -364.999,  -2.977, 266.704,
        -365.729,  -3.144, 254.383,
        -370.164,  -3.658, 250.829,
        -372.223,  -5.117, 257.394,
        -375.170,  -8.635, 264.637,
        -378.908, -10.363, 271.192,
        -386.117, -10.779, 267.998,
        -381.247, -10.753, 258.072,
        -383.255, -10.864, 245.193,
        -382.995, -12.024, 232.046,
        -381.293, -11.731, 219.360,
        -375.941, -11.703, 215.942,
        -370.582, -12.291, 215.840,
        -359.868, -10.800, 216.846,
        -351.834, -11.912, 217.148,
        -341.055, -12.060, 214.140,
        -340.027, -10.074, 205.651,
        -340.027,  -9.100, 193.970,
        -336.668,  -8.762, 180.773,
        -335.923,  -9.381, 170.791,
        -336.745,  -7.825, 157.783,
        -331.883,  -7.560, 147.643,
        -335.260,  -7.940, 133.466,
        -336.830,  -7.800, 120.519,
        -337.081,  -8.859, 112.497,
        -337.703,  -8.776,  99.369,
        -343.787,  -8.701,  95.995,
        -349.682,  -9.293,  95.724,
        -361.889,  -7.800,  96.368,
        -371.962,  -7.928,  94.832,
        -381.954,  -7.755,  90.451,
        -390.763,  -7.670,  94.670,
        -386.830,  -7.272,  97.294,
        -381.069,  -4.682,  99.785,
        -373.257,  -4.067, 102.266,
        -363.074,  -4.326, 101.810,
        -351.951,  -4.722, 101.503,
        -342.550,  -4.573, 109.882,
        -341.768,  -4.326, 119.408,
        -342.811,  -4.036, 131.774,
        -343.058,  -4.309, 146.583,
        -342.000,  -4.000, 157.000,
    },

    {
        -443.000,  -3.000, 319.000,
        -453.176,  -3.078, 318.755,
        -466.325,  -3.066, 316.108,
        -478.107,  -3.053, 312.478,
        -489.614,  -3.590, 308.811,
        -491.800,  -4.970, 302.951,
        -495.808,  -8.613, 295.365,
        -497.875, -10.274, 289.270,
        -502.379, -10.762, 285.358,
        -503.617, -10.800, 278.296,
        -504.315, -12.525, 269.530,
        -503.849, -11.730, 260.980,
        -500.706, -12.026, 249.538,
        -500.239, -12.021, 244.164,
        -499.813, -12.096, 234.352,
        -499.330, -12.056, 228.077,
        -494.773, -11.662, 222.811,
        -488.981, -11.918, 222.915,
        -478.878, -10.800, 223.094,
        -472.385, -10.876, 223.676,
        -466.484, -11.027, 221.420,
        -459.824, -10.698, 221.993,
        -453.329, -10.523, 221.541,
        -450.006, -10.313, 218.345,
        -453.463,  -9.462, 215.807,
        -457.070,  -7.650, 214.786,
        -461.234,  -5.651, 212.450,
        -465.285,  -4.376, 212.195,
        -467.487,  -3.139, 207.028,
        -461.283,  -3.183, 204.536,
        -454.014,  -2.978, 204.591,
        -448.000,  -3.000, 205.000,
    },
}

local function reversedRoute(route)
    local reversed = {}

    for i = #route - 2, 1, -3 do
        table.insert(reversed, route[i])
        table.insert(reversed, route[i + 1])
        table.insert(reversed, route[i + 2])
    end

    return reversed
end

local function setActionsEnabled(mob, enabled)
    mob:setAutoAttackEnabled(enabled)
    mob:setMagicCastingEnabled(enabled)
    mob:setMobAbilityEnabled(enabled)
end

local function rollFleeHPP(mob)
    mob:setLocalVar('fleeHPP', math.max(15, mob:getHPP() - math.random(10, 27)))
end

local function runAway(mob)
    local atSpawn = mob:getLocalVar('atSpawn') == 1
    local route   = sagelordRoutes[mob:getLocalVar('route')]

    mob:setRoamFlags(bit.bor(mob:getRoamFlags(), xi.roamFlag.IGNORE))
    mob:setMobMod(xi.mobMod.NO_MOVE, 0)
    mob:pathThrough(atSpawn and route or reversedRoute(route), bit.bor(xi.path.flag.SCRIPT, xi.path.flag.RUN))
    mob:setLocalVar('atSpawn', atSpawn and 0 or 1)
    mob:setLocalVar('fleeing', 2)
end

local function stopRunning(mob)
    mob:setRoamFlags(bit.band(mob:getRoamFlags(), bit.bnot(xi.roamFlag.IGNORE)))
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    setActionsEnabled(mob, true)
    rollFleeHPP(mob)
    mob:setLocalVar('fleeing', 0)
end

local function warpOut(mob)
    local instance = mob:getInstance()

    mob:setLocalVar('warpingOut', 1)
    setActionsEnabled(mob, false)
    mob:setMod(xi.mod.QUICK_MAGIC, 100)
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    mob:delStatusEffect(xi.effect.SILENCE)

    mob:timer(3000, function(mobArg)
        mobArg:showText(mobArg, ID.text.SAGELORD_YOU_WILL_PAY)
        mobArg:castSpell(xi.magic.spell.WARP, mobArg)
    end)

    mob:timer(6000, function(mobArg)
        mobArg:showText(mobArg, ID.text.SAGELORD_YOU_WILL_PAY + 1)
    end)

    mob:timer(9000, function(mobArg)
        mobArg:showText(mobArg, ID.text.SAGELORD_YOU_WILL_PAY + 2)
        DespawnMob(mobArg:getID(), instance)
        instance:setProgress(1)
    end)
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    for mobID = ID.mob.SAGELORD_MOLAAL_JA, ID.mob.SAGELORD_MOLAAL_JA + 19 do
        local mob = GetMobByID(mobID, instance)
        if mob and not mob:getMaster() then
            SpawnMob(mobID, instance)
        end
    end
end

content.onSagelordSpawn = function(mob)
    mob:setUnkillable(true)
    mob:setAggressive(false)
    mob:setSpellList(0)
    mob:setBaseSpeed(70)
    mob:setLocalVar('atSpawn', 1)
    rollFleeHPP(mob)
end

content.onSagelordFight = function(mob)
    local fleeing = mob:getLocalVar('fleeing')

    if fleeing == 2 then
        if not mob:isFollowingPath() then
            stopRunning(mob)
        end

        return
    end

    if
        fleeing == 1 or
        mob:getLocalVar('warpingOut') == 1 or
        xi.combat.behavior.isEntityBusy(mob)
    then
        return
    end

    local hpp = mob:getHPP()

    if hpp <= 15 then
        warpOut(mob)
    elseif hpp <= mob:getLocalVar('fleeHPP') then
        if mob:getLocalVar('atSpawn') == 1 then
            mob:setLocalVar('route', math.random(1, #sagelordRoutes))
        end

        mob:setLocalVar('fleeing', 1)
        mob:useMobAbility(xi.mobSkill.WARM_UP_2)
        setActionsEnabled(mob, false)

        mob:timer(2000, runAway)
    end
end

return content:register()
