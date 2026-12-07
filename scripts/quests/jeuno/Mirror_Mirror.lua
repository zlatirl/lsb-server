-----------------------------------
-- Mirror, Mirror
-----------------------------------
-- Log ID: 3, Quest ID: 79
-- Luto Mewrilah : !pos -52 0 46 244
-- Portaure      : !pos -22 -4 -106 232
-- Hut Door      : !pos -162 -11 78 140
-----------------------------------

local quest = Quest:new(xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR)

quest.reward =
{
    item = xi.item.SIGNAL_PEARL,
}

local function fellowParam(player)
    local data = player:getFellowData()

    return data and xi.fellow.getFellowParam(data) or 0
end

local function inMirrorMirror(player)
    local battlefield = player:getBattlefield()

    return battlefield ~= nil and battlefield:getID() == xi.battlefield.id.MIRROR_MIRROR
end

quest.sections =
{
    -- Quest start: Luto Mewrilah, after zoning since Girl in the Looking Glass
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.GIRL_IN_THE_LOOKING_GLASS)
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    if quest:getMustZone(player) then
                        return quest:event(10048)
                    end

                    return quest:progressEvent(10044, { [0] = 244, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10044] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    -- Prog 0: Portaure. Prog 1: the battlefield in Ghelsba Outpost.
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog <= 1
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] = quest:event(10045),
        },

        [xi.zone.PORT_SAN_DORIA] =
        {
            ['Portaure'] =
            {
                onTrigger = function(player, npc)
                    if quest:getVar(player, 'Prog') == 0 then
                        return quest:progressEvent(745, { [7] = fellowParam(player) })
                    end
                end,
            },

            onEventFinish =
            {
                [745] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,
            },
        },

        [xi.zone.GHELSBA_OUTPOST] =
        {
            onEventUpdate =
            {
                [32001] = function(player, csid, option, npc)
                    if inMirrorMirror(player) then
                        player:updateEvent(xi.zone.GHELSBA_OUTPOST, 0, 5, 197, 0, 1048578, 0, fellowParam(player))
                    end
                end,

                [32004] = function(player, csid, option, npc)
                    if inMirrorMirror(player) then
                        player:updateEvent(xi.zone.GHELSBA_OUTPOST, 0, 5, 0, 0, 1048578, 0, fellowParam(player))
                    end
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
                    return quest:progressEvent(10046, { [0] = 244, [1] = xi.item.SIGNAL_PEARL, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10046] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        xi.quest.setMustZone(player, xi.questLog.JEUNO, xi.quest.id.jeuno.PAST_REFLECTIONS)
                    end
                end,
            },
        },
    },
}

return quest
