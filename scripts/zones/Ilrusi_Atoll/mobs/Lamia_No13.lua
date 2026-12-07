-----------------------------------
-- Area: Ilrusi Atoll (Lamia No.13)
--  Mob: Lamia No.13
-----------------------------------
---@type TMobEntity
local entity = {}

local function lamiaNo13()
    return xi.assault.contents[xi.assault.mission.LAMIA_NO_13]
end

entity.onMobInitialize = function(mob)
    mob:setMobMod(xi.mobMod.NO_REST, 1)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onMobEngage = function(mob, target)
    lamiaNo13().onLamiaEngage(mob)
end

entity.onMobDeath = function(mob, player, optParams)
    if optParams.isKiller or optParams.noKiller then
        lamiaNo13().onLamiaDeath(mob)
    end
end

return entity
