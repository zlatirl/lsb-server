-----------------------------------
-- Assault: Saving Private Ryaaf
-- Instance 5603
-- Objective: Find and rescue Ryaaf, Balarahb and Rhagmakah
-----------------------------------
local ID = zones[xi.zone.PERIQIA]
-----------------------------------

local content = InstanceAssault:new(
{
    zoneID           = xi.zone.PERIQIA,
    assaultID        = xi.assault.mission.SAVING_PRIVATE_RYAAF,
    instanceID       = xi.assault.instance.SAVING_PRIVATE_RYAAF,
    assaultArea      = xi.assault.assaultArea.PERIQIA,
    requiredOrders   = xi.keyItem.PERIQIA_ASSAULT_ORDERS,

    runeOfReleasePos = { x = 18.000, y = -15.595, z = 547.000, rot = 32 },
    ancientBoxPos    = { x = 16.000, y = -15.315, z = 544.999, rot = 32 },
    releasePos       = { x = 8, z = 7 },

    suggestedLevel   = 70,
    basePoints       = 1100,
    requiredProgress = 3,

    entranceParams   =
    {
        instanceID   = xi.assault.instance.SAVING_PRIVATE_RYAAF,
        entryEvent   = { 143, 33, -4, 0, 70, 0, 1 },
        confirmEvent = { 143, 4 },
        memberEvent  = { 147, 0 },
    },
})

content.mobs =
{
    { baseID = ID.mob.CURSED_CHIGOE,       offset = 14 },
    { baseID = ID.mob.EXPERIMENTAL_UNDEAD, offset = 5 },
}

content.wallNPCs = ID.npc.RYAAF_OPEN_DOORS

content.loot =
{
    appraisalReward =
    {
        {
            { itemId = xi.item.UNAPPRAISED_BOX,     weight = 5000 },
            { itemId = xi.item.UNAPPRAISED_SHIELD,  weight = 2700 },
            { itemId = xi.item.UNAPPRAISED_POLEARM, weight = 2000 },
            { itemId = xi.item.UNAPPRAISED_AXE,     weight =  300 },
        },
    },

    bonusLoot =
    {
        {
            { itemId = xi.item.HI_POTION_P3,   weight = 10000 },
        },

        {
            { itemId = xi.item.HI_RERAISER,    weight =  1700 },
            { itemId = xi.item.NONE,           weight =  8300 },
        },

        {
            { itemId = xi.item.HI_POTION_TANK, weight =  2200 },
            { itemId = xi.item.NONE,           weight =  7800 },
        },

        {
            { itemId = xi.item.HI_ETHER_TANK,  weight =  2600 },
            { itemId = xi.item.NONE,           weight =  7400 },
        },
    },
}

local fakeCaptives =
{
    ID.mob.EXPERIMENTAL_UNDEAD + 6,
    ID.mob.EXPERIMENTAL_UNDEAD + 7,
}

local captiveText =
{
    [ID.npc.RYAAF]     = { textID = ID.text.RYAAF_TEXT,     lines = 5 },
    [ID.npc.BALARAHB]  = { textID = ID.text.BALARAHB_TEXT,  lines = 4 },
    [ID.npc.RHAGMAKAH] = { textID = ID.text.RHAGMAKAH_TEXT, lines = 4 },
}

local rooms =
{
    center = { -72.000, -19.810, 412.000 },
    north  = { -70.999, -19.250, 587.999 },
    east   = { 109.000, -19.250, 448.999 },
    south  = { -47.000, -16.250, 295.000 },
    west   = { -229.000, -19.810, 448.000 },
}

local layouts =
{
    {
        captives = { { ID.npc.RYAAF, 'center', 64 }, { ID.npc.BALARAHB, 'north', 192 }, { ID.npc.RHAGMAKAH, 'east', 0 } },
        fakes    = { 'west', 'south' },
    },
    {
        captives = { { ID.npc.RYAAF, 'west', 128 }, { ID.npc.BALARAHB, 'center', 64 }, { ID.npc.RHAGMAKAH, 'north', 192 } },
        fakes    = { 'south', 'east' },
    },
    {
        captives = { { ID.npc.RYAAF, 'north', 192 }, { ID.npc.BALARAHB, 'east', 0 }, { ID.npc.RHAGMAKAH, 'south', 128 } },
        fakes    = { 'west', 'center' },
    },
    {
        captives = { { ID.npc.RYAAF, 'south', 128 }, { ID.npc.BALARAHB, 'west', 128 }, { ID.npc.RHAGMAKAH, 'center', 64 } },
        fakes    = { 'north', 'east' },
    },
    {
        captives = { { ID.npc.RYAAF, 'east', 0 }, { ID.npc.BALARAHB, 'south', 128 }, { ID.npc.RHAGMAKAH, 'west', 128 } },
        fakes    = { 'north', 'center' },
    },
}

local function rescueCaptive(npc)
    local instance = npc:getInstance()
    local text     = captiveText[npc:getID()]

    npc:setAnimation(xi.animation.NONE)
    npc:hideName(false)
    npc:setStatus(xi.status.NORMAL)

    for line = 0, text.lines - 1 do
        npc:timer((line + 1) * 2000, function(npcArg)
            npcArg:showText(npcArg, text.textID + line)
        end)
    end

    npc:timer(12000, function(npcArg)
        instance:setProgress(instance:getProgress() + 1)
    end)

    npc:timer(14000, function(npcArg)
        npcArg:entityAnimationPacket(xi.animationString.STATUS_DISAPPEAR)
    end)

    npc:timer(16000, function(npcArg)
        npcArg:setStatus(xi.status.DISAPPEAR)
    end)
end

local function isFakeCaptive(mob)
    return mob:getID() == fakeCaptives[1] or mob:getID() == fakeCaptives[2]
end

local function disguiseFakeCaptive(mob)
    mob:setAnimation(xi.animation.HEALING)
    mob:hideName(true)
    mob:setUntargetable(true)
    mob:setMobMod(xi.mobMod.NO_MOVE, 1)
    mob:setLocalVar('sprung', 0)
end

local function revealFakeCaptive(mob, player)
    mob:setAnimation(xi.animation.NONE)
    mob:hideName(false)
    mob:setUntargetable(false)
    mob:setMobMod(xi.mobMod.NO_MOVE, 0)
    mob:updateEnmity(player)
end

function content:onInstanceCreated(instance)
    InstanceAssault.onInstanceCreated(self, instance)

    local layout = layouts[math.random(1, #layouts)]

    for _, captive in ipairs(layout.captives) do
        local npc = GetNPCByID(captive[1], instance)
        local pos = rooms[captive[2]]

        if npc then
            npc:setPos(pos[1], pos[2], pos[3], captive[3])
        end
    end

    for i, mobID in ipairs(fakeCaptives) do
        local mob = GetMobByID(mobID, instance)
        local pos = rooms[layout.fakes[i]]

        if mob then
            mob:setSpawn(pos[1], pos[2], pos[3], 0)
            SpawnMob(mobID, instance)
        end
    end
end

function content:onInstanceTimeUpdate(instance, elapsed)
    InstanceAssault.onInstanceTimeUpdate(self, instance, elapsed)

    for _, player in pairs(instance:getChars()) do
        for _, mobID in ipairs(fakeCaptives) do
            local mob = GetMobByID(mobID, instance)

            if
                mob and
                mob:isSpawned() and
                mob:getLocalVar('sprung') == 0 and
                player:checkDistance(mob) <= 5
            then
                mob:setLocalVar('sprung', 1)
                revealFakeCaptive(mob, player)
            end
        end

        for npcID, _ in pairs(captiveText) do
            local npc = GetNPCByID(npcID, instance)

            if
                npc and
                npc:getLocalVar('found') == 0 and
                player:checkDistance(npc) <= 5
            then
                npc:setLocalVar('found', 1)
                rescueCaptive(npc)
            end
        end
    end
end

content.onExperimentalUndeadSpawn = function(mob)
    if isFakeCaptive(mob) then
        disguiseFakeCaptive(mob)
    end
end

content.onExperimentalUndeadDisengage = function(mob)
    if isFakeCaptive(mob) then
        disguiseFakeCaptive(mob)
    end
end

return content:register()
