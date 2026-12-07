-----------------------------------
-- Past Reflections
-----------------------------------
-- Log ID: 3, Quest ID: 80
-- Luto Mewrilah    : !pos -52 0 46 244
-- Tosuka-Porika    : !pos -28 -5 104 238
-- Khumo Daramasteh : !pos 23 0 6 246
-----------------------------------

local quest = Quest:new(xi.questLog.JEUNO, xi.quest.id.jeuno.PAST_REFLECTIONS)

local requiredFood =
{
    xi.item.SERVING_OF_BISON_STEAK,
    xi.item.POT_OF_SAN_DORIAN_TEA,
    xi.item.SERVING_OF_ICECAP_ROLANBERRY,
    xi.item.LOAF_OF_WHITE_BREAD,
    xi.item.BOWL_OF_WHITEFISH_STEW,
    xi.item.WINDURST_SALAD,
}

local function fellowParam(player)
    local data = player:getFellowData()

    return data and xi.fellow.getFellowParam(data) or 0
end

quest.sections =
{
    -- Quest start: Luto Mewrilah, after zoning since Mirror, Mirror
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR) and
                not quest:getMustZone(player)
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10063, { [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10063] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    -- Prog 0: Tosuka-Porika. Prog 1: trade her the six foods.
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog <= 1
        end,

        [xi.zone.WINDURST_WATERS] =
        {
            ['Tosuka-Porika'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 0 then
                        return quest:progressEvent(907, { [7] = fellowParam(player) })
                    end
                end,

                onTrade = function(player, npc, trade)
                    if
                        quest:getVar(player, 'Prog') == 1 and
                        npcUtil.tradeHasExactly(trade, requiredFood)
                    then
                        return quest:progressEvent(908, { [7] = fellowParam(player) })
                    end
                end,
            },

            onEventFinish =
            {
                [907] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,

                [908] = function(player, csid, option, npc)
                    player:confirmTrade()
                    quest:setVar(player, 'Prog', 2)
                end,
            },
        },
    },

    -- Prog 2: Luto Mewrilah
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 2
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10064, { [2] = 256, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10064] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 3)
                end,
            },
        },
    },

    -- Prog 3: Khumo Daramasteh
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 3
        end,

        [xi.zone.PORT_JEUNO] =
        {
            ['Khumo_Daramasteh'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(309, { [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [309] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        local data = player:getFellowData()
                        if data ~= nil and data.bondCap < 50 then
                            player:setFellowData({ bondCap = 50 })
                        end
                    end
                end,
            },
        },
    },
}

return quest
