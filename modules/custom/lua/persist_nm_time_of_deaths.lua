-----------------------------------
-- Persists NM time of deaths to the database. They must be added to the list here
-- to get this extra behavior.
-- This is useful if you don't want players rushing to NM spawns after a server
-- restart or a crash (or trying to force crashes/restarts to get NM pops)
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('persist_nm_time_of_deaths')

-- NOTE: These names are as they are as filenames.
-- Example: Behemoth's Dominion => Behemoths_Dominion
-- Example: King Behemoth       => King_Behemoth
-- Format: { zone name, mob name, min respawn seconds, max respawn seconds }
local nmsToPersist =
{
    { 'Mount_Zhayolm',              'Cerberus',         172800, 259200 },
    { 'Wajaom_Woodlands',           'Hydra',            172800, 259200 },
    { 'Caedarva_Mire',              'Khimaira',         172800, 259200 },
    { 'The_Shrine_of_RuAvitau',     'Faust',             10800,  21600 },
    { 'Uleguerand_Range',           'Jormungand',       259200, 432000 },
    { 'Attohwa_Chasm',              'Tiamat',           259200, 432000 },
    { 'King_Ranperres_Tomb',        'Vrtra',            259200, 432000 },
    { 'Xarcabard_[S]',              'Zirnitra',          14400,  18000 },
    { 'Garlaige_Citadel',           'Serket',            75600,  86400 },
    { 'RoMaeve',                    'Shikigami_Weapon',  76500,  76500 },

    -- Era window
    { 'Sauromugue_Champaign',       'Roc',               64800,  86400 },
    { 'Rolanberry_Fields',          'Simurgh',           75600,  86400 },
    { 'Labyrinth_of_Onzozo',        'Lord_of_Onzozo',    64800,  86400 },
    { 'Meriphataud_Mountains',      'Lord_Asag',         86400, 259200 },

    -- 4 hours fixed
    { 'Garlaige_Citadel_[S]',       'Buarainech',        14400,  14400 },
    { 'Garlaige_Citadel_[S]',       'Elatha',            14400,  14400 },
    { 'The_Eldieme_Necropolis_[S]', 'Ethniu',            14400,  14400 },
    { 'The_Eldieme_Necropolis_[S]', 'Tethra',            14400,  14400 },
    { 'Crawlers_Nest_[S]',          'Lugh',              14400,  14400 },
}

-- NOTE: At the time we iterate over these entries, the Lua zone and mob objects won't be ready,
--     : so we deal with everything as strings for now.
for _, entry in pairs(nmsToPersist) do
    local zoneName    = entry[1]
    local mobName     = entry[2]
    local varName     = '[Respawn]' .. mobName
    local respawnMin  = entry[3]
    local respawnMax  = entry[4]

    m:addOverride(string.format('xi.zones.%s.mobs.%s.onMobDespawn', zoneName, mobName),
    function(mob)
        super(mob)

        local respawn = math.randomInt(respawnMin, respawnMax)
        mob:setRespawnTime(respawn)
        SetServerVariable(varName, (GetSystemTime() + respawn))
        print(string.format('Writing respawn time to server vars: %s %i', mob:getName(), respawn))
    end)

    m:addOverride(string.format('xi.zones.%s.Zone.onInitialize', zoneName),
    function(zone)
        super(zone)

        local mob = zone:queryEntitiesByName(mobName)[1]
        local respawn = GetServerVariable(varName)
        print(string.format('Getting respawn time from server vars: %s %i', mob:getName(), respawn))

        if GetSystemTime() < respawn then
            xi.mob.updateNMSpawnPoint(mob)
            mob:setRespawnTime(respawn - GetSystemTime())
        else
            SpawnMob(mob:getID())
        end
    end)
end
