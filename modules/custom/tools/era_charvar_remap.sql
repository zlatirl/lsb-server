-- ERA Custom: run once by hand after importing era characters. Not listed in init.txt.
--
-- Renames era character variables to the names LSB scripts read.
-- Safe to re-run: once the era names are gone it changes nothing.
--
-- era name                      -> LSB name
--   theCompetitionFishCountVar  -> carpsTraded (The Competition / The Rivalry)
--   SafekeepingVigil            -> [Mythic]Job (vigil weapon held by Abquhbah)
--   StoredAlexandrite           -> Quest[6][71]Alexandrite (Duties, Tasks, and Deeds)
--   DutiesTasksAndDeedsProgress -> Quest[6][71]Prog
--   FinishedAssaultMemoires     -> Quest[6][71]Memoires
--   ZasshalWyrmseekerCS         -> Quest[6][71]Zasshal
--   ComingFullCircleProgress    -> Quest[6][73]Prog (Coming Full Circle)
--   NM_Patern                   -> NM_Pattern (Explorer Moogle NM Hunt)
--   misspelled weaponskill donation flags -> the names martial_mastery.lua reads (wsexenterator...)
--   LAST_IMPERIAL_TAG           -> tagDrawTime (assault tag restock timer, chars under 7 tags)
--   LAST_PERMIT                 -> [Salvage]ZasshalIntro + [Salvage]NextPermit (returning permit buyers)
--   NyzulPreferredItems         -> [Nyzul]preferredItems (same bit layout)
--   Assault_Failed, Nyzul_Failed -> AssaultFailed, also set for chars mid-run with no orders so Rytaal closes
--                                  the assault. Unreported Assault_Failed pays era's 100 points here.
--
-- Deleted, not renamed:
--   EinherjarIntro (era 1 = seen, LSB 1 = not seen; deleting is how LSB stores seen. Era chars only)
--   AssaultComplete with no current assault, AssaultCap

INSERT INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `src`.`charid`, 'carpsTraded', `src`.`eraValue`, `src`.`eraExpiry`
FROM (
    SELECT `charid`, `value` AS `eraValue`, `expiry` AS `eraExpiry`
    FROM `char_vars`
    WHERE `varname` = 'theCompetitionFishCountVar'
) AS `src`
ON DUPLICATE KEY UPDATE `value` = GREATEST(`value`, `src`.`eraValue`);

DELETE FROM `char_vars` WHERE `varname` = 'theCompetitionFishCountVar';

INSERT INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `src`.`charid`, `src`.`lsbName`, `src`.`eraValue`, `src`.`eraExpiry`
FROM (
    SELECT `cv`.`charid`, `remap`.`lsbName`, `cv`.`value` AS `eraValue`, `cv`.`expiry` AS `eraExpiry`
    FROM `char_vars` AS `cv`
    JOIN (
        SELECT 'SafekeepingVigil'            AS `eraName`, '[Mythic]Job'              AS `lsbName` UNION ALL
        SELECT 'StoredAlexandrite',                        'Quest[6][71]Alexandrite'                UNION ALL
        SELECT 'DutiesTasksAndDeedsProgress',              'Quest[6][71]Prog'                       UNION ALL
        SELECT 'FinishedAssaultMemoires',                  'Quest[6][71]Memoires'                   UNION ALL
        SELECT 'ZasshalWyrmseekerCS',                      'Quest[6][71]Zasshal'                    UNION ALL
        SELECT 'ComingFullCircleProgress',                 'Quest[6][73]Prog'                       UNION ALL
        SELECT 'NM_Patern',                                'NM_Pattern'                             UNION ALL
        SELECT 'NyzulPreferredItems',                      '[Nyzul]preferredItems'
    ) AS `remap` ON `remap`.`eraName` = `cv`.`varname`
) AS `src`
ON DUPLICATE KEY UPDATE `value` = `src`.`eraValue`;

DELETE FROM `char_vars` WHERE `varname` IN (
    'SafekeepingVigil',
    'StoredAlexandrite',
    'DutiesTasksAndDeedsProgress',
    'FinishedAssaultMemoires',
    'ZasshalWyrmseekerCS',
    'ComingFullCircleProgress',
    'NM_Patern',
    'NyzulPreferredItems'
);

INSERT INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `src`.`charid`, `src`.`lsbName`, `src`.`eraValue`, 0
FROM (
    SELECT `cv`.`charid`, `remap`.`lsbName`, `cv`.`value` AS `eraValue`
    FROM `char_vars` AS `cv`
    JOIN (
        SELECT 'wsextenterator'     AS `eraName`, 'wsexenterator'     AS `lsbName` UNION ALL
        SELECT 'wsexentrator',                    'wsexenterator'                  UNION ALL
        SELECT 'wsextenerator',                   'wsexenterator'                  UNION ALL
        SELECT 'wstachishouha',                   'wstachishoha'                   UNION ALL
        SELECT 'wstachi:shoha',                   'wstachishoha'                   UNION ALL
        SELECT 'wsblade:shun',                    'wsbladeshun'                    UNION ALL
        SELECT 'bladeshun',                       'wsbladeshun'                    UNION ALL
        SELECT 'wsscloudsplitter',                'wscloudsplitter'                UNION ALL
        SELECT 'wsjishnusraidaince',              'wsjishnusradiance'              UNION ALL
        SELECT 'wsjishnusrariance',               'wsjishnusradiance'              UNION ALL
        SELECT 'wsvishnusradiance',               'wsjishnusradiance'              UNION ALL
        SELECT 'jisnushradiance',                 'wsjishnusradiance'              UNION ALL
        SELECT 'wsmykyr',                         'wsmyrkr'                        UNION ALL
        SELECT 'wsrealmrazor',                    'wsrealmrazer'                   UNION ALL
        SELECT 'wsrequ',                          'wsrequiescat'                   UNION ALL
        SELECT 'wsresolustion',                   'wsresolution'                   UNION ALL
        SELECT 'wsvictorysmit',                   'wsvictorysmite'                 UNION ALL
        SELECT 'wsshinjinspiral',                 'wsvictorysmite'                 UNION ALL
        SELECT 'wsentr',                          'wsentropy'                      UNION ALL
        SELECT 'wspack1',                         'wspack'
    ) AS `remap` ON `remap`.`eraName` = `cv`.`varname`
) AS `src`
ON DUPLICATE KEY UPDATE `value` = GREATEST(`value`, `src`.`eraValue`);

DELETE FROM `char_vars` WHERE `varname` IN (
    'wsextenterator', 'wsexentrator', 'wsextenerator', 'wstachishouha', 'wstachi:shoha', 'wsblade:shun',
    'bladeshun', 'wsscloudsplitter', 'wsjishnusraidaince', 'wsjishnusrariance', 'wsvishnusradiance',
    'jisnushradiance', 'wsmykyr', 'wsrealmrazor', 'wsrequ', 'wsresolustion', 'wsvictorysmit',
    'wsshinjinspiral', 'wsentr', 'wspack1'
);

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `p`.`charid`, 'tagDrawTime', COALESCE(`v`.`value`, 1), 0
FROM `char_points` AS `p`
LEFT JOIN `char_vars` AS `v` ON `v`.`charid` = `p`.`charid` AND `v`.`varname` = 'LAST_IMPERIAL_TAG'
WHERE `p`.`id_tags` < 7
  AND (`p`.`id_tags` > 0 OR `v`.`charid` IS NOT NULL)
  AND EXISTS (SELECT 1 FROM `char_vars` WHERE `varname` = 'LAST_IMPERIAL_TAG');

DELETE FROM `char_vars` WHERE `varname` = 'LAST_IMPERIAL_TAG';

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `charid`, '[Salvage]ZasshalIntro', 1, 0
FROM `char_vars`
WHERE `varname` = 'LAST_PERMIT';

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `charid`, '[Salvage]NextPermit', 1, 0
FROM `char_vars`
WHERE `varname` = 'LAST_PERMIT';

DELETE FROM `char_vars` WHERE `varname` = 'LAST_PERMIT';

DELETE FROM `char_vars` WHERE `varname` = 'EinherjarIntro';

DROP TABLE IF EXISTS `era_assault_import`;

CREATE TABLE `era_assault_import` AS
SELECT
    `c`.`charid`,
    ORD(SUBSTRING(`c`.`assault`, 1, 1)) + 256 * ORD(SUBSTRING(`c`.`assault`, 2, 1)) AS `cur`,
    COALESCE((ORD(SUBSTRING(`c`.`keyitems`, 160, 1)) & 124) <> 0 OR (ORD(SUBSTRING(`c`.`keyitems`, 174, 1)) & 64) <> 0, 0) AS `hasOrders`,
    `ac`.`charid` IS NOT NULL AS `isComplete`,
    `nf`.`charid` IS NOT NULL AS `nyzulFailed`,
    COALESCE(`af`.`value`, 0) AS `failArea`
FROM `chars` AS `c`
LEFT JOIN `char_vars` AS `ac` ON `ac`.`charid` = `c`.`charid` AND `ac`.`varname` = 'AssaultComplete'
LEFT JOIN `char_vars` AS `nf` ON `nf`.`charid` = `c`.`charid` AND `nf`.`varname` = 'Nyzul_Failed'
LEFT JOIN `char_vars` AS `af` ON `af`.`charid` = `c`.`charid` AND `af`.`varname` = 'Assault_Failed'
WHERE LENGTH(`c`.`assault`) = 130
  AND EXISTS (SELECT 1 FROM `char_vars` WHERE `varname` IN ('Assault_Failed', 'Nyzul_Failed'));

UPDATE `char_points` AS `p`
JOIN `era_assault_import` AS `a` ON `a`.`charid` = `p`.`charid`
SET
    `p`.`leujaoam_assault_point` = `p`.`leujaoam_assault_point` + IF(`a`.`failArea` = 1, 100, 0),
    `p`.`mamool_assault_point`   = `p`.`mamool_assault_point`   + IF(`a`.`failArea` = 2, 100, 0),
    `p`.`lebros_assault_point`   = `p`.`lebros_assault_point`   + IF(`a`.`failArea` = 3, 100, 0),
    `p`.`periqia_assault_point`  = `p`.`periqia_assault_point`  + IF(`a`.`failArea` = 4, 100, 0),
    `p`.`ilrusi_assault_point`   = `p`.`ilrusi_assault_point`   + IF(`a`.`failArea` = 5, 100, 0)
WHERE `a`.`cur` <> 0
  AND `a`.`hasOrders` = 0
  AND `a`.`isComplete` = 0
  AND `a`.`nyzulFailed` = 0
  AND `a`.`failArea` BETWEEN 1 AND 5;

INSERT IGNORE INTO `char_vars` (`charid`, `varname`, `value`, `expiry`)
SELECT `charid`, 'AssaultFailed', 1, 0
FROM `era_assault_import`
WHERE `cur` <> 0
  AND `hasOrders` = 0
  AND `isComplete` = 0;

DELETE `v`
FROM `char_vars` AS `v`
JOIN `era_assault_import` AS `a` ON `a`.`charid` = `v`.`charid`
WHERE `v`.`varname` = 'AssaultComplete'
  AND `a`.`cur` = 0;

DELETE FROM `char_vars` WHERE `varname` IN ('Assault_Failed', 'Nyzul_Failed', 'AssaultCap');

DROP TABLE `era_assault_import`;
