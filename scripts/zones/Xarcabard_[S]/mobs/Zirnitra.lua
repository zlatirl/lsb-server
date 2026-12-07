-----------------------------------
-- Area: Xarcabard [S]
--   NM: Zirnitra
-----------------------------------
local ID = zones[xi.zone.XARCABARD_S]
mixins =
{
    require('scripts/mixins/families/amphiptere'),
    require('scripts/mixins/draw_in'),
}
-----------------------------------
---@type TMobEntity
local entity = {}

local chainDelay = 3

local skills =
{
    above50 = { xi.mobSkill.TAIL_LASH, xi.mobSkill.BLOODY_BEAK, xi.mobSkill.REAVING_WIND, xi.mobSkill.STORM_WING },
    below50 =
    {
        xi.mobSkill.TAIL_LASH, xi.mobSkill.BLOODY_BEAK, xi.mobSkill.REAVING_WIND, xi.mobSkill.STORM_WING,
        xi.mobSkill.FERAL_PECK, xi.mobSkill.WARPED_WAIL, xi.mobSkill.CALAMITOUS_WIND,
    },
}

entity.onMobSpawn = function(mob)
    -- Precise regen/regain values need retail verification.
    -- Mob uses abilities with high frequency
    mob:setMod(xi.mod.REGEN, 50)
    mob:setMod(xi.mod.REGAIN, 100)
    mob:setMod(xi.mod.WIND_ABSORB, 100)

    mob:setLocalVar('chainReaving', 0)
    mob:setLocalVar('chainCalamitous', 0)
    mob:setLocalVar('chainNext', 0)
end

entity.onMobEngage = function(mob)
    mob:setLocalVar('hasEngaged', 1)
end

entity.onMobMobskillChoose = function(mob, target, skillId)
    local set = mob:getHPP() < 50 and skills.below50 or skills.above50

    return set[math.randomInt(1, #set)]
end

-- Below 30%, a natural Reaving Wind starts a chain: Reaving Wind x3, then Calamitous Wind x3.
entity.onMobWeaponSkill = function(mob, target, skill, action)
    if
        skill:getID() == xi.mobSkill.REAVING_WIND and
        mob:getHPP() < 30 and
        mob:getLocalVar('chainNext') == 0
    then
        mob:setLocalVar('chainReaving', 1)
        mob:setLocalVar('chainCalamitous', 0)
        mob:setLocalVar('chainNext', GetSystemTime() + chainDelay)
    end
end

entity.onMobFight = function(mob, target)
    local chainNext = mob:getLocalVar('chainNext')

    if chainNext == 0 or GetSystemTime() < chainNext then
        return
    end

    local reaving    = mob:getLocalVar('chainReaving')
    local calamitous = mob:getLocalVar('chainCalamitous')

    if reaving < 3 then
        mob:setLocalVar('chainReaving', reaving + 1)
        mob:setLocalVar('chainNext', GetSystemTime() + chainDelay)
        mob:useMobAbility(xi.mobSkill.REAVING_WIND)
    elseif calamitous < 3 then
        mob:setLocalVar('chainCalamitous', calamitous + 1)
        mob:setLocalVar('chainNext', GetSystemTime() + chainDelay)
        mob:useMobAbility(xi.mobSkill.CALAMITOUS_WIND)
    else
        mob:setLocalVar('chainNext', 0)
    end
end

entity.onMobRoam = function(mob)
    -- Based on video capture, mob prints this message if the party wipes.
    -- TODO: Message below should not originate from Zirnitra herself
    if mob:getLocalVar('hasEngaged') == 1 then
        mob:setLocalVar('hasEngaged', 0)
        mob:showText(mob, ID.text.VOIDWALKER_DESPAWN)
        DespawnMob(mob:getID())
    end
end

entity.onMobDespawn = function(mob)
    GetMobByID(ID.mob.ZIRNITRA):setRespawnTime(math.randomInt(14400, 18000)) -- 4 to 5 hours
end

entity.onMobDeath = function(mob, player, optParams)
    xi.hunts.checkHunt(mob, player, 543)
end

return entity
