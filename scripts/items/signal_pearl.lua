-----------------------------------
-- ID: 14810
-- Signal Pearl
-- Calls forth an adventuring fellow
-----------------------------------
---@type TItem
local itemObject = {}

itemObject.onItemCheck = function(target, item, caster)
    return xi.fellow.onPearlCheck(target)
end

itemObject.onItemUse = function(target, user)
    xi.fellow.onPearlUse(target)
end

return itemObject
