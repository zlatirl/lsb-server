-----------------------------------
-- An Imperial Heist
-----------------------------------
-- Log ID: 6, Quest ID: 70
-- Naja Salaheem : !pos 22.700 -7.804 -45.591 50
-- Abquhbah      : !pos 35.524 -6.601 -58.237 50
-----------------------------------
local whitegateID = zones[xi.zone.AHT_URHGAN_WHITEGATE]
-----------------------------------

local quest = Quest:new(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AN_IMPERIAL_HEIST)

local function getVigilWeaponList(firstJob)
    local weapons = {}
    for job = firstJob, firstJob + 4 do
        table.insert(weapons, xi.mythic.vigilWeapons[job])
    end

    return weapons
end

local function hasAllTitles(player)
    return xi.mythic.getTitleBits(player, xi.mythic.heistTitles.beastkings) == 7 and
        xi.mythic.getTitleBits(player, xi.mythic.heistTitles.chariots) == 15 and
        xi.mythic.getTitleBits(player, xi.mythic.heistTitles.archfiends) == 1
end

quest.sections =
{
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:getCurrentMission(xi.mission.log_id.TOAU) == xi.mission.id.toau.ETERNAL_MERCENARY and
                player:hasKeyItem(xi.mythic.getRequiredBadge(player))
        end,

        [xi.zone.AHT_URHGAN_WHITEGATE] =
        {
            onTriggerAreaEnter =
            {
                [13] = function(player, triggerArea)
                    return quest:progressEvent(3200, { text_table = 0 })
                end,
            },

            onEventFinish =
            {
                [3200] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status ~= xi.questStatus.QUEST_AVAILABLE
        end,

        [xi.zone.AHT_URHGAN_WHITEGATE] =
        {
            ['Abquhbah'] =
            {
                onTrigger = function(player, npc)
                    if quest:getLocalVar(player, 'Abquhbah') == 0 then
                        return quest:progressEvent(3201, { text_table = 0 })
                    end
                end,

                onTrade = function(player, npc, trade)
                    local mythicJob = xi.mythic.getJob(player)

                    if
                        player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AN_IMPERIAL_HEIST) ~= xi.questStatus.QUEST_ACCEPTED and
                        mythicJob == 0
                    then
                        return
                    end

                    for job, vigilWeapon in pairs(xi.mythic.vigilWeapons) do
                        if npcUtil.tradeHasExactly(trade, vigilWeapon) then
                            if not player:hasKeyItem(xi.keyItem.RUNIC_KEY) then
                                return quest:messageSpecial(whitegateID.text.NOT_IN_POSSESSION_OF, xi.keyItem.RUNIC_KEY, vigilWeapon)
                            elseif mythicJob == job then
                                return quest:messageSpecial(whitegateID.text.ALREADY_TURNED_IN, vigilWeapon)
                            elseif player:hasItem(xi.mythic.weapons[job]) then
                                return quest:messageSpecial(whitegateID.text.ALREADY_POSSESS_THUS_UNABLE, xi.mythic.weapons[job], vigilWeapon)
                            elseif mythicJob == 0 then
                                quest:setLocalVar(player, 'TradedJob', job)

                                return quest:progressEvent(3202, { [0] = job, text_table = 0 })
                            else
                                local dutiesStatus = player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS)

                                return quest:progressEvent(3206, {
                                    [0] = mythicJob,
                                    [3] = dutiesStatus ~= xi.questStatus.QUEST_AVAILABLE and 1 or 0,
                                    text_table = 0,
                                })
                            end
                        end
                    end
                end,
            },

            onEventUpdate =
            {
                [3201] = function(player, csid, option, npc)
                    if option >= 11 and option <= 14 then
                        player:updateEvent(unpack(getVigilWeaponList((option - 11) * 5 + 1)))
                    end
                end,
            },

            onEventFinish =
            {
                [3201] = function(player, csid, option, npc)
                    quest:setLocalVar(player, 'Abquhbah', 1)
                end,

                [3202] = function(player, csid, option, npc)
                    player:confirmTrade()
                    xi.mythic.setJob(player, quest:getLocalVar(player, 'TradedJob'))
                end,

                [3206] = function(player, csid, option, npc)
                    local vigilWeapon = xi.mythic.vigilWeapons[xi.mythic.getJob(player)]

                    if option == 1 and npcUtil.giveItem(player, vigilWeapon) then
                        player:messageSpecial(whitegateID.text.HAS_BEEN_RETURNED, vigilWeapon)
                        xi.mythic.resetChain(player)
                        player:addQuest(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AN_IMPERIAL_HEIST)
                    end
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and
                xi.mythic.getJob(player) ~= 0
        end,

        [xi.zone.AHT_URHGAN_WHITEGATE] =
        {
            ['Naja_Salaheem'] =
            {
                onTrigger = function(player, npc)
                    if hasAllTitles(player) then
                        return quest:progressEvent(3204, { text_table = 0 })
                    elseif quest:getLocalVar(player, 'Naja') == 0 then
                        return quest:progressEvent(3203, {
                            [0] = xi.mythic.getTitleBits(player, xi.mythic.heistTitles.beastkings),
                            [1] = xi.mythic.getTitleBits(player, xi.mythic.heistTitles.chariots),
                            [2] = xi.mythic.getTitleBits(player, xi.mythic.heistTitles.archfiends),
                            text_table = 0,
                        })
                    end
                end,
            },

            onEventFinish =
            {
                [3203] = function(player, csid, option, npc)
                    quest:setLocalVar(player, 'Naja', 1)
                end,

                [3204] = function(player, csid, option, npc)
                    quest:complete(player)
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_COMPLETED and
                player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS) ~= xi.questStatus.QUEST_COMPLETED
        end,

        [xi.zone.AHT_URHGAN_WHITEGATE] =
        {
            ['Naja_Salaheem'] =
            {
                onTrigger = function(player, npc)
                    if quest:getLocalVar(player, 'Naja') == 0 then
                        return quest:event(3205, { text_table = 0 })
                    end
                end,
            },

            onEventFinish =
            {
                [3205] = function(player, csid, option, npc)
                    quest:setLocalVar(player, 'Naja', 1)
                end,
            },
        },
    },
}

return quest
