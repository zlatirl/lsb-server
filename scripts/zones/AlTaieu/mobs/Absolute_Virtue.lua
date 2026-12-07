-----------------------------------
-- Area: Al'Taieu
--  HNM: Absolute Virtue
-- !pos 461.266 -1.643 -580.192 33
-- !exec SpawnMob(zones[xi.zone.ALTAIEU].mob.ABSOLUTE_VIRTUE)
-----------------------------------
local ID = zones[xi.zone.ALTAIEU]
-----------------------------------
--[[
    misc sources:
    http://rukenshin.livejournal.com/15173.html

    Post-nerf HP: 11k heal at 95% HP. 11000 / (1 - .95) = 220,000
    http://home.eyesonff.com/showthread.php/80870-Absolute-Virtue-Beaten

    Stats: +100 MDB, +132 MAB
    https://www.bluegartr.com/threads/81211-Absolute-Virtue-Information-(OP-Updated)

    - Near instant to instant fast cast
    - Enhanced Movement Speed (~150%)
    - Immune to all enfeebles except Shadowbind, Elemental DoTs, Dia, and Bio [?? - any other exceptions?]
    - Quickly gains resistance to Souleater damage (September '08 patch)
    - Resists Modus Veritas (October '09 patch)

    In addition to the magic defense bonus +100 outlined earlier, AV has a general all damage types reduced that gradually
    increases as its current HP decreases. This applies to all forms of damage - magic, physical, and even non-elemental
    such as Shield Bash. This damage reduction seems to increase proportionally to its remaining HP%
    (for instance, at 50% HP, it has roughly -50% damage taken on top of MDB). It is unknown how this modifier works at extremely
    low HP, since if this reduction remained linear, at 1% HP, it would have 99% damage reduction (virtually unkillable).

    TODO:
    - Remove magic numbers
    - Replace all var strings with table entries
    - Move 'JoL_Qn_xzomit_Killed' tracking onto xi.av object instead of local vars
    - Move 'JoL_Qn_hpemde_Killed' tracking onto xi.av object instead of local vars
    - Give all variables better names
    - Address all inline TODOs
    - Align and format file
]]

-----------------------------------
-- Helper Functions, Tables, etc.
-----------------------------------

-- Set to true to get local debug prints about AV's behavior
local debugAV = false
local avdebug = utils.getDebugPlayerPrinter(debugAV)

local config =
{
    regen =
    {
        base          = 500,
        jolPetsKilled = 200, -- Removed when every Qn'xzomit and Qn'hpemde dies in the Jailer of Love fight
        perSpell      = 4,
        floor         = 60,
    },

    damageReduction =
    {
        cap = -6000, -- Linear on retail. capped so the low HP end of the fight (and its regen) stays beatable.
    },

    bracelets =
    {
        statBonus = 50,
        attBonus  = 300,
        mattBonus = 50,
    },

    sp =
    {
        minDelay   = 45,
        maxDelay   = 90,
        lockWindow = 5,
        lockRange  = 15,
    },
}

local allSPs =
{
    xi.mobSkill.MIGHTY_STRIKES_1,
    xi.mobSkill.BENEDICTION_1,
    xi.mobSkill.HUNDRED_FISTS_1,
    xi.mobSkill.MANAFONT_1,
    xi.mobSkill.CHAINSPELL_1,
    xi.mobSkill.PERFECT_DODGE_1, -- no combo
    xi.mobSkill.INVINCIBLE_1,
    xi.mobSkill.BLOOD_WEAPON_1, -- no combo
    xi.mobSkill.SOUL_VOICE_1,
    xi.mobSkill.MEIKYO_SHISUI_1,
    xi.mobSkill.MIJIN_GAKURE_1,
    xi.mobSkill.EES_AERN,
    xi.mobSkill.CALL_WYVERN_1,
    xi.mobSkill.FAMILIAR_1,
    xi.mobSkill.ASTRAL_FLOW_1,
}

local braceletSPs =
{
    xi.mobSkill.CHAINSPELL_1,
    xi.mobSkill.MIGHTY_STRIKES_1,
    xi.mobSkill.MEIKYO_SHISUI_1,
    xi.mobSkill.INVINCIBLE_1,
    xi.mobSkill.CALL_WYVERN_1,
}

local combos =
{
    [xi.mobSkill.CHAINSPELL_1] =
    {
        { xi.mobSkill.CHAINSPELL_1, xi.mobSkill.MANAFONT_1   }, -- Instant cast Meteor
        { xi.mobSkill.CHAINSPELL_1, xi.mobSkill.SOUL_VOICE_1 }, -- Maiden's Virelai spam
    },

    [xi.mobSkill.MIGHTY_STRIKES_1] =
    {
        { xi.mobSkill.MIGHTY_STRIKES_1, xi.mobSkill.HUNDRED_FISTS_1 },
    },

    [xi.mobSkill.MEIKYO_SHISUI_1] =
    {
        { xi.mobSkill.MEIKYO_SHISUI_1, xi.mobSkill.EES_AERN, xi.mobSkill.EES_AERN, xi.mobSkill.EES_AERN },
    },

    [xi.mobSkill.INVINCIBLE_1] =
    {
        { xi.mobSkill.INVINCIBLE_1, xi.mobSkill.BENEDICTION_1, xi.mobSkill.MIJIN_GAKURE_1 },
    },

    [xi.mobSkill.CALL_WYVERN_1] =
    {
        { xi.mobSkill.CALL_WYVERN_1, xi.mobSkill.FAMILIAR_1, xi.mobSkill.ASTRAL_FLOW_1 },
    },
}

local handleDamageResists = function(mob)
    local nextThreehold = mob:getLocalVar('dmgThreshold')
    local currentHPP    = mob:getHPP()

    if currentHPP <= nextThreehold then
        local dmg = math.max((100 - currentHPP) * -100, config.damageReduction.cap) -- This modifiers are base 10000
        mob:setMod(xi.mod.UDMGPHYS, dmg)
        mob:setMod(xi.mod.UDMGRANGE, dmg)
        mob:setMod(xi.mod.UDMGMAGIC, dmg)
        mob:setMod(xi.mod.UDMGBREATH, dmg)
        mob:setLocalVar('dmgThreshold', nextThreehold - 10)
    end
end

local playerAbilityToMobSP =
{
    [xi.ja.MIGHTY_STRIKES] = xi.mobSkill.MIGHTY_STRIKES_1,
    [xi.ja.HUNDRED_FISTS ] = xi.mobSkill.HUNDRED_FISTS_1,
    [xi.ja.BENEDICTION   ] = xi.mobSkill.BENEDICTION_1,
    [xi.ja.MANAFONT      ] = xi.mobSkill.MANAFONT_1,
    [xi.ja.CHAINSPELL    ] = xi.mobSkill.CHAINSPELL_1,
    [xi.ja.PERFECT_DODGE ] = xi.mobSkill.PERFECT_DODGE_1,
    [xi.ja.INVINCIBLE    ] = xi.mobSkill.INVINCIBLE_1,
    [xi.ja.BLOOD_WEAPON  ] = xi.mobSkill.BLOOD_WEAPON_1,
    [xi.ja.FAMILIAR      ] = xi.mobSkill.FAMILIAR_1,
    [xi.ja.SOUL_VOICE    ] = xi.mobSkill.SOUL_VOICE_1,
    [xi.ja.EAGLE_EYE_SHOT] = xi.mobSkill.EES_AERN,
    [xi.ja.MEIKYO_SHISUI ] = xi.mobSkill.MEIKYO_SHISUI_1,
    [xi.ja.MIJIN_GAKURE  ] = xi.mobSkill.MIJIN_GAKURE_1,
    [xi.ja.ASTRAL_FLOW   ] = xi.mobSkill.ASTRAL_FLOW_1,
    [xi.ja.CALL_WYVERN   ] = xi.mobSkill.CALL_WYVERN_1,
}

local isLocked = function(mob, sp)
    return mob:getLocalVar(string.format('spLocked_%u', sp)) == 1
end

local lock = function(mob, sp)
    avdebug(string.format('locked: %d', sp))
    mob:setLocalVar(string.format('spLocked_%u', sp), 1)
end

local wynavSPs =
{
    [xi.mobSkill.FAMILIAR_1    ] = true,
    [xi.mobSkill.ASTRAL_FLOW_1 ] = true,
    [xi.mobSkill.MIJIN_GAKURE_1] = true,
}

local hasWynavOut = function()
    for _, petId in ipairs(ID.mob.ABSOLUTE_VIRTUES_WYNAV) do
        local pet = GetMobByID(petId)
        if pet and pet:isAlive() then
            return true
        end
    end

    return false
end

local hasWynavToCall = function()
    for _, petId in ipairs(ID.mob.ABSOLUTE_VIRTUES_WYNAV) do
        local pet = GetMobByID(petId)
        if pet and not pet:isSpawned() then
            return true
        end
    end

    return false
end

local canUseSP = function(mob, sp)
    if isLocked(mob, sp) then
        return false
    end

    if sp == xi.mobSkill.CALL_WYVERN_1 then
        return hasWynavToCall()
    end

    return not wynavSPs[sp] or hasWynavOut()
end

-- Usable SPs from a list, never repeating the last one used
local getUsableSPs = function(mob, spList)
    local usable = {}

    for _, sp in ipairs(spList) do
        if canUseSP(mob, sp) and sp ~= mob:getLocalVar('lastSP') then
            table.insert(usable, sp)
        end
    end

    return usable
end

local despawnWynavs = function()
    for _, petId in ipairs(ID.mob.ABSOLUTE_VIRTUES_WYNAV) do
        DespawnMob(petId)
    end
end

local wynavBreaths =
{
    xi.mobSkill.PET_FLAME_BREATH,
    xi.mobSkill.PET_FROST_BREATH,
    xi.mobSkill.PET_GUST_BREATH,
    xi.mobSkill.PET_SAND_BREATH,
    xi.mobSkill.PET_LIGHTNING_BREATH,
    xi.mobSkill.PET_HYDRO_BREATH,
}

local forEachFightingWynav = function(func)
    for _, petId in ipairs(ID.mob.ABSOLUTE_VIRTUES_WYNAV) do
        local pet = GetMobByID(petId)
        if pet and pet:isAlive() and pet:getTarget() then
            func(pet)
        end
    end
end

local callWynavs = function(mob)
    local callPetParams =
    {
        callPetJob   = xi.job.DRG,
        maxSpawns    = mob:getLocalVar('bracelets') == 1 and 6 or 3,
        ignoreBusy   = true,
        dieWithOwner = true,
    }

    xi.mob.callPets(mob, ID.mob.ABSOLUTE_VIRTUES_WYNAV, callPetParams)
end

local useSP = function(mob, sp)
    mob:setLocalVar(string.format('sp_%u', sp), GetSystemTime())
    mob:setLocalVar('lastSP', sp)
    avdebug(string.format('%s using %d', mob:getName(), sp))

    if sp == xi.mobSkill.CALL_WYVERN_1 then
        callWynavs(mob)
    elseif sp == xi.mobSkill.MIJIN_GAKURE_1 then
        mob:injectActionPacket(mob:getID(), xi.action.category.MOBABILITY_FINISH, 18, 0, 0x18, xi.msg.basic.USES, sp, 0)

        forEachFightingWynav(function(pet)
            pet:useMobAbility(sp, pet:getTarget())
        end)
    elseif sp == xi.mobSkill.ASTRAL_FLOW_1 then
        mob:injectActionPacket(mob:getID(), xi.action.category.MOBABILITY_FINISH, 438, 0, 0x18, xi.msg.basic.USES, sp, 0)

        forEachFightingWynav(function(pet)
            pet:useMobAbility(utils.randomEntry(wynavBreaths), pet:getTarget())
        end)
    else
        mob:useMobAbility(sp)
    end
end

local clearCombo = function(mob)
    mob:setLocalVar('comboTrigger', 0)
    mob:setLocalVar('comboOption', 0)
    mob:setLocalVar('comboStep', 0)
end

local continueCombo = function(mob)
    local trigger = mob:getLocalVar('comboTrigger')
    if trigger == 0 then
        return false
    end

    local combo = combos[trigger][mob:getLocalVar('comboOption')]
    local step  = mob:getLocalVar('comboStep')

    while combo[step] and not canUseSP(mob, combo[step]) do
        step = step + 1
    end

    if not combo[step] then
        clearCombo(mob)
        return false
    end

    useSP(mob, combo[step])
    mob:setLocalVar('comboStep', step + 1)

    return true
end

local spacedCombos =
{
    [xi.mobSkill.CALL_WYVERN_1] = true,
    [xi.mobSkill.INVINCIBLE_1 ] = true,
}

local startCombo = function(mob)
    local triggers = {}
    for _, sp in ipairs(getUsableSPs(mob, braceletSPs)) do
        if sp ~= mob:getLocalVar('lastCombo') then
            table.insert(triggers, sp)
        end
    end

    if #triggers == 0 then
        return false
    end

    local trigger = utils.randomEntry(triggers)
    local option  = math.randomInt(1, #combos[trigger])

    mob:setLocalVar('lastCombo', trigger)

    if spacedCombos[trigger] then
        mob:setLocalVar('comboTrigger', trigger)
        mob:setLocalVar('comboOption', option)
        mob:setLocalVar('comboStep', 1)

        return continueCombo(mob)
    end

    for _, sp in ipairs(combos[trigger][option]) do
        if canUseSP(mob, sp) then
            useSP(mob, sp)
        end
    end

    return true
end

local timedSPEffects =
{
    xi.effect.MIGHTY_STRIKES,
    xi.effect.HUNDRED_FISTS,
    xi.effect.MANAFONT,
    xi.effect.CHAINSPELL,
    xi.effect.PERFECT_DODGE,
    xi.effect.INVINCIBLE,
    xi.effect.BLOOD_WEAPON,
    xi.effect.SOUL_VOICE,
    xi.effect.MEIKYO_SHISUI,
}

local hasTimedSPActive = function(mob)
    for _, effect in ipairs(timedSPEffects) do
        if mob:hasStatusEffect(effect) then
            return true
        end
    end

    return false
end

-- TODO: handle pets and pet sp abilities
local handleSP = function(mob)
    local now = GetSystemTime()

    if hasTimedSPActive(mob) then
        mob:setLocalVar('nextSP', 0)
        return
    end

    if mob:getLocalVar('nextSP') == 0 then
        mob:setLocalVar('nextSP', now + math.randomInt(config.sp.minDelay, config.sp.maxDelay))
        return
    end

    if now <= mob:getLocalVar('nextSP') then
        return
    end

    if mob:getLocalVar('bracelets') == 1 then
        if not continueCombo(mob) then
            startCombo(mob)
        end
    else
        local usableSPs = getUsableSPs(mob, allSPs)
        if #usableSPs ~= 0 then
            useSP(mob, utils.randomEntry(usableSPs))
        end
    end

    mob:setLocalVar('nextSP', now + math.randomInt(config.sp.minDelay, config.sp.maxDelay))
end

-----------------------------------
-- AV Entity Hooks
-----------------------------------

---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.ABILITY_RESPONSE, 1)
    mob:setMobMod(xi.mobMod.AOE_HIT_ALL, 1)
    mob:setMobMod(xi.mobMod.IDLE_DESPAWN, 180)
    mob:setMobMod(xi.mobMod.MAGIC_COOL, 35) -- Casts roughly every 15-35 seconds

    -- Immune to most enfeebles; Shadowbind, Stun, Gravity, elemental DoTs, Dia and Bio still land
    mob:addImmunity(xi.immunity.DARK_SLEEP)
    mob:addImmunity(xi.immunity.LIGHT_SLEEP)
    mob:addImmunity(xi.immunity.SILENCE)
    mob:addImmunity(xi.immunity.PARALYZE)
    mob:addImmunity(xi.immunity.BLIND)
    mob:addImmunity(xi.immunity.SLOW)
    mob:addImmunity(xi.immunity.POISON)
    mob:addImmunity(xi.immunity.ELEGY)
    mob:addImmunity(xi.immunity.REQUIEM)
    mob:addImmunity(xi.immunity.PETRIFY)
    mob:addImmunity(xi.immunity.TERROR)
    mob:addImmunity(xi.immunity.PLAGUE)

    mob:setMod(xi.mod.STUNRES, 70)
    mob:setMod(xi.mod.GRAVITYRES, 70)

    -- mob:setMod(xi.mod.SOULEATERRES, 4)

    mob:addListener('EFFECT_GAIN', 'AV_SOUL_VOICE', function(mobArg, effect)
        if effect:getEffectType() == xi.effect.SOUL_VOICE then
            effect:setDuration(90000)
        end
    end)
end

entity.onMobSpawn = function(mob)
    -- reset av
    mob:setAnimationSub(1)
    mob:setMod(xi.mod.REFRESH, 500)
    mob:setMod(xi.mod.UFASTCAST, 100)
    mob:setMod(xi.mod.MOVE_SPEED_STACKABLE, 50)
    mob:setMod(xi.mod.REGAIN, 200)
    mob:setMod(xi.mod.ATT, 400)
    mob:setMod(xi.mod.MAIN_DMG_RATING, 150)
    mob:setMod(xi.mod.DEF, 450)
    mob:setMod(xi.mod.MATT, 132)
    mob:setMod(xi.mod.MDEF, 200)

    local regen = config.regen.base
    local jol   = GetMobByID(ID.mob.JAILER_OF_LOVE)

    if
        jol and
        jol:getLocalVar('JoL_Qn_xzomit_Killed') >= 9 and
        jol:getLocalVar('JoL_Qn_hpemde_Killed') >= 9
    then
        regen = regen - config.regen.jolPetsKilled
    end

    mob:setMod(xi.mod.REGEN, regen)

    mob:setMod(xi.mod.UDMGPHYS, 0)
    mob:setMod(xi.mod.UDMGRANGE, 0)
    mob:setMod(xi.mod.UDMGMAGIC, 0)
    mob:setMod(xi.mod.UDMGBREATH, 0)
    mob:setLocalVar('dmgThreshold', 90) -- Damage reduction starts at 90% HP and steps every 10%
    mob:setLocalVar('[MeikyoShisui]SkillCount', 5)
end

entity.onMobEngage = function(mob, target)
    mob:setLocalVar('nextSP', GetSystemTime() + math.randomInt(config.sp.minDelay, config.sp.maxDelay))
end

entity.onPlayerAbilityUse = function(mob, player, ability)
    avdebug(string.format('%s used ability: %s', player:getName(), ability:getName()))
    local abilityID = ability:getID()
    local sp = playerAbilityToMobSP[abilityID]
    if sp ~= nil and player:checkDistance(mob) <= config.sp.lockRange then
        local now = GetSystemTime()
        local used = mob:getLocalVar(string.format('sp_%u', sp))
        if used ~= 0 and now < used + config.sp.lockWindow then
            avdebug(string.format('%s used within lock window, trying to lock!', ability:getName()))
            lock(mob, sp)
        end
    end
end

-- TODO: make AV and JoL pets link to mobs current target when idle
entity.onMobFight = function(mob, target)
    handleDamageResists(mob) -- damage taken scales with HP

    local soulVoice = mob:hasStatusEffect(xi.effect.SOUL_VOICE)
    local meleeSP   = mob:hasStatusEffect(xi.effect.MIGHTY_STRIKES) or mob:hasStatusEffect(xi.effect.HUNDRED_FISTS)
    local meikyo    = mob:hasStatusEffect(xi.effect.MEIKYO_SHISUI)

    mob:setMagicCastingEnabled(not (soulVoice or meleeSP or meikyo))
    mob:setMobAbilityEnabled(not (soulVoice or meleeSP))

    if xi.combat.behavior.isEntityBusy(mob) then
        return
    end

    if soulVoice and target and GetSystemTime() >= mob:getLocalVar('nextVirelai') then
        local delay = 10
        if mob:hasStatusEffect(xi.effect.CHAINSPELL) then
            delay = 3
        elseif mob:getLocalVar('bracelets') == 1 then
            delay = 7
        end

        mob:castSpell(xi.magic.spell.MAIDENS_VIRELAI, target)
        mob:setLocalVar('nextVirelai', GetSystemTime() + delay)
    end

    handleSP(mob) -- AV has complex special ability logic

    if mob:getLocalVar('bracelets') == 0 and mob:getHPP() <= 60 then
        mob:setLocalVar('bracelets', 1)
        mob:queue(0, function(mobArg)
            mobArg:setAnimationSub(2)
            mobArg:stun(2000)

            for stat = xi.mod.STR, xi.mod.CHR do
                mobArg:addMod(stat, config.bracelets.statBonus)
            end

            mobArg:addMod(xi.mod.ATT, config.bracelets.attBonus)
            mobArg:addMod(xi.mod.MATT, config.bracelets.mattBonus)
        end)
    end
end

entity.onMobWeaponSkill = function(mob, target, skill, action)
    if skill:getID() == xi.mobSkill.FAMILIAR_1 then
        for _, petId in ipairs(ID.mob.ABSOLUTE_VIRTUES_WYNAV) do
            local pet = GetMobByID(petId)
            if
                pet and
                pet:isAlive() and
                pet:getLocalVar('hasFamiliarBuffs') == 0
            then
                local maxHP = pet:getMaxHP()

                pet:setLocalVar('hasFamiliarBuffs', 1)
                pet:setMaxHP(maxHP * 2)
                pet:addHP(maxHP)
                pet:addMod(xi.mod.ATTP, 10)
            end
        end
    end
end

entity.onMobMobskillChoose = function(mob, target, skillId)
    if mob:hasStatusEffect(xi.effect.MEIKYO_SHISUI) then
        return utils.randomEntry({ xi.mobSkill.MEDUSA_JAVELIN, xi.mobSkill.EXPLOSIVE_IMPULSE })
    end
end

entity.onMobSpellChoose = function(mob, target, spellId)
    if mob:hasStatusEffect(xi.effect.MANAFONT) then
        return utils.randomEntry({ xi.magic.spell.METEOR, xi.magic.spell.COMET })
    end

    if mob:hasStatusEffect(xi.effect.CHAINSPELL) then
        return utils.randomEntry({ xi.magic.spell.AERO_V, xi.magic.spell.AEROGA_IV, xi.magic.spell.TORNADO_II })
    end

    if mob:getHPP() < 80 then
        return utils.randomEntry({ xi.magic.spell.AERO_V, xi.magic.spell.AEROGA_IV, xi.magic.spell.TORNADO_II, xi.magic.spell.METEOR, xi.magic.spell.COMET })
    end
end

entity.onSpellPrecast = function(mob, spell)
    if spell:getID() == xi.magic.spell.METEOR then
        spell:setAoE(xi.magic.aoe.RADIAL)
        spell:setRadius(30)
        spell:setAnimation(280) -- AoE Meteor Animation
    end
end

entity.onMagicHit = function(caster, target, spell)
    local regen = target:getMod(xi.mod.REGEN)

    if
        regen > config.regen.floor and
        VanadielDayElement() == spell:getElement() and
        (caster:isPC() or caster:isPet())
    then
        target:setMod(xi.mod.REGEN, math.max(regen - config.regen.perSpell, config.regen.floor))
    end
end

entity.onMobDisengage = function(mob)
    mob:eraseAllStatusEffect()
end

entity.onMobDeath = function(mob, player, optParams)
    local firstCall = optParams.isKiller or optParams.noKiller
    if firstCall then
        despawnWynavs()
    end
end

entity.onMobDespawn = function(mob)
    despawnWynavs()
end

return entity
