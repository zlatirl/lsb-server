-----------------------------------
-- Spawn Shadow
-- Family: Shadow Lord (Fiat Lux)
-- Description: Summons two copies of the Shadow Lord.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

local cloneCount    = 2
local cloneLifetime = 180

local function hasFreeClone(mob)
    for i = 1, cloneCount do
        local clone = GetMobByID(mob:getID() + i)

        if clone and not clone:isSpawned() then
            return true
        end
    end

    return false
end

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    if mob:getName() ~= 'Shadow_Lord' or not hasFreeClone(mob) then
        return 1
    end

    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    for i = 1, cloneCount do
        local clone = GetMobByID(mob:getID() + i)

        if clone and not clone:isSpawned() then
            clone:setSpawn(mob:getXPos(), mob:getYPos(), mob:getZPos())
            SpawnMob(clone:getID())
            clone:setLocalVar('despawnAt', GetSystemTime() + cloneLifetime)

            if mob:getTarget() then
                clone:updateEnmity(mob:getTarget())
            end
        end
    end

    skill:setMsg(xi.msg.basic.USES)

    return 0
end

return mobskillObject
