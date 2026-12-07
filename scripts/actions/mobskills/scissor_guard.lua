-----------------------------------
-- Scissor Guard
-- Enhances defense 100%.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    if mob:getPool() == xi.mobPool.SUNDERCLAW then
        skill:setMsg(xi.mobskills.mobBuffMove(target, xi.effect.PROTECT, 300, 0, 30))

        local effect = target:getStatusEffect(xi.effect.PROTECT)
        if effect then
            effect:delEffectFlag(xi.effectFlag.DISPELABLE)
            effect:addMod(xi.mod.UDMGPHYS, -9000)
        end

        return xi.effect.PROTECT
    end

    skill:setMsg(xi.mobskills.mobBuffMove(target, xi.effect.DEFENSE_BOOST, 100, 0, 60))

    return xi.effect.DEFENSE_BOOST
end

return mobskillObject
