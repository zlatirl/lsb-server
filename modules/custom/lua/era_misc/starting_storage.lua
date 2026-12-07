-----------------------------------
-- Era: New characters start with Mog Safe, Satchel, Sack and Case at 80
-----------------------------------
require('modules/module_utils')
require('scripts/globals/player')
-----------------------------------
local m = Module:new('era_starting_storage')

m:addOverride('xi.player.charCreate', function(player)
    super(player)

    player:changeContainerSize(xi.inv.MOG_SAFE, 80)
    player:changeContainerSize(xi.inv.MOG_SAFE_2, 80)
    player:changeContainerSize(xi.inv.MOG_SATCHEL, 80)
    player:changeContainerSize(xi.inv.MOG_SACK, 80)
    player:changeContainerSize(xi.inv.MOG_CASE, 80)
end)
