-----------------------------------
-- Era: Mythic weapon buffs (stats live in modules/custom/sql/era_mythic_buffs.sql)
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_mythic_buffs')

-- Ryunohige: weaponskills heal the wyvern for 20% of its max HP
local function healWyvern(attacker)
    if attacker:getEquipID(xi.slot.MAIN) ~= xi.item.RYUNOHIGE_75 then
        return
    end

    local pet = attacker:getPet()
    if pet and pet:isAlive() and pet:getHP() < pet:getMaxHP() then
        pet:addHP(math.floor(pet:getMaxHP() * 0.20))
    end
end

m:addOverride('xi.weaponskills.doPhysicalWeaponskill', function(attacker, ...)
    local results = { super(attacker, ...) }

    healWyvern(attacker)

    return unpack(results)
end)

m:addOverride('xi.weaponskills.doMagicWeaponskill', function(attacker, ...)
    local results = { super(attacker, ...) }

    healWyvern(attacker)

    return unpack(results)
end)

-- Nagi: Innin adds +10 MATT, MACC and Ninjutsu skill
m:addOverride('xi.effects.innin.onEffectGain', function(target, effect)
    super(target, effect)

    if target:getEquipID(xi.slot.MAIN) == xi.item.NAGI_75 then
        effect:addMod(xi.mod.MATT, 10)
        effect:addMod(xi.mod.MACC, 10)
        effect:addMod(xi.mod.NINJUTSU, 10)
    end
end)

-- Nagi: Yonin adds +1 Utsusemi shadow, -25% magic damage taken II and +10 enmity
m:addOverride('xi.effects.yonin.onEffectGain', function(target, effect)
    super(target, effect)

    if target:getEquipID(xi.slot.MAIN) == xi.item.NAGI_75 then
        effect:addMod(xi.mod.UTSUSEMI_BONUS, 1)
        effect:addMod(xi.mod.DMGMAGIC_II, -2500)
        effect:addMod(xi.mod.ENMITY, 10)
    end
end)

-- Tizona: 20% chance on melee hits to gain 10-20% of the damage as MP
m:addOverride('xi.additionalEffect.attack', function(attacker, defender, baseAttackDamage, item)
    if item:getID() ~= xi.item.TIZONA_75 then
        return super(attacker, defender, baseAttackDamage, item)
    end

    if
        item:getReqLvl() > attacker:getMainLvl() or
        math.random(1, 100) > 20
    then
        return 0, 0, 0
    end

    local mp = math.floor(baseAttackDamage * math.random(10, 20) / 100)
    attacker:addMP(mp)

    return xi.subEffect.MP_DRAIN, xi.msg.basic.ADD_EFFECT_MP_DRAIN, mp
end)

-- All mythics: level 2 and 3 aftermath can overwrite themselves
m:addOverride('xi.aftermath.canOverwrite', function(player, tp, aftermathId, aftermathType)
    if super(player, tp, aftermathId, aftermathType) then
        return true
    end

    local effect = player:getStatusEffect(xi.effect.AFTERMATH)

    return aftermathType == xi.aftermath.type.MYTHIC and
        effect ~= nil and
        effect:getTier() == xi.aftermath.type.MYTHIC and
        math.floor(effect:getSubPower() / 1000) == math.floor(tp / 1000)
end)

-- Conqueror: Berserk has no defense penalty
m:addOverride('xi.effects.berserk.onEffectGain', function(target, effect)
    super(target, effect)

    if target:getMod(xi.mod.BERSERK_POTENCY) > 0 then
        effect:addMod(xi.mod.DEFP, effect:getSubPower())
    end
end)
