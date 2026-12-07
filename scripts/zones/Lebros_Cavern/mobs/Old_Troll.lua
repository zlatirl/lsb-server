-----------------------------------
-- Area: Lebros Cavern (Siegemaster Assassination)
--  Mob: Old Troll
-----------------------------------
mixins =
{
    require('scripts/mixins/job_special'),
    require('scripts/mixins/weapon_break'),
}
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)

    xi.mix.jobSpecial.config(mob, {
        chance = 100,
        hpp    = math.random(25, 85),
    })
end

entity.onMobFight = function(mob, target)
    xi.assault.contents[xi.assault.mission.SIEGEMASTER_ASSASSINATION].onOldTrollFight(mob, target)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        xi.assault.contents[xi.assault.mission.SIEGEMASTER_ASSASSINATION].onOldTrollDeath(mob)
    end
end

return entity
