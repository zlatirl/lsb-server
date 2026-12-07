-----------------------------------
-- Era: Voidwalker limited to era's VNMs, no Black Abyssite
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_voidwalker_cap')

local lockedZones =
{
    [xi.zone.NORTH_GUSTABERG]         = true,
    [xi.zone.NORTH_GUSTABERG_S]       = true,
    [xi.zone.PASHHOW_MARSHLANDS_S]    = true,
    [xi.zone.MERIPHATAUD_MOUNTAINS]   = true,
    [xi.zone.MERIPHATAUD_MOUNTAINS_S] = true,
    [xi.zone.WEST_SARUTABARUTA_S]     = true,
    [xi.zone.KONSCHTAT_HIGHLANDS]     = true,
    [xi.zone.LA_THEINE_PLATEAU]       = true,
    [xi.zone.TAHRONGI_CANYON]         = true,
    [xi.zone.BEAUCEDINE_GLACIER]      = true,
    [xi.zone.BEAUCEDINE_GLACIER_S]    = true,
    [xi.zone.XARCABARD_S]             = true,
}

m:addOverride('xi.voidwalker.onHealing', function(player)
    if lockedZones[player:getZoneID()] then
        return
    end

    super(player)
end)

m:addOverride('xi.voidwalker.onMobDeath', function(mob, player, optParams, keyItem)
    if keyItem == xi.keyItem.BLACK_ABYSSITE then
        return
    end

    super(mob, player, optParams, keyItem)
end)
