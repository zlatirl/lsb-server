-----------------------------------
-- Area: Nyzul Isle (Forging a New Myth)
--  Mob: Zahak
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------
---@type TMobEntity
local entity = {}

local function getPlayer(mob)
    return mob:getInstance():getChars()[1]
end

local function canBreakHeads(mob)
    local player = getPlayer(mob)

    return player ~= nil and xi.mythic.isLockedWeaponEquipped(player)
end

entity.onMobInitialize = function(mob)
    mob:addListener('CRITICAL_TAKE', 'ZAHAK_CRITICAL_TAKE', function(mobArg, attacker)
        if not canBreakHeads(mobArg) then
            return
        end

        local brokenHeads = mobArg:getAnimationSub()
        if brokenHeads <= 1 and math.random(1, 100) <= 5 then
            mobArg:setAnimationSub(brokenHeads + 1)
        end
    end)

    mob:addListener('WEAPONSKILL_TAKE', 'ZAHAK_WEAPONSKILL_TAKE', function(attacker, mobArg, skill, tp, action)
        if
            attacker:isPet() or
            not canBreakHeads(mobArg) or
            action:getMsg(mobArg:getID()) ~= xi.msg.basic.DAMAGE
        then
            return
        end

        local brokenHeads = mobArg:getAnimationSub()
        if brokenHeads < 2 then
            mobArg:setAnimationSub(brokenHeads + 1)
            return
        end

        if mobArg:getLocalVar('despawning') == 0 then
            mobArg:setLocalVar('despawning', 1)
            mobArg:timer(1000, function(zahak)
                local instance = zahak:getInstance()

                DespawnMob(zahak:getID(), instance)
                SpawnMob(ID.mob.BALRAHN, instance)
            end)
        end
    end)
end

entity.onMobSpawn = function(mob)
    mob:setUnkillable(true)
    mob:setMobMod(xi.mobMod.SOUND_RANGE, 15)
    mob:setMod(xi.mod.MAIN_DMG_RATING, -math.floor(mob:getWeaponDmg() * 0.8))
end

entity.onMobRoam = function(mob)
    if mob:getHPP() == 100 and mob:getAnimationSub() ~= 0 then
        mob:setAnimationSub(0)
    end
end

entity.onMobDeath = function(mob, player, optParams)
end

return entity
