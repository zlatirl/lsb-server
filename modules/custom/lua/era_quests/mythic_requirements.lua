-----------------------------------
-- Era: Mythic quest requirements follow era's assault rank cap
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_mythic_requirements')

m:addOverride('xi.mythic.getRequiredBadge', function(player)
    return xi.keyItem.C_WILDCAT_BADGE
end)

m:addOverride('xi.mythic.getRequiredAssaults', function(player)
    return 5
end)

m:addOverride('xi.mythic.getRequiredAlexandrite', function(player)
    return 5000
end)
