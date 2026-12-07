-----------------------------------
-- Area: Throne Room [S]
-- Name: Campaign Ops -- Fiat Lux
-----------------------------------
local ID = zones[xi.zone.THRONE_ROOM_S]
-----------------------------------

local content = Battlefield:new({
    zoneId           = xi.zone.THRONE_ROOM_S,
    battlefieldId    = xi.battlefield.id.FIAT_LUX,
    maxPlayers       = 6,
    timeLimit        = utils.minutes(30),
    index            = 0,
    entryNpc         = '_4c1',
    exitNpcs         = { '_4c2', '_4c3', '_4c4' },
    requiredItems    = { xi.item.VATICAL_FRAGMENT },
    requiredKeyItems = { xi.keyItem.MEDAL_OF_ALTANA, keep = true },
    armouryCrates    =
    {
        ID.npc.ARMOURY_CRATE,
        ID.npc.ARMOURY_CRATE + 4,
        ID.npc.ARMOURY_CRATE + 8,
    },
})

content:addEssentialMobs({ 'Shadow_Lord' })

table.insert(content.groups, {
    mobs    = { 'Shadow_Lord_Clone' },
    spawned = false,
})

content.loot =
{
    {
        { itemId = xi.item.NONE,                          weight = 7620 },
        { itemId = xi.item.NOCTURNUS_MAIL,                weight = 1200 },
        { itemId = xi.item.NOCTURNUS_HELM,                weight =  690 },
        { itemId = xi.item.PIECE_OF_ANGEL_SKIN,           weight =  190 },
        { itemId = xi.item.DAMASCUS_INGOT,                weight =  100 },
        { itemId = xi.item.LIGHT_CLUSTER,                 weight =  100 },
        { itemId = xi.item.SQUARE_OF_SCARLET_LINEN_CLOTH, weight =  100 },
    },

    {
        { itemId = xi.item.NONE,                          weight = 7690 },
        { itemId = xi.item.NIGHTFALL,                     weight = 2310 },
    },

    {
        { itemId = xi.item.NONE,                          weight = 2860 },
        { itemId = xi.item.HECATES_CAPE,                  weight = 5180 },
        { itemId = xi.item.TIERCEL_NECKLACE,              weight = 1960 },
    },

    {
        { itemId = xi.item.NONE,                          weight = 2000 },
        { itemId = xi.item.REIGN_GRIP,                    weight = 5130 },
        { itemId = xi.item.PETRIFIED_LOG,                 weight = 1000 },
        { itemId = xi.item.EBONY_LOG,                     weight =  330 },
        { itemId = xi.item.SPOOL_OF_GOLD_THREAD,          weight =  170 },
        { itemId = xi.item.CHUNK_OF_MYTHRIL_ORE,          weight =  170 },
        { itemId = xi.item.DRAGON_BONE,                   weight =  400 },
        { itemId = xi.item.CHUNK_OF_GOLD_ORE,             weight =  400 },
        { itemId = xi.item.IMPERIAL_WOOTZ_INGOT,          weight =  400 },
    },
}

return content:register()
