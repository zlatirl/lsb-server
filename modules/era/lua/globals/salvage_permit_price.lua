-----------------------------------
-- Salvage Permit Price
-- Remnants Permits cost 1500 assault points (reduced from 2000 on June 6, 2007, later to 500)
-- Source: https://ffxiclopedia.fandom.com/wiki/Category:Salvage
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('salvage_permit_price', xi.pre(xi.expansion.ABYSSEA))

m:addOverride('xi.salvage.getPermitPrice', function(player)
    return 1500
end)
