-----------------------------------
-- Area: Sauromugue Champaign [S]
--  Mob: Sandworm
-- Note:  Title Given if Sandworm does not Doomvoid
-----------------------------------
mixins = { require('scripts/mixins/families/sandworm') }
-----------------------------------
---@type TMobEntity
local entity = {}

entity.onMobInitialize = function(mob)
    xi.sandworm.onMobInitialize(mob)
end

return entity
