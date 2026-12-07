-----------------------------------
-- Metalid Body
--
-- Gives the effect of "Stoneskin."
-- Type: Magical
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local power = 25 -- ffxiclopedia claims its always 25 on the crabs page. Tested on wootzshell in mt zhayolm..
    --[[
    if mob:isNM() then
        power = ???  Betting NMs aren't 25 but I don't have data..
    end
    ]]
    local isKrabkatoa = mob:getPool() == xi.mobPool.KRABKATOA

    if isKrabkatoa then
        power = 1000
    end

    skill:setMsg(xi.mobskills.mobBuffMove(target, xi.effect.STONESKIN, power, 0, 300))

    if isKrabkatoa then
        local effect = target:getStatusEffect(xi.effect.STONESKIN)
        if effect then
            effect:delEffectFlag(xi.effectFlag.DISPELABLE)
        end
    end

    return xi.effect.STONESKIN
end

return mobskillObject
