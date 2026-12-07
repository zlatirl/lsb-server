-----------------------------------
-- Era Lu Shang's Fishing Rod
-- The Competition / The Rivalry need 2500 carps instead of 10000.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_lu_shang_carp_count')

local carpsNeeded = 2500

local brothers =
{
    { file = 'scripts/quests/sandoria/The_Competition', npc = 'Joulet',    startEvent = 304, finishEvent = 307 },
    { file = 'scripts/quests/sandoria/The_Rivalry',     npc = 'Gallijaux', startEvent = 300, finishEvent = 303 },
}

local function rateNotice(player)
    player:printToPlayer(string.format('Era\'s rate to get a Lu rod is %d fish enjoy', carpsNeeded), xi.msg.channel.SAY, 'Era Staff')
end

m:addOverride('xi.server.onServerStart', function()
    super()

    for _, brother in ipairs(brothers) do
        xi.module.modifyInteractionEntry(brother.file, function(quest)
            quest.sections[1][xi.zone.PORT_SAN_DORIA][brother.npc] =
            {
                onTrigger = function(player, npc)
                    rateNotice(player)

                    return quest:progressEvent(brother.startEvent, xi.item.MOAT_CARP_1, xi.item.FOREST_CARP)
                end,
            }

            local accepted     = quest.sections[2][xi.zone.PORT_SAN_DORIA][brother.npc]
            local baseTrigger  = accepted.onTrigger
            local baseTrade    = accepted.onTrade

            accepted.onTrigger = function(player, npc)
                rateNotice(player)

                return baseTrigger(player, npc)
            end

            accepted.onTrade = function(player, npc, trade)
                local moatCarp   = trade:getItemQty(xi.item.MOAT_CARP_1)
                local forestCarp = trade:getItemQty(xi.item.FOREST_CARP)
                local carps      = moatCarp + forestCarp
                local totalFish  = carps + player:getCharVar('carpsTraded')

                if
                    carps > 0 and
                    carps == trade:getItemCount() and
                    totalFish >= carpsNeeded
                then
                    player:setLocalVar('FishTraded', totalFish)
                    player:setLocalVar('GilToReward', moatCarp * 10 + forestCarp * 15)

                    return quest:progressEvent(brother.finishEvent)
                end

                return baseTrade(player, npc, trade)
            end
        end)
    end
end)
