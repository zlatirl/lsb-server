SET SQL_MODE="NO_AUTO_VALUE_ON_ZERO";
-- ----------------------------
-- Table structure for char_equip_saved
-- One row per equip slot, per job. containerid/slotid point at the exact copy that was worn.
-- ----------------------------
DROP TABLE IF EXISTS `char_equip_saved`;
CREATE TABLE IF NOT EXISTS `char_equip_saved` (
    `charid` int(10) unsigned NOT NULL,
    `jobid` tinyint(2) unsigned NOT NULL,
    `equipslotid` tinyint(1) unsigned NOT NULL,
    `itemid` smallint(5) unsigned NOT NULL DEFAULT '0',
    `containerid` tinyint(1) unsigned NOT NULL DEFAULT '0',
    `slotid` tinyint(1) unsigned NOT NULL DEFAULT '0',
    PRIMARY KEY (`charid`, `jobid`, `equipslotid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
