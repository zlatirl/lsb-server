-----------------------------------
-- Picture Perfect
-----------------------------------
-- Log ID: 4, Quest ID: 31
-- Diederik   : !pos -36 0 -28 248
-- Angelica   : !pos -64 -9 -8 238
-- Umberto    : !pos -56 -4 -134 235
-- Brass Door : !pos 145 -19 -140 151
-- ???        : !pos 184 -15 -140 151
-----------------------------------

local oztrojaID = zones[xi.zone.CASTLE_OZTROJA]

local quest = Quest:new(xi.questLog.OTHER_AREAS, xi.quest.id.otherAreas.PICTURE_PERFECT)

quest.reward =
{
    title = xi.title.TEAM_PLAYER,
}

local route =
{
    ANGELICA = 1,
    UMBERTO  = 2,
}

local function fellowParams(player)
    local data = player:getFellowData()
    if data == nil then
        return {}
    end

    return
    {
        [5] = xi.fellow.getStyleParam(data),
        [6] = xi.fellow.getLookParam(data),
        [7] = xi.fellow.getFellowParam(data),
    }
end

local function fellowOnly(player)
    local data = player:getFellowData()

    return { [7] = data and xi.fellow.getFellowParam(data) or 0 }
end

local function pearlEquipped(player)
    for _, slot in ipairs({ xi.slot.EAR1, xi.slot.EAR2 }) do
        local itemId = player:getEquipID(slot)
        if itemId == xi.item.SIGNAL_PEARL or itemId == xi.item.TACTICS_PEARL then
            return true
        end
    end

    return false
end

local function despawnFellowAfter(player, delay)
    player:timer(delay, function(playerArg)
        playerArg:despawnFellow()
    end)
end

xi.fellow = xi.fellow or {}
xi.fellow.triggerHandlers = xi.fellow.triggerHandlers or {}

xi.fellow.triggerHandlers.picturePerfect = function(player, fellow)
    if
        player:getZoneID() ~= xi.zone.CASTLE_OZTROJA or
        player:getQuestStatus(xi.questLog.OTHER_AREAS, xi.quest.id.otherAreas.PICTURE_PERFECT) ~= xi.questStatus.QUEST_ACCEPTED or
        quest:getLocalVar(player, 'TalkToFellow') == 0
    then
        return false
    end

    xi.fellow.questSay(player, fellow, oztrojaID.text.FELLOW_SEARCH_FOR_STONE, xi.keyItem.OPALESCENT_STONE)
    quest:setLocalVar(player, 'TalkToFellow', 0)
    quest:setVar(player, 'Prog', 5)
    despawnFellowAfter(player, 6000)

    return true
end

quest.sections =
{
    -- Quest start: Diederik
    {
        check = function(player, status, vars)
            local data = player:getFellowData()

            return status == xi.questStatus.QUEST_AVAILABLE and
                data ~= nil and
                data.bond >= 35 and
                data.level >= 50 and
                player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR) and
                player:hasCompletedQuest(xi.questLog.WINDURST, xi.quest.id.windurst.A_POSE_BY_ANY_OTHER_NAME) and
                pearlEquipped(player)
        end,

        [xi.zone.SELBINA] =
        {
            ['Diederik'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(1110, fellowOnly(player))
                end,
            },

            onEventFinish =
            {
                [1110] = function(player, csid, option, npc)
                    if option == route.ANGELICA or option == route.UMBERTO then
                        quest:begin(player)
                        quest:setVar(player, 'Route', option)
                    end
                end,
            },
        },
    },

    -- Prog 0 to 2: Bal Shell for Angelica or Umberto, then Diederik on Umberto's route
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog <= 2
        end,

        [xi.zone.SELBINA] =
        {
            ['Diederik'] =
            {
                onTrigger = function(player, npc)
                    local prog = quest:getVar(player, 'Prog')

                    if quest:getVar(player, 'Route') == route.ANGELICA then
                        return quest:event(1112)
                    elseif prog == 2 then
                        return quest:progressEvent(1114, fellowOnly(player))
                    end

                    return quest:event(1113)
                end,
            },

            onEventFinish =
            {
                [1114] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 3)
                end,
            },
        },

        [xi.zone.WINDURST_WATERS] =
        {
            ['Angelica'] =
            {
                onTrigger = function(player, npc)
                    if
                        quest:getVar(player, 'Route') == route.ANGELICA and
                        quest:getVar(player, 'Prog') == 0 and
                        pearlEquipped(player)
                    then
                        return quest:progressEvent(911, fellowParams(player))
                    end
                end,

                onTrade = function(player, npc, trade)
                    if
                        quest:getVar(player, 'Route') == route.ANGELICA and
                        quest:getVar(player, 'Prog') == 1 and
                        pearlEquipped(player) and
                        npcUtil.tradeHasExactly(trade, xi.item.BAL_SHELL)
                    then
                        return quest:progressEvent(912, fellowParams(player))
                    end
                end,
            },

            onEventFinish =
            {
                [911] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,

                [912] = function(player, csid, option, npc)
                    player:confirmTrade()
                    quest:setVar(player, 'Prog', 3)
                end,
            },
        },

        [xi.zone.BASTOK_MARKETS] =
        {
            ['Umberto'] =
            {
                onTrigger = function(player, npc)
                    if
                        quest:getVar(player, 'Route') == route.UMBERTO and
                        quest:getVar(player, 'Prog') == 0 and
                        pearlEquipped(player)
                    then
                        return quest:progressEvent(403, fellowOnly(player))
                    end
                end,

                onTrade = function(player, npc, trade)
                    if
                        quest:getVar(player, 'Route') == route.UMBERTO and
                        quest:getVar(player, 'Prog') == 1 and
                        pearlEquipped(player) and
                        npcUtil.tradeHasExactly(trade, xi.item.BAL_SHELL)
                    then
                        return quest:progressEvent(404, fellowParams(player))
                    end
                end,
            },

            onEventFinish =
            {
                [403] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 1)
                end,

                [404] = function(player, csid, option, npc)
                    player:confirmTrade()
                    quest:setVar(player, 'Prog', 2)
                end,
            },
        },
    },

    -- Prog 3: the Brass Door. Prog 4: Yagudo Muralist. Prog 5: the Opalescent Stone.
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog >= 3 and vars.Prog <= 5
        end,

        [xi.zone.CASTLE_OZTROJA] =
        {
            ['_476'] =
            {
                onTrigger = function(player, npc)
                    if
                        quest:getVar(player, 'Prog') == 3 and
                        player:getXPos() < 145 and
                        pearlEquipped(player)
                    then
                        return quest:progressEvent(90, fellowParams(player))
                    end
                end,
            },

            ['qm4'] =
            {
                onTrigger = function(player, npc)
                    local prog = quest:getVar(player, 'Prog')

                    if prog == 5 then
                        return quest:progressEvent(91, fellowParams(player))
                    end

                    if
                        prog == 4 and
                        pearlEquipped(player) and
                        not GetMobByID(oztrojaID.mob.YAGUDO_MURALIST):isSpawned()
                    then
                        return quest:progressEvent(94, fellowParams(player))
                    end
                end,
            },

            ['Yagudo_Muralist'] =
            {
                onMobDeath = function(mob, player, optParams)
                    local fellow = player:getFellow()
                    if fellow == nil or fellow:isDead() or quest:getVar(player, 'Prog') ~= 4 then
                        return
                    end

                    quest:setLocalVar(player, 'TalkToFellow', 1)
                    despawnFellowAfter(player, 30000)
                end,
            },

            onEventFinish =
            {
                [90] = function(player, csid, option, npc)
                    quest:setVar(player, 'Prog', 4)
                end,

                [91] = function(player, csid, option, npc)
                    if npcUtil.giveKeyItem(player, xi.keyItem.OPALESCENT_STONE) then
                        quest:setVar(player, 'Prog', 6)
                    end
                end,

                [94] = function(player, csid, option, npc)
                    if player:getFellow() == nil and not player:spawnFellow(true) then
                        return
                    end

                    local muralist = SpawnMob(oztrojaID.mob.YAGUDO_MURALIST)
                    if muralist == nil then
                        return
                    end

                    muralist:updateEnmity(player)

                    local fellow = player:getFellow()
                    fellow:setLocalVar('independent', 1)
                    fellow:engage(muralist:getTargID())
                end,
            },
        },
    },

    -- Prog 6: Angelica paints the portrait
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 6
        end,

        [xi.zone.WINDURST_WATERS] =
        {
            ['Angelica'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(913, fellowParams(player))
                end,
            },

            onEventFinish =
            {
                [913] = function(player, csid, option, npc)
                    if npcUtil.giveKeyItem(player, xi.keyItem.OLD_WOMANS_PORTRAIT) then
                        player:delKeyItem(xi.keyItem.OPALESCENT_STONE)
                        quest:setVar(player, 'Prog', 7)
                    end
                end,
            },
        },
    },

    -- Prog 7: Umberto
    {
        check = function(player, status, vars)
            return status == xi.questStatus.QUEST_ACCEPTED and vars.Prog == 7
        end,

        [xi.zone.BASTOK_MARKETS] =
        {
            ['Umberto'] =
            {
                onTrigger = function(player, npc)
                    return quest:progressEvent(405, fellowOnly(player))
                end,
            },

            onEventFinish =
            {
                [405] = function(player, csid, option, npc)
                    if quest:complete(player) then
                        player:delKeyItem(xi.keyItem.OLD_WOMANS_PORTRAIT)

                        local data = player:getFellowData()
                        if data ~= nil and data.levelCap < 55 then
                            player:setFellowData({ levelCap = 55 })
                        end
                    end
                end,
            },
        },
    },
}

return quest
