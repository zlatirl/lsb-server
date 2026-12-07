-----------------------------------
-- Coming Full Circle
-----------------------------------
-- Log ID: 6, Quest ID: 73
-- Seaprince's Tombstone: !pos -433.640 7.000 -586.112 79
-- Imperial Whitegate   : !pos 154.296 -4.199 0.030 50
-----------------------------------

local quest = Quest:new(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.COMING_FULL_CIRCLE)

quest.reward =
{
    item = { { xi.item.IMPERIAL_SILVER_PIECE, 3 } },
}

quest.sections =
{
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED
        end,

        [xi.zone.CAEDARVA_MIRE] =
        {
            ['Seaprinces_Tombstone'] =
            {
                onTrigger = function(player, npc)
                    local progress = quest:getVar(player, 'Prog')

                    if progress == 0 then
                        return quest:progressEvent(25, xi.mythic.getJob(player))
                    elseif progress == 1 then
                        return quest:event(27, xi.mythic.getJob(player))
                    end
                end,

                onTrade = function(player, npc, trade)
                    local mythicJob = xi.mythic.getJob(player)

                    if
                        quest:getVar(player, 'Prog') == 1 and
                        npcUtil.tradeHasExactly(trade, xi.mythic.lockedWeapons[mythicJob])
                    then
                        return quest:progressEvent(26, mythicJob)
                    end
                end,
            },

            onEventFinish =
            {
                [25] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,

                [26] = function(player, csid, option, npc)
                    player:confirmTrade()

                    if npcUtil.giveItem(player, xi.mythic.weapons[xi.mythic.getJob(player)]) then
                        quest:setVar(player, 'Prog', 2)
                    end
                end,
            },
        },

        [xi.zone.AHT_URHGAN_WHITEGATE] =
        {
            ['Imperial_Whitegate'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 2 then
                        return quest:progressEvent(3216, { [0] = xi.mythic.getJob(player), text_table = 0 })
                    end
                end,
            },

            onTriggerAreaEnter =
            {
                [13] = function(player, triggerArea)
                    if quest:getVar(player, 'Prog') == 3 then
                        return quest:progressEvent(3217, { text_table = 0 })
                    end
                end,
            },

            onEventFinish =
            {
                [3216] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 3)
                end,

                [3217] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        player:delKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF_SHARD)
                    end
                end,
            },
        },
    },
}

return quest
