-----------------------------------
-- Bubble Curtain
--
-- Description: Reduces magical damage received by 50%
-- Type: Enhancing
-- Utsusemi/Blink absorb: N/A
-- Range: Self
-- Notes:Nightmare Crabs use an enhanced version that applies a Magic Defense Boost that cannot be dispelled.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    if mob:getPool() == xi.mobPool.SUNDERCLAW then
        skill:setMsg(xi.mobskills.mobBuffMove(target, xi.effect.MAGIC_DEF_BOOST, 90, 0, 30))

        local effect = target:getStatusEffect(xi.effect.MAGIC_DEF_BOOST)
        if effect then
            effect:delEffectFlag(xi.effectFlag.DISPELABLE)
        end

        return xi.effect.MAGIC_DEF_BOOST
    end

    skill:setMsg(xi.mobskills.mobBuffMove(target, xi.effect.SHELL, 5000, 0, 180))

    return xi.effect.SHELL
end

return mobskillObject
