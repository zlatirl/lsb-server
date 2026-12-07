-----------------------------------
-- Area: Hazhalm Testing Grounds
--   NM: Odin (Einherjar: Odin's Chamber)
-----------------------------------
-- Every 10% HP (below 90% down to 20%) Odin uses Sanngetall, which cycles his mode:
--   Mode 0 (until the first Sanngetall): melee only
--   Mode 1: spells only
--   Mode 2: Ofnir + spells
--   Mode 3: Valfodr, no spells
--   Mode 4: Gagnrath, no spells
-- Below 90% and 60% he calls three Valkyries, and below 75%, 50% and 25% he uses Geirrothr.
-- At 50% Geirrothr goes first and Sanngetall follows 3 seconds later.
-- Below 10% he uses Zantetsuken (only /healing avoids it) and Yggr, then calls the last three Valkyries.
-----------------------------------
local ID = zones[xi.zone.HAZHALM_TESTING_GROUNDS]
mixins = { require('scripts/mixins/draw_in') }
-----------------------------------
---@type TMobEntity
local entity = {}

local modes =
{
    [0] = { tpMove = nil,                   spells = false },
    [1] = { tpMove = nil,                   spells = true  },
    [2] = { tpMove = xi.mobSkill.OFNIR,     spells = true  },
    [3] = { tpMove = xi.mobSkill.VALFODR,   spells = false },
    [4] = { tpMove = xi.mobSkill.GAGNRATH,  spells = false },
}

-- Each fires once, in order, when HP drops below it
local hpEvents =
{
    { hpp = 90, sanngetall  = true, valkyries = 1    },
    { hpp = 80, sanngetall  = true                   },
    { hpp = 75, geirrothr   = true                   },
    { hpp = 70, sanngetall  = true                   },
    { hpp = 60, sanngetall  = true, valkyries = 2    },
    { hpp = 50, sanngetall  = true, geirrothr = true },
    { hpp = 40, sanngetall  = true                   },
    { hpp = 30, sanngetall  = true                   },
    { hpp = 25, geirrothr   = true                   },
    { hpp = 20, sanngetall  = true                   },
    { hpp = 10, zantetsuken = true                   },
}

local sanngetallLines =
{
    ID.text.ODIN_MIGHTYHILDULFR,
    ID.text.ODIN_WISEGONDLIR,
    ID.text.ODIN_ASGARTHWINDS,
    ID.text.ODIN_NOBLEHERJANN,
    ID.text.ODIN_VITHURR,
    ID.text.ODIN_RAGNAROK,
}

-- The nine Valkyries are the nine mobs right after Odin, called three at a time
local valkyrieGroups =
{
    { 1, 2, 3 },
    { 4, 5, 6 },
    { 7, 8, 9 },
}

-- Show lines one second apart
local function say(mob, lines)
    for i, line in ipairs(lines) do
        mob:timer((i - 1) * 1000, function(mobArg)
            mobArg:showText(mobArg, line)
        end)
    end
end

local function setMode(mob, mode)
    mob:setLocalVar('mode', mode)
    mob:setMagicCastingEnabled(modes[mode].spells)
end

local function summonValkyries(mob, target, group)
    local pos = mob:getPos()

    say(mob, { ID.text.ODIN_LOYALWARRIORS })

    for _, offset in ipairs(valkyrieGroups[group]) do
        local valkyrie = SpawnMob(mob:getID() + offset)
        if valkyrie then
            valkyrie:setPos(pos.x, pos.y, pos.z)
            valkyrie:setMobMod(xi.mobMod.SUPERLINK, mob:getID())
            valkyrie:updateEnmity(target)
        end
    end
end

local function despawnValkyries(mob)
    for _, group in ipairs(valkyrieGroups) do
        for _, offset in ipairs(group) do
            DespawnMob(mob:getID() + offset)
        end
    end
end

local function useZantetsuken(mob)
    say(mob, { ID.text.ODIN_OBSIDIANBLADE, ID.text.ODIN_CRIMSONFULLER, ID.text.ODIN_PLAINSOFVALHALLA })
    mob:useMobAbility(xi.mobSkill.ZANTETSUKEN)
    mob:useMobAbility(xi.mobSkill.YGGR)
    mob:setMod(xi.mod.HUMANOID_KILLER, 40)
end

local function useSanngetall(mob)
    say(mob, { utils.randomEntry(sanngetallLines) })
    mob:useMobAbility(xi.mobSkill.SANNGETALL)
end

local function useGeirrothr(mob)
    say(mob, { ID.text.ODIN_GUNGNIRTRUEPOWER })
    mob:useMobAbility(xi.mobSkill.GEIRROTHR)
end

local function handleHPEvents(mob, target)
    local eventIndex = mob:getLocalVar('nextHPEvent') + 1
    local event      = hpEvents[eventIndex]
    if not event or mob:getHPP() >= event.hpp then
        return
    end

    mob:setLocalVar('nextHPEvent', eventIndex)

    if event.valkyries then
        summonValkyries(mob, target, event.valkyries)
    end

    -- When both land on the same threshold, Geirrothr goes first and Sanngetall follows 3 seconds later
    if event.geirrothr then
        useGeirrothr(mob)
    end

    if event.sanngetall then
        if event.geirrothr then
            mob:timer(3000, function(mobArg)
                useSanngetall(mobArg)
            end)
        else
            useSanngetall(mob)
        end
    end

    if event.zantetsuken then
        useZantetsuken(mob)
    end
end

entity.onMobInitialize = function(mob)
    mob:addListener('WEAPONSKILL_USE', 'ODIN_WEAPONSKILL_USE', function(mobArg, target, skill, tp, action)
        local skillId = skill:getID()

        -- Each Sanngetall moves on to the next mode
        if skillId == xi.mobSkill.SANNGETALL then
            setMode(mobArg, mobArg:getLocalVar('mode') % 4 + 1)

        -- The last three Valkyries arrive 4 seconds after Zantetsuken
        elseif skillId == xi.mobSkill.ZANTETSUKEN then
            mobArg:timer(4000, function(odin)
                local odinTarget = odin:getTarget()
                if odinTarget then
                    summonValkyries(odin, odinTarget, 3)
                end
            end)
        end
    end)
end

entity.onMobSpawn = function(mob)
    mob:setMod(xi.mod.ATT, 750)
    mob:setMod(xi.mod.DEF, 400)
    mob:setMod(xi.mod.MATT, 85)
    mob:setMod(xi.mod.MEVA, 380)
    mob:setMod(xi.mod.MDEF, 50)
    mob:addMod(xi.mod.STR, 40)
    mob:addMod(xi.mod.DEX, 30)
    mob:addMod(xi.mod.VIT, 40)
    mob:setMod(xi.mod.CHR, 336)
    mob:addMod(xi.mod.ACC, 60)
    mob:addMod(xi.mod.EVA, 15)
    mob:setMod(xi.mod.HUMANOID_KILLER, 0)
    mob:setMobMod(xi.mobMod.ALWAYS_AGGRO, 1)

    setMode(mob, 0)
end

entity.onMobEngage = function(mob, target)
    say(mob, { ID.text.ODIN_JOURNEYED, ID.text.ODIN_GUIDED, ID.text.ODIN_REJOICED })
end

entity.onMobFight = function(mob, target)
    if xi.combat.behavior.isEntityBusy(mob) then
        return
    end

    handleHPEvents(mob, target)

    local tpMove = modes[mob:getLocalVar('mode')].tpMove
    if tpMove and mob:getTP() >= 1000 then
        mob:useMobAbility(tpMove)
    end
end

entity.onMobDeath = function(mob, player, optParams)
    if player then
        player:addTitle(xi.title.ELITE_EINHERJAR)
    end

    if optParams.isKiller or optParams.noKiller then
        say(mob, { ID.text.ODIN_RETURNTOASGARTH, ID.text.ODIN_CORRUPTION, ID.text.ODIN_FAREWELL })
        despawnValkyries(mob)
    end
end

entity.onMobDespawn = function(mob)
    despawnValkyries(mob)
end

return entity
