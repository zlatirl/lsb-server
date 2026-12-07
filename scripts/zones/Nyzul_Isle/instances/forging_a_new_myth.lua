-----------------------------------
-- Forging a New Myth
-- !instance 7703
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------
local instanceObject = {}

local function setDamageLock(mob, locked)
    if mob and mob:isSpawned() then
        local damageTaken = (locked or mob:getHP() <= 1) and -10000 or 0

        mob:setMod(xi.mod.UDMGPHYS, damageTaken)
        mob:setMod(xi.mod.UDMGMAGIC, damageTaken)
        mob:setMod(xi.mod.UDMGRANGE, damageTaken)
        mob:setMod(xi.mod.UDMGBREATH, damageTaken)
    end
end

instanceObject.registryRequirements = function(player)
    local mythicJob = xi.mythic.getJob(player)

    return player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.FORGING_A_NEW_MYTH) == xi.questStatus.QUEST_ACCEPTED and
        player:hasKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF) and
        player:getMainJob() == mythicJob and
        xi.mythic.isLockedWeaponEquipped(player) and
        #player:getParty() == 1
end

instanceObject.entryRequirements = function(player)
    return false
end

instanceObject.onInstanceCreated = function(instance)
    SpawnMob(ID.mob.ZAHAK, instance)
end

instanceObject.onInstanceCreatedCallback = function(player, instance)
    xi.instance.onInstanceCreatedCallback(player, instance)

    if player:getZoneID() == instance:getEntranceZoneID() then
        player:updateEvent(405, 3, 3, 3, 3, 3, 3, 3)
    end
end

instanceObject.afterInstanceRegister = function(player)
    local instance = player:getInstance()

    player:messageSpecial(ID.text.TIME_TO_COMPLETE, instance:getTimeLimit() / 60)

    if player:hasKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF) then
        player:delKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF)
        player:messageSpecial(ID.text.FADES_INTO_NOTHINGNESS, xi.keyItem.SERPENTKING_ZAHAK_RELIEF)
    end

    player:addTempItem(xi.item.UNDERSEA_RUINS_FIREFLIES)
end

instanceObject.onInstanceTimeUpdate = function(instance, elapsed)
    xi.instance.updateInstanceTime(instance, elapsed, ID.text)

    local player = instance:getChars()[1]
    if not player then
        return
    end

    local locked = not xi.mythic.isLockedWeaponEquipped(player)

    setDamageLock(GetMobByID(ID.mob.ZAHAK, instance), locked)
    setDamageLock(GetMobByID(ID.mob.BALRAHN, instance), locked)
end

instanceObject.onInstanceFailure = function(instance)
    for _, char in pairs(instance:getChars()) do
        xi.mythic.returnWeaponskill(char)
        char:messageSpecial(ID.text.MISSION_FAILED, 10, 10)
        char:startEvent(1)
    end
end

instanceObject.onInstanceProgressUpdate = function(instance, progress)
end

instanceObject.onInstanceComplete = function(instance)
    for _, char in pairs(instance:getChars()) do
        xi.mythic.returnWeaponskill(char)
        xi.quest.setVar(char, xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.FORGING_A_NEW_MYTH, 'Won', 1)
        char:startEvent(1)
    end
end

return instanceObject
