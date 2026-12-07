-----------------------------------
-- Era: Assault rank stops at Corporal
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_assault_rank_cap')

m:addOverride('xi.server.onServerStart', function()
    super()

    xi.module.modifyInteractionEntry('scripts/quests/ahtUrhgan/Promotion_Sergeant', function(quest)
        quest.sections[1].check = function(player, status, vars)
            return false
        end
    end)
end)
