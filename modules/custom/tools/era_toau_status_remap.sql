-- ERA Custom: run once by hand after importing era characters AND running dbtool
-- (needs the 1050 byte mission blobs). Not listed in init.txt.
--
-- Era kept Treasures of Aht Urhgan progress in AhtUrganStatus; LSB keeps it in the ToAU mission
-- status (bytes 283-286 of the mission blob). Mission IDs are the same in both.
--   President Salaheem  era 1 -> 0, 2 -> 1
--   Knight of Gold      era 1 -> 2, 2 -> 3, 3 -> 4
--   Lost Kingdom        era 3 -> 2
--   Guests of the Empire era 1 -> 2
--   Westerly Winds, Royal Puppeteer, The Black Coffin, Teahouse Tumult, Shield of Diplomacy,
--   Shades of Vengeance, Gaze of the Saboteur, Path of Darkness: same number
-- Immortal Sentries players at status 0 without the Supplies Package get it back, and players who
-- claimed their Coronation ring (era TOAU_RINGTIME) have Mission[4][45]Ring set, so the palace door
-- won't offer another. Owning a ring isn't enough: Jalzahn's Ring also comes from the mentor shop.
-- Then the era ToAU vars are deleted. Safe to re-run.

DROP TABLE IF EXISTS `era_toau_import`;

CREATE TABLE `era_toau_import` AS
SELECT
    `c`.`charid`,
    ORD(SUBSTRING(`c`.`missions`, 281, 1)) + 256 * ORD(SUBSTRING(`c`.`missions`, 282, 1)) AS `cur`,
    COALESCE(`v`.`value`, 0) AS `st`
FROM `chars` AS `c`
LEFT JOIN `char_vars` AS `v` ON `v`.`charid` = `c`.`charid` AND `v`.`varname` = 'AhtUrganStatus'
WHERE LENGTH(`c`.`missions`) = 1050
  AND EXISTS (SELECT 1 FROM `char_vars` WHERE `varname` = 'AhtUrganStatus');

UPDATE `chars` AS `c`
JOIN (
    SELECT `charid`,
        CASE
            WHEN `cur` = 2 THEN IF(`st` = 2, 1, 0)
            WHEN `cur` = 3 THEN CASE `st` WHEN 1 THEN 2 WHEN 2 THEN 3 WHEN 3 THEN 4 ELSE 0 END
            WHEN `cur` = 12 THEN IF(`st` = 3, 2, `st`)
            WHEN `cur` = 16 THEN IF(`st` >= 1, 2, 0)
            WHEN `cur` IN (6, 11, 14, 19, 21, 30, 35, 41) THEN `st`
            ELSE 0
        END AS `newStatus`
    FROM `era_toau_import`
) AS `s` ON `s`.`charid` = `c`.`charid`
SET `c`.`missions` = CONCAT(LEFT(`c`.`missions`, 284), CHAR(`s`.`newStatus`), SUBSTRING(`c`.`missions`, 286))
WHERE `s`.`newStatus` > 0
  AND SUBSTRING(`c`.`missions`, 283, 4) = 0x00000000;

UPDATE `chars` AS `c`
JOIN `era_toau_import` AS `e` ON `e`.`charid` = `c`.`charid`
SET `c`.`keyitems` = CONCAT(
    LEFT(`c`.`keyitems`, 160),
    CHAR(ORD(SUBSTRING(`c`.`keyitems`, 161, 1)) | 128),
    SUBSTRING(`c`.`keyitems`, 162)
)
WHERE `e`.`cur` = 1 AND `e`.`st` = 0
  AND LENGTH(`c`.`keyitems`) >= 161
  AND (ORD(SUBSTRING(`c`.`keyitems`, 161, 1)) & 128) = 0;

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `v`.`charid`, 'Mission[4][45]Ring', COALESCE(MIN(`i`.`itemId`), 15807), 0
FROM `char_vars` AS `v`
LEFT JOIN `char_inventory` AS `i` ON `i`.`charid` = `v`.`charid` AND `i`.`itemId` IN (15807, 15808, 15809)
WHERE `v`.`varname` = 'TOAU_RINGTIME'
GROUP BY `v`.`charid`;

DELETE FROM `char_vars` WHERE `varname` IN (
    'AhtUrganStatus', 'TOAUM3_STARTDAY', 'TOAUM11_STARTDAY', 'TOAUM18_STARTDAY', 'TOAUM23_STARTDAY',
    'TOAUM24_STARTDAY', 'TOAUM38_STARTDAY', 'TOAUM31_PERMITDAY', 'TOAU_RINGTIME', 'TOAU_RINGRECV'
);

DROP TABLE `era_toau_import`;
