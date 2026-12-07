-----------------------------------
-- Area: Throne Room [S]
--  Mob: Shadow Lord
-- Campaign Ops: Fiat Lux
-----------------------------------
local ID = zones[xi.zone.THRONE_ROOM_S]
-----------------------------------
---@type TMobEntity
local entity = {}

local greatSword  = 20
local dualWield   = 2
local cloneCount  = 2
local swapInvuln  = 10
local swapDamage  = 4000
local swapTimeout = 90

local skills =
{
    [greatSword] =
    {
        normal = { xi.mobSkill.BOON_VOID, xi.mobSkill.CRUEL_SLASH, xi.mobSkill.SPELL_WALL, xi.mobSkill.UMBRAL_ORB },
        sub35  = { xi.mobSkill.BOON_VOID, xi.mobSkill.CRUEL_SLASH, xi.mobSkill.SPELL_WALL, xi.mobSkill.UMBRAL_ORB, xi.mobSkill.IMPLOSION_2539, xi.mobSkill.DOOM_ARC },
    },

    [dualWield] =
    {
        normal = { xi.mobSkill.CROSS_SMASH, xi.mobSkill.BLIGHTING_BLITZ, xi.mobSkill.SPAWN_SHADOW, xi.mobSkill.SOMA_WALL },
        sub35  = { xi.mobSkill.CROSS_SMASH, xi.mobSkill.BLIGHTING_BLITZ, xi.mobSkill.SPAWN_SHADOW, xi.mobSkill.SOMA_WALL, xi.mobSkill.IMPLOSION_2539, xi.mobSkill.DOOM_ARC },
    },
}

local function forEachClone(mob, func)
    for i = 1, cloneCount do
        local clone = GetMobByID(mob:getID() + i)

        if clone and clone:isSpawned() then
            func(clone)
        end
    end
end

local function hasFreeClone(mob)
    for i = 1, cloneCount do
        local clone = GetMobByID(mob:getID() + i)

        if clone and not clone:isSpawned() then
            return true
        end
    end

    return false
end

local function canUse(mob, skillId)
    if skillId == xi.mobSkill.SPELL_WALL then
        return not mob:hasStatusEffect(xi.effect.MAGIC_SHIELD)
    elseif skillId == xi.mobSkill.SOMA_WALL then
        return not mob:hasStatusEffect(xi.effect.PHYSICAL_SHIELD)
    elseif skillId == xi.mobSkill.SPAWN_SHADOW then
        return hasFreeClone(mob)
    end

    return true
end

local function setInvulnerable(mob, on)
    local value = on and -10000 or 0

    mob:setMod(xi.mod.UDMGPHYS, value)
    mob:setMod(xi.mod.UDMGMAGIC, value)
    mob:setMod(xi.mod.UDMGRANGE, value)
    mob:setMod(xi.mod.UDMGBREATH, value)
end

local function swapStance(mob)
    local stance    = mob:getLocalVar('stance') == greatSword and dualWield or greatSword
    local animation = stance == dualWield and 'sp02' or 'sp20'

    mob:setLocalVar('stance', stance)
    mob:setLocalVar('swapEnds', GetSystemTime() + swapInvuln)
    mob:setLocalVar('swapHP', mob:getHP())
    mob:setLocalVar('swapTime', GetSystemTime())

    mob:entityAnimationPacket(animation)
    mob:setAnimationSub(stance)

    forEachClone(mob, function(clone)
        clone:entityAnimationPacket(animation)
        clone:setAnimationSub(stance)
    end)

    setInvulnerable(mob, true)

    for _, member in ipairs(mob:getBattlefield():getPlayers()) do
        mob:resetEnmity(member)
    end
end

entity.onMobSpawn = function(mob)
    mob:setLocalVar('stance', greatSword)
    mob:setLocalVar('swapHP', mob:getMaxHP())
    mob:setLocalVar('swapTime', GetSystemTime())
    mob:setLocalVar('swapEnds', 0)
    mob:setAnimationSub(greatSword)

    mob:setMod(xi.mod.MEVA, 80)
    mob:setMod(xi.mod.STUNRES, 20)
    mob:setMod(xi.mod.MDEF, 100)
    setInvulnerable(mob, false)

    mob:addListener('WEAPONSKILL_STATE_ENTER', 'SHADOW_LORD_SKILL_TEXT', function(mobArg, skillId)
        if skillId == xi.mobSkill.DOOM_ARC or skillId == xi.mobSkill.IMPLOSION_2539 then
            mobArg:showText(mobArg, ID.text.SHADOW_LORD_KNEEL_BEFORE_ME)
        elseif skillId == xi.mobSkill.SPAWN_SHADOW then
            mobArg:showText(mobArg, ID.text.SHADOW_LORD_COWER_BEFORE_ME)
        end
    end)

    mob:addListener('WEAPONSKILL_USE', 'SHADOW_LORD_CLONE_MIMIC', function(mobArg, target, skill)
        if skill:getID() == xi.mobSkill.SPAWN_SHADOW then
            return
        end

        forEachClone(mobArg, function(clone)
            clone:useMobAbility(skill:getID())
        end)
    end)
end

entity.onMobEngage = function(mob, target)
    mob:showText(mob, ID.text.SHADOW_LORD_WRETCHED_MORTALS)
    mob:timer(1000, function(mobArg)
        mobArg:showText(mobArg, ID.text.SHADOW_LORD_FACE_ME)
    end)
end

entity.onMobFight = function(mob, target)
    local now      = GetSystemTime()
    local swapEnds = mob:getLocalVar('swapEnds')

    if swapEnds > 0 then
        if now < swapEnds then
            return
        end

        setInvulnerable(mob, false)
        mob:setLocalVar('swapEnds', 0)
    end

    forEachClone(mob, function(clone)
        local despawnAt = clone:getLocalVar('despawnAt')

        if despawnAt > 0 and now >= despawnAt then
            DespawnMob(clone:getID())
        end
    end)

    if
        mob:getHP() <= mob:getLocalVar('swapHP') - swapDamage or
        now - mob:getLocalVar('swapTime') > swapTimeout
    then
        swapStance(mob)
    end
end

entity.onMobMobskillChoose = function(mob, target, skillId)
    local phase  = mob:getHPP() <= 35 and 'sub35' or 'normal'
    local usable = {}

    for _, id in ipairs(skills[mob:getLocalVar('stance')][phase]) do
        if canUse(mob, id) then
            table.insert(usable, id)
        end
    end

    return usable[math.randomInt(1, #usable)]
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller then
        mob:showText(mob, ID.text.SHADOW_LORD_NO_END)

        forEachClone(mob, function(clone)
            DespawnMob(clone:getID())
        end)
    end
end

return entity
