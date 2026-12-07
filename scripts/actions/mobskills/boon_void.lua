-----------------------------------
-- Boon Void
-- Family: Shadow Lord (Fiat Lux)
-- Description: Single target damage. Additional Effect: Dispels three effects
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local params = {}

    params.baseDamage     = mob:getWeaponDmg()
    params.numHits        = 1
    params.fTP            = { 2.5, 2.5, 2.5 }
    params.attackType     = xi.attackType.PHYSICAL
    params.damageType     = xi.damageType.SLASHING
    params.shadowBehavior = math.randomInt(xi.mobskills.shadowBehavior.NUMSHADOWS_2, xi.mobskills.shadowBehavior.NUMSHADOWS_3)

    local info = xi.mobskills.mobPhysicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)

        for _ = 1, 3 do
            target:dispelStatusEffect()
        end
    end

    return info.damage
end

return mobskillObject
