-----------------------------------
-- Blighted Gloom
-----------------------------------
-- Log ID: 3, Quest ID: 81
-- Luto Mewrilah    : !pos -52 0 46 244
-- ??? (Korroloka)  : !pos -413 0 120 173
-- ??? (Ordelle's)  : !pos 44 30 429 193
-- ??? (Jugner)     : !pos -155 0 492 104
-----------------------------------

local quest = Quest:new(xi.questLog.JEUNO, xi.quest.id.jeuno.BLIGHTED_GLOOM)

local slimeZones =
{
    [xi.zone.KORROLOKA_TUNNEL] = { npc = 'qm3', event = 1  },
    [xi.zone.ORDELLES_CAVES]   = { npc = 'qm8', event = 56 },
}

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

xi.fellow.triggerHandlers.blightedGloom = function(player, fellow)
    local zoneId = player:getZoneID()

    if
        slimeZones[zoneId] == nil or
        player:getQuestStatus(xi.questLog.JEUNO, xi.quest.id.jeuno.BLIGHTED_GLOOM) ~= xi.questStatus.QUEST_ACCEPTED or
        quest:getLocalVar(player, 'TalkToFellow') == 0
    then
        return false
    end

    xi.fellow.questSay(player, fellow, zones[zoneId].text.FELLOW_SLIME_CHECK, xi.keyItem.VITRALLUM)
    quest:setLocalVar(player, 'TalkToFellow', 0)
    quest:setVar(player, 'Prog', 1)
    despawnFellowAfter(player, 6000)

    return true
end

local function slimeZone(zoneId)
    local zoneID = zones[zoneId]
    local config = slimeZones[zoneId]

    return
    {
        [config.npc] =
        {
            onTrigger = function(player, npc)
                local prog = quest:getVar(player, 'Prog')

                if prog == 1 then
                    quest:setVar(player, 'Prog', 2)

                    return quest:keyItem(xi.keyItem.VITRALLUM)
                end

                if GetMobByID(zoneID.mob.METALLIC_SLIME):isSpawned() then
                    return quest:messageSpecial(zoneID.text.NOTHING_OUT_OF_ORDINARY)
                end

                return quest:progressEvent(config.event, { [0] = zoneId, [1] = 23, [2] = 1743, [7] = fellowParam(player) })
            end,
        },

        ['Metallic_Slime'] =
        {
            onMobDeath = function(mob, player, optParams)
                local fellow = player:getFellow()
                if fellow == nil or fellow:isDead() then
                    return
                end

                xi.fellow.questSay(player, fellow, zoneID.text.FELLOW_SLIME_DEFEATED)
                quest:setLocalVar(player, 'TalkToFellow', 1)
                despawnFellowAfter(player, 30000)
            end,
        },

        onEventFinish =
        {
            [config.event] = function(player, csid, option, npc)
                if player:getFellow() == nil and not player:spawnFellow(true) then
                    return
                end

                local slime = SpawnMob(zoneID.mob.METALLIC_SLIME)
                if slime == nil then
                    return
                end

                slime:updateClaim(player)

                local fellow = player:getFellow()
                fellow:setLocalVar('independent', 1)
                fellow:engage(slime:getTargID())
                xi.fellow.questSay(player, fellow, zoneID.text.FELLOW_SLIME_CHARGE)
            end,
        },
    }
end

quest.sections =
{
    -- Quest start: Luto Mewrilah
    {
        check = function(player, status, vars)
            local data = player:getFellowData()

            return status == xi.questStatus.QUEST_AVAILABLE and
                player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.PAST_REFLECTIONS) and
                data ~= nil and
                data.bond >= 45
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10065, { [0] = 244, [1] = 1, [2] = 2964, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10065] = function(player, csid, option, npc)
                    quest:begin(player)
                end,
            },
        },
    },

    -- Prog 0: Metallic Slime. Prog 1: take the Vitrallum from the ???.
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog <= 1
        end,

        [xi.zone.KORROLOKA_TUNNEL] = slimeZone(xi.zone.KORROLOKA_TUNNEL),
        [xi.zone.ORDELLES_CAVES]   = slimeZone(xi.zone.ORDELLES_CAVES),
    },

    -- Prog 2 with the Vitrallum: Luto Mewrilah
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and
                vars.Prog == 2 and
                player:hasKeyItem(xi.keyItem.VITRALLUM)
        end,

        [xi.zone.UPPER_JEUNO] =
        {
            ['Luto_Mewrilah'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(10066, { [0] = 244, [1] = 1, [2] = 1743, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [10066] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 3)
                end,
            },
        },
    },

    -- Prog 3: the ??? by the lake in Jugner Forest
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 3
        end,

        [xi.zone.JUGNER_FOREST] =
        {
            ['qm3'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(31, { [0] = xi.zone.JUGNER_FOREST, [1] = 23, [2] = 1743, [7] = fellowParam(player) })
                end,
            },

            onEventFinish =
            {
                [31] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        player:delKeyItem(xi.keyItem.VITRALLUM)

                        local data = player:getFellowData()
                        if data ~= nil and data.bondCap < 70 then
                            player:setFellowData({ bondCap = 70 })
                        end
                    end
                end,
            },
        },
    },
}

return quest
