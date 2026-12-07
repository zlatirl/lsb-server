-- ERA Custom: run once by hand after importing era characters AND running dbtool
-- (needs the 1050 byte mission blobs and LSB CoP mission IDs). Not listed in init.txt.
--
-- Era kept Chains of Promathia progress in PromathiaStatus and side vars; LSB keeps it in
-- Mission[6][<id>]* char vars plus the CoP status nibbles in the mission blob.
--   Mission[6][<id>]Status / Option / LProg / CProg / firstRing <- PromathiaStatus and side vars
--   blob nibbles (Road Forks, Three Paths, Calm Before the Storm, Garden of Antiquity)
--   Reliquiarium Key for Secrets of Worship chars who already killed Mariselle
--   chars parked on Emptiness Bleeds (758, a log heading) move to Garden of Antiquity (800)
-- Then the era CoP vars are deleted. Safe to re-run: existing LSB vars are never overwritten.

DROP TABLE IF EXISTS `era_cop_import`;

CREATE TABLE `era_cop_import` AS
SELECT
    `c`.`charid`,
    ORD(SUBSTRING(`c`.`missions`, 421, 1)) + 256 * ORD(SUBSTRING(`c`.`missions`, 422, 1)) AS `cur`,
    COALESCE((ORD(SUBSTRING(`c`.`keyitems`, 137, 1)) & 64) > 0, 0) AS `reliquiariumKey`,
    COALESCE((ORD(SUBSTRING(`c`.`keyitems`, 140, 1)) & 16) > 0, 0) AS `psoxjaPass`,
    COALESCE((ORD(SUBSTRING(`c`.`keyitems`, 141, 1)) & 32) > 0, 0) AS `delkfuttDevice`,
    COALESCE(`v`.`st`, 0)              AS `st`,
    COALESCE(`v`.`vowsDone`, 0)        AS `vowsDone`,
    COALESCE(`v`.`emeraldWaters`, 0)   AS `emeraldWaters`,
    COALESCE(`v`.`memoriesMaiden`, 0)  AS `memoriesMaiden`,
    COALESCE(`v`.`louverancePath`, 0)  AS `louverancePath`,
    COALESCE(`v`.`tenzenPath`, 0)      AS `tenzenPath`,
    COALESCE(`v`.`ulmiaPath`, 0)       AS `ulmiaPath`,
    COALESCE(`v`.`aglaia`, 0)          AS `aglaia`,
    COALESCE(`v`.`euphrosyne`, 0)      AS `euphrosyne`,
    COALESCE(`v`.`thalia`, 0)          AS `thalia`,
    COALESCE(`v`.`boggelmann`, 0)      AS `boggelmann`,
    COALESCE(`v`.`cryptonberry`, 0)    AS `cryptonberry`,
    COALESCE(`v`.`dalham`, 0)          AS `dalham`,
    COALESCE(`v`.`southTower`, 0)      AS `southTower`,
    COALESCE(`v`.`westTower`, 0)       AS `westTower`,
    COALESCE(`v`.`eastTower`, 0)       AS `eastTower`,
    COALESCE(`v`.`louveranceStory`, 0) AS `louveranceStory`,
    COALESCE(`v`.`taruStory`, 0)       AS `taruStory`,
    COALESCE(`v`.`shikareesStory`, 0)  AS `shikareesStory`,
    COALESCE(`v`.`jabbosStory`, 0)     AS `jabbosStory`,
    COALESCE(`v`.`tenzenStory`, 0)     AS `tenzenStory`,
    COALESCE(`v`.`ringsTaken`, 0)      AS `ringsTaken`
FROM `chars` AS `c`
LEFT JOIN (
    SELECT
        `charid`,
        MAX(CASE WHEN `varname` = 'PromathiaStatus'             THEN `value` END) AS `st`,
        MAX(CASE WHEN `varname` = 'VowsDone'                    THEN `value` END) AS `vowsDone`,
        MAX(CASE WHEN `varname` = 'EMERALD_WATERS_Status'       THEN `value` END) AS `emeraldWaters`,
        MAX(CASE WHEN `varname` = 'MEMORIES_OF_A_MAIDEN_Status' THEN `value` END) AS `memoriesMaiden`,
        MAX(CASE WHEN `varname` = 'COP_Louverance_s_Path'       THEN `value` END) AS `louverancePath`,
        MAX(CASE WHEN `varname` = 'COP_Tenzen_s_Path'           THEN `value` END) AS `tenzenPath`,
        MAX(CASE WHEN `varname` = 'COP_Ulmia_s_Path'            THEN `value` END) AS `ulmiaPath`,
        MAX(CASE WHEN `varname` = 'Warder_Aglaia_KILL'          THEN `value` END) AS `aglaia`,
        MAX(CASE WHEN `varname` = 'Warder_Euphrosyne_KILL'      THEN `value` END) AS `euphrosyne`,
        MAX(CASE WHEN `varname` = 'Warder_Thalia_KILL'          THEN `value` END) AS `thalia`,
        MAX(CASE WHEN `varname` = 'COP_Boggelmann_KILL'         THEN `value` END) AS `boggelmann`,
        MAX(CASE WHEN `varname` = 'Cryptonberry_Executor_KILL'  THEN `value` END) AS `cryptonberry`,
        MAX(CASE WHEN `varname` = 'COP_Dalham_KILL'             THEN `value` END) AS `dalham`,
        MAX(CASE WHEN `varname` = '[SEA][AlTieu]SouthTowerCS'   THEN `value` END) AS `southTower`,
        MAX(CASE WHEN `varname` = '[SEA][AlTieu]WestTowerCS'    THEN `value` END) AS `westTower`,
        MAX(CASE WHEN `varname` = '[SEA][AlTieu]EastTowerCS'    THEN `value` END) AS `eastTower`,
        MAX(CASE WHEN `varname` = 'COP_louverance_story'        THEN `value` END) AS `louveranceStory`,
        MAX(CASE WHEN `varname` = 'COP_3-taru_story'            THEN `value` END) AS `taruStory`,
        MAX(CASE WHEN `varname` = 'COP_shikarees_story'         THEN `value` END) AS `shikareesStory`,
        MAX(CASE WHEN `varname` = 'COP_jabbos_story'            THEN `value` END) AS `jabbosStory`,
        MAX(CASE WHEN `varname` = 'COP_tenzen_story'            THEN `value` END) AS `tenzenStory`,
        MAX(CASE WHEN `varname` = 'COP-ringsTakenbr'            THEN `value` END) AS `ringsTaken`
    FROM `char_vars`
    WHERE `varname` IN (
        'PromathiaStatus', 'VowsDone', 'EMERALD_WATERS_Status', 'MEMORIES_OF_A_MAIDEN_Status',
        'COP_Louverance_s_Path', 'COP_Tenzen_s_Path', 'COP_Ulmia_s_Path',
        'Warder_Aglaia_KILL', 'Warder_Euphrosyne_KILL', 'Warder_Thalia_KILL',
        'COP_Boggelmann_KILL', 'Cryptonberry_Executor_KILL', 'COP_Dalham_KILL',
        '[SEA][AlTieu]SouthTowerCS', '[SEA][AlTieu]WestTowerCS', '[SEA][AlTieu]EastTowerCS',
        'COP_louverance_story', 'COP_3-taru_story', 'COP_shikarees_story', 'COP_jabbos_story', 'COP_tenzen_story',
        'COP-ringsTakenbr'
    )
    GROUP BY `charid`
) AS `v` ON `v`.`charid` = `c`.`charid`
WHERE LENGTH(`c`.`missions`) = 1050;

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `s`.`charid`, CONCAT('Mission[6][', `s`.`cur`, ']Status'), `s`.`newValue`, 0
FROM (
    SELECT
        `charid`,
        `cur`,
        CASE
            WHEN `cur` = 110 THEN IF(`st` = 0, 1, 2)
            WHEN `cur` IN (118, 128, 138, 218) THEN LEAST(`st`, 1)
            WHEN `cur` IN (228, 238, 248, 318, 368, 418, 438, 448, 578, 618, 638, 828) THEN `st`
            WHEN `cur` = 258 THEN CASE WHEN `st` >= 1 THEN 2 WHEN `vowsDone` = 1 THEN 0 ELSE 1 END
            WHEN `cur` = 358 THEN CASE `st` WHEN 0 THEN 0 WHEN 1 THEN IF(`psoxjaPass`, 3, 1) WHEN 2 THEN 4 ELSE 5 END
            WHEN `cur` = 428 THEN LEAST(`st`, 3)
            WHEN `cur` = 518 THEN IF(`st` <= 6, 0, `st` - 6)
            WHEN `cur` = 800 THEN CASE WHEN `st` <= 1 THEN 0 WHEN `st` = 2 THEN 1 ELSE 2 END
            WHEN `cur` = 818 THEN IF(`st` <= 1, 0, 1)
            WHEN `cur` = 840 THEN IF(`st` <= 2, `st`, `st` + 1)
            ELSE 0
        END AS `newValue`
    FROM `era_cop_import`
) AS `s`
WHERE `s`.`newValue` > 0;

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `s`.`charid`, CONCAT('Mission[6][', `s`.`cur`, ']', `s`.`varName`), `s`.`newValue`, 0
FROM (
    SELECT `charid`, `cur`, 'Option' AS `varName`,
        CASE `st` WHEN 2 THEN 1 WHEN 3 THEN 9 WHEN 4 THEN 11 WHEN 5 THEN 27 WHEN 6 THEN 31 ELSE IF(`st` >= 7, 63, 0) END AS `newValue`
    FROM `era_cop_import` WHERE `cur` = 518
    UNION ALL
    SELECT `charid`, `cur`, 'Option', IF(`tenzenPath` IN (6, 7) AND NOT `delkfuttDevice`, 1, 0)
    FROM `era_cop_import` WHERE `cur` = 530
    UNION ALL
    SELECT `charid`, `cur`, 'Option', (`aglaia` > 0) | ((`euphrosyne` > 0) << 1) | ((`thalia` > 0) << 2)
    FROM `era_cop_import` WHERE `cur` = 618 AND `st` = 1
    UNION ALL
    SELECT `charid`, `cur`, 'Option',
        31 - ((`louveranceStory` >= 3) | ((`taruStory` >= 2) << 1) | ((`shikareesStory` >= 1) << 2) | ((`jabbosStory` >= 1) << 3) | ((`tenzenStory` >= 1) << 4))
    FROM `era_cop_import` WHERE `cur` = 840 AND `st` = 3
    UNION ALL
    SELECT `charid`, `cur`, 'LProg', IF(`louveranceStory` IN (1, 2), `louveranceStory`, 0)
    FROM `era_cop_import` WHERE `cur` = 840 AND `st` = 3
    UNION ALL
    SELECT `charid`, `cur`, 'CProg', IF(`taruStory` = 1, 1, 0)
    FROM `era_cop_import` WHERE `cur` = 840 AND `st` = 3
    UNION ALL
    SELECT `charid`, `cur`, 'firstRing', IF(`ringsTaken` = 0, 1, 0)
    FROM `era_cop_import` WHERE `cur` = 840 AND `st` >= 5
) AS `s`
WHERE `s`.`newValue` > 0;

UPDATE `chars` AS `c`
JOIN (
    SELECT
        `charid`,
        `ulmia`                       AS `b423`,
        `cid` | (`rubious` << 4)      AS `b424`,
        `sandoria` | (`windurst` << 4) AS `b425`,
        `louverance` | (`tenzen` << 4) AS `b426`
    FROM (
        SELECT
            `charid`,
            CASE
                WHEN `cur` > 325 THEN 14
                WHEN `cur` = 325 THEN CASE `emeraldWaters` WHEN 2 THEN 1 WHEN 3 THEN 2 WHEN 4 THEN 5 WHEN 5 THEN 5 WHEN 6 THEN 9 WHEN 7 THEN 14 ELSE 0 END
                ELSE 0
            END AS `sandoria`,
            CASE
                WHEN `cur` > 325 THEN 14
                WHEN `cur` = 325 THEN CASE `memoriesMaiden`
                    WHEN 2 THEN 1 WHEN 3 THEN 2 WHEN 4 THEN 3 WHEN 5 THEN 5 WHEN 6 THEN 6 WHEN 7 THEN 8
                    WHEN 8 THEN 8 WHEN 9 THEN 9 WHEN 10 THEN 11 WHEN 11 THEN 12 WHEN 12 THEN 14 ELSE 0 END
                ELSE 0
            END AS `windurst`,
            CASE
                WHEN `cur` > 530 THEN 14
                WHEN `cur` = 530 THEN CASE `louverancePath`
                    WHEN 1 THEN 2 WHEN 2 THEN 3 WHEN 3 THEN 6 WHEN 4 THEN 6 WHEN 5 THEN 8 WHEN 6 THEN 9
                    WHEN 7 THEN 11 WHEN 8 THEN 11 WHEN 9 THEN 12 WHEN 10 THEN 14 ELSE 0 END
                ELSE 0
            END AS `louverance`,
            CASE
                WHEN `cur` > 530 THEN 14
                WHEN `cur` = 530 THEN CASE `tenzenPath`
                    WHEN 1 THEN 2 WHEN 2 THEN 3 WHEN 3 THEN 5 WHEN 4 THEN 6 WHEN 5 THEN 6
                    WHEN 6 THEN IF(`delkfuttDevice`, 8, 6) WHEN 7 THEN IF(`delkfuttDevice`, 8, 6)
                    WHEN 8 THEN 9 WHEN 9 THEN 11 WHEN 10 THEN 12 WHEN 11 THEN 14 ELSE 0 END
                ELSE 0
            END AS `tenzen`,
            CASE
                WHEN `cur` > 530 THEN 14
                WHEN `cur` = 530 THEN CASE `ulmiaPath`
                    WHEN 1 THEN 2 WHEN 2 THEN 3 WHEN 3 THEN 4 WHEN 4 THEN 6 WHEN 5 THEN 7 WHEN 6 THEN 8
                    WHEN 7 THEN 9 WHEN 8 THEN 14 ELSE 0 END
                ELSE 0
            END AS `ulmia`,
            CASE
                WHEN `cur` > 800 THEN 15
                WHEN `cur` = 800 THEN 7 | IF(`st` >= 3 OR (`st` = 2 AND `southTower` > 0), 8, 0)
                WHEN `cur` > 738 THEN 7
                WHEN `cur` = 738 THEN (`boggelmann` = 2) | ((`cryptonberry` = 2) << 1) | ((`dalham` = 2) << 2)
                ELSE 0
            END AS `cid`,
            CASE
                WHEN `cur` > 800 THEN 3
                WHEN `cur` = 800 AND `st` >= 3 THEN 3
                WHEN `cur` = 800 AND `st` = 2 THEN (`eastTower` > 0) | ((`westTower` > 0) << 1)
                ELSE 0
            END AS `rubious`
        FROM `era_cop_import`
        WHERE `cur` BETWEEN 325 AND 850
    ) AS `n`
) AS `s` ON `s`.`charid` = `c`.`charid`
SET `c`.`missions` = CONCAT(
    LEFT(`c`.`missions`, 422),
    CHAR(ORD(SUBSTRING(`c`.`missions`, 423, 1)) | `s`.`b423`),
    CHAR(ORD(SUBSTRING(`c`.`missions`, 424, 1)) | `s`.`b424`),
    CHAR(ORD(SUBSTRING(`c`.`missions`, 425, 1)) | `s`.`b425`),
    CHAR(ORD(SUBSTRING(`c`.`missions`, 426, 1)) | `s`.`b426`),
    SUBSTRING(`c`.`missions`, 427)
)
WHERE (`s`.`b423` | `s`.`b424` | `s`.`b425` | `s`.`b426`) > 0;

UPDATE `chars` AS `c`
JOIN `era_cop_import` AS `e` ON `e`.`charid` = `c`.`charid`
SET `c`.`keyitems` = CONCAT(
    LEFT(`c`.`keyitems`, 136),
    CHAR(ORD(SUBSTRING(`c`.`keyitems`, 137, 1)) | 64),
    SUBSTRING(`c`.`keyitems`, 138)
)
WHERE `e`.`cur` = 428 AND `e`.`st` = 4 AND NOT `e`.`reliquiariumKey` AND LENGTH(`c`.`keyitems`) >= 137;

UPDATE `chars` AS `c`
JOIN `era_cop_import` AS `e` ON `e`.`charid` = `c`.`charid`
SET `c`.`missions` = CONCAT(LEFT(`c`.`missions`, 420), CHAR(32), CHAR(3), SUBSTRING(`c`.`missions`, 423))
WHERE `e`.`cur` = 758;

DELETE FROM `char_vars` WHERE `varname` IN (
    'PromathiaStatus', 'COP1', 'VowsDone', 'EMERALD_WATERS_Status', 'MEMORIES_OF_A_MAIDEN_Status',
    'COP_Louverance_s_Path', 'COP_Tenzen_s_Path', 'COP_Ulmia_s_Path',
    'Warder_Aglaia_KILL', 'Warder_Euphrosyne_KILL', 'Warder_Thalia_KILL',
    'COP_Boggelmann_KILL', 'Cryptonberry_Executor_KILL', 'COP_Dalham_KILL',
    '[SEA][AlTieu]SouthTower', '[SEA][AlTieu]WestTower', '[SEA][AlTieu]EastTower',
    '[SEA][AlTieu]SouthTowerCS', '[SEA][AlTieu]WestTowerCS', '[SEA][AlTieu]EastTowerCS',
    'COP_louverance_story', 'COP_3-taru_story', 'COP_shikarees_story', 'COP_jabbos_story', 'COP_tenzen_story',
    'COP-ringsTakenbr', 'COP-lastRingday', 'Promathia_kill_day', 'Promathia_CID_timer', 'LioumereKilled',
    'COP_optional_CS_Anoki', 'COP_optional_CS_chasalvigne', 'COP_optional_CS_Despachaire'
);

DROP TABLE `era_cop_import`;
