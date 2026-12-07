-----------------------------------
-- Duties, Tasks, and Deeds
-----------------------------------
-- Log ID: 6, Quest ID: 71
-- Paparoon : !pos -2.009 0.000 10.771 53
-----------------------------------
local nashmauID = zones[xi.zone.NASHMAU]
-----------------------------------

local quest = Quest:new(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS)

local task =
{
    ALEXANDRITE = 0,
    WYRMSEEKER  = 1,
    MEMOIRES    = 2,
    EYEPATCH    = 3,
}

local allMemoires = bit.lshift(1, #xi.mythic.assaultMemoires) - 1

local function isTaskDone(player, taskBit)
    return utils.mask.getBit(quest:getVar(player, 'Prog'), taskBit)
end

local function setTaskDone(player, taskBit)
    quest:setVar(player, 'Prog', utils.mask.setBit(quest:getVar(player, 'Prog'), taskBit, true))
end

local function hasAnyMemoire(player)
    for _, memoire in ipairs(xi.mythic.assaultMemoires) do
        if player:hasItem(memoire) then
            return true
        end
    end

    return false
end

quest.sections =
{
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.AN_IMPERIAL_HEIST) == xi.questStatus.QUEST_COMPLETED
        end,

        [xi.zone.NASHMAU] =
        {
            ['Paparoon'] =
            {
                onTrigger = function(player, npc)
                    if hasAnyMemoire(player) then
                        return quest:progressEvent(35)
                    end

                    return quest:progressEvent(27)
                end,
            },

            onEventUpdate =
            {
                [27] = function(player, csid, option, npc)
                    if option ~= 99 then
                        return
                    end

                    if player:getFreeSlotsCount() < #xi.mythic.assaultMemoires then
                        player:updateEvent(1)
                        return
                    end

                    player:updateEvent(0)

                    for i = #xi.mythic.assaultMemoires, 1, -1 do
                        player:addItem(xi.mythic.assaultMemoires[i])
                    end

                    quest:begin(player)
                end,
            },

            onEventFinish =
            {
                [27] = function(player, csid, option, npc)
                    if option == 1 then
                        for i = #xi.mythic.assaultMemoires, 1, -1 do
                            player:messageSpecial(nashmauID.text.ITEM_OBTAINED, xi.mythic.assaultMemoires[i])
                        end
                    end
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED
        end,

        [xi.zone.NASHMAU] =
        {
            ['Paparoon'] =
            {
                onTrigger = function(player, npc)
                    local progress = quest:getVar(player, 'Prog')

                    if utils.mask.isFull(progress, 4) then
                        return quest:progressEvent(33)
                    end

                    return quest:progressEvent(28, 0, 0, 0, progress)
                end,

                onTrade = function(player, npc, trade)
                    if not isTaskDone(player, task.ALEXANDRITE) then
                        if npcUtil.tradeHasExactly(trade, xi.item.CATS_EYE) then
                            quest:setLocalVar(player, 'CatsEye', 1)

                            return quest:progressEvent(29, 0, 0, 0, 0, 0, 0, 0, 2)
                        end

                        local traded = trade:getItemQty(xi.item.ALEXANDRITE)
                        if traded > 0 and traded == trade:getItemCount() then
                            local remaining = xi.mythic.getRequiredAlexandrite(player) - quest:getVar(player, 'Alexandrite')
                            local used      = math.min(remaining, traded)

                            if npcUtil.tradeHas(trade, { { xi.item.ALEXANDRITE, used } }) then
                                quest:setLocalVar(player, 'CatsEye', 0)
                                quest:setLocalVar(player, 'UsedAlexandrite', used)
                                quest:setLocalVar(player, 'ReturnedAlexandrite', traded - used)

                                return quest:progressEvent(29, 0, 0, 0, 0, 0, 0, 0, used == remaining and 1 or 0)
                            end
                        end
                    end

                    if
                        not isTaskDone(player, task.WYRMSEEKER) and
                        npcUtil.tradeHasExactly(trade, xi.item.WYRMSEEKER_OF_AREUHAT)
                    then
                        return quest:progressEvent(30)
                    end

                    if
                        not isTaskDone(player, task.EYEPATCH) and
                        npcUtil.tradeHasExactly(trade, xi.item.BALRAHNS_EYEPATCH)
                    then
                        return quest:progressEvent(32)
                    end

                    for i, memoire in ipairs(xi.mythic.assaultMemoires) do
                        if npcUtil.tradeHasExactly(trade, memoire) then
                            local bits, count = xi.mythic.getAssaultLog(trade:getItem(0))

                            if count < xi.mythic.getRequiredAssaults(player) then
                                return quest:progressEvent(333 + i, 0, bits, 0, 0, 0, memoire)
                            end

                            quest:setLocalVar(player, 'Memoire', i)

                            return quest:progressEvent(31, #xi.mythic.assaultMemoires + 1 - i)
                        end
                    end
                end,
            },

            onEventUpdate =
            {
                [29] = function(player, csid, option, npc)
                    if option == 99 then
                        local stored = quest:getVar(player, 'Alexandrite') + quest:getLocalVar(player, 'UsedAlexandrite')

                        player:updateEvent(xi.mythic.getRequiredAlexandrite(player) - stored)
                    end
                end,

                [31] = function(player, csid, option, npc)
                    local finished = utils.mask.setBit(quest:getVar(player, 'Memoires'), quest:getLocalVar(player, 'Memoire') - 1, true)

                    if option == 99 and finished == allMemoires then
                        player:updateEvent(allMemoires)
                    end
                end,
            },

            onEventFinish =
            {
                [29] = function(player, csid, option, npc)
                    if option ~= 0 then
                        return
                    end

                    if quest:getLocalVar(player, 'CatsEye') == 1 then
                        player:confirmTrade()
                        quest:setVar(player, 'Alexandrite', xi.mythic.getRequiredAlexandrite(player))
                        setTaskDone(player, task.ALEXANDRITE)

                        return
                    end

                    local stored   = quest:getVar(player, 'Alexandrite') + quest:getLocalVar(player, 'UsedAlexandrite')
                    local returned = quest:getLocalVar(player, 'ReturnedAlexandrite')

                    player:confirmTrade()
                    quest:setVar(player, 'Alexandrite', stored)

                    if stored >= xi.mythic.getRequiredAlexandrite(player) then
                        setTaskDone(player, task.ALEXANDRITE)
                    end

                    if returned > 0 then
                        player:messageSpecial(nashmauID.text.HAVE_BEEN_RETURNED, xi.item.ALEXANDRITE, returned)
                    end
                end,

                [30] = function(player, csid, option, npc)
                    player:confirmTrade()
                    setTaskDone(player, task.WYRMSEEKER)
                end,

                [31] = function(player, csid, option, npc)
                    local finished = utils.mask.setBit(quest:getVar(player, 'Memoires'), quest:getLocalVar(player, 'Memoire') - 1, true)

                    player:confirmTrade()
                    quest:setVar(player, 'Memoires', finished)

                    if finished == allMemoires then
                        setTaskDone(player, task.MEMOIRES)
                    end
                end,

                [32] = function(player, csid, option, npc)
                    player:confirmTrade()
                    setTaskDone(player, task.EYEPATCH)
                end,

                [33] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        npcUtil.giveKeyItem(player, xi.keyItem.PAPAROONS_SEALED_INVITATION)
                    end
                end,
            },
        },
    },

    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_COMPLETED
        end,

        [xi.zone.NASHMAU] =
        {
            ['Paparoon'] = quest:event(34),
        },
    },
}

return quest
