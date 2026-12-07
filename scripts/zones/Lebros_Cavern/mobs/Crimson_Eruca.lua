-----------------------------------
-- Area: Lebros Cavern
--  Mob: Crimson Eruca
-----------------------------------
---@type TMobEntity
local entity = {}

local resistBuildUp =
{
    [xi.magic.spell.SLEEP]      = xi.mod.SLEEPRES,
    [xi.magic.spell.SLEEP_II]   = xi.mod.SLEEPRES,
    [xi.magic.spell.SLEEPGA]    = xi.mod.SLEEPRES,
    [xi.magic.spell.SLEEPGA_II] = xi.mod.SLEEPRES,
    [xi.magic.spell.BIND]       = xi.mod.BINDRES,
    [xi.magic.spell.GRAVITY]    = xi.mod.GRAVITYRES,
}

entity.onMobSpawn = function(mob)
    xi.assault.adjustMobLevel(mob)
end

entity.onMagicHit = function(caster, target, spell)
    local resistMod = resistBuildUp[spell:getID()]

    if resistMod and spell:tookEffect() then
        target:addMod(resistMod, 50)
    end
end

return entity
