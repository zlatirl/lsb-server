-----------------------------------
-- Area: Mamool Ja Training Grounds (Sagelord Elimination)
--  Mob: Mamool Ja Trainee (NIN, BLU, BST)
-----------------------------------
mixins = { require('scripts/mixins/weapon_break') }
-----------------------------------
---@type TMobEntity
local entity = {}

local function isBeastmaster(mob)
    return mob:getMainJob() == xi.job.BST
end

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.LINK_RADIUS, 30)

    if isBeastmaster(mob) then
        mob:setPet(GetMobByID(mob:getID() + 1, mob:getInstance()))
    end
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
    mob:setLocalVar('petResummonTicks', 17)
end

entity.onMobRoam = function(mob)
    if not isBeastmaster(mob) then
        return
    end

    local pet = mob:getPet()
    if
        (pet and pet:isAlive()) or
        mob:isFollowingPath()
    then
        return
    end

    mob:setLocalVar('petResummonTicks', mob:getLocalVar('petResummonTicks') + 1)

    if mob:getLocalVar('petResummonTicks') < 20 then
        return
    end

    mob:setLocalVar('petResummonTicks', 0)
    mob:stun(3000)
    mob:entityAnimationPacket(xi.animationString.CAST_SUMMONER_START)

    mob:timer(3000, function(mobArg)
        local position = mobArg:getPos()
        local instance = mobArg:getInstance()
        local lizard   = GetMobByID(mobArg:getID() + 1, instance)

        mobArg:entityAnimationPacket(xi.animationString.CAST_SUMMONER_STOP)

        if not lizard then
            return
        end

        lizard:setSpawn(position.x + math.randomInt(-2, 2), position.y, position.z + math.randomInt(-2, 2), position.rot)
        SpawnMob(lizard:getID(), instance)
        mobArg:setPet(lizard)
    end)
end

entity.onMobDeath = function(mob, player, optParams)
    local pet = mob:getPet()
    if
        isBeastmaster(mob) and
        pet and
        pet:isAlive()
    then
        pet:setHP(0)
    end
end

return entity
