-----------------------------------
-- Chameleon Capers
-----------------------------------
-- Log ID: 3, Quest ID: 84
-- Luto Mewrilah    : !pos -52 0 46 244
-- Muhoho           : !pos -4 -4 27 243
-- Gelzerio         : !pos -15 0 -6 234
-- Chamama          : !pos -64 -9 -8 238
-- ??? (J-9)        : !pos 552 0 -32 184
-- ??? (I-5)        : !pos 508 0 129 184
-----------------------------------

local delkfuttID = zones[xi.zone.LOWER_DELKFUTTS_TOWER]

local quest = Quest:new(xi.questLog.JEUNO, xi.quest.id.jeuno.CHAMELEON_CAPERS)

local manuals =
{
    xi.item.TACTICS_MANUAL_OF_FORTITUDE,
    xi.item.TACTICS_MANUAL_OF_MIGHT,
    xi.item.TACTICS_MANUAL_OF_ENDURANCE,
}

local function fellowData(player)
    return player:getFellowData()
end

local function fellowParam(player)
    local data = fellowData(player)

    return data and xi.fellow.getFellowParam(data) or 0
end

local function eventParams(player, params)
    params[7] = fellowParam(player)

    return params
end

local function updateParams(player, params)
    local data = fellowData(player)

    player:updateEvent(
        params[0] or 0,
        0,
        params[2] or 0,
        params[3] or 0,
        0,
        data and xi.fellow.getStyleParam(data) or 0,
        data and xi.fellow.getLookParam(data) or 0,
        fellowParam(player)
    )
end

local function despawnFellowAfter(player, delay)
    player:timer(delay, function(playerArg)
        playerArg:despawnFellow()
    end)
end

local delkfuttEvents =
{
    [27] = { [0] = xi.zone.LOWER_DELKFUTTS_TOWER, [2] = 2 },
    [28] = { [0] = xi.zone.LOWER_DELKFUTTS_TOWER, [2] = 0x19D8FF, [3] = 0x7F00026B },
    [29] = { [0] = xi.zone.LOWER_DELKFUTTS_TOWER, [1] = 44, [2] = 0x88C37 },
    [30] = { [0] = xi.zone.LOWER_DELKFUTTS_TOWER, [1] = -1, [2] = 0x19D8FF, [3] = 0x7F00026B, [4] = 26369, [5] = 0x20000 },
}

local function delkfuttEvent(player, csid)
    local params = {}
    for index, value in pairs(delkfuttEvents[csid]) do
        params[index] = value
    end

    if csid == 29 then
        params[6] = player:getID()
    end

    return quest:progressEvent(csid, eventParams(player, params))
end

xi.fellow = xi.fellow or {}
xi.fellow.triggerHandlers = xi.fellow.triggerHandlers or {}

xi.fellow.triggerHandlers.chameleonCapers = function(player, fellow)
    if
        player:getZoneID() ~= xi.zone.LOWER_DELKFUTTS_TOWER or
        player:getQuestStatus(xi.questLog.JEUNO, xi.quest.id.jeuno.CHAMELEON_CAPERS) ~= xi.questStatus.QUEST_ACCEPTED or
        quest:getLocalVar(player, 'TalkToFellow') == 0
    then
        return false
    end

    xi.fellow.questSay(player, fellow, delkfuttID.text.FELLOW_FAKE_LUTO)
    quest:setLocalVar(player, 'TalkToFellow', 0)
    quest:setVar(player, 'Prog', 7)
    despawnFellowAfter(player, 6000)

    return true
end

quest.sections =
{
    -- Quest start: Luto Mewrilah
    {
        check = function(player, status, vars)
            local data = fellowData(player)

            return status == xi.questStatus.QUEST_AVAILABLE and
                data ~= nil and
                data.bond >= 65
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10055, eventParams(player, { [0] = xi.zone.UPPER_JEUNO }))
                end,
            },

            onEventUpdate =
            {
                [10055] = function(player, csid, option, npc)
                    updateParams(player, { [0] = xi.zone.UPPER_JEUNO })
                end,
            },

            onEventFinish =
            {
                [10055] = function(player, csid, option, npc)
                    quest:begin(player)
                    npcUtil.giveKeyItem(player, xi.keyItem.COSTUME_KIT)
                end,
            },
        },
    },

    -- Prog 0 to 2: Muhoho, Gelzerio, Chamama
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog <= 2
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] = quest:event(10056, { [0] = xi.zone.UPPER_JEUNO }),
        },

        [xi.zone.RULUDE_GARDENS] =
        {
            ['Muhoho'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 0 then
                        return quest:progressEvent(10070, { [0] = xi.zone.RULUDE_GARDENS })
                    end
                end,
            },

            onEventFinish =
            {
                [10070] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,
            },
        },

        [xi.zone.BASTOK_MINES] =
        {
            ['Gelzerio'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 1 then
                        return quest:progressEvent(502, { [0] = VanadielTime() })
                    end
                end,
            },

            onEventFinish =
            {
                [502] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 2)
                end,
            },
        },

        [xi.zone.WINDURST_WATERS] =
        {
            ['Chamama'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 2 then
                        return quest:progressEvent(906, { [0] = VanadielTime(), [2] = 5 })
                    end
                end,
            },

            onEventFinish =
            {
                [906] = function(player, csid, option, npc)
                    if npcUtil.giveKeyItem(player, xi.keyItem.JAR_OF_REVERSION_DUST) then
                        quest:setVar(player, 'Prog', 3)
                    end
                end,
            },
        },
    },

    -- Prog 3: Luto Mewrilah with the Jar of Reversion Dust
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 3
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10057, eventParams(player, { [0] = xi.zone.UPPER_JEUNO, [1] = 1, [2] = 1752 }))
                end,
            },

            onEventUpdate =
            {
                [10057] = function(player, csid, option, npc)
                    updateParams(player, { [0] = xi.zone.UPPER_JEUNO, [2] = 1752 })
                end,
            },

            onEventFinish =
            {
                [10057] = function(player, csid, option, npc)
                    player:delKeyItem(xi.keyItem.JAR_OF_REVERSION_DUST)
                    quest:setVar(player, 'Prog', 4)
                end,
            },
        },
    },

    -- Prog 4 to 7: Lower Delkfutt's Tower
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog >= 4
        end,

        [xi.zone.LOWER_DELKFUTTS_TOWER] =
        {
            ['qm8'] =
            {
                onTrigger = function(player, npc)
                    local prog = quest:getVar(player, 'Prog')

                    if prog == 4 then
                        return delkfuttEvent(player, 27)
                    elseif prog == 6 and not GetMobByID(delkfuttID.mob.ILLUSORY_POT):isSpawned() then
                        return delkfuttEvent(player, 28)
                    elseif prog == 7 then
                        return delkfuttEvent(player, 29)
                    end
                end,
            },

            ['qm11'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 5 then
                        return delkfuttEvent(player, 30)
                    end
                end,
            },

            ['Illusory_Pot'] =
            {
                onMobDeath = function(mob, player, optParams)
                    local fellow = player:getFellow()
                    if fellow == nil or fellow:isDead() or quest:getVar(player, 'Prog') ~= 6 then
                        return
                    end

                    xi.fellow.questSay(player, fellow, delkfuttID.text.FELLOW_CHECK_ON_LUTO)
                    quest:setLocalVar(player, 'TalkToFellow', 1)
                    despawnFellowAfter(player, 30000)
                end,
            },

            onEventUpdate =
            {
                [27] = function(player, csid, option, npc)
                    updateParams(player, delkfuttEvents[27])
                end,

                [28] = function(player, csid, option, npc)
                    updateParams(player, delkfuttEvents[28])
                end,

                [29] = function(player, csid, option, npc)
                    updateParams(player, delkfuttEvents[29])
                end,

                [30] = function(player, csid, option, npc)
                    updateParams(player, delkfuttEvents[30])
                end,
            },

            onEventFinish =
            {
                [27] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 5)
                end,

                [30] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 6)
                end,

                [28] = function(player, csid, option, npc)
                    if player:getFellow() == nil and not player:spawnFellow(true) then
                        return
                    end

                    local pot = SpawnMob(delkfuttID.mob.ILLUSORY_POT)
                    if pot == nil then
                        return
                    end

                    pot:updateEnmity(player)

                    local fellow = player:getFellow()
                    fellow:setLocalVar('independent', 1)
                    fellow:engage(pot:getTargID())
                end,

                [29] = function(player, csid, option, npc)
                    local manual = manuals[option]
                    if manual == nil then
                        return
                    end

                    if npcUtil.giveItem(player, manual) and quest:complete(player) then
                        player:delKeyItem(xi.keyItem.COSTUME_KIT)
                    end
                end,
            },
        },
    },
}

return quest
