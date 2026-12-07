-----------------------------------
-- Forging a New Myth
-----------------------------------
-- Log ID: 6, Quest ID: 72
-- Imperial Whitegate   : !pos 154.296 -4.199 0.030 50
-- Seaprince's Tombstone: !pos -433.640 7.000 -586.112 79
-- Runic Seal           : !pos 125 -2 20 72
-----------------------------------

local quest = Quest:new(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.FORGING_A_NEW_MYTH)

quest.reward =
{
    keyItem = xi.keyItem.SERPENTKING_ZAHAK_RELIEF_SHARD,
}

quest.sections =
{
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasKeyItem(xi.keyItem.PAPAROONS_SEALED_INVITATION)
        end,

        [xi.zone.AHT_URHGAN_WHITEGATE] =
        {
            ['Imperial_Whitegate'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(3215, { [0] = xi.mythic.getJob(player), text_table = 0 })
                end,
            },

            onEventFinish =
            {
                [3215] = function(player, csid, option, npc)
                    local lockedWeapon = xi.mythic.lockedWeapons[xi.mythic.getJob(player)]

                    if npcUtil.giveItem(player, { lockedWeapon, xi.item.IMPERIAL_GOLD_PIECE }) then
                        player:delKeyItem(xi.keyItem.PAPAROONS_SEALED_INVITATION)
                        quest:begin(player)
                    end
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED
        end,

        [xi.zone.CAEDARVA_MIRE] =
        {
            ['Seaprinces_Tombstone'] =
            {
                onTrade = function(player, npc, trade)
                    if
                        not player:hasKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF) and
                        npcUtil.tradeHasExactly(trade, { xi.item.TINNINS_FANG, xi.item.SARAMEYAS_HIDE, xi.item.TYGERS_TAIL })
                    then
                        return quest:progressEvent(24)
                    end
                end,
            },

            onEventFinish =
            {
                [24] = function(player, csid, option, npc)
                    player:confirmTrade()
                    npcUtil.giveKeyItem(player, xi.keyItem.SERPENTKING_ZAHAK_RELIEF)
                end,
            },
        },

        [xi.zone.ALZADAAL_UNDERSEA_RUINS] =
        {
            onZoneIn = function(player, prevZone)
                xi.mythic.returnWeaponskill(player)

                if quest:getVar(player, 'Won') == 1 then
                    return 11
                end
            end,

            onEventFinish =
            {
                [11] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        player:addQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.COMING_FULL_CIRCLE)
                    end
                end,
            },
        },
    },
}

return quest
