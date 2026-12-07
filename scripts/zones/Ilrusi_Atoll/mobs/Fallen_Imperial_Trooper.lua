-----------------------------------
-- Area: Ilrusi Atoll (Lamia No.13)
--  Mob: Fallen Imperial Trooper
-----------------------------------
---@type TMobEntity
local entity = {}

local function lamiaNo13()
    return xi.assault.contents[xi.assault.mission.LAMIA_NO_13]
end

entity.onMobInitialize = function(mob)
    mob:setMod(xi.mod.REGEN, 10)
end

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onMobRoam = function(mob)
    lamiaNo13().updateFallenSide(mob)
end

entity.onMobFight = function(mob, target)
    lamiaNo13().updateFallenSide(mob)
end

return entity
