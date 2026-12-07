-----------------------------------
-- Era Lord Asag
--   Area: Meriphataud Mountains (119)
-- Unkillable until all 14 skillchain types land on him; full heals and resets below 70% HP before then.
-- Respawn (1-3 days) is handled by persist_nm_time_of_deaths.
-----------------------------------
require('modules/module_utils')
require('scripts/mixins/rage')
-----------------------------------
local m = Module:new('era_lord_asag')

xi.module.ensureTable('xi.zones.Meriphataud_Mountains.mobs.Lord_Asag')

local mobPath       = 'xi.zones.Meriphataud_Mountains.mobs.Lord_Asag'
local healThreshold = 70
local homePos       = { x = 199.044, y = -0.423, z = -514.473 }

local scBitMap =
{
    [xi.skillchainType.TRANSFIXION]   = 1,
    [xi.skillchainType.COMPRESSION]   = 2,
    [xi.skillchainType.LIQUEFACTION]  = 3,
    [xi.skillchainType.SCISSION]      = 4,
    [xi.skillchainType.REVERBERATION] = 5,
    [xi.skillchainType.DETONATION]    = 6,
    [xi.skillchainType.INDURATION]    = 7,
    [xi.skillchainType.IMPACTION]     = 8,
    [xi.skillchainType.GRAVITATION]   = 9,
    [xi.skillchainType.DISTORTION]    = 10,
    [xi.skillchainType.FUSION]        = 11,
    [xi.skillchainType.FRAGMENTATION] = 12,
    [xi.skillchainType.LIGHT]         = 13,
    [xi.skillchainType.DARKNESS]      = 14,
}

local scCompleteMask = 16383

local twoHourAbilities =
{
    { hpp = 95, ability = xi.mobSkill.HUNDRED_FISTS_1,  activeEffect = xi.effect.HUNDRED_FISTS  },
    { hpp = 75, ability = xi.mobSkill.INVINCIBLE_1,     activeEffect = xi.effect.INVINCIBLE     },
    { hpp = 50, ability = xi.mobSkill.EES_GOBLIN,       activeEffect = nil                      },
    { hpp = 25, ability = xi.mobSkill.CHARM,            activeEffect = nil                      },
    { hpp = 10, ability = xi.mobSkill.MIGHTY_STRIKES_1, activeEffect = xi.effect.MIGHTY_STRIKES },
    { hpp = 5,  ability = xi.mobSkill.MIJIN_GAKURE_1,   activeEffect = nil                      },
}

local jobPunishments =
{
    [xi.job.WAR] = { type = 'mobskill', id = xi.mobSkill.BOOMING_BOMBINATION },
    [xi.job.MNK] = { type = 'mobskill', id = xi.mobSkill.WING_THRUST         },
    [xi.job.WHM] = { type = 'mobskill', id = xi.mobSkill.WATER_BOMB          },
    [xi.job.BLM] = { type = 'mobskill', id = xi.mobSkill.BAD_BREATH_1        },
    [xi.job.RDM] = { type = 'mobskill', id = xi.mobSkill.THROAT_STAB         },
    [xi.job.THF] = { type = 'mobskill', id = xi.mobSkill.STRAP_CUTTER        },
    [xi.job.PLD] = { type = 'mobskill', id = xi.mobSkill.HEAD_SNATCH         },
    [xi.job.DRK] = { type = 'mobskill', id = xi.mobSkill.BATTERHORN_2099          },
    [xi.job.BST] = { type = 'mobskill', id = xi.mobSkill.BRAINJACK           },
    [xi.job.BRD] = { type = 'mobskill', id = xi.mobSkill.LUNATIC_VOICE       },
    [xi.job.RNG] = { type = 'mobskill', id = xi.mobSkill.EES_GOBLIN          },
    [xi.job.SAM] = { type = 'mobskill', id = xi.mobSkill.TENEBROUS_MIST      },
    [xi.job.NIN] = { type = 'mobskill', id = xi.mobSkill.VENOM_STORM_1       },
    [xi.job.DRG] = { type = 'mobskill', id = xi.mobSkill.PLEIADES_RAY        },
    [xi.job.SMN] = { type = 'mobskill', id = xi.mobSkill.MANA_STORM          },
    [xi.job.BLU] = { type = 'mobskill', id = xi.mobSkill.EVERYONES_RANCOR    },
    [xi.job.COR] = { type = 'mobskill', id = xi.mobSkill.LETHE_ARROWS        },
    [xi.job.PUP] = { type = 'mobskill', id = xi.mobSkill.KIBOSH              },
    [xi.job.DNC] = { type = 'mobskill', id = xi.mobSkill.ABRASIVE_TANTARA     },
    [xi.job.SCH] = { type = 'mobskill', id = xi.mobSkill.CHOKE_CHAIN         },
}

local function allSCsLanded(mob)
    return mob:getLocalVar('scBits') == scCompleteMask
end

local function broadcastMessage(mob, message)
    for _, entry in ipairs(mob:getEnmityList()) do
        if entry.entity and entry.entity:isPC() then
            entry.entity:printToPlayer(message, xi.msg.channel.SAY, 'Lord Asag')
        end
    end
end

local function resetTwoHours(mob)
    for _, twoHr in ipairs(twoHourAbilities) do
        mob:setLocalVar('used2hr_' .. twoHr.ability, 0)
    end
end

local function resetFightState(mob)
    mob:setLocalVar('scBits', 0)
    mob:setLocalVar('lastPunish', 0)
    mob:setLocalVar('lastHealMsg', 0)
    mob:setUnkillable(true)
    resetTwoHours(mob)
end

local function onSkillchain(mob, damage, scType)
    if damage <= 0 or allSCsLanded(mob) then
        return
    end

    local bitIndex = scBitMap[scType]
    if not bitIndex then
        return
    end

    local bits = mob:getLocalVar('scBits')
    local mask = 2 ^ (bitIndex - 1)

    if bit.band(bits, mask) ~= 0 then
        broadcastMessage(mob, 'I have already felt that one.')
        return
    end

    bits = bit.bor(bits, mask)
    mob:setLocalVar('scBits', bits)

    if bits == scCompleteMask then
        mob:setUnkillable(false)
        broadcastMessage(mob, 'No ... impossible!')
    else
        broadcastMessage(mob, 'Interesting ... show me more.')
    end
end

local function drawInAlliance(mob)
    local target = mob:getTarget()
    if
        not target or
        mob:checkDistance(target) < mob:getMeleeRange(target) * 2 or
        GetSystemTime() - mob:getLocalVar('drawInTime') < 2
    then
        return
    end

    local player = target:isPet() and target:getMaster() or target
    if not player or not player:isPC() then
        return
    end

    local mobPos = mob:getPos()

    for _, member in ipairs(player:getAlliance()) do
        if
            member:getZoneID() == mob:getZoneID() and
            not member:isDead() and
            mob:checkDistance(member) > 2
        then
            DrawIn(member, mobPos, 0, 0)
        end
    end

    mob:setLocalVar('drawInTime', GetSystemTime())
end

local function registerListeners(mob)
    mob:addListener('COMBAT_TICK', 'ASAG_DRAW_IN', drawInAlliance)

    mob:addListener('WEAPONSKILL_USE', 'ASAG_GRAVITY_AURA', function(mobArg, target, skill, tp, action)
        if not mobArg:hasStatusEffect(xi.effect.COLURE_ACTIVE) then
            mobArg:addStatusEffect(xi.effect.COLURE_ACTIVE, { power = 6, duration = 30, origin = mobArg, tick = 3, subType = xi.effect.WEIGHT, subPower = 50, tier = xi.auraTarget.ENEMIES, flag = bit.bor(xi.effectFlag.NO_LOSS_MESSAGE, xi.effectFlag.AURA) })
        end
    end)

    mob:addListener('WEAPONSKILL_TAKE', 'ASAG_PET_RETALIATE', function(attacker, mobArg, skill, tp, action)
        if attacker:isPet() then
            attacker:setHP(0)
            mobArg:addHP(attacker:getMaxHP())
            broadcastMessage(mobArg, 'Did you bring that for me?')
        end
    end)
end

local function punish(mob)
    local players = {}

    for _, entry in ipairs(mob:getEnmityList()) do
        if
            entry.entity and
            entry.entity:isPC() and
            jobPunishments[entry.entity:getMainJob()]
        then
            table.insert(players, entry.entity)
        end
    end

    if #players == 0 then
        return
    end

    local target = players[math.randomInt(1, #players)]

    if mob:checkDistance(target) > 5 then
        DrawIn(target, mob:getPos(), 0, 0)
    end

    local punishment = jobPunishments[target:getMainJob()]

    if punishment.type == 'mobskill' then
        mob:useMobAbility(punishment.id, target)
    else
        mob:castSpell(punishment.id, target)
    end

    mob:setLocalVar('lastPunish', GetSystemTime())
end

-- LSB has no skillchain listener; era added one in core for Asag.
m:addOverride('xi.combat.skillchain.calculateSkillchainDamage', function(actor, target, baseDamage)
    local scEffect = target:getStatusEffect(xi.effect.SKILLCHAIN)
    local scType   = scEffect and scEffect:getPower() or 0
    local damage   = super(actor, target, baseDamage)

    if target:isMob() and target:getName() == 'Lord_Asag' then
        onSkillchain(target, damage, scType)
    end

    return damage
end)

m:addOverride(mobPath .. '.onMobInitialize', function(mob)
    super(mob)

    g_mixins.rage(mob)
end)

m:addOverride(mobPath .. '.onMobSpawn', function(mob)
    super(mob)

    mob:setMod(xi.mod.PIERCE_SDT, -6000)
    mob:setMod(xi.mod.SLASH_SDT, -6000)
    mob:setMod(xi.mod.HTH_SDT, -6000)
    mob:setMod(xi.mod.IMPACT_SDT, -2000)
    mob:setMod(xi.mod.DEF, 300)
    mob:setMod(xi.mod.MEVA, 50)
    mob:setMod(xi.mod.MDEF, 50)
    mob:setMod(xi.mod.TRIPLE_ATTACK, 10)
    mob:setMod(xi.mod.FASTCAST, 200)
    mob:setMod(xi.mod.REFRESH, 500)
    mob:addImmunity(xi.immunity.SILENCE)
    mob:addImmunity(xi.immunity.ASPIR)
    mob:setMP(9999)
    mob:setLocalVar('[rage]timer', 2700)

    resetFightState(mob)
    registerListeners(mob)
end)

m:addOverride(mobPath .. '.onMobEngage', function(mob, target)
    super(mob, target)

    local player = target:isPet() and target:getMaster() or target
    if not player or not player:isPC() then
        return
    end

    for _, member in ipairs(player:getAlliance()) do
        if member:isPC() then
            member:printToPlayer('Show me thy art, the flowing combinations of thine entwined collaborations.', xi.msg.channel.SAY, 'Lord Asag')
        end
    end
end)

m:addOverride(mobPath .. '.onMobFight', function(mob, target)
    super(mob, target)

    local pos = mob:getPos()
    local hpp = mob:getHPP()

    if pos.x < 164 or pos.x > 260 or pos.y > 8 then
        mob:setPos(homePos.x, homePos.y, homePos.z)
        mob:castSpell(xi.magic.spell.METEOR)
    end

    if hpp < healThreshold and not allSCsLanded(mob) then
        mob:setHP(mob:getMaxHP())
        mob:setLocalVar('scBits', 0)
        resetTwoHours(mob)

        if mob:getLocalVar('lastHealMsg') == 0 then
            broadcastMessage(mob, 'Pathetic.')
            mob:setLocalVar('lastHealMsg', 1)
        end
    else
        mob:setLocalVar('lastHealMsg', 0)
    end

    if mob:actionQueueEmpty() then
        for _, twoHr in ipairs(twoHourAbilities) do
            local effectActive = twoHr.activeEffect and mob:hasStatusEffect(twoHr.activeEffect)
            local alreadyUsed  = mob:getLocalVar('used2hr_' .. twoHr.ability) == 1

            if hpp < twoHr.hpp and not effectActive and not alreadyUsed then
                mob:useMobAbility(twoHr.ability)
                mob:setLocalVar('used2hr_' .. twoHr.ability, 1)
                break
            end
        end
    end

    if
        hpp < healThreshold and
        allSCsLanded(mob) and
        mob:actionQueueEmpty() and
        GetSystemTime() - mob:getLocalVar('lastPunish') >= 45 and
        math.randomInt(1, 100) <= 40
    then
        punish(mob)
    end
end)

m:addOverride(mobPath .. '.onMobDisengage', function(mob)
    super(mob)

    resetFightState(mob)
end)

m:addOverride(mobPath .. '.onMobDeath', function(mob, player, optParams)
    super(mob, player, optParams)

    if not player then
        return
    end

    player:addTitle(xi.title.DEVILS_DEMISE)
    player:printToPlayer('You smear some of his blood all over yourself as proof of your victory.', xi.msg.channel.SYSTEM_1)
    player:setCharVar('asagKiller', 1)

    if not player:hasKeyItem(xi.keyItem.RAPTOR_COMPANION) then
        player:addKeyItem(xi.keyItem.RAPTOR_COMPANION)
        player:messageSpecial(zones[xi.zone.MERIPHATAUD_MOUNTAINS].text.KEYITEM_OBTAINED, xi.keyItem.RAPTOR_COMPANION)
    end
end)

m:addOverride(mobPath .. '.onMobDespawn', function(mob)
    super(mob)

    resetFightState(mob)
end)

return m
