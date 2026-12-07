-----------------------------------
-- Era: Zasshal tells players the real Remnants Permit price
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_zasshal_price_notice')

m:addOverride('xi.salvage.onZasshalTrigger', function(player, npc)
    if
        not player:hasKeyItem(xi.keyItem.REMNANTS_PERMIT) and
        player:getCurrentMission(xi.mission.log_id.TOAU) > xi.mission.id.toau.GUESTS_OF_THE_EMPIRE and
        player:getMainLvl() >= 65
    then
        player:printToPlayer(string.format('Remnants Permit costs %d assault points, Zasshal lies!', xi.salvage.getPermitPrice(player)), xi.msg.channel.SYSTEM_3)
    end

    super(player, npc)
end)

m:addOverride('xi.salvage.onZasshalEventFinish', function(player, csid, option, npc)
    local hadPermit = player:hasKeyItem(xi.keyItem.REMNANTS_PERMIT)

    super(player, csid, option, npc)

    if
        (csid == 819 or csid == 820) and
        option == 100 and
        not hadPermit and
        not player:hasKeyItem(xi.keyItem.REMNANTS_PERMIT)
    then
        player:printToPlayer(string.format('You could not obtain the Remnants Permit. On FFEra, its price is %d assault points.', xi.salvage.getPermitPrice(player)), xi.msg.channel.SYSTEM_3)
    end
end)
