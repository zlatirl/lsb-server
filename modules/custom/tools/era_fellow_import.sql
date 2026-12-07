-- ERA Custom: run by hand after importing era characters, with them logged out. Copies each finished
-- Adventuring Fellow from the era database (dspdb) into char_fellow for every character that exists in
-- xidb, converting era's layout. Fellows never finished in era (no personality or size) are skipped.
-- Idempotent.

REPLACE INTO `char_fellow` (
    `charid`, `race`, `name_id`, `face`, `size`, `personality`, `style`,
    `level`, `level_cap`, `exp`, `bond`, `bond_cap`, `options`, `armor_locks`,
    `head`, `body`, `hands`, `legs`, `feet`, `main`, `sub`, `kills`,
    `summon_time_limit`, `summoned_at`, `next_pearl`, `next_tactics`, `next_rendezvous`
)
SELECT
    d.`charid`,
    d.`fellowid` >> 4,
    IF((d.`fellowid` & 15) > 7, 0, d.`fellowid` & 15),
    d.`face`,
    d.`size` DIV 4,
    FIELD(d.`personality`, 4, 8, 12, 16, 40, 44, 20, 24, 28, 32, 36, 48),
    d.`job`,
    d.`level`,
    d.`lvlcap`,
    d.`exp`,
    d.`bond`,
    d.`bondcap`,
    d.`optionsMask`,
    d.`armorLock`,
    d.`head`,
    d.`body`,
    d.`hands`,
    d.`legs`,
    d.`feet`,
    d.`main`,
    d.`sub`,
    d.`kills`,
    IF(d.`maxTime` > 65535, 0, d.`maxTime`),
    d.`spawnTime`,
    d.`pearlTime`,
    d.`tacticsTime`,
    d.`rendezvousTime`
FROM `dspdb`.`char_fellow` AS d
JOIN `chars` AS c ON c.`charid` = d.`charid`
WHERE d.`personality` > 0 AND d.`size` > 0;
