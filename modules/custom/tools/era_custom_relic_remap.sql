-- ERA Custom: run once by hand after importing era characters. Not listed in init.txt.
--
-- Era's Pacomart handed out Magian weapons as custom relics. On LSB the custom relics are
-- non-Magian items, so this swaps every copy a character owns for the new item.
-- Safe to re-run: once the old IDs are gone it changes nothing.
--
-- era item              -> LSB item
--   19337 Side-sword    -> 18897 Isador (BLU)

UPDATE `char_inventory` SET `itemId` = 18897 WHERE `itemId` = 19337;
