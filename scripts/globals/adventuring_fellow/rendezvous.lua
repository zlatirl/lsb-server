-----------------------------------
-- Adventuring Fellow: Rendezvous Point
-----------------------------------
xi = xi or {}
xi.fellow = xi.fellow or {}
xi.fellow.rendezvous = xi.fellow.rendezvous or {}

local menu =
{
    CALL       = 0x00,
    SIGNAL_SET = 0x01,
    STYLE_SET  = 0x02,
    HEAD_SET   = 0x03,
    PEARL      = 0x04,
    QUESTS     = 0x06,
    BATTLE     = 0x07,
    APPEARANCE = 0x08,
    SIGNALS    = 0x09,
    STYLES     = 0x0A,
    HEADWEAR   = 0x0B,
    EQUIPMENT  = 0x0C,
    LOCK       = 0x0D,
    LOCK_MORE  = 0x0E,
    TACTICS    = 0x0F,
    AOE        = 0x10,
}

local prefix =
{
    LEVEL  = 0x1,
    TALK   = 0x5,
    MENU   = 0xA,
}

local manuals =
{
    { item = xi.item.TACTICS_MANUAL_OF_FORTITUDE, option = xi.fellowOption.TM_FORTITUDE },
    { item = xi.item.TACTICS_MANUAL_OF_MIGHT,     option = xi.fellowOption.TM_MIGHT     },
    { item = xi.item.TACTICS_MANUAL_OF_ENDURANCE, option = xi.fellowOption.TM_ENDURANCE },
}

local styleManual =
{
    [xi.fellowStyle.STALWART] = xi.fellowOption.TM_FORTITUDE,
    [xi.fellowStyle.FIERCE]   = xi.fellowOption.TM_MIGHT,
    [xi.fellowStyle.SOOTHING] = xi.fellowOption.TM_ENDURANCE,
}

local signalChoices =
{
    xi.fellowOption.SIGNAL_LOW_HP,
    xi.fellowOption.SIGNAL_LOW_MP,
    xi.fellowOption.SIGNAL_WEAPON_SKILL,
    xi.fellowOption.SIGNAL_OTHER,
}

local lockChoices =
{
    xi.fellowArmorLock.BODY,
    xi.fellowArmorLock.HANDS,
    xi.fellowArmorLock.LEGS,
    xi.fellowArmorLock.FEET,
}

local headwearBonds = { 45, 55, 65, 75, 90, 105, 115 }

local function hasOption(data, option)
    return bit.band(data.options, option) ~= 0
end

local function setOption(player, data, option, enabled)
    if enabled then
        player:setFellowData({ options = bit.bor(data.options, option) })
    else
        player:setFellowData({ options = bit.band(data.options, bit.bnot(option)) })
    end
end

xi.fellow.getStyleParam = function(data)
    return bit.lshift(math.floor(data.feet / 100), 12) +
        bit.lshift(math.floor(data.legs / 100) * 4, 8) +
        bit.lshift(math.floor(data.hands / 100), 8) +
        bit.lshift(math.floor(data.body / 100) * 4, 4)
end

xi.fellow.getLookParam = function(data)
    return bit.lshift(data.feet % 100, 16) +
        bit.lshift(data.legs % 100, 12) +
        bit.lshift(data.hands % 100, 8) +
        bit.lshift(data.body % 100, 4) +
        data.head
end

xi.fellow.getFellowParam = function(data)
    return bit.bor(
        data.nameId,
        bit.lshift(data.race, 4),
        bit.lshift(data.personality, 10),
        bit.lshift(data.size, 18),
        bit.lshift(data.face, 20)
    )
end

local function levelParam(data)
    return bit.lshift(data.style, 8) + data.level
end

local function equipLocks(data)
    if data.bond >= 95 then
        return 2
    elseif data.bond >= 75 then
        return 1
    end

    return 0
end

local function update(player, data, param1, param2, look)
    player:updateEvent(
        player:getZoneID(),
        0,
        param1 or 0,
        param2 or 0,
        0,
        xi.fellow.getStyleParam(data),
        look or xi.fellow.getLookParam(data),
        xi.fellow.getFellowParam(data)
    )
end

local handlers = {}

handlers[menu.CALL] = function(player, data, choice, optionPrefix)
    if optionPrefix == prefix.MENU then
        update(player, data)
    end
end

handlers[menu.PEARL] = function(player, data, choice, optionPrefix)
    if
        optionPrefix ~= prefix.MENU or
        data.nextPearl > GetSystemTime() or
        player:hasItem(xi.item.SIGNAL_PEARL)
    then
        return
    end

    if npcUtil.giveItem(player, xi.item.SIGNAL_PEARL) then
        xi.fellow.addBond(player, -5)
        player:setFellowData({ nextPearl = JstMidnight() })
    end
end

handlers[menu.QUESTS] = function(player, data, choice, optionPrefix)
    local questParam = 0
    if player:getQuestStatus(xi.questLog.JEUNO, xi.quest.id.jeuno.PAST_REFLECTIONS) == xi.questStatus.QUEST_ACCEPTED then
        questParam = 1
    end

    update(player, data, questParam)
end

handlers[menu.BATTLE] = function(player, data, choice, optionPrefix)
    if optionPrefix == prefix.LEVEL then
        player:updateEvent(player:getZoneID(), 0, 0, 0, 0, 0, levelParam(data), xi.fellow.getFellowParam(data))
        return
    end

    local battleParam = 232
    if data.bond >= 5 then
        battleParam = battleParam - 8
    end

    update(player, data, battleParam, 0, levelParam(data))
end

handlers[menu.APPEARANCE] = function(player, data, choice, optionPrefix)
    local appearanceParam = 252
    if data.bond >= 60 then
        appearanceParam = appearanceParam - 4
    end

    update(player, data, appearanceParam)
end

handlers[menu.HEADWEAR] = function(player, data, choice, optionPrefix)
    local headwearParam = 65532
    for index, bond in ipairs(headwearBonds) do
        if data.bond >= bond then
            headwearParam = headwearParam - bit.lshift(1, index + 1)
        end
    end

    update(player, data, headwearParam)
end

handlers[menu.HEAD_SET] = function(player, data, choice, optionPrefix)
    if choice >= 1 and choice <= 10 then
        player:setFellowData({ head = choice % 10 })
    end
end

handlers[menu.EQUIPMENT] = function(player, data, choice, optionPrefix)
    update(player, data, 192, equipLocks(data))
end

handlers[menu.LOCK] = function(player, data, choice, optionPrefix)
    local lock = lockChoices[choice] or 0
    player:setFellowData({ armorLocks = lock })

    if lock == 0 then
        update(player, data)
    else
        update(player, data, lock, equipLocks(data))
    end
end

handlers[menu.LOCK_MORE] = function(player, data, choice, optionPrefix)
    local lock = lockChoices[choice]
    if lock == nil then
        return
    end

    local locks = bit.bor(data.armorLocks, lock)
    player:setFellowData({ armorLocks = locks })
    update(player, data, locks, equipLocks(data))
end

handlers[menu.SIGNALS] = function(player, data, choice, optionPrefix)
    local signalsParam = 244
    if data.style == xi.fellowStyle.SHIELD then
        signalsParam = 246
    elseif data.style == xi.fellowStyle.ATTACKER or data.style == xi.fellowStyle.FIERCE then
        signalsParam = 242
    end

    update(player, data, signalsParam)
end

handlers[menu.SIGNAL_SET] = function(player, data, choice, optionPrefix)
    local option = signalChoices[math.floor((choice + 1) / 2)]
    if option ~= nil then
        setOption(player, data, option, choice % 2 == 1)
    end
end

handlers[menu.AOE] = function(player, data, choice, optionPrefix)
    setOption(player, data, xi.fellowOption.AOE_WEAPON_SKILLS, choice == 1)
end

handlers[menu.STYLES] = function(player, data, choice, optionPrefix)
    local combatParam = 248
    if hasOption(data, xi.fellowOption.TM_FORTITUDE) then
        combatParam = combatParam - 8
    end

    if hasOption(data, xi.fellowOption.TM_MIGHT) then
        combatParam = combatParam - 16
    end

    if hasOption(data, xi.fellowOption.TM_ENDURANCE) then
        combatParam = combatParam - 32
    end

    update(player, data, combatParam)
end

handlers[menu.STYLE_SET] = function(player, data, choice, optionPrefix)
    if choice < xi.fellowStyle.SHIELD or choice > xi.fellowStyle.SOOTHING then
        return
    end

    local manual = styleManual[choice]
    if manual ~= nil and not hasOption(data, manual) then
        return
    end

    player:setFellowData({ style = choice })
end

xi.fellow.rendezvous.onTrigger = function(player, npc, events)
    if
        player:getFellowData() == nil or
        not player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.MIRROR_MIRROR)
    then
        return
    end

    local now = GetSystemTime()
    if player:getFellowData().nextRendezvous < now then
        player:setFellowData({ nextRendezvous = now + 72000 })
        xi.fellow.addBond(player, 1)
    end

    local data   = player:getFellowData()
    local zone   = player:getZoneID()
    local style  = xi.fellow.getStyleParam(data)
    local look   = xi.fellow.getLookParam(data)
    local fellow = xi.fellow.getFellowParam(data)

    if player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.CHAMELEON_CAPERS) then
        for _, manual in ipairs(manuals) do
            if player:hasItem(manual.item) and not hasOption(data, manual.option) then
                player:startEvent(events.manual, zone, manual.item, 0, 0, 0, style, look, fellow)
                return
            end
        end
    end

    local menuParam = 240
    if data.bond >= 30 then
        menuParam = menuParam - 16
    end

    if not player:hasItem(xi.item.SIGNAL_PEARL) then
        menuParam = menuParam - 32
    end

    local pearl = data.nextPearl > now and 1 or 0

    player:startEvent(events.menu, zone, menuParam, 0, 0, pearl, style, look, fellow)
end

xi.fellow.rendezvous.onEventUpdate = function(player, csid, option, npc, events)
    if csid ~= events.menu then
        return
    end

    local data = player:getFellowData()
    if data == nil then
        return
    end

    local optionPrefix = bit.rshift(option, 24)
    local menuId       = bit.band(option, 0xFF)
    local handler      = handlers[menuId]

    if
        handler ~= nil and
        (optionPrefix == prefix.MENU or
        optionPrefix == prefix.TALK or
        (optionPrefix == prefix.LEVEL and menuId == menu.BATTLE))
    then
        handler(player, data, bit.band(bit.rshift(option, 8), 0xFFFF), optionPrefix)
    end
end

xi.fellow.rendezvous.onEventFinish = function(player, csid, option, npc, events)
    if csid ~= events.manual then
        return
    end

    local data = player:getFellowData()
    if data == nil then
        return
    end

    for _, manual in ipairs(manuals) do
        if option == manual.item and player:hasItem(manual.item) then
            setOption(player, data, manual.option, true)
            return
        end
    end
end
