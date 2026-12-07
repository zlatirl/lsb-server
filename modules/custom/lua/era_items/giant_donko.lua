-----------------------------------
-- Era: Giant Donko is a 1 hour food
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_giant_donko')

xi.module.ensureTable('xi.items.giant_donko')

m:addOverride('xi.items.giant_donko.onItemCheck', function(target, item, param, caster)
    if item:getID() ~= xi.item.GIANT_DONKO_1 then
        return 0
    end

    return xi.itemUtils.foodOnItemCheck(target, xi.foodType.BASIC)
end)

m:addOverride('xi.items.giant_donko.onItemUse', function(target, user, item, action)
    if item:getID() ~= xi.item.GIANT_DONKO_1 then
        return
    end

    target:addStatusEffect(xi.effect.FOOD, { duration = 3600, origin = user, sourceType = xi.effectSourceType.FOOD, sourceTypeParam = item:getID() })
end)

m:addOverride('xi.items.giant_donko.onEffectGain', function(target, effect)
    effect:addMod(xi.mod.FOOD_HP, 35)
    effect:addMod(xi.mod.STR, 7)
    effect:addMod(xi.mod.AGI, 3)
    effect:addMod(xi.mod.INT, 4)
    effect:addMod(xi.mod.MND, 3)
    effect:addMod(xi.mod.CHR, 2)
    effect:addMod(xi.mod.MACC, 4)
    effect:addMod(xi.mod.MATT, 7)
    effect:addMod(xi.mod.FOOD_MPP, 6)
    effect:addMod(xi.mod.FOOD_MP_CAP, 55)
    effect:addMod(xi.mod.FOOD_ACCP, 15)
    effect:addMod(xi.mod.FOOD_ACC_CAP, 72)
    effect:addMod(xi.mod.FOOD_RACCP, 15)
    effect:addMod(xi.mod.FOOD_RACC_CAP, 72)
    effect:addMod(xi.mod.FOOD_ATTP, 25)
    effect:addMod(xi.mod.FOOD_ATT_CAP, 150)
    effect:addMod(xi.mod.FOOD_RATTP, 25)
    effect:addMod(xi.mod.FOOD_RATT_CAP, 150)
    effect:addMod(xi.mod.DEMON_KILLER, 6)
    effect:addMod(xi.mod.SLEEPRES, 5)
    effect:addMod(xi.mod.HPHEAL, 6)
    effect:addMod(xi.mod.MPHEAL, 3)
end)

m:addOverride('xi.items.giant_donko.onEffectLose', function(target, effect)
end)
