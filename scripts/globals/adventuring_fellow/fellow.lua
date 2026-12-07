-----------------------------------
-- Adventuring Fellow
-----------------------------------
xi = xi or {}
xi.fellow = xi.fellow or {}

xi.fellow.message =
{
    WS_READY          = 0,
    HP_LOW_NOTICE     = 15,
    MP_LOW_NOTICE     = 30,
    MP_FULL_NOTICE    = 45,
    LAST_ENEMY        = 60,
    TIME_EXPIRED      = 75,
    LEAVE             = 90,
    GOODBYE           = 105,
    NOT_DONE_YET      = 120,
    PROVOKE           = 135,
    CALL              = 150,
    FIVE_MIN_WARNING  = 165,
    NEXT_LAST_ENEMY   = 180,
    DISBAND           = 195,
    UNABLE_TO_DISBAND = 209,
    WEAPONSKILL       = 211,
    FULL_HP           = 226,
    HIGH_HP           = 241,
    MID_HP            = 256,
    LOW_HP            = 271,
    NO_HP             = 286,
    HIGH_MP           = 301,
    MID_MP            = 316,
    LOW_MP            = 331,
    LOW_EXP           = 346,
    SOME_EXP          = 361,
    MID_EXP           = 376,
    MORE_EXP          = 391,
    HIGH_EXP          = 406,
    GENERAL_CHAT      = 420,
    GENERAL_CHAT2     = 434,
    GENERAL_CHAT3     = 448,
    WEAPONSKILL2      = 463,
    BLESSED_RADIANCE  = 477,
    LOW_KILLS         = 491,
    MID_KILLS         = 505,
    HIGH_KILLS        = 519,
}

local timeWarning =
{
    NONE     = 0,
    FIVE_MIN = 1,
    EXPIRED  = 2,
}

local chatStep =
{
    GENERAL = 0,
    KILLS   = 1,
    MP      = 2,
    HP      = 3,
    EXP     = 4,
}

local style = xi.fellowStyle

local weaponSkills =
{
    [xi.skill.HAND_TO_HAND] =
    {
        { xi.weaponskill.COMBO,           1  },
        { xi.weaponskill.SHOULDER_TACKLE, 13 },
        { xi.weaponskill.ONE_INCH_PUNCH,  24 },
        { xi.weaponskill.BACKHAND_BLOW,   33 },
        { xi.weaponskill.RAGING_FISTS,    41 },
        { xi.weaponskill.SPINNING_ATTACK, 49, true },
        { xi.weaponskill.HOWLING_FIST,    60 },
        { xi.weaponskill.DRAGON_KICK,     65 },
    },
    [xi.skill.DAGGER] =
    {
        { xi.weaponskill.WASP_STING,   1  },
        { xi.weaponskill.GUST_SLASH,   13 },
        { xi.weaponskill.SHADOWSTITCH, 23 },
        { xi.weaponskill.VIPER_BITE,   33 },
        { xi.weaponskill.CYCLONE,      41, true },
        { xi.weaponskill.ENERGY_STEAL, 49 },
        { xi.weaponskill.ENERGY_DRAIN, 55 },
        { xi.weaponskill.DANCING_EDGE, 60 },
        { xi.weaponskill.SHARK_BITE,   66 },
    },
    [xi.skill.SWORD] =
    {
        { xi.weaponskill.FAST_BLADE,      1  },
        { xi.weaponskill.BURNING_BLADE,   9  },
        { xi.weaponskill.RED_LOTUS_BLADE, 16 },
        { xi.weaponskill.FLAT_BLADE,      24 },
        { xi.weaponskill.SHINING_BLADE,   33 },
        { xi.weaponskill.SERAPH_BLADE,    41 },
        { xi.weaponskill.CIRCLE_BLADE,    49, true },
        { xi.weaponskill.SPIRITS_WITHIN,  55 },
        { xi.weaponskill.VORPAL_BLADE,    60 },
        { xi.weaponskill.SWIFT_BLADE,     65 },
    },
    [xi.skill.GREAT_SWORD] =
    {
        { xi.weaponskill.HARD_SLASH,     1  },
        { xi.weaponskill.POWER_SLASH,    9  },
        { xi.weaponskill.FROSTBITE,      23 },
        { xi.weaponskill.FREEZEBITE,     33 },
        { xi.weaponskill.SHOCKWAVE,      49, true },
        { xi.weaponskill.CRESCENT_MOON,  55 },
        { xi.weaponskill.SICKLE_MOON,    60 },
        { xi.weaponskill.SPINNING_SLASH, 65 },
    },
    [xi.skill.AXE] =
    {
        { xi.weaponskill.RAGING_AXE,    1  },
        { xi.weaponskill.SMASH_AXE,     13 },
        { xi.weaponskill.GALE_AXE,      23 },
        { xi.weaponskill.AVALANCHE_AXE, 33 },
        { xi.weaponskill.SPINNING_AXE,  49 },
        { xi.weaponskill.RAMPAGE,       55 },
        { xi.weaponskill.CALAMITY,      60 },
        { xi.weaponskill.MISTRAL_AXE,   66 },
    },
    [xi.skill.GREAT_AXE] =
    {
        { xi.weaponskill.SHIELD_BREAK, 1  },
        { xi.weaponskill.IRON_TEMPEST, 13 },
        { xi.weaponskill.STURMWIND,    23 },
        { xi.weaponskill.ARMOR_BREAK,  33 },
        { xi.weaponskill.KEEN_EDGE,    49 },
        { xi.weaponskill.WEAPON_BREAK, 55 },
        { xi.weaponskill.RAGING_RUSH,  60 },
        { xi.weaponskill.FULL_BREAK,   65 },
    },
    [xi.skill.SCYTHE] =
    {
        { xi.weaponskill.SLICE,            1  },
        { xi.weaponskill.DARK_HARVEST,     9  },
        { xi.weaponskill.SHADOW_OF_DEATH,  23 },
        { xi.weaponskill.NIGHTMARE_SCYTHE, 33 },
        { xi.weaponskill.SPINNING_SCYTHE,  41, true },
        { xi.weaponskill.VORPAL_SCYTHE,    49 },
        { xi.weaponskill.GUILLOTINE,       60 },
        { xi.weaponskill.CROSS_REAPER,     65 },
    },
    [xi.skill.POLEARM] =
    {
        { xi.weaponskill.DOUBLE_THRUST,   1  },
        { xi.weaponskill.THUNDER_THRUST,  9  },
        { xi.weaponskill.RAIDEN_THRUST,   23 },
        { xi.weaponskill.LEG_SWEEP,       33 },
        { xi.weaponskill.PENTA_THRUST,    49 },
        { xi.weaponskill.VORPAL_THRUST,   55 },
        { xi.weaponskill.SKEWER,          60 },
        { xi.weaponskill.WHEELING_THRUST, 65 },
    },
    [xi.skill.KATANA] =
    {
        { xi.weaponskill.BLADE_RIN,   1  },
        { xi.weaponskill.BLADE_RETSU, 9  },
        { xi.weaponskill.BLADE_TEKI,  23 },
        { xi.weaponskill.BLADE_TO,    33 },
        { xi.weaponskill.BLADE_CHI,   49 },
        { xi.weaponskill.BLADE_EI,    55 },
        { xi.weaponskill.BLADE_JIN,   60 },
        { xi.weaponskill.BLADE_TEN,   66 },
    },
    [xi.skill.GREAT_KATANA] =
    {
        { xi.weaponskill.TACHI_ENPI,     1  },
        { xi.weaponskill.TACHI_HOBAKU,   9  },
        { xi.weaponskill.TACHI_GOTEN,    23 },
        { xi.weaponskill.TACHI_KAGERO,   33 },
        { xi.weaponskill.TACHI_JINPU,    49 },
        { xi.weaponskill.TACHI_KOKI,     55 },
        { xi.weaponskill.TACHI_YUKIKAZE, 60 },
        { xi.weaponskill.TACHI_GEKKO,    65 },
    },
    [xi.skill.CLUB] =
    {
        { xi.weaponskill.SHINING_STRIKE, 1  },
        { xi.weaponskill.SERAPH_STRIKE,  13 },
        { xi.weaponskill.BRAINSHAKER,    23 },
        { xi.weaponskill.SKULLBREAKER,   49 },
        { xi.weaponskill.TRUE_STRIKE,    55 },
        { xi.weaponskill.JUDGMENT,       60 },
        { xi.weaponskill.HEXA_STRIKE,    67 },
    },
    [xi.skill.STAFF] =
    {
        { xi.weaponskill.HEAVY_SWING,   1  },
        { xi.weaponskill.ROCK_CRUSHER,  13 },
        { xi.weaponskill.EARTH_CRUSHER, 23, true },
        { xi.weaponskill.STARBURST,     33 },
        { xi.weaponskill.SUNBURST,      49 },
        { xi.weaponskill.SHELL_CRUSHER, 55 },
        { xi.weaponskill.FULL_SWING,    60 },
        { xi.weaponskill.SPIRIT_TAKER,  63 },
    },
}

local cures =
{
    { xi.magic.spell.CURE_V,   61, 135 },
    { xi.magic.spell.CURE_IV,  41, 88  },
    { xi.magic.spell.CURE_III, 21, 46  },
    { xi.magic.spell.CURE_II,  11, 24  },
    { xi.magic.spell.CURE,     1,  8   },
}

local cureThresholds =
{
    { hpp = 30, chance = { [style.HEALER] = 95, [style.STALWART] = 100, [style.SOOTHING] = 100 } },
    { hpp = 50, chance = { [style.HEALER] = 70, [style.STALWART] = 100, [style.SOOTHING] = 90  } },
    { hpp = 60, chance = { [style.HEALER] = 50, [style.STALWART] = 100, [style.SOOTHING] = 80  } },
    { hpp = 70, chance = { [style.STALWART] = 0, [style.SOOTHING] = 10 } },
    { hpp = 80, chance = { [style.STALWART] = 0, [style.SOOTHING] = 0  } },
}

local protects =
{
    { xi.magic.spell.PROTECT_IV,  63, 65 },
    { xi.magic.spell.PROTECT_III, 47, 46 },
    { xi.magic.spell.PROTECT_II,  27, 28 },
    { xi.magic.spell.PROTECT,     7,  9  },
}

local shells =
{
    { xi.magic.spell.SHELL_IV,  68, 75 },
    { xi.magic.spell.SHELL_III, 57, 56 },
    { xi.magic.spell.SHELL_II,  37, 37 },
    { xi.magic.spell.SHELL,     17, 18 },
}

local dias =
{
    { xi.magic.spell.DIA_II, 36, 30 },
    { xi.magic.spell.DIA,    3,  7  },
}

local ailments =
{
    { effect = xi.effect.PETRIFICATION, spell = xi.magic.spell.STONA,    level = 40, mp = 12, self = false },
    { effect = xi.effect.BLINDNESS,     spell = xi.magic.spell.BLINDNA,  level = 14, mp = 16, self = true  },
    { effect = xi.effect.PARALYSIS,     spell = xi.magic.spell.PARALYNA, level = 9,  mp = 12, self = true  },
    { effect = xi.effect.CURSE_II,      spell = xi.magic.spell.CURSNA,   level = 29, mp = 30, self = true  },
    { effect = xi.effect.CURSE_I,       spell = xi.magic.spell.CURSNA,   level = 29, mp = 30, self = true  },
    { effect = xi.effect.DISEASE,       spell = xi.magic.spell.VIRUNA,   level = 34, mp = 48, self = true  },
    { effect = xi.effect.SILENCE,       spell = xi.magic.spell.SILENA,   level = 19, mp = 24, self = false },
    { effect = xi.effect.POISON,        spell = xi.magic.spell.POISONA,  level = 6,  mp = 8,  self = true  },
}

local castChance =
{
    roam =
    {
        [style.HEALER]   = { cure = 50, ailment = 30, buff = 10 },
        [style.SOOTHING] = { cure = 80, ailment = 60, buff = 40 },
    },
    fight =
    {
        [style.HEALER]   = { cure = 60, ailment = 40, debuff = 20, buff = 10 },
        [style.SOOTHING] = { cure = 90, ailment = 70, debuff = 50, buff = 40 },
    },
}

local mageJobs = set{
    xi.job.WHM,
    xi.job.BLM,
    xi.job.RDM,
    xi.job.BRD,
    xi.job.RNG,
    xi.job.SMN,
    xi.job.COR,
    xi.job.SCH,
}

local function personalityOffset(personality)
    if personality <= 6 then
        return personality - 1
    end

    return personality
end

xi.fellow.say = function(fellow, message, param)
    local master = fellow:getMaster()
    if master == nil then
        return
    end

    local ID = zones[fellow:getZoneID()]
    if ID == nil or ID.text.FELLOW_MESSAGE_OFFSET == nil then
        return
    end

    local data = master:getFellowData()
    if data == nil then
        return
    end

    master:showText(fellow, ID.text.FELLOW_MESSAGE_OFFSET + message + personalityOffset(data.personality), param)
end

local function signal(mob, data, option, message)
    if bit.band(data.options, option) ~= 0 then
        xi.fellow.say(mob, message)
    end
end

local function usesMP(fellowStyle)
    return fellowStyle ~= style.SHIELD and fellowStyle ~= style.ATTACKER and fellowStyle ~= style.FIERCE
end

local function tieredMessage(value, tiers)
    for _, tier in ipairs(tiers) do
        if value >= tier[1] then
            return tier[2]
        end
    end

    return tiers[#tiers][2]
end

local function rolled(percent)
    return percent ~= nil and math.random(1, 100) <= percent
end

local function bestTier(tiers, level)
    for _, tier in ipairs(tiers) do
        if level >= tier[2] then
            return tier
        end
    end

    return nil
end

local function castOn(mob, spell, target)
    mob:castSpell(spell, target)
    mob:setLocalVar('castCooldown', GetSystemTime() + math.random(15, 25))

    return true
end

local function checkCure(mob, master, fellowStyle)
    local level = mob:getMainLvl()
    local mp    = mob:getMP()
    local tier  = 0

    for index, cure in ipairs(cures) do
        if level >= cure[2] and mp >= cure[3] then
            tier = index
            break
        end
    end

    if tier == 0 then
        return false
    end

    local function cureTarget(target)
        for _, threshold in ipairs(cureThresholds) do
            local chance = threshold.chance[fellowStyle]
            if chance ~= nil and target:getHPP() <= threshold.hpp then
                local spell = cures[tier][1]
                if tier < #cures and math.random(1, 100) > chance then
                    spell = cures[tier + 1][1]
                end

                return castOn(mob, spell, target)
            end
        end

        return false
    end

    if fellowStyle == style.HEALER then
        return cureTarget(mob) or cureTarget(master)
    elseif fellowStyle == style.STALWART then
        return cureTarget(mob)
    elseif fellowStyle == style.SOOTHING then
        return cureTarget(master) or cureTarget(mob)
    end

    return false
end

local function checkAilment(mob, master)
    local level = mob:getMainLvl()
    local mp    = mob:getMP()

    for _, ailment in ipairs(ailments) do
        if level >= ailment.level and mp >= ailment.mp then
            if ailment.self and mob:hasStatusEffect(ailment.effect) then
                return castOn(mob, ailment.spell, mob)
            elseif master:hasStatusEffect(ailment.effect) then
                return castOn(mob, ailment.spell, master)
            end
        end
    end

    return false
end

local function checkBuff(mob, master, fellowStyle)
    local level      = mob:getMainLvl()
    local mp         = mob:getMP()
    local mpp        = mob:getMPP()
    local hasteFloor = 30

    if fellowStyle == style.SOOTHING and mageJobs[master:getMainJob()] then
        hasteFloor = 80
    end

    local buffs =
    {
        {
            effect = xi.effect.STONESKIN,
            spell  = { xi.magic.spell.STONESKIN, 28, 29 },
            master = false,
            chance = { [style.HEALER] = { 10, 0 }, [style.SOOTHING] = { 20, 60 } },
        },
        {
            effect = xi.effect.PROTECT,
            spell  = bestTier(protects, level),
            master = true,
            chance = { [style.HEALER] = { 50, 0 }, [style.SOOTHING] = { 50, 0 } },
        },
        {
            effect = xi.effect.SHELL,
            spell  = bestTier(shells, level),
            master = true,
            chance = { [style.HEALER] = { 50, 0 }, [style.SOOTHING] = { 50, 0 } },
        },
        {
            effect = xi.effect.BLINK,
            spell  = { xi.magic.spell.BLINK, 19, 20 },
            master = false,
            chance = { [style.HEALER] = { 10, 0 }, [style.SOOTHING] = { 20, 60 } },
        },
        {
            effect = xi.effect.HASTE,
            spell  = { xi.magic.spell.HASTE, 40, 40 },
            master = true,
            chance = { [style.HEALER] = { 65, 0 }, [style.SOOTHING] = { 65, hasteFloor } },
        },
    }

    for _, buff in ipairs(buffs) do
        local chance = buff.chance[fellowStyle]
        local spell  = buff.spell

        if
            chance ~= nil and
            spell ~= nil and
            level >= spell[2] and
            mp >= spell[3] and
            mpp > chance[2] and
            rolled(chance[1])
        then
            if not mob:hasStatusEffect(buff.effect) then
                return castOn(mob, spell[1], mob)
            elseif buff.master and not master:hasStatusEffect(buff.effect) then
                return castOn(mob, spell[1], master)
            end
        end
    end

    return false
end

local function checkDebuff(mob, target)
    local level = mob:getMainLvl()
    local mp    = mob:getMP()

    local debuffs =
    {
        { effect = xi.effect.PARALYSIS, spell = { xi.magic.spell.PARALYZE, 4, 6 },  chance = 25, immunity = xi.immunity.PARALYZE },
        { effect = xi.effect.SILENCE,   spell = { xi.magic.spell.SILENCE, 15, 16 }, chance = 60, immunity = xi.immunity.SILENCE  },
        { effect = xi.effect.SLOW,      spell = { xi.magic.spell.SLOW, 13, 15 },    chance = 25, immunity = xi.immunity.SLOW     },
        { effect = xi.effect.DIA,       spell = bestTier(dias, level),              chance = 75 },
    }

    for _, debuff in ipairs(debuffs) do
        local spell = debuff.spell

        if
            spell ~= nil and
            level >= spell[2] and
            mp >= spell[3] and
            (debuff.effect ~= xi.effect.SILENCE or target:hasSpellList()) and
            (debuff.immunity == nil or not target:hasImmunity(debuff.immunity)) and
            not target:hasStatusEffect(debuff.effect) and
            rolled(debuff.chance)
        then
            return castOn(mob, spell[1], target)
        end
    end

    return false
end

local function checkProvoke(mob, master, target, fellowStyle)
    if mob:getLocalVar('provokeCooldown') > GetSystemTime() then
        return false
    end

    local isTank = fellowStyle == style.SHIELD or fellowStyle == style.STALWART
    if not isTank and master:getHPP() >= 25 then
        return false
    end

    if mob:getHPP() <= 25 and master:getHPP() >= 10 then
        return false
    end

    local targetTarget = target:getTarget()
    if
        target:isEngaged() and
        targetTarget ~= nil and
        targetTarget:getID() == mob:getID()
    then
        return false
    end

    mob:useJobAbility(xi.jobAbility.PROVOKE, target)
    mob:setLocalVar('provokeCooldown', GetSystemTime() + 30)

    return true
end

local function useWeaponSkill(mob, target, data)
    local list = weaponSkills[mob:getWeaponSkillType(xi.slot.MAIN)]
    if list == nil then
        return false
    end

    local aoeAllowed = bit.band(data.options, xi.fellowOption.AOE_WEAPON_SKILLS) ~= 0
    local choices    = {}

    for _, ws in ipairs(list) do
        if mob:getMainLvl() >= ws[2] and (aoeAllowed or not ws[3]) then
            table.insert(choices, ws[1])
        end
    end

    if #choices == 0 then
        return false
    end

    mob:useWeaponSkill(choices[math.random(1, #choices)], target)
    mob:setLocalVar('wsWait', 0)
    mob:setLocalVar('wsReadySaid', 0)

    return true
end

local function checkWeaponSkill(mob, master, target, data)
    local tp       = mob:getTP()
    local masterTP = master:getTP()

    if tp < 1000 then
        return false
    end

    if
        (data.style == style.ATTACKER or data.style == style.FIERCE) and
        tp < 3000 and
        masterTP > 500 and
        masterTP < 1000 and
        mob:getLocalVar('wsReadySaid') == 0
    then
        mob:setLocalVar('wsReadySaid', 1)
        signal(mob, data, xi.fellowOption.SIGNAL_WEAPON_SKILL, xi.fellow.message.WS_READY)
    end

    if data.style == style.ATTACKER then
        if tp >= 3000 or masterTP > 1000 or masterTP < 500 then
            return useWeaponSkill(mob, target, data)
        end
    elseif data.style == style.FIERCE then
        if tp >= 3000 or masterTP < 500 then
            return useWeaponSkill(mob, target, data)
        elseif masterTP > 1000 then
            local wait = mob:getLocalVar('wsWait')
            if wait == 0 and target:getHPP() > 15 then
                mob:setLocalVar('wsWait', GetSystemTime() + 5)
                xi.fellow.say(mob, xi.fellow.message.WEAPONSKILL2)
            elseif wait <= GetSystemTime() then
                return useWeaponSkill(mob, target, data)
            end
        end
    else
        return useWeaponSkill(mob, target, data)
    end

    return false
end

local function checkTimeLimit(fellow)
    local master = fellow:getMaster()
    if master == nil then
        return false
    end

    local data = master:getFellowData()
    if data == nil or data.summonTimeLimit == 0 then
        return false
    end

    local remaining = data.summonedAt + data.summonTimeLimit - GetSystemTime()
    local warned    = fellow:getLocalVar('timeWarning')

    if remaining <= 0 then
        if warned < timeWarning.EXPIRED then
            xi.fellow.say(fellow, xi.fellow.message.TIME_EXPIRED)
        end

        xi.fellow.say(fellow, xi.fellow.message.LEAVE)
        master:despawnFellow()

        return true
    elseif remaining <= 4 and warned < timeWarning.EXPIRED then
        xi.fellow.say(fellow, xi.fellow.message.TIME_EXPIRED)
        fellow:setLocalVar('timeWarning', timeWarning.EXPIRED)
    elseif remaining <= 300 and warned < timeWarning.FIVE_MIN then
        xi.fellow.say(fellow, xi.fellow.message.FIVE_MIN_WARNING)
        fellow:setLocalVar('timeWarning', timeWarning.FIVE_MIN)
    end

    return false
end

local function healerRoam(mob, master, fellowStyle)
    local chance = castChance.roam[fellowStyle]
    if chance == nil then
        return
    end

    if rolled(chance.cure) and checkCure(mob, master, fellowStyle) then
        return
    end

    if rolled(chance.ailment) and checkAilment(mob, master) then
        return
    end

    if rolled(chance.buff) then
        checkBuff(mob, master, fellowStyle)
    end
end

local function healerFight(mob, master, target, fellowStyle)
    local chance = castChance.fight[fellowStyle]
    if chance == nil then
        return
    end

    if rolled(chance.cure) and checkCure(mob, master, fellowStyle) then
        return
    end

    if rolled(chance.ailment) and checkAilment(mob, master) then
        return
    end

    if rolled(chance.debuff) and checkDebuff(mob, target) then
        return
    end

    if rolled(chance.buff) then
        checkBuff(mob, master, fellowStyle)
    end
end

local function checkLowSignals(mob, data)
    if mob:getHPP() <= 25 then
        if mob:getLocalVar('hpWarning') == 0 then
            mob:setLocalVar('hpWarning', 1)
            signal(mob, data, xi.fellowOption.SIGNAL_LOW_HP, xi.fellow.message.HP_LOW_NOTICE)
        end
    else
        mob:setLocalVar('hpWarning', 0)
    end

    if mob:getMaxMP() == 0 then
        return
    end

    if mob:getMPP() <= 25 then
        if mob:getLocalVar('mpWarning') == 0 then
            mob:setLocalVar('mpWarning', 1)
            signal(mob, data, xi.fellowOption.SIGNAL_LOW_MP, xi.fellow.message.MP_LOW_NOTICE)
        end
    else
        mob:setLocalVar('mpWarning', 0)
    end
end

xi.fellow.triggerHandlers = xi.fellow.triggerHandlers or {}

xi.fellow.questSay = function(player, fellow, textId, param)
    local data = player:getFellowData()
    if data ~= nil then
        player:showText(fellow, textId + data.personality - 1, param)
    end
end

xi.fellow.onTrigger = function(player, fellow)
    for _, handler in pairs(xi.fellow.triggerHandlers) do
        if handler(player, fellow) then
            return
        end
    end

    local data = player:getFellowData()
    if data == nil then
        return
    end

    local step       = player:getLocalVar('fellowChat')
    local afterKills = usesMP(data.style) and chatStep.MP or chatStep.HP
    local afterHP    = chatStep.GENERAL

    if data.level < data.levelCap and data.expNextLevel > 0 then
        afterHP = chatStep.EXP
    end

    if step == chatStep.KILLS then
        local message = tieredMessage(data.kills, {
            { 11, xi.fellow.message.HIGH_KILLS },
            { 6,  xi.fellow.message.MID_KILLS  },
            { 0,  xi.fellow.message.LOW_KILLS  },
        })

        xi.fellow.say(fellow, message, data.kills)
        player:setLocalVar('fellowChat', afterKills)
    elseif step == chatStep.MP and fellow:getMaxMP() > 0 then
        local message = tieredMessage(fellow:getMPP(), {
            { 67, xi.fellow.message.HIGH_MP },
            { 34, xi.fellow.message.MID_MP  },
            { 0,  xi.fellow.message.LOW_MP  },
        })

        xi.fellow.say(fellow, message)
        player:setLocalVar('fellowChat', chatStep.HP)
    elseif step == chatStep.MP or step == chatStep.HP then
        local message = tieredMessage(fellow:getHPP(), {
            { 81, xi.fellow.message.FULL_HP },
            { 61, xi.fellow.message.HIGH_HP },
            { 41, xi.fellow.message.MID_HP  },
            { 21, xi.fellow.message.LOW_HP  },
            { 0,  xi.fellow.message.NO_HP   },
        })

        xi.fellow.say(fellow, message)
        player:setLocalVar('fellowChat', afterHP)
    elseif step == chatStep.EXP and data.expNextLevel > 0 then
        local message = tieredMessage(math.floor(100 * data.exp / data.expNextLevel), {
            { 80, xi.fellow.message.HIGH_EXP },
            { 60, xi.fellow.message.MORE_EXP },
            { 40, xi.fellow.message.MID_EXP  },
            { 20, xi.fellow.message.SOME_EXP },
            { 0,  xi.fellow.message.LOW_EXP  },
        })

        xi.fellow.say(fellow, message)
        player:setLocalVar('fellowChat', chatStep.GENERAL)
    else
        local chats =
        {
            xi.fellow.message.GENERAL_CHAT,
            xi.fellow.message.GENERAL_CHAT2,
            xi.fellow.message.GENERAL_CHAT3,
        }

        xi.fellow.say(fellow, chats[math.random(1, #chats)])
        player:setLocalVar('fellowChat', data.kills > 0 and chatStep.KILLS or afterKills)
    end
end

xi.fellow.addBond = function(player, amount)
    local data = player:getFellowData()
    if data == nil then
        return
    end

    local bond = utils.clamp(data.bond + amount, 0, data.bondCap)
    if bond ~= data.bond then
        player:setFellowData({ bond = bond })
    end
end

xi.fellow.onPearlCheck = function(player)
    if
        player:getFellowData() == nil or
        player:getFellow() ~= nil or
        player:hasStatusEffect(xi.effect.LEVEL_RESTRICTION) or
        player:hasStatusEffect(xi.effect.LEVEL_SYNC)
    then
        return xi.msg.basic.ITEM_UNABLE_TO_USE
    end

    if not player:canUseMisc(xi.zoneMisc.FELLOW) or player:inMogHouse() then
        return xi.msg.basic.CANT_BE_USED_IN_AREA
    end

    return 0
end

xi.fellow.onPearlUse = function(player)
    if player:spawnFellow() then
        xi.fellow.addBond(player, 1)
    end
end

xi.fellow.onDisband = function(player, fellow)
    xi.fellow.say(fellow, xi.fellow.message.DISBAND)
    player:despawnFellow()
end

local armorSlots =
{
    { field = 'body',  lock = xi.fellowArmorLock.BODY  },
    { field = 'hands', lock = xi.fellowArmorLock.HANDS },
    { field = 'legs',  lock = xi.fellowArmorLock.LEGS  },
    { field = 'feet',  lock = xi.fellowArmorLock.FEET  },
}

local noArmorChangeZones = set{
    xi.zone.PROMYVION_HOLLA,
    xi.zone.PROMYVION_DEM,
    xi.zone.PROMYVION_MEA,
}

xi.fellow.onLeave = function(fellow, master)
    local region = fellow:getCurrentRegion()

    if
        fellow:getLocalVar('zoneKills') < 15 or
        region > xi.region.TAVNAZIAN_ARCHIPELAGO or
        noArmorChangeZones[fellow:getZoneID()]
    then
        return
    end

    local data = master:getFellowData()
    if data == nil then
        return
    end

    local unlocked = {}
    for _, slot in ipairs(armorSlots) do
        if bit.band(data.armorLocks, slot.lock) == 0 then
            table.insert(unlocked, slot.field)
        end
    end

    if #unlocked == 0 then
        return
    end

    local field     = unlocked[math.random(1, #unlocked)]
    local armor     = data[field]
    local nation    = GetRegionOwner(region)
    local completed = data.killLimit > 0 and data.kills >= data.killLimit
    local tier      = armor % 100

    if math.floor(armor / 100) ~= nation then
        tier = 0
    elseif completed then
        tier = (tier + 1) % 12
    else
        tier = math.max(tier - 1, 0)
    end

    master:setFellowData({ [field] = nation * 100 + tier })
end

xi.fellow.onKill = function(fellow, master, kills, killLimit)
    fellow:setLocalVar('zoneKills', fellow:getLocalVar('zoneKills') + 1)

    if killLimit == 0 then
        return
    end

    if kills >= killLimit then
        xi.fellow.say(fellow, xi.fellow.message.LEAVE)
        master:despawnFellow()
    elseif kills == killLimit - 1 then
        xi.fellow.say(fellow, xi.fellow.message.NEXT_LAST_ENEMY)
    end
end

xi.fellow.onMobSpawn = function(mob)
    mob:setLocalVar('castCooldown', GetSystemTime() + math.random(15, 25))

    local master = mob:getMaster()
    if master ~= nil then
        master:setLocalVar('fellowChat', chatStep.GENERAL)
    end
end

xi.fellow.onMobRoam = function(mob)
    if checkTimeLimit(mob) then
        return
    end

    local master = mob:getMaster()
    if master == nil then
        return
    end

    local data = master:getFellowData()
    if
        data == nil or
        not mob:actionQueueEmpty() or
        mob:getLocalVar('castCooldown') > GetSystemTime()
    then
        return
    end

    healerRoam(mob, master, data.style)
end

xi.fellow.onMobFight = function(mob, target)
    if mob:getLocalVar('lastTimeCheck') ~= GetSystemTime() then
        mob:setLocalVar('lastTimeCheck', GetSystemTime())
        if checkTimeLimit(mob) then
            return
        end
    end

    local master = mob:getMaster()
    if master == nil then
        return
    end

    local data = master:getFellowData()
    if data == nil then
        return
    end

    checkLowSignals(mob, data)

    if not mob:actionQueueEmpty() then
        return
    end

    if checkProvoke(mob, master, target, data.style) then
        signal(mob, data, xi.fellowOption.SIGNAL_OTHER, xi.fellow.message.PROVOKE)
        return
    end

    if checkWeaponSkill(mob, master, target, data) then
        signal(mob, data, xi.fellowOption.SIGNAL_OTHER, xi.fellow.message.WEAPONSKILL)
        return
    end

    if mob:getLocalVar('castCooldown') > GetSystemTime() then
        return
    end

    if data.style == style.STALWART then
        checkCure(mob, master, data.style)
    else
        healerFight(mob, master, target, data.style)
    end
end

xi.fellow.onMobDeath = function(mob, player, optParams)
end

xi.fellow.onMobDespawn = function(mob)
end
