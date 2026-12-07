-----------------------------------
-- Intimidate
-- Inflicts slow on targets in a fan-shaped area of effect.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local power    = 1250
    local duration = 120

    if mob:getPool() == xi.mobPool.QUAGMIRE_PUGIL then
        power = 2000
    elseif mob:getPool() == xi.mobPool.CAPRICORNUS then
        power    = 2500
        duration = 15

        mob:resetEnmity(target)
    end

    skill:setMsg(xi.mobskills.mobGazeMove(mob, target, xi.effect.SLOW, power, 0, duration))

    return xi.effect.SLOW
end

return mobskillObject
