-----------------------------------
-- Regaining Trust
-----------------------------------
-- Log ID: 3, Quest ID: 85
-- Luto Mewrilah   : !pos -52 0 46 244
-- Monberaux       : !pos -42 0 -1 244
-- Giant Footprint : !pos -501 -11 354 126
-----------------------------------

local qufimID = zones[xi.zone.QUFIM_ISLAND]

local quest = Quest:new(xi.questLog.JEUNO, xi.quest.id.jeuno.REGAINING_TRUST)

quest.reward =
{
    title = xi.title.WORTHY_OF_TRUST,
}

local function fellowParam(player)
    local data = player:getFellowData()

    return { [7] = data and xi.fellow.getFellowParam(data) or 0 }
end

local function despawnFellowAfter(player, delay)
    player:timer(delay, function(playerArg)
        playerArg:despawnFellow()
    end)
end

xi.fellow = xi.fellow or {}
xi.fellow.triggerHandlers = xi.fellow.triggerHandlers or {}

xi.fellow.triggerHandlers.regainingTrust = function(player, fellow)
    if
        player:getZoneID() ~= xi.zone.QUFIM_ISLAND or
        player:getQuestStatus(xi.questLog.JEUNO, xi.quest.id.jeuno.REGAINING_TRUST) ~= xi.questStatus.QUEST_ACCEPTED or
        quest:getLocalVar(player, 'TalkToFellow') == 0
    then
        return false
    end

    xi.fellow.questSay(player, fellow, qufimID.text.LUTO_WORRIED)
    quest:setLocalVar(player, 'TalkToFellow', 0)
    quest:setVar(player, 'Prog', 3)
    despawnFellowAfter(player, 6000)

    return true
end

quest.sections =
{
    -- Quest start: Luto Mewrilah
    {
        check = function(player, status, vars)
            local data = player:getFellowData()

            return status == xi.questStatus.QUEST_AVAILABLE and
                data ~= nil and
                data.bond >= 55 and
                data.level >= 51
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] = quest:progressEvent(10058),

            onEventFinish =
            {
                [10058] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    -- Prog 0: Monberaux. Prog 1: Luto Mewrilah.
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog <= 1
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Monberaux'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 0 then
                        return quest:progressEvent(10059, fellowParam(player))
                    end
                end,
            },

            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 1 then
                        return quest:progressEvent(10060, fellowParam(player))
                    end
                end,
            },

            onEventFinish =
            {
                [10059] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,

                [10060] = function(player, csid, option, npc)
                    player:startEvent(10204, fellowParam(player))
                end,

                [10204] = function(player, csid, option, npc)
                    player:startEvent(10205, fellowParam(player))
                end,

                [10205] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 2)
                end,
            },
        },
    },

    -- Prog 2: Ingaevon on Qufim Island
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 2
        end,

        [xi.zone.QUFIM_ISLAND] =
        {
            ['Giant_Footprint'] =
            {
                onTrigger = function(player, npc)
                    if GetMobByID(qufimID.mob.INGAEVON):isSpawned() then
                        return quest:messageSpecial(qufimID.text.GIGANTIC_FOOTPRINT)
                    end

                    return quest:progressEvent(10000, fellowParam(player))
                end,
            },

            ['Ingaevon'] =
            {
                onMobDeath = function(mob, player, optParams)
                    local fellow = player:getFellow()
                    if fellow == nil or fellow:isDead() then
                        return
                    end

                    quest:setLocalVar(player, 'TalkToFellow', 1)
                    despawnFellowAfter(player, 30000)
                end,
            },

            onEventFinish =
            {
                [10000] = function(player, csid, option, npc)
                    if player:getFellow() == nil and not player:spawnFellow(true) then
                        return
                    end

                    local ingaevon = SpawnMob(qufimID.mob.INGAEVON)
                    if ingaevon == nil then
                        return
                    end

                    ingaevon:updateEnmity(player)

                    local fellow = player:getFellow()
                    fellow:setLocalVar('independent', 1)
                    fellow:engage(ingaevon:getTargID())
                end,
            },
        },
    },

    -- Prog 3: Luto Mewrilah
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 3
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10061, fellowParam(player))
                end,
            },

            onEventFinish =
            {
                [10061] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 4)
                end,
            },
        },
    },

    -- Prog 4: Monberaux
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 4
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Monberaux'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10062, fellowParam(player))
                end,
            },

            onEventFinish =
            {
                [10062] = function(player, csid, option, npc)
                    player:startEvent(10206, fellowParam(player))
                end,

                [10206] = function(player, csid, option, npc)
                    player:startEvent(10207, fellowParam(player))
                end,

                [10207] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        local data = player:getFellowData()
                        if data ~= nil and data.levelCap < 60 then
                            player:setFellowData({ levelCap = 60 })
                        end
                    end
                end,
            },
        },
    },
}

return quest
