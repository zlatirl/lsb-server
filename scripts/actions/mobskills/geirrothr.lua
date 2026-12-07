-----------------------------------
-- Geirrothr
-- Family: Odin
-- Description: 10000 damage split between all enemies in an area of effect. Additional Effect: Bind, Stun
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local params = {}

    params.baseDamage         = 10000 / skill:getTotalTargets()
    params.numHits            = 1
    params.fTP                = { 1.0, 1.0, 1.0 }
    params.attackType         = xi.attackType.PHYSICAL
    params.damageType         = xi.damageType.LIGHT
    params.shadowBehavior     = xi.mobskills.shadowBehavior.IGNORE_SHADOWS
    params.guaranteedFirstHit = true
    params.skipPDIF           = true
    params.skipFSTR           = true
    params.skipParry          = true
    params.skipGuard          = true
    params.skipBlock          = true

    local info = xi.mobskills.mobPhysicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)
        xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.BIND, 30, 0, 10)
        xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.STUN, 25, 0, 2)
    end

    return info.damage
end

return mobskillObject
