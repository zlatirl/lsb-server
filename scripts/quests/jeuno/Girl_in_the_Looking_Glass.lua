-----------------------------------
-- Girl in the Looking Glass
-----------------------------------
-- Log ID: 3, Quest ID: 78
-- Luto Mewrilah : !pos -52 0 46 244
-- Bheem         : !pos -89 0 168 244
-- ???           : !pos -262 0 146 195
-----------------------------------

local eldiemeID = zones[xi.zone.THE_ELDIEME_NECROPOLIS]

local quest = Quest:new(xi.questLog.JEUNO, xi.quest.id.jeuno.GIRL_IN_THE_LOOKING_GLASS)

local function fellowParam(player)
    local data = player:getFellowData()

    return data and xi.fellow.getFellowParam(data) or 0
end

local function despawnFellowAfter(player, delay)
    player:timer(delay, function(playerArg)
        playerArg:despawnFellow()
    end)
end

xi.fellow = xi.fellow or {}
xi.fellow.triggerHandlers = xi.fellow.triggerHandlers or {}

xi.fellow.triggerHandlers.girlInTheLookingGlass = function(player, fellow)
    if
        player:getZoneID() ~= xi.zone.THE_ELDIEME_NECROPOLIS or
        player:getQuestStatus(xi.questLog.JEUNO, xi.quest.id.jeuno.GIRL_IN_THE_LOOKING_GLASS) ~= xi.questStatus.QUEST_ACCEPTED or
        quest:getLocalVar(player, 'TalkToFellow') == 0
    then
        return false
    end

    xi.fellow.questSay(player, fellow, eldiemeID.text.GIRL_BACK_TO_JEUNO)
    quest:setLocalVar(player, 'TalkToFellow', 0)
    quest:setVar(player, 'Prog', 2)
    despawnFellowAfter(player, 6000)

    return true
end

quest.sections =
{
    -- Quest start: Luto Mewrilah, after zoning since Unlisted Qualities
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.UNLISTED_QUALITIES)
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    if quest:getMustZone(player) then
                        return quest:event(10034)
                    end

                    return quest:progressEvent(10039)
                end,
            },

            onEventFinish =
            {
                [10039] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    -- Prog 0: Bheem
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 0
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Bheem'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10040, { [0] = 244, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10040] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,
            },
        },
    },

    -- Prog 1: The Eldieme Necropolis, fight Namorodo with your fellow
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 1
        end,

        [xi.zone.THE_ELDIEME_NECROPOLIS] =
        {
            ['qm2'] =
            {
                onTrigger = function(player, npc)
                    if GetMobByID(eldiemeID.mob.NAMORODO):isSpawned() then
                        return quest:messageSpecial(eldiemeID.text.NOT_TIME_TO_SEARCH)
                    end

                    return quest:progressEvent(65, { [0] = 195, [7] = fellowParam(player) })
                end,
            },

            ['Namorodo'] =
            {
                onMobDeath = function(mob, player, optParams)
                    local fellow = player:getFellow()
                    if fellow == nil or fellow:isDead() then
                        return
                    end

                    xi.fellow.questSay(player, fellow, eldiemeID.text.SEEMS_TO_BE_THE_END)
                    quest:setLocalVar(player, 'TalkToFellow', 1)
                    despawnFellowAfter(player, 30000)
                end,
            },

            onEventFinish =
            {
                [65] = function(player, csid, option, npc)
                    if player:getFellow() == nil and not player:spawnFellow() then
                        return
                    end

                    local namorodo = SpawnMob(eldiemeID.mob.NAMORODO)
                    if namorodo == nil then
                        return
                    end

                    local fellow = player:getFellow()
                    fellow:setLocalVar('independent', 1)
                    fellow:engage(namorodo:getTargID())
                end,
            },
        },
    },

    -- Prog 2: Return to Luto Mewrilah
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 2
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10043, { [0] = 244, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10043] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        xi.quest.setMustZone(player, xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR)
                    end
                end,
            },
        },
    },
}

return quest
