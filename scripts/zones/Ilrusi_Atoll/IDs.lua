-----------------------------------
-- Area: Ilrusi_Atoll
-----------------------------------
zones = zones or {}

zones[xi.zone.ILRUSI_ATOLL] =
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
        PLAYER_OBTAINS_ITEM           = 7332, -- <name> obtains <item>!
        ASSAULT_START_OFFSET          = 7467, -- Max MP Down removed for <name>.
        ASSAULT_41_START              = 7478, -- Commencing <assault>! Objective: Rescue the agent
        ASSAULT_42_START              = 7479, -- Commencing <assault>! Objective: Destroy the assassins
        ASSAULT_43_START              = 7480, -- Commencing <assault>! Objective: Defeat Sagelord Molaal Ja
        ASSAULT_44_START              = 7481, -- Commencing <assault>! Objective: Steal the supplies
        ASSAULT_45_START              = 7482, -- Commencing <assault>! Objective: Apprehend the spy
        ASSAULT_46_START              = 7483, -- Commencing <assault>! Objective: Recover the treasure
        ASSAULT_47_START              = 7484, -- Commencing <assault>! Objective: Annihilate the enemy
        ASSAULT_48_START              = 7485, -- Commencing <assault>! Objective: Neutralize the marids
        ASSAULT_49_START              = 7486, -- Commencing <assault>! Objective: Gather pathological data
        ASSAULT_50_START              = 7487, -- Commencing <assault>! Objective: Defeat Orochi
        TIME_TO_COMPLETE              = 7528, -- You have <number> [minute/minutes] (Earth time) to complete this mission.
        MISSION_FAILED                = 7529, -- The mission has failed. Leaving area.
        RUNE_UNLOCKED_POS             = 7530, -- Mission objective completed. Unlocking Rune of Release ([A/B/C/D/E/F/G/H/I/J/K/L/M/N/O/P/Q/R/S/T/U/V/W/X/Y/Z]-<number>).
        RUNE_UNLOCKED                 = 7531, -- Mission objective completed. Unlocking Rune of Release.
        ASSAULT_POINTS_OBTAINED       = 7532, -- You gain <number> [Assault point/Assault points]!
        TIME_REMAINING_MINUTES        = 7533, -- Time remaining: <number> [minute/minutes] (Earth time).
        TIME_REMAINING_SECONDS        = 7534, -- Time remaining: <number> [second/seconds] (Earth time).
        PARTY_FALLEN                  = 7536, -- All party members have fallen in battle. Mission failure in <number> [minute/minutes].
        MUST_BE_CLOSER_TO_OPEN_CHEST  = 7545, -- You must be closer to the chest to open it.
        CHEST                         = 7546, -- The chest contains...
        GOLDEN                        = 7547, -- ...a golden figurehead!
        MASTER_NOT_FOUND              = 7548, -- Master not found... Initiating safety program. New master registration required to shut down safety program.
        MASTER_DESTROYED              = 7549, -- Master destroyed... Initiating safety program. New master registration required to shut down safety program.
        MASTER_PROFILE_LOST           = 7550, -- Master profile lost. Initiating safety program. New master registration required to shut down safety program.
        INITIATING_SAFETY_SHUTDOWN    = 7551, -- Initiating safety program shutdown in...
        SHUTDOWN_COUNTDOWN_OFFSET     = 7552, -- ...5.
        NEW_MASTER_REGISTERED         = 7558, -- Safety program has been shut down. New master profile registered.
        TARGET_AQUIRED                = 7559, -- Target acquired. Initiating demoliton mode.
        DANGER_MALFUNCTION            = 7560, -- Danger. Danger. Malfunction. Malfun... <Beeeeeeeep>
        TAKE_THIS_AUTOMATON           = 7561, -- You lot are the mercenary reinforcements? Great. Take this construction automaton and use it to clear up those shipwrecks on the reef. This is not a combat model, so try not to scratch 'er up.
        LEMME_FIX_ER_UP               = 7562, -- I told you to take it easy with this thing. Anyway, lemme fix 'er up so you can get back to work.
        GET_BACK_TO_YOUR_DEMOLITION   = 7563, -- Everything seems to be in working order. You can get back to your demolition duty.
        WHERES_THE_AUTOMATON          = 7564, -- Eh? Where's the automaton? If you want me to fix 'er, you gotta bring 'er with you.
        I_HAVE_A_SPARE                = 7565, -- What! You broke the automaton!? Dammit, didn't I tell you to take it easy...? Hang on, I think I have a spare around here somewhere...
        TAKE_THIS_REPLACEMENT         = 7566, -- What! You lost the automaton!? Dammit, didn't I tell you to take it easy...? I'm gonna have to report this to the command center! Take this replacement and get back to work!
        LOOKS_LIKE_YOURE_DONE         = 7567, -- Looks like you're done with demolition duty. I've given you a score of <number> [point/points] on your work assessment. Time for you to head on home.
        HEAD_ON_HOME                  = 7568, -- My unit will take care of the rest. Head on home.
        BRING_FRIENDS_TO_ME           = 7569, -- Yooo bring friends here tooo me. They scared of orobooon.
        BRING_EVERYBODY               = 7570, -- Hmmm, still not everybooody. Yooo bring everyboody!
        YOU_SAVED_EVERYBODY           = 7571, -- Thank yooo! Yooo save everybooody!
        TAKE_ME_TO_BOSS               = 7572, -- Orobooon! Orobooon! Everybooody be eeeten by orobooon! Can yooo take me to boooss?
        WHERE_DID_BOSS_GET_TO         = 7573, -- Where did booosss get tooo...?
        READY_TO_GO_TO_BOSS_NOW       = 7574, -- Orobobobooon! Big eyes! Hoooge mouth! Ready tooo gooo tooo boooss nooow.
        DONT_EAT_ME                   = 7575, -- Aaahhh! Dooon't eeet meee!
        GOTTA_RUN                     = 7576, -- Goootta run, goootta run, goootta run...
        BOSS                          = 7577, -- Boooss!
        THANK_YOU_NASTY_OROBON        = 7578, -- Thank yooo! Nasty orobooon...
        GLURP                         = 7579, -- Glurp...
    },
    mob =
    {
        -- Golden Salvage.
        CURSED_CHEST    = GetFirstID('Cursed_Chest'),
        PERCIPIENT_FISH = GetFirstID('Percipient_Fish'),

        -- Lamia No.13.
        LAMIA_NO13      = GetFirstID('Lamia_No13'),

        -- Extermination.
        CARRION_CRAB    = GetFirstID('Carrion_Crab'),
        UNDEAD_CRAB     = GetFirstID('Undead_Crab'),
        UNDEAD_LEECH    = GetFirstID('Undead_Leech'),
        UNDEAD_SLIME    = GetFirstID('Undead_Slime'),
        UNDEAD_TOAD     = GetFirstID('Undead_Toad'),

        -- Demolition Duty.
        DEMOLITION_AUTO = GetFirstID('Demolition_Automaton'),
        IMP             = GetFirstID('Imp'),
        WRECKAGE        = GetFirstID('Wreckage'),
    },
    npc =
    {
        ANCIENT_LOCKBOX     = GetFirstID('Ancient_Lockbox'),
        RUNE_OF_RELEASE     = GetFirstID('Rune_of_Release'),

        -- Golden Salvage.
        _1ji                = GetFirstID('_1ji'), -- Zone obstacle.
        _1jj                = GetFirstID('_1jj'), -- Zone obstacle.
        _1jo                = GetFirstID('_1jo'), -- Zone obstacle.
        _1jp                = GetFirstID('_1jp'), -- Zone obstacle.
        _1jq                = GetFirstID('_1jq'), -- Zone obstacle.
        _jja                = GetFirstID('_jja'), -- Zone obstacle.
        _jjb                = GetFirstID('_jjb'), -- Zone obstacle.
        CURSED_CHEST_OFFSET = GetFirstID('Cursed_Chest'),

        -- Extermination.
        _jj3                = GetFirstID('_jj3'), -- Zone obstacle.
        _jj5                = GetFirstID('_jj5'), -- Zone obstacle.
        _jjc                = GetFirstID('_jjc'), -- Zone obstacle.

        -- Demolition Duty.
        WRECKAGE_DOORS      =
        {
            GetFirstID('_jj4'),
            GetFirstID('_jj6'),
            GetFirstID('_jj7'),
            GetFirstID('_jj8'),
            GetFirstID('_jj9'),
        },

        -- Searat Salvation.
        _1js                = GetFirstID('_1js'),
        GIANT_OROBONS       = GetTableOfIDs('Giant_Orobon'),
        QIQIRN_CHIEF_DIVER  = GetFirstID('Qiqirn_Chief_Diver'),
        QIQIRN_DIVERS       = GetTableOfIDs('Qiqirn_Diver'),

        -- Lamia No. 13.
        LAMIA_OPEN_DOORS    =
        {
            GetFirstID('_1jd'),
            GetFirstID('_jj1'),
            GetFirstID('_jj2'),
        },
    },
}

return zones[xi.zone.ILRUSI_ATOLL]
