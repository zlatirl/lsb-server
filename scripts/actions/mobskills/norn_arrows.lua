-----------------------------------
-- Norn Arrows
-- Family: Verthandi
-- Description: Removes and disables equipment slots for a period of time.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local params = {}

    params.baseDamage     = mob:getRangedDmg()
    params.numHits        = 1
    params.fTP            = { 1.0, 2.0, 3.0 }
    params.attackType     = xi.attackType.RANGED
    params.damageType     = xi.damageType.PIERCING
    params.shadowBehavior = xi.mobskills.shadowBehavior.IGNORE_SHADOWS

    local info = xi.mobskills.mobRangedMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)

        if target:isPC() then
            local power = 0

            for slot = xi.slot.MAIN, xi.slot.BACK do
                target:unequipItem(slot)
                power = bit.bor(power, bit.lshift(1, slot))
            end

            target:delStatusEffectSilent(xi.effect.ENCUMBRANCE_I)
            target:addStatusEffect(xi.effect.ENCUMBRANCE_I, { power = power, duration = 40, origin = mob })
        end
    end

    return info.damage
end

return mobskillObject
