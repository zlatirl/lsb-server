-----------------------------------
-- Mythic Weapons
-----------------------------------
xi = xi or {}
xi.mythic = xi.mythic or {}
-----------------------------------

xi.mythic.vigilWeapons =
{
    [xi.job.WAR] = xi.item.STURDY_AXE,
    [xi.job.MNK] = xi.item.BURNING_FISTS,
    [xi.job.WHM] = xi.item.WEREBUSTER,
    [xi.job.BLM] = xi.item.MAGES_STAFF,
    [xi.job.RDM] = xi.item.VORPAL_SWORD,
    [xi.job.THF] = xi.item.SWORDBREAKER,
    [xi.job.PLD] = xi.item.BRAVE_BLADE,
    [xi.job.DRK] = xi.item.DEATH_SICKLE,
    [xi.job.BST] = xi.item.DOUBLE_AXE,
    [xi.job.BRD] = xi.item.DANCING_DAGGER,
    [xi.job.RNG] = xi.item.KILLER_BOW,
    [xi.job.SAM] = xi.item.WINDSLICER,
    [xi.job.NIN] = xi.item.SASUKE_KATANA,
    [xi.job.DRG] = xi.item.RADIANT_LANCE,
    [xi.job.SMN] = xi.item.SCEPTER_STAFF,
    [xi.job.BLU] = xi.item.WIGHTSLAYER,
    [xi.job.COR] = xi.item.QUICKSILVER,
    [xi.job.PUP] = xi.item.INFERNO_CLAWS,
    [xi.job.DNC] = xi.item.MAIN_GAUCHE,
    [xi.job.SCH] = xi.item.ELDER_STAFF,
}

xi.mythic.lockedWeapons =
{
    [xi.job.WAR] = xi.item.CONQUEROR_BASE,
    [xi.job.MNK] = xi.item.GLANZFAUST_BASE,
    [xi.job.WHM] = xi.item.YAGRUSH_BASE,
    [xi.job.BLM] = xi.item.LAEVATEINN_BASE,
    [xi.job.RDM] = xi.item.MURGLEIS_BASE,
    [xi.job.THF] = xi.item.VAJRA_BASE,
    [xi.job.PLD] = xi.item.BURTGANG_BASE,
    [xi.job.DRK] = xi.item.LIBERATOR_BASE,
    [xi.job.BST] = xi.item.AYMUR_BASE,
    [xi.job.BRD] = xi.item.CARNWENHAN_BASE,
    [xi.job.RNG] = xi.item.GASTRAPHETES_BASE,
    [xi.job.SAM] = xi.item.KOGARASUMARU_BASE,
    [xi.job.NIN] = xi.item.NAGI_BASE,
    [xi.job.DRG] = xi.item.RYUNOHIGE_BASE,
    [xi.job.SMN] = xi.item.NIRVANA_BASE,
    [xi.job.BLU] = xi.item.TIZONA_BASE,
    [xi.job.COR] = xi.item.DEATH_PENALTY_BASE,
    [xi.job.PUP] = xi.item.KENKONKEN_BASE,
    [xi.job.DNC] = xi.item.TERPSICHORE_BASE,
    [xi.job.SCH] = xi.item.TUPSIMATI_BASE,
}

xi.mythic.weapons =
{
    [xi.job.WAR] = xi.item.CONQUEROR_75,
    [xi.job.MNK] = xi.item.GLANZFAUST_75,
    [xi.job.WHM] = xi.item.YAGRUSH_75,
    [xi.job.BLM] = xi.item.LAEVATEINN_75,
    [xi.job.RDM] = xi.item.MURGLEIS_75,
    [xi.job.THF] = xi.item.VAJRA_75,
    [xi.job.PLD] = xi.item.BURTGANG_75,
    [xi.job.DRK] = xi.item.LIBERATOR_75,
    [xi.job.BST] = xi.item.AYMUR_75,
    [xi.job.BRD] = xi.item.CARNWENHAN_75,
    [xi.job.RNG] = xi.item.GASTRAPHETES_75,
    [xi.job.SAM] = xi.item.KOGARASUMARU_75,
    [xi.job.NIN] = xi.item.NAGI_75,
    [xi.job.DRG] = xi.item.RYUNOHIGE_75,
    [xi.job.SMN] = xi.item.NIRVANA_75,
    [xi.job.BLU] = xi.item.TIZONA_75,
    [xi.job.COR] = xi.item.DEATH_PENALTY_75,
    [xi.job.PUP] = xi.item.KENKONKEN_75,
    [xi.job.DNC] = xi.item.TERPSICHORE_75,
    [xi.job.SCH] = xi.item.TUPSIMATI_75,
}

xi.mythic.weaponskills =
{
    [xi.job.WAR] = { id = xi.weaponskill.KINGS_JUSTICE,    unlock = xi.wsUnlock.KINGS_JUSTICE,    aftermath = 29 },
    [xi.job.MNK] = { id = xi.weaponskill.ASCETICS_FURY,    unlock = xi.wsUnlock.ASCETICS_FURY,    aftermath = 29 },
    [xi.job.WHM] = { id = xi.weaponskill.MYSTIC_BOON,      unlock = xi.wsUnlock.MYSTIC_BOON,      aftermath = 30 },
    [xi.job.BLM] = { id = xi.weaponskill.VIDOHUNIR,        unlock = xi.wsUnlock.VIDOHUNIR,        aftermath = 31 },
    [xi.job.RDM] = { id = xi.weaponskill.DEATH_BLOSSOM,    unlock = xi.wsUnlock.DEATH_BLOSSOM,    aftermath = 31 },
    [xi.job.THF] = { id = xi.weaponskill.MANDALIC_STAB,    unlock = xi.wsUnlock.MANDALIC_STAB,    aftermath = 29 },
    [xi.job.PLD] = { id = xi.weaponskill.ATONEMENT,        unlock = xi.wsUnlock.ATONEMENT,        aftermath = 29 },
    [xi.job.DRK] = { id = xi.weaponskill.INSURGENCY,       unlock = xi.wsUnlock.INSURGENCY,       aftermath = 29 },
    [xi.job.BST] = { id = xi.weaponskill.PRIMAL_REND,      unlock = xi.wsUnlock.PRIMAL_REND,      aftermath = 29 },
    [xi.job.BRD] = { id = xi.weaponskill.MORDANT_RIME,     unlock = xi.wsUnlock.MORDANT_RIME,     aftermath = 30 },
    [xi.job.RNG] = { id = xi.weaponskill.TRUEFLIGHT,       unlock = xi.wsUnlock.TRUEFLIGHT,       aftermath = 33 },
    [xi.job.SAM] = { id = xi.weaponskill.TACHI_RANA,       unlock = xi.wsUnlock.TACHI_RANA,       aftermath = 29 },
    [xi.job.NIN] = { id = xi.weaponskill.BLADE_KAMU,       unlock = xi.wsUnlock.BLADE_KAMU,       aftermath = 29 },
    [xi.job.DRG] = { id = xi.weaponskill.DRAKESBANE,       unlock = xi.wsUnlock.DRAKESBANE,       aftermath = 29 },
    [xi.job.SMN] = { id = xi.weaponskill.GARLAND_OF_BLISS, unlock = xi.wsUnlock.GARLAND_OF_BLISS, aftermath = 29 },
    [xi.job.BLU] = { id = xi.weaponskill.EXPIACION,        unlock = xi.wsUnlock.EXPIACION,        aftermath = 32 },
    [xi.job.COR] = { id = xi.weaponskill.LEADEN_SALUTE,    unlock = xi.wsUnlock.LEADEN_SALUTE,    aftermath = 33 },
    [xi.job.PUP] = { id = xi.weaponskill.STRINGING_PUMMEL, unlock = xi.wsUnlock.STRINGING_PUMMEL, aftermath = 29 },
    [xi.job.DNC] = { id = xi.weaponskill.PYRRHIC_KLEOS,    unlock = xi.wsUnlock.PYRRHIC_KLEOS,    aftermath = 29 },
    [xi.job.SCH] = { id = xi.weaponskill.OMNISCIENCE,      unlock = xi.wsUnlock.OMNISCIENCE,      aftermath = 31 },
}

xi.mythic.assaultMemoires =
{
    xi.item.LEUJAOAM_OBSERVATION_LOG,
    xi.item.MAMOOL_JA_BATTLE_JOURNAL,
    xi.item.LEBROS_EXPLORATION_CHRONICLE,
    xi.item.PERIQIA_ADVENTURE_DIARY,
    xi.item.ILRUSI_TRAVEL_LEDGER,
}

xi.mythic.heistTitles =
{
    beastkings =
    {
        xi.title.SHINING_SCALE_RIFLER,
        xi.title.TROLL_SUBJUGATOR,
        xi.title.GORGONSTONE_SUNDERER,
    },

    chariots =
    {
        xi.title.STAR_CHARIOTEER,
        xi.title.SUN_CHARIOTEER,
        xi.title.COMET_CHARIOTEER,
        xi.title.MOON_CHARIOTEER,
    },

    archfiends =
    {
        xi.title.ELITE_EINHERJAR,
    },
}

xi.mythic.getRequiredBadge = function(player)
    return xi.keyItem.CAPTAIN_WILDCAT_BADGE
end

xi.mythic.getRequiredAssaults = function(player)
    return 10
end

xi.mythic.getRequiredAlexandrite = function(player)
    return 30000
end

xi.mythic.getJob = function(player)
    return player:getCharVar('[Mythic]Job')
end

xi.mythic.setJob = function(player, job)
    player:setCharVar('[Mythic]Job', job)
end

xi.mythic.getJobForVigilWeapon = function(itemId)
    for job, vigilWeapon in pairs(xi.mythic.vigilWeapons) do
        if vigilWeapon == itemId then
            return job
        end
    end

    return 0
end

xi.mythic.isLockedWeaponEquipped = function(player)
    local lockedWeapon = xi.mythic.lockedWeapons[xi.mythic.getJob(player)]

    return lockedWeapon ~= nil and
        (player:getEquipID(xi.slot.MAIN) == lockedWeapon or player:getEquipID(xi.slot.RANGED) == lockedWeapon)
end

xi.mythic.getLockedWeaponSlot = function(player)
    local job = xi.mythic.getJob(player)

    if job == xi.job.RNG or job == xi.job.COR then
        return xi.slot.RANGED
    end

    return xi.slot.MAIN
end

xi.mythic.lendWeaponskill = function(player)
    local weaponskill = xi.mythic.weaponskills[xi.mythic.getJob(player)]
    if weaponskill == nil or player:hasLearnedWeaponskill(weaponskill.unlock) then
        return
    end

    player:addLearnedWeaponskill(weaponskill.unlock)
    player:setCharVar('[Mythic]LentWeaponskill', weaponskill.unlock)
end

xi.mythic.returnWeaponskill = function(player)
    local unlock = player:getCharVar('[Mythic]LentWeaponskill')
    if unlock == 0 then
        return
    end

    player:delLearnedWeaponskill(unlock)
    player:setCharVar('[Mythic]LentWeaponskill', 0)
end

xi.mythic.getAssaultLog = function(memoire)
    local flags = memoire:getExData().flags or {}
    local bits  = 0
    local count = 0

    for i = 1, 10 do
        if flags[i] then
            bits  = bit.bor(bits, bit.lshift(1, i - 1))
            count = count + 1
        end
    end

    return bits, count
end

xi.mythic.getTitleBits = function(player, titles)
    local bits = 0

    for i, title in ipairs(titles) do
        if player:hasTitle(title) then
            bits = bit.bor(bits, bit.lshift(1, i - 1))
        end
    end

    return bits
end

xi.mythic.resetChain = function(player)
    for _, questId in ipairs({
        xi.quest.id.ahtUrhgan.AN_IMPERIAL_HEIST,
        xi.quest.id.ahtUrhgan.DUTIES_TASKS_AND_DEEDS,
        xi.quest.id.ahtUrhgan.FORGING_A_NEW_MYTH,
        xi.quest.id.ahtUrhgan.COMING_FULL_CIRCLE,
    }) do
        player:delQuest(xi.questLog.AHT_URHGAN, questId)
        player:clearVarsWithPrefix(xi.quest.getVarPrefix(xi.questLog.AHT_URHGAN, questId))
    end

    player:delKeyItem(xi.keyItem.PAPAROONS_SEALED_INVITATION)
    player:delKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF)
    player:delKeyItem(xi.keyItem.SERPENTKING_ZAHAK_RELIEF_SHARD)
    xi.mythic.setJob(player, 0)
end
