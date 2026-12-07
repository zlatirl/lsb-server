-----------------------------------
-- Era Odin
--   Area: Hazhalm Testing Grounds (Einherjar: Odin's Chamber)
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_odin')

m:addOverride('xi.zones.Hazhalm_Testing_Grounds.mobs.Odin.onMobDeath', function(mob, player, optParams)
    super(mob, player, optParams)

    if not player then
        return
    end

    if not player:hasKeyItem(xi.keyItem.RAPTOR_COMPANION) then
        npcUtil.giveKeyItem(player, xi.keyItem.RAPTOR_COMPANION)
    end
end)

return m
