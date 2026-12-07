-----------------------------------
-- Area: Lebros_Cavern
-----------------------------------
zones = zones or {}

zones[xi.zone.LEBROS_CAVERN] =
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
        MINE_COUNTDOWN                = 6987, -- <number>...
        CARRIED_OVER_POINTS           = 7006, -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY       = 7007, -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                  = 7008, -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED = 7028, -- Your party is unable to participate because certain members' levels are restricted.
        TEMP_ITEM                     = 7230, -- Obtained temporary item: <item>!
        PLAYER_OBTAINS_ITEM           = 7231, -- <name> obtains <item>!
        ASSAULT_START_OFFSET          = 7366, -- Max MP Down removed for <name>.
        TIME_TO_COMPLETE              = 7427, -- You have <number> [minute/minutes] (Earth time) to complete this mission.
        MISSION_FAILED                = 7428, -- The mission has failed. Leaving area.
        RUNE_UNLOCKED_POS             = 7429, -- Mission objective completed. Unlocking Rune of Release ([A/B/C/D/E/F/G/H/I/J/K/L/M/N/O/P/Q/R/S/T/U/V/W/X/Y/Z]-<number>).
        ASSAULT_POINTS_OBTAINED       = 7431, -- You gain <number> [Assault point/Assault points]!
        TIME_REMAINING_MINUTES        = 7432, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7433, -- Time remaining: <number> [second/seconds] (Earth time).
        PARTY_FALLEN                  = 7435, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        STILL_HUNGRY_FED              = 7444, -- Thank Zahak you're here. I was about to start eating my boots!
        FULL_FED                      = 7445, -- You brought more supplies? Well, you can never have too much...
        STILL_HUNGRY_TRIGGER          = 7446, -- The provisions... Have you brought the provisions?
        FULL_HUNGRY                   = 7447, -- There's nothing like a full belly to put the power back in your sword swing. I pity the next monster that crosses my path!
        HAVE_RATIONS                  = 7448, -- Why don't you deliver the rations I already gave you?
        DEPENDING_ON                  = 7449, -- The advance unit is depending on these provisions. Don't let them down!
        STEWPOT_TALK                  = 7450, -- This should keep a whole unit filled up for a while.
        RATIONS                       = 7451, -- There are still brave soldiers starving out there! Quickly, those rations must be delivered!
        SWITCH_LIGHTS_UP              = 7456, -- A switch lights up on the device... It is flickering faintly...
        SWITCH_WARNING                = 7457, -- The switch looks like it may cut out at any moment...
        SWITCH_NOTHING                = 7458, -- Nothing happens... The other switches appear to have shut down as well...
        SWITCHES_GLOWING              = 7459, -- The switch on the device is glowing brightly. You don't think it will fade any time soon.
        BORGERLUR_LOST                = 7460, -- Uggghhh... H-how did you know...? Borgerlur, lost in own clever plan...
    },

    mob =
    {
        -- Excavation Duty.
        BRITTLE_ROCK         = GetFirstID('Brittle_Rock'),
        VOLCANIC_BOMB        = GetFirstID('Volcanic_Bomb'),

        -- Lebros Supplies.
        CRIMSON_ERUCA        = GetFirstID('Crimson_Eruca'),

        -- Troll Fugitives.
        BROKEN_TROLL_SOLDIER = GetFirstID('Broken_Troll_Soldier'),

        -- Evade and Escape.
        DAHAK                = GetFirstID('Dahak'),

        -- Siegemaster Assassination.
        OLD_TROLL            = GetFirstID('Old_Troll'),

        -- Wamoura Farm Raid.
        WAMOURA_OFFSET       = GetTableOfIDs('Ranch_Wamoura'),
        [xi.assault.mission.WAMOURA_FARM_RAID] =
        {
            MOBS_START =
            {
                17035359, 17035360, 17035361, 17035362, 17035363, 17035364, 17035365, 17035366, 17035367, 17035368,
                17035369, 17035370, 17035371, 17035372, 17035373, 17035374, 17035375, 17035376, 17035377, 17035378
            },
        },
    },
    npc =
    {
        ANCIENT_LOCKBOX       = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE       = GetFirstID('Rune_of_Release'),

        -- Excavation Duty.
        _1rx                  = GetFirstID('_1rx'),
        _1ry                  = GetFirstID('_1ry'),
        _1rz                  = GetFirstID('_1rz'),
        _jr0                  = GetFirstID('_jr0'),
        _jr1                  = GetFirstID('_jr1'),
        EXCAVATION_OPEN_DOORS =
        {
            GetFirstID('_jrc'),
            GetFirstID('_jre'),
        },

        -- Lebros Supplies.
        IMPERIAL_STORMER      = GetTableOfIDs('Imperial_Stormer'),
        SUPPLIES_OPEN_DOORS   =
        {
            GetFirstID('_1rp'),
        },

        -- Evade and Escape.
        SWITCHES              = GetTableOfIDs('Switch'),
        ESCAPE_OPEN_DOORS     =
        {
            GetFirstID('_jrb'),
            GetFirstID('_jrc'),
            GetFirstID('_jrd'),
            GetFirstID('_jre'),
            GetFirstID('_jrf'),
            GetFirstID('_jrg'),
            GetFirstID('_jri'),
            GetFirstID('_jrh'),
            GetFirstID('_jrj'),
            GetFirstID('_jrk'),
        },
    },
}

return zones[xi.zone.LEBROS_CAVERN]
