-----------------------------------
-- Recoil Dive
-- Family: Pugil (Jagil)
-- Description: Deals conal AoE physical damage to targets in front of mob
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
    params.fTP            = { 2.0, 2.0, 2.0 }
    params.attackType     = xi.attackType.PHYSICAL
    params.damageType     = xi.damageType.SLASHING
    params.shadowBehavior = xi.mobskills.shadowBehavior.NUMSHADOWS_3 -- TODO: Capture shadowBehavior
    params.canCrit        = true
    params.criticalChance = { 0.10, 0.20, 0.25 } -- TODO: Capture crit rate

    local isCapricornus = mob:getPool() == xi.mobPool.CAPRICORNUS

    if isCapricornus then
        target:delStatusEffect(xi.effect.BLINK)
        params.shadowBehavior = xi.mobskills.shadowBehavior.NUMSHADOWS_2
    end

    local info = xi.mobskills.mobPhysicalMove(mob, target, skill, action, params)

    if xi.mobskills.processDamage(mob, target, skill, action, info) then
        target:takeDamage(info.damage, mob, info.attackType, info.damageType)
    end

    if isCapricornus then
        mob:resetEnmity(target)
    end

    return info.damage
end

return mobskillObject
