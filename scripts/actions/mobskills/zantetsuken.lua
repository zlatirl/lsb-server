-----------------------------------
-- Zantetsuken
-- Family: Odin
-- Description: Instantly K.O.s enemies in range. Anyone resting (/heal) avoids it.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    if target:getAnimation() == xi.animation.HEALING then
        skill:setMsg(xi.msg.basic.EVADES)

        return 0
    end

    target:setHP(0)
    skill:setMsg(xi.msg.basic.SKILL_ENFEEB_IS)

    return xi.effect.KO
end

return mobskillObject
