import mariadb

# Old column name -> equip slot id (SLOT_MAIN .. SLOT_BACK)
equip_slots = [
    ("main", 0),
    ("sub", 1),
    ("ranged", 2),
    ("ammo", 3),
    ("head", 4),
    ("body", 5),
    ("hands", 6),
    ("legs", 7),
    ("feet", 8),
    ("neck", 9),
    ("waist", 10),
    ("ear1", 11),
    ("ear2", 12),
    ("ring1", 13),
    ("ring2", 14),
    ("back", 15),
]


def migration_name():
    return "Storing item locations in char_equip_saved"


def check_preconditions(cur):
    return


def needs_to_run(cur):
    cur.execute("SHOW COLUMNS FROM char_equip_saved LIKE 'main'")
    if cur.fetchone():
        return True
    return False


def migrate(cur, db):
    try:
        cur.execute("DROP TABLE IF EXISTS char_equip_saved_new;")
        cur.execute(
            "CREATE TABLE char_equip_saved_new ( \
                `charid` int(10) unsigned NOT NULL, \
                `jobid` tinyint(2) unsigned NOT NULL, \
                `equipslotid` tinyint(1) unsigned NOT NULL, \
                `itemid` smallint(5) unsigned NOT NULL DEFAULT '0', \
                `containerid` tinyint(1) unsigned NOT NULL DEFAULT '0', \
                `slotid` tinyint(1) unsigned NOT NULL DEFAULT '0', \
                PRIMARY KEY (`charid`, `jobid`, `equipslotid`) \
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;"
        )

        # Existing sets only know item ids; containerid/slotid 0 makes the server search for them by id.
        for column, equip_slot in equip_slots:
            cur.execute(
                f"INSERT INTO char_equip_saved_new (charid, jobid, equipslotid, itemid) \
                    SELECT charid, jobid, {equip_slot}, `{column}` FROM char_equip_saved WHERE `{column}` > 0;"
            )

        cur.execute("DROP TABLE char_equip_saved;")
        cur.execute("RENAME TABLE char_equip_saved_new TO char_equip_saved;")
        db.commit()
    except mariadb.Error as err:
        print("Something went wrong: {}".format(err))
