-- Era Custom Stats on mythics

-- Terpsichore
REPLACE INTO item_mods VALUES (18989, 8, 7);       -- STR: 7
REPLACE INTO item_mods VALUES (18989, 9, 7);       -- DEX: 7
REPLACE INTO item_mods VALUES (18989, 14, 7);      -- CHR: 7
REPLACE INTO item_mods VALUES (18989, 23, 15);     -- ATT: 15
REPLACE INTO item_mods VALUES (18989, 415, 10);    -- SAMBA_DOUBLE_DAMAGE: 10
REPLACE INTO item_mods VALUES (18989, 490, 60);    -- SAMBA_DURATION: 60
REPLACE INTO item_mods VALUES (18989, 1077, -50);  -- STEP_TP_CONSUMED: -50
UPDATE item_weapon SET dmg = 36 WHERE itemId = 18989;

-- Tupsimati
REPLACE INTO item_mods VALUES (18990, 336, 30);    -- LIGHT_ARTS_SKILL: 30
REPLACE INTO item_mods VALUES (18990, 337, 30);    -- DARK_ARTS_SKILL: 30
REPLACE INTO item_mods VALUES (18990, 489, -5);    -- GRIMOIRE_SPELLCASTING: -5
REPLACE INTO item_mods VALUES (18990, 902, 200);   -- OCCULT_ACUMEN: 200
UPDATE item_weapon SET dmg = 72 WHERE itemId = 18990;

-- Conqueror
REPLACE INTO item_mods VALUES (18991, 23, 15);     -- ATT: 15
UPDATE item_weapon SET dmg = 103 WHERE itemId = 18991;

-- Glanzfaust
REPLACE INTO item_mods VALUES (18992, 25, 15);     -- ACC: 15
REPLACE INTO item_mods VALUES (18992, 292, 15);    -- KICK_ATTACK_RATE: 15
REPLACE INTO item_mods VALUES (18992, 386, 20);    -- KICK_DMG: 20
REPLACE INTO item_mods VALUES (18992, 482, 20);    -- EXTRA_KICK_ATTACK: 20
UPDATE item_weapon SET dmg = 25 WHERE itemId = 18992;

-- Yagrush
REPLACE INTO item_mods VALUES (18993, 30, 30);     -- MACC: 30
REPLACE INTO item_mods VALUES (18993, 296, 25);    -- CONSERVE_MP: 25
REPLACE INTO item_mods VALUES (18993, 310, 20);    -- ENHANCES_CURSNA: 20
REPLACE INTO item_mods VALUES (18993, 910, 2);     -- DIVINE_BENISON: 2
UPDATE item_weapon SET dmg = 48 WHERE itemId = 18993;

-- Laevateinn
REPLACE INTO item_mods VALUES (18994, 28, 30);     -- MATT: 30
REPLACE INTO item_mods VALUES (18994, 30, 30);     -- MACC: 30
REPLACE INTO item_mods VALUES (18994, 116, 20);    -- DARK: 20
REPLACE INTO item_mods VALUES (18994, 530, 3);     -- NO_SPELL_MP_DEPLETION: 3
REPLACE INTO item_mods VALUES (18994, 566, 15);    -- IRIDESCENCE: 15
REPLACE INTO item_mods VALUES (18994, 902, 200);   -- OCCULT_ACUMEN: 200
UPDATE item_weapon SET dmg = 72 WHERE itemId = 18994;

-- Murgleis
REPLACE INTO item_mods VALUES (18995, 25, 15);     -- ACC: 15
REPLACE INTO item_mods VALUES (18995, 30, 30);     -- MACC: 30
REPLACE INTO item_mods VALUES (18995, 432, 15);    -- ENSPELL_DMG_BONUS: 15
REPLACE INTO item_mods VALUES (18995, 890, 15);    -- ENH_MAGIC_DURATION: 15
UPDATE item_weapon SET dmg = 45 WHERE itemId = 18995;

-- Vajra
REPLACE INTO item_mods VALUES (18996, 25, 15);     -- ACC: 15
REPLACE INTO item_mods VALUES (18996, 303, 2);     -- TREASURE_HUNTER: 2
UPDATE item_weapon SET dmg = 36 WHERE itemId = 18996;

-- Burtgang
REPLACE INTO item_mods VALUES (18997, 25, 15);     -- ACC: 15
REPLACE INTO item_mods VALUES (18997, 516, 10);    -- ABSORB_DMG_TO_MP: 10
REPLACE INTO item_mods VALUES (18997, 615, 15);    -- WSDMG_ATONEMENT: 15
REPLACE INTO item_mods VALUES (18997, 2000, 310);  -- ADDS_SPELL: Enlight
UPDATE item_weapon SET dmg = 51 WHERE itemId = 18997;

-- Liberator
REPLACE INTO item_mods VALUES (18998, 30, 30);     -- MACC: 30
REPLACE INTO item_mods VALUES (18998, 315, 25);    -- ENH_DRAIN_ASPIR: 25
REPLACE INTO item_mods VALUES (18998, 369, 1);     -- REFRESH: 1
REPLACE INTO item_mods VALUES (18998, 998, 10);    -- DREAD_SPIKES_EFFECT: 10
REPLACE INTO item_mods VALUES (18998, 1071, -90);  -- DARK_MAGIC_CAST: -90
REPLACE INTO item_mods VALUES (18998, 2000, 311);  -- ADDS_SPELL: Endark
UPDATE item_weapon SET dmg = 103 WHERE itemId = 18998;

-- Aymur
REPLACE INTO item_mods VALUES (18999, 25, 15);     -- ACC: 15
UPDATE item_weapon SET dmg = 55 WHERE itemId = 18999;

-- Carnwenhan
REPLACE INTO item_mods VALUES (19000, 30, 30);     -- MACC: 30
REPLACE INTO item_mods VALUES (19000, 454, 35);    -- SONG_DURATION_BONUS: 35
REPLACE INTO item_mods VALUES (19000, 455, -8);    -- SONG_SPELLCASTING_TIME: -8
UPDATE item_weapon SET dmg = 34 WHERE itemId = 19000;

-- Gastraphetes
REPLACE INTO item_mods VALUES (19001, 24, 15);     -- RATT: 15
REPLACE INTO item_mods VALUES (19001, 26, 15);     -- RACC: 15
REPLACE INTO item_mods VALUES (19001, 28, 15);     -- MATT: 15
REPLACE INTO item_mods VALUES (19001, 30, 20);     -- MACC: 20
UPDATE item_weapon SET dmg = 56 WHERE itemId = 19001;

-- Kogarasumaru
REPLACE INTO item_mods VALUES (19002, 23, 15);     -- ATT: 15
REPLACE INTO item_mods VALUES (19002, 163, -500);  -- DMGMAGIC: -5%
REPLACE INTO item_mods VALUES (19002, 306, 100);   -- ZANSHIN: 100
REPLACE INTO item_mods VALUES (19002, 508, 20);    -- THIRD_EYE_COUNTER_RATE: 20
UPDATE item_weapon SET dmg = 91 WHERE itemId = 19002;

-- Nagi
DELETE FROM item_mods WHERE itemId = 19003 AND modId IN (27, 30);
REPLACE INTO item_mods VALUES (19003, 25, 15);     -- ACC: 15
REPLACE INTO item_mods VALUES (19003, 911, 10);    -- DAKEN: 10
UPDATE item_weapon SET dmg = 42 WHERE itemId = 19003;

-- Ryunohige
REPLACE INTO item_mods VALUES (19004, 23, 15);     -- ATT: 15
REPLACE INTO item_mods VALUES (19004, 362, 10);    -- JUMP_ATT_BONUS: 10
REPLACE INTO item_mods VALUES (19004, 402, 20);    -- WYVERN_BREATH: 20
REPLACE INTO item_mods VALUES (19004, 986, 20);    -- WYVERN_BREATH_MACC: 20
UPDATE item_weapon SET dmg = 101 WHERE itemId = 19004;

-- Nirvana
REPLACE INTO item_mods VALUES (19005, 369, 1);         -- REFRESH: 1
REPLACE INTO item_mods_pet VALUES (19005, 30, 20, 1);  -- Avatar: MACC: 20
REPLACE INTO item_mods_pet VALUES (19005, 368, 20, 1); -- Avatar: REGAIN: 20
UPDATE item_weapon SET dmg = 72 WHERE itemId = 19005;

-- Tizona
REPLACE INTO item_mods VALUES (19006, 30, 30);     -- MACC: 30
REPLACE INTO item_mods VALUES (19006, 175, 1000);  -- SKILLCHAINDMG: 10%
REPLACE INTO item_mods VALUES (19006, 1075, 10);   -- BREATH_DMG_DEALT: 10
REPLACE INTO item_mods VALUES (19006, 1147, -10);  -- BLUE_MAGIC_RECAST: -10
UPDATE item_weapon SET dmg = 47 WHERE itemId = 19006;

-- Death Penalty
REPLACE INTO item_mods VALUES (19007, 26, 15);     -- RACC: 15
REPLACE INTO item_mods VALUES (19007, 28, 15);     -- MATT: 15
REPLACE INTO item_mods VALUES (19007, 30, 15);     -- MACC: 15
REPLACE INTO item_mods VALUES (19007, 365, 10);    -- SNAPSHOT: 10
REPLACE INTO item_mods VALUES (19007, 881, 3);     -- PHANTOM_ROLL: 3
UPDATE item_weapon SET dmg = 45 WHERE itemId = 19007;

-- Kenkonken
REPLACE INTO item_mods VALUES (19008, 25, 15);     -- ACC: 15
REPLACE INTO item_mods VALUES (19008, 101, 10);    -- AUTO_MELEE_SKILL: 10
REPLACE INTO item_mods VALUES (19008, 102, 10);    -- AUTO_RANGED_SKILL: 10
REPLACE INTO item_mods VALUES (19008, 103, 10);    -- AUTO_MAGIC_SKILL: 10
REPLACE INTO item_mods VALUES (19008, 165, 6);     -- CRITHITRATE: 6
UPDATE item_weapon SET dmg = 22 WHERE itemId = 19008;

-- Enlight / Endark
UPDATE spell_list SET content_tag = NULL WHERE spellid IN (310, 311);
