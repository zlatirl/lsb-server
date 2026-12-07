-----------------------------------
-- Mirror, Mirror
-- Ghelsba Outpost Adventuring Fellow quest battlefield
-- !pos -162 -11 78 140
-----------------------------------
local ghelsbaID = zones[xi.zone.GHELSBA_OUTPOST]
-----------------------------------

local content = BattlefieldQuest:new({
    zoneId        = xi.zone.GHELSBA_OUTPOST,
    battlefieldId = xi.battlefield.id.MIRROR_MIRROR,
    maxPlayers    = 3,
    levelCap      = 40,
    timeLimit     = utils.minutes(15),
    index         = 5,
    area          = 1,
    entryNpc      = 'Hut_Door',
    questArea     = xi.questLog.JEUNO,
    quest         = xi.quest.id.jeuno.MIRROR_MIRROR,
})

local function fellowParam(player)
    local data = player:getFellowData()

    return data and xi.fellow.getFellowParam(data) or 0
end

local function onQuest(player)
    return player:getQuestStatus(xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR) == xi.questStatus.QUEST_ACCEPTED
end

local function fellowLost(battlefield)
    if battlefield:getStatus() ~= xi.battlefield.status.LOCKED then
        return
    end

    for _, member in pairs(battlefield:getPlayers()) do
        member:messageSpecial(ghelsbaID.text.UNABLE_TO_PROTECT)
    end

    battlefield:setStatus(xi.battlefield.status.LOST)
end

local function callFellow(player, battlefield)
    if not onQuest(player) or player:getFellowData() == nil then
        return
    end

    if player:getFellow() == nil and not player:spawnFellow(true) then
        return
    end

    local fellow = player:getFellow()
    fellow:setLocalVar('independent', 1)
    fellow:addListener('DEATH', 'MIRROR_MIRROR_FELLOW', function(fellowArg)
        fellowLost(battlefield)
    end)

    player:timer(20000, function(playerArg)
        local currentFellow = playerArg:getFellow()
        local dragon        = GetMobByID(ghelsbaID.mob.CARRION_DRAGON + 1)

        if currentFellow ~= nil and dragon ~= nil and dragon:isAlive() then
            currentFellow:engage(dragon:getTargID())
        end
    end)
end

local function startSecondPhase(battlefield, dragon)
    battlefield:setLocalVar('dragonHP', dragon:getHP())
    DespawnMob(dragon:getID())

    for _, member in pairs(battlefield:getPlayers()) do
        member:disengage()

        if onQuest(member) then
            member:startEvent(32004, xi.zone.GHELSBA_OUTPOST, 0, 5, 0, 0, 0, 0, fellowParam(member))
        end
    end
end

function content:entryRequirement(player, npc, isRegistrant, trade)
    return onQuest(player) and
        xi.quest.getVar(player, xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR, 'Prog') == 1
end

function content:onBattlefieldWin(player, battlefield)
    local _, clearTime, partySize = battlefield:getRecord()

    player:setLocalVar('battlefieldWin', battlefield:getID())
    player:startEvent(32001, battlefield:getArea(), clearTime, partySize, battlefield:getTimeInside(), player:getZoneID(), self.index, 0, fellowParam(player))
end

function content:onEventFinishWin(player, csid, option, npc)
    player:despawnFellow()

    if
        onQuest(player) and
        xi.quest.getVar(player, xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR, 'Prog') == 1
    then
        xi.quest.setVar(player, xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR, 'Prog', 2)
    end
end

function content:onEventFinishBattlefield(player, csid, option, npc)
    local battlefield = player:getBattlefield()
    if csid ~= 32004 or battlefield == nil then
        return
    end

    local dragon = GetMobByID(ghelsbaID.mob.CARRION_DRAGON + 1)
    if dragon ~= nil and not dragon:isSpawned() then
        SpawnMob(dragon:getID())
        dragon:setHP(battlefield:getLocalVar('dragonHP'))
    end

    callFellow(player, battlefield)
end

content.groups =
{
    {
        mobIds =
        {
            ghelsbaID.mob.CARRION_DRAGON,
        },

        setup = function(battlefield, mobs)
            for _, dragon in ipairs(mobs) do
                dragon:addListener('COMBAT_TICK', 'MIRROR_MIRROR_PHASE', function(mob)
                    if mob:getHPP() <= 75 and mob:getLocalVar('phaseTwo') == 0 then
                        mob:setLocalVar('phaseTwo', 1)
                        startSecondPhase(battlefield, mob)
                    end
                end)
            end
        end,
    },

    {
        mobIds =
        {
            ghelsbaID.mob.CARRION_DRAGON + 1,
        },

        spawned = false,

        allDeath = function(battlefield, mob)
            battlefield:setStatus(xi.battlefield.status.WON)
        end,
    },
}

return content:register()
