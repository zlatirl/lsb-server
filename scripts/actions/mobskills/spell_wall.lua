-----------------------------------
-- Spell Wall
-- Family: Shadow Lord (Fiat Lux)
-- Description: Absorbs all magic damage for 45 seconds
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    if mob:hasStatusEffect(xi.effect.MAGIC_SHIELD) then
        return 1
    end

    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    skill:setMsg(xi.mobskills.mobBuffMove(mob, xi.effect.MAGIC_SHIELD, 3, 0, 45))

    return xi.effect.MAGIC_SHIELD
end

return mobskillObject
