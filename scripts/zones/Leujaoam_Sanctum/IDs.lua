-----------------------------------
-- Area: Leujaoam_Sanctum
-----------------------------------
zones = zones or {}

zones[xi.zone.LEUJAOAM_SANCTUM] =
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
        TEMP_ITEM                     = 7331, -- Obtained temporary item: <item>!
        PLAYER_OBTAINS_ITEM           = 7332, -- <name> obtains <item>!
        ASSAULT_START_OFFSET          = 7467, -- Max MP Down removed for <name>.
        TIME_TO_COMPLETE              = 7528, -- You have <number> [minute/minutes] (Earth time) to complete this mission.
        MISSION_FAILED                = 7529, -- The mission has failed. Leaving area.
        RUNE_UNLOCKED_POS             = 7530, -- Mission objective completed. Unlocking Rune of Release ([A/B/C/D/E/F/G/H/I/J/K/L/M/N/O/P/Q/R/S/T/U/V/W/X/Y/Z]-<number>).
        ASSAULT_POINTS_OBTAINED       = 7532, -- You gain <number> [Assault point/Assault points]!
        TIME_REMAINING_MINUTES        = 7533, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7534, -- Time remaining: <number> [second/seconds] (Earth time).
        PARTY_FALLEN                  = 7536, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        RUNE_UNLOCKED                 = 7531, -- Mission objective completed. Unlocking Rune of Release.
        MINE_FAIL                     = 7545, -- You find nothing.
        GATHER_SUCCESS                = 7546, -- <name> finds <item>!
        MINE_NO_PICK                  = 7549, -- Mining is possible here if you have % (temporary item).
        MUST_MOVE_CLOSER              = 7550, -- You must move closer to the target.
        CANT_MINE                     = 7551, -- You can't mine here right now...
        BREAK_PICKAXE                 = 7552, -- Your <item> breaks! You don't think you can mine with it anymore...
        MULWAHAH_FINISH               = 7553, -- You found some? Let's take a look then...
        MULWAHAH_TAKE_THIS            = 7557, -- Take this. If you come across <item>, bring it directly back to me.
        PROFESSOR_LOST                = 7560, -- Oh dear... There was no such branching of passages on the map I was given...
        VEGETATION_OFFSET             = 7579, -- There is some shanarha grass growing here. It is still untouched.
        HARVEST_NO_SICKLE             = 7583, -- You might be able to harvest here if you had temporary item: % (temporary item).
        BREAK_SICKLE                  = 7584, -- Your <item> breaks! You can no longer use it to harvest here...
        HARVEST_FAIL                  = 7585, -- You were unable to harvest anything...
        TEMP_ITEM2                    = 7586, -- Obtained temporary item: <item>!
        SHEPHERD_EXPLAIN              = 7587, -- If yooo want big karakul sheeeep, yooo give either 1 <item>, 4 <item>, or 2 of 10 <item>, okay?
        SHEPHERD_NOT_ENOUGH           = 7588, -- Clink clink sooo nice! But not enough, yooo know? Much muches and many more if yooo want big karakul sheep, okay?
        SHEPHERD_BUY_SHEEP            = 7589, -- Clink clink! Ohhh, nice sound! Perfect for big karakul sheep!
        SHEPHERD_BRING_SHEEP_HERE     = 7590, -- Yooo bring big karakul sheep yooo like here, okay?
        SHEPHERD_BUST_AND_BREAK_NOW   = 7591, -- Yooo like this sheep? Okay, then it bust and break now!
        SHEPHERD_YOU_WAIT             = 7592, -- Yooo wait, okay? It over sooon.
        SHEPHERD_SET_DANGER_THING     = 7593, -- Hehe. ♪ Set danger thing, yooo know? Heart pound! But sheeep seem fine and okay! Yooo no need worry, because good with danger thing, okay?
        SHEPHERD_ICE_NOT_CRACKITY     = 7594, -- Ohhh...tooo bad. Crackity ice not very crackity, yooo know? Need more danger thing?
        SHEPHERD_HUNGRY               = 7595, -- Sooo hungry. Maybe starving? Yooo have something yummy? Maybe want <item>, yooo know? No can mooove without!
        SHEPHERD_THIRSTY              = 7596, -- Sooo thirsty. Mouth like desert, yooo know? Yooo have some nice drink? Want <item>, or no can work!
        SHEPHERD_TAKE_FOOD            = 7597, -- Oh, yooo bring <item>! Thank yooo!
        SHEPHERD_GULP                 = 7598, -- <Gulp gulp>...
        SHEPHERD_MUNCH                = 7599, -- <Munch munch>...
        SHEPHERD_VERY_HAPPY           = 7600, -- Phew! Very happy, healthy, and powerfoool thank to yooo! Maybe can make crack in crackity ice now?
        QIQIRN_ALREADY_HAVE_PICKAXE   = 7601, -- Yooo want <item>? But already have one yooo know? Yooo greedy.
        QIQIRN_GIVE_TOOL              = 7602, -- Yooo want help? Then here, give yooo this. If find nice thing, will exchange for clink clink, okay?
        QIQIRN_EXCHANGE_ITEMS         = 7603, -- This <item> sooo nice. ♪ Give yooo <item> in return!
        QIQIRN_ALREADY_HAVE_SICKLE    = 7604, -- Oh? Yooo want <item>? But already have one, yes? Maybe yooo make joke?
        DEALER_EXPLAIN                = 7610, -- You can bet 5 <item> or 1 <item> to throwing dice once! If yooo win, get <item>!
    },

    mob =
    {
        -- Leujaoam Cleansing.
        LEUJAOAM_WORM = GetFirstID('Leujaoam_Worm'),

        -- Orichalcum Survey.
        MINERAL_EATER = GetFirstID('Mineral_Eater'),
        QIQIRN_MINER  = GetFirstID('Qiqirn_Miner'),

        -- Escort Professor Chanoix.
        CHANOIX       = GetFirstID('Clavauert_B_Chanoix'),

        -- Shanarha Grass Conservation.
        CONEY         = GetFirstID('Coney'),

        -- Counting Sheep.
        ICE_CAGE      = GetFirstID('Ice_Cage'),
    },
    npc =
    {
        ANCIENT_LOCKBOX    = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE    = GetFirstID('Rune_of_Release'),

        -- Orichalcum Survey.
        MINING_POINTS      = GetFirstID('Mining_Point'),
        MULWAHAH           = GetFirstID('Mulwahah'),
        SURVEY_OPEN_DOORS  =
        {
            GetFirstID('_1xk'),
            GetFirstID('_1xo'),
        },

        -- Shanarha Grass Conservation.
        VEGETATION         = GetFirstID('Vegetation'),
        GRASS_OPEN_DOORS   =
        {
            GetFirstID('_1xc'),
            GetFirstID('_1xz'),
            GetFirstID('_jx6'),
            GetFirstID('_jx7'),
        },

        -- Counting Sheep.
        CAGE_DOORS         =
        {
            GetFirstID('_jxd'),
            GetFirstID('_jxe'),
            GetFirstID('_jxg'),
            GetFirstID('_jxi'),
            GetFirstID('_jxj'),
        },
        DEALER             = GetFirstID('Qiqirn_Dealer'),
        GREENGROCER        = GetFirstID('Qiqirn_Greengrocer'),
        HARVEST_POINTS     = GetFirstID('Harvesting_Point'),
        KARAKUL            = GetTableOfIDs('Karakul'),
        MINE_BARON         = GetFirstID('Qiqirn_Mine_Baron'),
        SHEPHERDS          = GetTableOfIDs('Qiqirn_Shepherd'),
        SHEEP_OPEN_DOORS   =
        {
            GetFirstID('_jxf'),
            GetFirstID('_jxh'),
        },

        -- Escort Professor Chanoix.
        CHANOIX_OPEN_DOORS =
        {
            GetFirstID('_jx0'),
            GetFirstID('_jx1'),
            GetFirstID('_jx2'),
            GetFirstID('_jx3'),
            GetFirstID('_jx4'),
            GetFirstID('_jx5'),
            GetFirstID('_jx8'),
            GetFirstID('_jxb'),
        },
    },
}

return zones[xi.zone.LEUJAOAM_SANCTUM]
