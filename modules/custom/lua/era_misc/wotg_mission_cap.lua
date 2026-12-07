-----------------------------------
-- Era: WotG story stops at A Nation on the Brink
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_wotg_mission_cap')

local stopMessage = 'You\'ve reached the stopping point for now. More WotG to come soon!'

m:addOverride('xi.server.onServerStart', function()
    super()

    xi.module.modifyInteractionEntry('scripts/missions/wotg/13_Borne_by_the_Wind', function(mission)
        local sauromugue = mission.sections[1][xi.zone.SAUROMUGUE_CHAMPAIGN_S]

        sauromugue.onEventFinish[5] = function(player, csid, option, npc)
            if mission:complete(player) then
                player:printToPlayer(stopMessage, xi.msg.channel.SYSTEM_3)
            end
        end
    end)

    xi.module.modifyInteractionEntry('scripts/missions/wotg/14_A_Nation_on_the_Brink', function(mission)
        mission.sections[1][xi.zone.EVERBLOOM_HOLLOW] = nil
        mission.sections[1][xi.zone.BATALLIA_DOWNS_S] =
        {
            ['Underpass_Hatch'] =
            {
                onTrigger = function(player, npc)
                    player:printToPlayer(stopMessage, xi.msg.channel.SYSTEM_3)

                    return mission:noAction()
                end,
            },
        }
    end)
end)
