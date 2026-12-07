-----------------------------------
-- Adventuring Fellow: Luto Mewrilah weapon gifts
-----------------------------------
xi = xi or {}
xi.fellow = xi.fellow or {}
xi.fellow.luto = xi.fellow.luto or {}

xi.fellow.luto.tierBonds = { 10, 20, 40, 50, 60, 90, 110 }

xi.fellow.luto.tiers =
{
    {
        xi.item.CESTI,           xi.item.BRONZE_KNIFE,    xi.item.BRONZE_SWORD,     xi.item.CLAYMORE,
        xi.item.BRONZE_AXE,      xi.item.BUTTERFLY_AXE,   xi.item.BRONZE_ZAGHNAL,   xi.item.HARPOON,
        xi.item.KUNAI,           xi.item.UCHIGATANA,      xi.item.BRONZE_MACE,      xi.item.ASH_STAFF,
        xi.item.LAUAN_SHIELD,
    },
    {
        xi.item.BRONZE_KNUCKLES, xi.item.BRONZE_DAGGER,   xi.item.XIPHOS,           xi.item.TWO_HANDED_SWORD,
        xi.item.BRASS_AXE,       xi.item.GREATAXE,        xi.item.BRASS_ZAGHNAL,    xi.item.BRONZE_SPEAR,
        xi.item.WAKIZASHI,       xi.item.NODACHI,         xi.item.BRONZE_HAMMER,    xi.item.ASH_POLE,
        xi.item.SHELL_SHIELD,
    },
    {
        xi.item.BAGHNAKHS,       xi.item.BASELARD,        xi.item.SCIMITAR,         xi.item.INFERNO_SWORD,
        xi.item.BATTLEAXE,       xi.item.HYDRO_AXE,       xi.item.SCYTHE,           xi.item.SPEAR,
        xi.item.HIBARI,          xi.item.KANESADA,        xi.item.WILLOW_WAND,      xi.item.HOLLY_POLE,
        xi.item.ASPIS,
    },
    {
        xi.item.CLAWS,           xi.item.KUKRI,           xi.item.LONGSWORD,        xi.item.FALX,
        xi.item.WAR_PICK,        xi.item.VOULGE,          xi.item.ZAGHNAL,          xi.item.LANCE,
        xi.item.BUSUTO,          xi.item.ASHURA,          xi.item.BRASS_ROD,        xi.item.SPIKED_CLUB,
        xi.item.MAHOGANY_SHIELD,
    },
    {
        xi.item.KATARS,          xi.item.KRIS,            xi.item.TUCK,             xi.item.MYTHRIL_CLAYMORE,
        xi.item.MYTHRIL_AXE,     xi.item.TWICER,          xi.item.MYTHRIL_SCYTHE,   xi.item.HALBERD,
        xi.item.KODACHI,         xi.item.HOSODACHI,       xi.item.BONE_CUDGEL,      xi.item.OAK_STAFF,
        xi.item.KITE_SHIELD,
    },
    {
        xi.item.PATAS,           xi.item.BONE_KNIFE,      xi.item.TULWAR,           xi.item.GREATSWORD,
        xi.item.TABAR,           xi.item.HEAVY_AXE,       xi.item.MYTHRIL_ZAGHNAL,  xi.item.MYTHRIL_LANCE,
        xi.item.SAKURAFUBUKI,    xi.item.MIKAZUKI,        xi.item.BONE_ROD,         xi.item.OAK_POLE,
        xi.item.TARGE,
    },
    {
        xi.item.JAMADHARS,       xi.item.DARKSTEEL_KNIFE, xi.item.SCHLAEGER,        xi.item.RAM_DAO,
        xi.item.MYTHRIL_PICK,    xi.item.HYDRO_CUTTER,    xi.item.MANDIBULAR_SICKLE, xi.item.KAMAYARI,
        xi.item.KABUTOWARI,      xi.item.KIKU_ICHIMONJI,  xi.item.DARKSTEEL_MACE,   xi.item.QUARTERSTAFF,
        xi.item.HEATER_SHIELD,
    },
}

local function itemTier(itemId)
    for tier, items in ipairs(xi.fellow.luto.tiers) do
        for _, id in ipairs(items) do
            if id == itemId then
                return tier
            end
        end
    end

    return nil
end

local function unlockedTier(bond)
    local tier = 0
    for index, required in ipairs(xi.fellow.luto.tierBonds) do
        if bond >= required then
            tier = index
        end
    end

    return tier
end

local function blocksShield(itemId)
    local weapon = GetItemByID(itemId)

    return weapon ~= nil and (weapon:isTwoHanded() or weapon:isHandToHand())
end

xi.fellow.luto.onTrigger = function(player, npc)
    local data = player:getFellowData()
    if data == nil then
        return
    end

    local tier = unlockedTier(data.bond)
    local told = player:getCharVar('[Fellow]WeaponTier')
    if tier <= told then
        return
    end

    local ID = zones[xi.zone.UPPER_JEUNO]

    if told == 0 then
        player:showText(npc, ID.text.LUTO_HOW_TO_CHOOSE_WEAPON)
        player:showText(npc, ID.text.LUTO_FELLOW_AT_WEAPON_STORE + data.race, data.nameId)
        player:showText(npc, ID.text.LUTO_THEORY_MAKES_SENSE)
        player:showText(npc, ID.text.LUTO_LEND_SPARE_WEAPONS, 0, data.race)
        player:showText(npc, ID.text.LUTO_BEGINNERS_GEAR)
        player:showText(npc, ID.text.LUTO_LEAVE_WEAPON_WITH_ME, 0, data.race)
        player:showText(npc, ID.text.LUTO_TRUST_ME, 0, data.race)
    else
        player:showText(npc, ID.text.LUTO_FELLOW_WANTS_UPGRADE + data.race, data.nameId)
        player:showText(npc, ID.text.LUTO_STILL_CONFUSED)
        player:showText(npc, ID.text.LUTO_LEAVE_NEW_WEAPON, 0, data.race)
    end

    player:setCharVar('[Fellow]WeaponTier', tier)
end

xi.fellow.luto.onTrade = function(player, npc, trade)
    local data = player:getFellowData()
    if data == nil or trade:getItemCount() ~= 1 then
        return
    end

    local itemId = trade:getItemId(0)
    local tier   = itemTier(itemId)
    if tier == nil then
        return
    end

    local ID = zones[xi.zone.UPPER_JEUNO]

    if tier > unlockedTier(data.bond) then
        player:showText(npc, ID.text.LUTO_NOTHING_AT_THE_MOMENT)
        return
    end

    local item = GetItemByID(itemId)
    if item:isShield() then
        if blocksShield(data.main) then
            player:showText(npc, ID.text.LUTO_CANT_USE_SHIELD, 0, data.race)
            return
        end

        if not player:tradeComplete() then
            return
        end

        player:setFellowData({ sub = itemId })
    else
        if not player:tradeComplete() then
            return
        end

        player:setFellowData({ main = itemId })
    end

    player:showText(npc, ID.text.LUTO_GIVE_WEAPON + data.race, data.nameId, itemId)
end
