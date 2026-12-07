-----------------------------------
-- Salvage NPC Handler Functions
-----------------------------------
xi = xi or {}
xi.salvage = xi.salvage or {}
-----------------------------------

local wyrmseekerPrice = 150000

local permitAreas =
{
    xi.assault.assaultArea.LEUJAOAM_SANCTUM,
    xi.assault.assaultArea.MAMOOL_JA_TRAINING_GROUNDS,
    xi.assault.assaultArea.LEBROS_CAVERN,
    xi.assault.assaultArea.PERIQIA,
    xi.assault.assaultArea.ILRUSI_ATOLL,
}

xi.salvage.getPermitPrice = function(player)
    return 500
end

local function getDutiesTasksAndDeedsVar(player, name)
    return xi.quest.getVar(player, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS, name)
end

local function isOnDutiesTasksAndDeeds(player)
    return player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS) == xi.questStatus.QUEST_ACCEPTED
end

local function canBuyWyrmseeker(player)
    return isOnDutiesTasksAndDeeds(player) and
        not utils.mask.getBit(getDutiesTasksAndDeedsVar(player, 'Prog'), 1) and
        not player:hasItem(xi.item.WYRMSEEKER_OF_AREUHAT)
end

local function canBuyPermit(player)
    return GetSystemTime() >= player:getCharVar('[Salvage]NextPermit')
end

local function getNextPermitTime(player)
    if player:hasKeyItem(xi.keyItem.RHAPSODY_IN_AZURE) then
        return getVanaMidnight()
    end

    return JstMidnight()
end

xi.salvage.onZasshalTrigger = function(player, npc)
    if
        isOnDutiesTasksAndDeeds(player) and
        getDutiesTasksAndDeedsVar(player, 'Zasshal') == 0
    then
        player:startEvent(286)
    elseif player:hasKeyItem(xi.keyItem.REMNANTS_PERMIT) then
        player:startEvent(821, 0, 0, 0, 0, 0, 0, canBuyWyrmseeker(player) and 0 or 32, 0)
    elseif
        player:getCurrentMission(xi.mission.log_id.TOAU) > xi.mission.id.toau.GUESTS_OF_THE_EMPIRE and
        player:getMainLvl() >= 65
    then
        if player:getCharVar('[Salvage]ZasshalIntro') == 0 then
            player:startEvent(818)
        elseif player:getCharVar('[Salvage]NextPermit') == 0 then
            player:startEvent(819, 0, 0, 0, 0, 0, 0, 0, 1)
        else
            local wyrmseekerMask = canBuyWyrmseeker(player) and 0 or 32
            local preventPermit  = canBuyPermit(player) and 0 or 1

            player:startEvent(820, 0, 0, 0, 0, 0, 0, wyrmseekerMask, preventPermit)
        end
    else
        player:startEvent(817)
    end
end

xi.salvage.onZasshalEventUpdate = function(player, csid, option, npc)
    if csid ~= 819 and csid ~= 820 and csid ~= 821 then
        return
    end

    if (csid == 820 or csid == 821) and option == 5 then
        player:updateEvent(0, 0, player:getCurrency('nyzul_isle_assault_point'))
        return
    end

    local assaultPoints = {}
    for i, assaultArea in ipairs(permitAreas) do
        assaultPoints[i] = player:getAssaultPoint(assaultArea)
    end

    player:updateEvent(unpack(assaultPoints))

    if (csid == 819 or csid == 820) and option >= 10 and option <= 14 then
        player:setLocalVar('SalvagePermitArea', option - 9)
    end
end

xi.salvage.onZasshalEventFinish = function(player, csid, option, npc)
    if csid == 286 then
        xi.quest.setVar(player, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS, 'Zasshal', 1)
    elseif csid == 818 then
        player:setCharVar('[Salvage]ZasshalIntro', 1)
    elseif (csid == 819 or csid == 820) and option == 100 then
        local assaultArea = permitAreas[player:getLocalVar('SalvagePermitArea')]
        local price       = xi.salvage.getPermitPrice(player)

        player:setLocalVar('SalvagePermitArea', 0)

        if
            assaultArea and
            canBuyPermit(player) and
            player:getAssaultPoint(assaultArea) >= price and
            npcUtil.giveKeyItem(player, xi.keyItem.REMNANTS_PERMIT)
        then
            player:delAssaultPoint(assaultArea, price)
            player:setCharVar('[Salvage]NextPermit', getNextPermitTime(player))
        end
    elseif (csid == 820 or csid == 821) and option == 101 then
        if
            canBuyWyrmseeker(player) and
            player:getCurrency('nyzul_isle_assault_point') >= wyrmseekerPrice and
            npcUtil.giveItem(player, xi.item.WYRMSEEKER_OF_AREUHAT)
        then
            player:delCurrency('nyzul_isle_assault_point', wyrmseekerPrice)
        end
    end
end
