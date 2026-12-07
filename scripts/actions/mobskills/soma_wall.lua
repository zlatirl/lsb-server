-----------------------------------
-- Soma Wall
-- Family: Shadow Lord (Fiat Lux)
-- Description: Absorbs all physical damage for 45 seconds
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    if mob:hasStatusEffect(xi.effect.PHYSICAL_SHIELD) then
        return 1
    end

    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    skill:setMsg(xi.mobskills.mobBuffMove(mob, xi.effect.PHYSICAL_SHIELD, 2, 0, 45))

    return xi.effect.PHYSICAL_SHIELD
end

return mobskillObject
