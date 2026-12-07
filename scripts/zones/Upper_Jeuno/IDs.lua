-----------------------------------
-- Area: Upper_Jeuno
-----------------------------------
zones = zones or {}

zones[xi.zone.UPPER_JEUNO] =
{
    text =
    {
        CONQUEST_BASE                    = 0,     -- Tallying conquest results...
        ASSIST_CHANNEL                   = 6539,  -- You will be able to use the Assist Channel until #/#/# at #:# (JST).
        ITEM_CANNOT_BE_OBTAINED          = 6546,  -- You cannot obtain the <item>. Come back after sorting your inventory.
        ITEM_OBTAINED                    = 6554,  -- Obtained: <item>.
        GIL_OBTAINED                     = 6555,  -- Obtained <number> gil.
        KEYITEM_OBTAINED                 = 6557,  -- Obtained key item: <keyitem>.
        KEYITEM_LOST                     = 6558,  -- Lost key item: <keyitem>.
        NOT_HAVE_ENOUGH_GIL              = 6559,  -- You do not have enough gil.
        NOTHING_OUT_OF_ORDINARY          = 6568,  -- There is nothing out of the ordinary here.
        YOU_MUST_WAIT_ANOTHER_N_DAYS     = 6590,  -- You must wait another <number> [day/days] to perform that action.
        CARRIED_OVER_POINTS              = 6593,  -- You have carried over <number> login point[/s].
        LOGIN_CAMPAIGN_UNDERWAY          = 6594,  -- The [/January/February/March/April/May/June/July/August/September/October/November/December] <number> Login Campaign is currently underway!
        LOGIN_NUMBER                     = 6595,  -- In celebration of your most recent login (login no. <number>), we have provided you with <number> points! You currently have a total of <number> points.
        MEMBERS_LEVELS_ARE_RESTRICTED    = 6615,  -- Your party is unable to participate because certain members' levels are restricted.
        HOMEPOINT_SET                    = 6700,  -- Home point set!
        MOG_LOCKER_OFFSET                = 6818,  -- Your Mog Locker lease is valid until <timestamp>, kupo.
        GLYKE_SHOP_DIALOG                = 7001,  -- Can I help you?
        MEJUONE_SHOP_DIALOG              = 7002,  -- Welcome to the Chocobo Shop.
        VIETTES_SHOP_DIALOG              = 7003,  -- Welcome to Viette's Finest Weapons.
        DURABLE_SHIELDS_SHOP_DIALOG      = 7004,  -- Welcome to Durable Shields.
        MP_SHOP_DIALOG                   = 7005,  -- Welcome to M & P's Market.
        GUIDE_STONE                      = 7006,  -- Up: Ru'Lude Gardens Down: Lower Jeuno (facing Bastok)
        IT_READS_STAFF_ONLY              = 7008,  -- It reads, Staff Only.
        ITS_LOCKED                       = 7009,  -- It's locked.
        LEILLAINE_SHOP_DIALOG            = 7031,  -- Hello. Are you feeling all right?
        YOU_CAN_NOW_BECOME_A_BEASTMASTER = 7211,  -- You can now become a beastmaster.
        NO_ONES_HOME                     = 7214,  -- Looks like no one's home.
        WASTING_YOUR_TIME                = 7453,  -- Hah! You're wasting your time!
        WITHER_AND_DIE                   = 7461,  -- Just you watch them wither and die.
        YOU_ARE_GIVEN_THREE_SPRIGS       = 7738,  -- You are given three sprigs of <item>.
        CONQUEST                         = 7767,  -- You've earned conquest points!
        ITEM_DELIVERY_DIALOG             = 8100,  -- Delivering goods to residences everywhere!
        DECIMATION_LEARNED               = 8223,  -- You have learned the weapon skill Decimation!
        LEND_PRISHE_AMULET               = 8360,  -- You lend the <item> to Prishe.
        LUTO_HOW_TO_CHOOSE_WEAPON        = 9194,  -- <name>, I have a question for you. How do you go about choosing a weapon?
        LUTO_FELLOW_AT_WEAPON_STORE      = 9195,  -- I met <fellow> at the weapon store earlier, and he said that he always makes his decision after using the weapon or shield in real combat.
        LUTO_THEORY_MAKES_SENSE          = 9203,  -- While that does make sense in theory, I shudder to think how much gil you would go through if you couldn't make up your mind.
        LUTO_LEND_SPARE_WEAPONS          = 9204,  -- Here's an idea. If you have any spare weapons lying arrround, why don't you lend them to [him/her]?
        LUTO_BEGINNERS_GEAR              = 9205,  -- But rrrather than just handing over some expensive axe or jeweled dagger, why not start with some beginner's gear for prrractice?
        LUTO_LEAVE_WEAPON_WITH_ME        = 9206,  -- If you leave the weapon with me, I'll be happy to make sure it gets to [him/her].
        LUTO_TRUST_ME                    = 9207,  -- You can trrrust me! I'm only interested in trrreasure. The weapon will get to [him/her].
        LUTO_FELLOW_WANTS_UPGRADE        = 9208,  -- Hi, <name>. <fellow> told me he was thinking about upgrading his weapon.
        LUTO_STILL_CONFUSED              = 9216,  -- I still sensed some serrrious confusion, though.
        LUTO_LEAVE_NEW_WEAPON            = 9217,  -- Why don't you help [him/her] out and leave a new weapon or shield with me?
        LUTO_GIVE_WEAPON                 = 9218,  -- You want to give <item> to <fellow>? Okay, I'll make sure he gets your gift.
        LUTO_CANT_USE_SHIELD             = 9226,  -- Your friend can't use a shield with [his/her] current equipment.
        LUTO_NOTHING_AT_THE_MOMENT       = 9229,  -- Hmmm. Nothing at the moment. Check back with me again later.
        YOU_OBTAIN_ITEM                  = 11204, -- You obtain <item>!
        FINBARR_TRADE_TICKET_AND_CARDS   = 11748, -- When you're ready, trade your ticket and both of the chocobo's chococards to me.
        UNLOCK_DANCER                    = 11863, -- You can now become a dancer!
    },
    mob =
    {
    },
    npc =
    {
        MAPITOTO = GetFirstID('Mapitoto'),
    },
}

return zones[xi.zone.UPPER_JEUNO]
