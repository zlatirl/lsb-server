-----------------------------------
-- Yggr
-- Family: Odin
-- Description: Intimidates enemies. Only used alongside Zantetsuken; Odin's script applies the effect.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 1
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    skill:setMsg(xi.msg.basic.USES)

    return 0
end

return mobskillObject
