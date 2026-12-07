-----------------------------------
-- Area: Periqia
-----------------------------------
zones = zones or {}

zones[xi.zone.PERIQIA] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        FULL_INVENTORY_AFTER_TRADE    = 6391, -- You cannot obtain the <item>. Try trading again after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
        KEYITEM_LOST                  = 6399, -- Lost key item: <keyitem>.
        NOT_HAVE_ENOUGH_GIL           = 6400, -- You do not have enough gil.
        ITEMS_OBTAINED                = 6404, -- You obtain <number> <item>!
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        PLAYER_OBTAINS_ITEM           = 7332, -- <name> obtains <item>!
        ASSAULT_START_OFFSET          = 7467, -- Max MP Down removed for <name>.
        TIME_TO_COMPLETE              = 7528, -- You have <number> [minute/minutes] (Earth time) to complete this mission.
        MISSION_FAILED                = 7529, -- The mission has failed. Leaving area.
        RUNE_UNLOCKED_POS             = 7530, -- Mission objective completed. Unlocking Rune of Release ([A/B/C/D/E/F/G/H/I/J/K/L/M/N/O/P/Q/R/S/T/U/V/W/X/Y/Z]-<number>).
        RUNE_UNLOCKED                 = 7531, -- Mission objective completed. Unlocking Rune of Release.
        ASSAULT_POINTS_OBTAINED       = 7532, -- You gain <number> [Assault point/Assault points]!
        TIME_REMAINING_MINUTES        = 7533, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7534, -- Time remaining: <number> [second/seconds] (Earth time).
        FADES_INTO_NOTHINGNESS        = 7535, -- The <keyitem> fades into nothingness...
        PARTY_FALLEN                  = 7536, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        EXCALIACE_MESSAGE_OFFSET      = 7545, -- Such a lot of trouble for one little corsair... Shall we be on our way?
        RYAAF_TEXT                    = 7563, -- Y-you're not a zombie...? You came all the way in here to find me...?
        RHAGMAKAH_TEXT                = 7568, -- My thanks!
        BALARAHB_TEXT                 = 7572, -- I thank you for saving me. My name is Balarahb. It wouldn't have been long before a draugar or a qutrub dragged me down into unlife with them.
        MONSTER_LOOKED_THIS_WAY       = 7576, -- You think the monster may have looked this way!
        YOUVE_BEEN_FOUND              = 7577, -- You've been found!
        YOU_LIFT_THE_SWITCH           = 7585, -- You lift the switch on the bridge mechanism.
        SWITCH_IS_ALREADY_ON          = 7586, -- The switch is already on.
        MACHINERY_COMING_TO_LIFE      = 7587, -- You lift the switch on the bridge mechanism. From a distance, you hear the sound of machinery coming to life...
    },

    mob =
    {
        -- Seagull Grounded.
        DEBAUCHER             = GetFirstID('Debaucher') + 7,
        EXCALIACE             = GetFirstID('Excaliace'),

        -- Requiem.
        PUTRID_IMMORTAL_GUARD = GetFirstID('Putrid_Immortal_Guard'),

        -- Saving Private Ryaaf.
        CURSED_CHIGOE         = GetFirstID('Cursed_Chigoe'),
        EXPERIMENTAL_UNDEAD   = GetFirstID('Experimental_Undead'),

        -- Shooting Down the Baron.
        BLACK_BARON           = GetFirstID('Black_Baron'),

        -- Building Bridges.
        LAMIA_NECROMANCER     = GetFirstID('Lamia_Necromancer'),

        -- Shades of Vengeance.
        K23H1_LAMIA           = GetFirstID('K23H1-LAMIA'),
    },
    npc =
    {
        ANCIENT_LOCKBOX    = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE    = GetFirstID('Rune_of_Release'),

        -- Requiem.
        _1KH               = GetFirstID('_1kh'),
        _1KT               = GetFirstID('_1kt'),
        _JK5               = GetFirstID('_jk5'),
        _JK6               = GetFirstID('_jk6'),
        _JK7               = GetFirstID('_jk7'),
        _JKH               = GetFirstID('_jkh'),
        _JKI               = GetFirstID('_jki'),

        -- Saving Private Ryaaf.
        BALARAHB           = GetFirstID('Balarahb'),
        RHAGMAKAH          = GetFirstID('Rhagmakah'),
        RYAAF              = GetFirstID('Ryaaf'),
        RYAAF_OPEN_DOORS   =
        {
            GetFirstID('_1k1'),
        },

        -- Building Bridges.
        BRIDGE_SWITCHES    = GetTableOfIDs('Bridge_Switch'),
        BRIDGES_OPEN_DOORS =
        {
            GetFirstID('_1k1'),
        },

        -- Unused.
        _1K6               = GetFirstID('_1k6'),
        _1KX               = GetFirstID('_1kx'),
        _1KZ               = GetFirstID('_1kz'),
        _JK1               = GetFirstID('_jk1'),
        _JK3               = GetFirstID('_jk3'),

        -- Shades of Vengeance.
        SHADES_OPEN_DOORS  =
        {
            GetFirstID('_1ks'),
        },

        -- Seagull Grounded.
        SEAGULL_OPEN_DOORS =
        {
            GetFirstID('_1k9'),
        },

        -- Shooting Down the Baron.
        BARON_OPEN_DOORS   =
        {
            GetFirstID('_jkg'),
        },
    },
}

return zones[xi.zone.PERIQIA]
