-----------------------------------
-- Area: Mamool_Ja_Training_Grounds
-----------------------------------
zones = zones or {}

zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS] =
{
    text =
    {
        ITEM_CANNOT_BE_OBTAINED       = 6387, -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                 = 6395, -- Obtained: <item>.
        GIL_OBTAINED                  = 6396, -- Obtained <number> gil.
        KEYITEM_OBTAINED              = 6398, -- Obtained key item: <keyitem>.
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
        BRUJEEL_TEXT                  = 7545, -- Am I glad to see you!
        SAGELORD_YOU_WILL_PAY         = 7551, -- <Cough, cough>... Pay for...insulting the Sagelord...you shall...
        NOTHING_HAPPENS               = 7557, -- Nothing happens.
        PECULIAR_SENSATION            = 7558, -- <player> is overcome by a peculiar sensation.
        GIVE_EM_HELL                  = 7561, -- The time for this mission is limited. Get as many supplies as you can from those lizard bastards before time runs out. Let's give 'em hell, soldier!
        YOU_FOUND_SOME_SUPPLIES       = 7562, -- Great, you found some supplies! I'll hold on to them for you. Keep it up, soldier!
        YOU_MANAGED_TO_SEIZE          = 7563, -- You managed to seize <number> [supply package/supply packages]. Great work, soldier. I'll report these results to the Imperial Army.
        OUR_WORK_HERE_IS_DONE         = 7564, -- Our work here is done. Time to leave this hellhole, soldier.
        BROUGHT_BY_STRANGE_MAGIC      = 7565, -- You seem to have been brought here by some strange magic...
        SUPPLIES_ARE_MISSING          = 7566, -- The supplies you seized are missing!
        SCALELESS_HEATHEN             = 7567, -- Scaleless heathen... A taste of my wrath, you shall have!
        AGENT_JUST_X_YALMS            = 7568, -- Yooo loook for double agent spy Qiqirn? Just <number> [yalm/yalms] over there, okay?♪
        AGENT_TO_EAST                 = 7569, -- Yooo loook for double agent spy Qiqirn? To east, okay?
        AGENT_TO_SOUTH_AND_EAST       = 7570, -- Yooo loook for double agent spy Qiqirn? To south and east, okay?
        AGENT_TO_SOUTH                = 7571, -- Yooo loook for double agent spy Qiqirn? To south, okay?
        AGENT_TO_SOUTH_AND_WEST       = 7572, -- Yooo loook for double agent spy Qiqirn? To south and west, okay?
        AGENT_TO_WEST                 = 7573, -- Yooo loook for double agent spy Qiqirn? To west, okay?
        AGENT_TO_NORTH_AND_WEST       = 7574, -- Yooo loook for double agent spy Qiqirn? To north and west, okay?
        AGENT_TO_NORTH                = 7575, -- Yooo loook for double agent spy Qiqirn? To north, okay?
        AGENT_TO_NORTH_AND_EAST       = 7576, -- Yooo loook for double agent spy Qiqirn? To north and east, okay?
        AGENT_MAYBE_EAST              = 7577, -- Yooo loook for double agent spy Qiqirn? Think maybe somewhere in east?
        AGENT_MAYBE_SOUTH             = 7578, -- Yooo loook for double agent spy Qiqirn? Think maybe somewhere in south?
        AGENT_MAYBE_WEST              = 7579, -- Yooo loook for double agent spy Qiqirn? Think maybe somewhere in west?
        AGENT_MAYBE_NORTH             = 7580, -- Yooo loook for double agent spy Qiqirn? Think maybe somewhere in north?
        AGENT_REALLY_REALLY_CLOSE     = 7581, -- Yooo loook for double agent spy Qiqirn? Shooold really really be close, okay?
        AGENT_CLOSE                   = 7582, -- Yooo loook for double agent spy Qiqirn? Shooold be close, okay?
        AGENT_FAR                     = 7583, -- Yooo loook for double agent spy Qiqirn? Shooold be far from here, okay?
        AGENT_REALLY_REALLY_FAR       = 7584, -- Yooo loook for double agent spy Qiqirn? Shooold really really be far, okay?
        AGENT_I_KNOW_NOTHING          = 7585, -- Yooo loook for double agent spy Qiqirn? Hm hm hm... I know nooothing, yooo know?
        AGENT_JUST_COME_FOR_FUN       = 7586, -- Yooo loook for double agent spy Qiqirn? Hm hm hm... Just come here for fun, yooo know?
        AGENT_NO_REMEMBER             = 7587, -- Yooo loook for double agent spy Qiqirn? Hm hm hm... Know where, yes yes! ...Or nooo? No remember? Hm hm, which was it?
        AGENT_NO_QIQIRN_LIKE_THAT     = 7588, -- Yooo loook for double agent spy Qiqirn? Hm hm hm... There nooo Qiqirn like that, yooo know?
        NO_LISTEN_LAAA_LAAA           = 7589, -- Hooo hooo... Nooo listen♪ Laaa laaa♪
        YOU_VERY_VERY_ROOD            = 7590, -- Yooo very, very very roood! Hm hm hm...what is doooble agent?
        QIQIRN_NETWORK                = 7591, -- Yooo know Qiqirn network? Qiqirn secret, seeecret network. Maybe even have double agent?
        HAVE_NO_SECRET_INFO_CRY       = 7592, -- Have nooo secret infooo, so very sad. Maybe cry, okay?
        DOUBLE_AGENT_CAUGHT           = 7593, -- ...How yooo know that?
        HAVE_NO_SECRET_INFO_SHOCK     = 7594, -- Have nooo secret infooo. Hm hm hm... sooo shock, no?
        YOU_CATCHED_DOUBLE_AGENT_NO   = 7595, -- Hoo hoo... Yooo catched double agent, nooo?
    },

    mob =
    {
        -- Imperial Agent Rescue.
        DILAPIDATED_GATE     = GetFirstID('Dilapidated_Gate'),
        MAMOOL_JA_WARDER_WHM = GetFirstID('Mamool_Ja_Warder_whm'),

        -- Preemptive Strike.
        PUK_EXECUTIONER      = GetFirstID('Puk_Executioner'),

        -- Sagelord Elimination.
        SAGELORD_MOLAAL_JA   = GetFirstID('Sagelord_Molaal_Ja'),

        -- Breaking Morale.
        MAMOOL_JA_RECRUIT    = GetFirstID('Mamool_Ja_Recruit'),

        -- The Double Agent.
        PUK                  = GetFirstID('Puk'),
    },
    npc =
    {
        ANCIENT_LOCKBOX     = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE     = GetFirstID('Rune_of_Release'),

        -- Imperial Agent Rescue.
        BRUJEEL             = GetFirstID('Brujeel'),
        _JU3                = GetFirstID('_ju3'),
        _JU5                = GetFirstID('_ju5'),
        _JU7                = GetFirstID('_ju7'),
        _JUL                = GetFirstID('_jul'),
        _JUM                = GetFirstID('_jum'),
        _JUN                = GetFirstID('_jun'),

        -- Breaking Morale.
        SUPPLIES_CRATES     = GetTableOfIDs('Supplies_Crate'),
        MORALE_OPEN_DOORS   =
        {
            GetFirstID('_jud'),
            GetFirstID('_jue'),
            GetFirstID('_juf'),
            GetFirstID('_jug'),
        },

        -- The Double Agent.
        QIQIRN_SPIES        = GetTableOfIDs('Qiqirn_Spy'),
        AGENT_OPEN_DOORS    =
        {
            GetFirstID('_1u1'),
            GetFirstID('_1ux'),
            GetFirstID('_1uy'),
            GetFirstID('_1uz'),
        },

        -- Sagelord Elimination.
        SAGELORD_OPEN_DOORS =
        {
            GetFirstID('_1ul'),
            GetFirstID('_1um'),
        },
    },
}

return zones[xi.zone.MAMOOL_JA_TRAINING_GROUNDS]
