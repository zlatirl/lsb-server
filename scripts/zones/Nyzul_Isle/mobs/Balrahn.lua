-----------------------------------
-- Area: Nyzul Isle (Forging a New Myth)
--  Mob: Balrahn
-----------------------------------
local ID = zones[xi.zone.NYZUL_ISLE]
-----------------------------------
---@type TMobEntity
local entity = {}

local weaponModels =
{
    [xi.job.WAR] = 414,
    [xi.job.MNK] = 502,
    [xi.job.WHM] = 415,
    [xi.job.BLM] = 416,
    [xi.job.RDM] = 420,
    [xi.job.THF] = 422,
    [xi.job.PLD] = 426,
    [xi.job.DRK] = 425,
    [xi.job.BST] = 413,
    [xi.job.BRD] = 427,
    [xi.job.RNG] = 96,
    [xi.job.SAM] = 424,
    [xi.job.NIN] = 421,
    [xi.job.DRG] = 423,
    [xi.job.SMN] = 417,
    [xi.job.BLU] = 419,
    [xi.job.COR] = 95,
    [xi.job.PUP] = 503,
    [xi.job.DNC] = 428,
    [xi.job.SCH] = 429,
}

local otherWeaponskills =
{
    [xi.job.WAR] = { xi.weaponskill.FULL_BREAK,      xi.weaponskill.STEEL_CYCLONE },
    [xi.job.MNK] = { xi.weaponskill.DRAGON_KICK,     xi.weaponskill.ASURAN_FISTS  },
    [xi.job.WHM] = { xi.weaponskill.HEXA_STRIKE,     xi.weaponskill.BLACK_HALO    },
    [xi.job.BLM] = { xi.weaponskill.SPIRIT_TAKER,    xi.weaponskill.RETRIBUTION   },
    [xi.job.RDM] = { xi.weaponskill.SWIFT_BLADE,     xi.weaponskill.SAVAGE_BLADE  },
    [xi.job.THF] = { xi.weaponskill.SHARK_BITE,      xi.weaponskill.EVISCERATION  },
    [xi.job.PLD] = { xi.weaponskill.SWIFT_BLADE,     xi.weaponskill.SAVAGE_BLADE  },
    [xi.job.DRK] = { xi.weaponskill.CROSS_REAPER,    xi.weaponskill.SPIRAL_HELL   },
    [xi.job.BST] = { xi.weaponskill.MISTRAL_AXE,     xi.weaponskill.DECIMATION    },
    [xi.job.BRD] = { xi.weaponskill.SHARK_BITE,      xi.weaponskill.EVISCERATION  },
    [xi.job.RNG] = { xi.weaponskill.HEAVY_SHOT,      xi.weaponskill.DETONATOR     },
    [xi.job.SAM] = { xi.weaponskill.TACHI_GEKKO,     xi.weaponskill.TACHI_KASHA   },
    [xi.job.NIN] = { xi.weaponskill.BLADE_TEN,       xi.weaponskill.BLADE_KU      },
    [xi.job.DRG] = { xi.weaponskill.WHEELING_THRUST, xi.weaponskill.IMPULSE_DRIVE },
    [xi.job.SMN] = { xi.weaponskill.SPIRIT_TAKER,    xi.weaponskill.RETRIBUTION   },
    [xi.job.BLU] = { xi.weaponskill.SWIFT_BLADE,     xi.weaponskill.SAVAGE_BLADE  },
    [xi.job.COR] = { xi.weaponskill.HEAVY_SHOT,      xi.weaponskill.DETONATOR     },
    [xi.job.PUP] = { xi.weaponskill.DRAGON_KICK,     xi.weaponskill.ASURAN_FISTS  },
    [xi.job.DNC] = { xi.weaponskill.SHARK_BITE,      xi.weaponskill.EVISCERATION  },
    [xi.job.SCH] = { xi.weaponskill.SPIRIT_TAKER,    xi.weaponskill.RETRIBUTION   },
}

local aftermathTiers =
{
    [xi.effect.AFTERMATH_LV1] = 1,
    [xi.effect.AFTERMATH_LV2] = 2,
    [xi.effect.AFTERMATH_LV3] = 3,
}

local function getPlayer(mob)
    return mob:getInstance():getChars()[1]
end

local function onAftermathGain(player, effect)
    local weaponskill = xi.mythic.weaponskills[xi.mythic.getJob(player)]
    local tier        = aftermathTiers[effect:getIcon()]

    if
        effect:getEffectType() ~= xi.effect.AFTERMATH or
        weaponskill == nil or
        effect:getPower() ~= weaponskill.aftermath or
        tier == nil
    then
        return
    end

    local tiers    = player:getLocalVar('[Mythic]AftermathTiers')
    local newTiers = utils.mask.setBit(tiers, tier - 1, true)
    if newTiers == tiers then
        return
    end

    player:setLocalVar('[Mythic]AftermathTiers', newTiers)

    local count   = utils.mask.countBits(newTiers, 3)
    local balrahn = GetMobByID(ID.mob.BALRAHN, player:getInstance())
    if balrahn == nil then
        return
    end

    player:messageText(balrahn, ID.text.YOU_FEEL_IT + count - 1)

    if count == 3 then
        player:removeListener('MYTHIC_AFTERMATH_GAIN')

        balrahn:timer(1000, function(mob)
            DespawnMob(mob:getID(), mob:getInstance())
        end)

        player:timer(3000, function(playerArg)
            local instance = playerArg:getInstance()

            if instance then
                instance:complete()
            end
        end)
    end
end

entity.onMobSpawn = function(mob)
    mob:setUnkillable(true)
    mob:setMod(xi.mod.MAIN_DMG_RATING, -math.floor(mob:getWeaponDmg() * 0.8))
    mob:setMod(xi.mod.REGEN, 10)

    local player = getPlayer(mob)
    if player then
        local mythicJob = xi.mythic.getJob(player)
        local slot      = xi.mythic.getLockedWeaponSlot(player)

        mob:setLocalVar('mythicJob', mythicJob)

        if weaponModels[mythicJob] then
            mob:setModelId((slot == xi.slot.RANGED and 0x8000 or 0x6000) + weaponModels[mythicJob], slot)
        end

        player:setLocalVar('[Mythic]AftermathTiers', 0)
        player:addListener('EFFECT_GAIN', 'MYTHIC_AFTERMATH_GAIN', onAftermathGain)
    end
end

entity.onMobRoam = function(mob)
    if mob:getLocalVar('greeted') == 1 then
        return
    end

    local player = getPlayer(mob)
    if player and mob:checkDistance(player) < 8 then
        mob:setLocalVar('greeted', 1)
        mob:independentAnimation(mob, 5, 0)
        mob:timer(3000, function(mobArg)
            local target = getPlayer(mobArg)
            if target then
                for i = 0, 2 do
                    target:messageText(mobArg, ID.text.QUITE_THE_ACCOMPLISHMENT + i)
                end
            end
        end)
    end
end

entity.onMobMobskillChoose = function(mob, target, skillId)
    local job         = mob:getLocalVar('mythicJob')
    local weaponskill = xi.mythic.weaponskills[job]
    local others      = otherWeaponskills[job]

    if weaponskill == nil or others == nil then
        return 0
    end

    local roll = math.random(1, 100)
    if roll <= 50 then
        return weaponskill.id
    elseif roll <= 75 then
        return others[1]
    end

    return others[2]
end

entity.onMobWeaponSkill = function(mob, target, skill, action)
    local player      = getPlayer(mob)
    local weaponskill = xi.mythic.weaponskills[mob:getLocalVar('mythicJob')]

    if
        player == nil or
        weaponskill == nil or
        skill:getID() ~= weaponskill.id or
        mob:getLocalVar('lentPower') == 1
    then
        return
    end

    mob:setLocalVar('lentPower', 1)

    local weapon = player:getStorageItem(0, 0, xi.mythic.getLockedWeaponSlot(player))
    if weapon then
        weapon:addMod(xi.mod.AFTERMATH, weaponskill.aftermath)
    end

    player:addMod(xi.mod.REGAIN, 10)
    xi.mythic.lendWeaponskill(player)
    player:messageText(mob, ID.text.POWER_OF_MYTH)
end

entity.onMobDeath = function(mob, player, optParams)
end

return entity
