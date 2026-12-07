-----------------------------------
-- Era Quests: Venika
--   Area: Lower Jeuno
-- Desc: Egg reward for killing Lord Asag (once per conquest week), and costume trades for Bloody Robes and Magicked Skulls.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('era_venika')

xi.module.ensureTable('xi.zones.Lower_Jeuno.npcs.Venika')

local npcName = 'Venika'

local randomEggs =
{
    xi.item.G_EGG,
    xi.item.H_EGG,
    xi.item.J_EGG,
    xi.item.R_EGG,
    xi.item.V_EGG,
}

local costumeTrades =
{
    { trade = { xi.item.BLOODY_ROBE, xi.item.MAGICKED_SKULL }, reward = xi.item.TRICK_STAFF     },
    { trade = { xi.item.BLOODY_ROBE },                         reward = xi.item.PUMPKIN_HEAD    },
    { trade = { xi.item.MAGICKED_SKULL },                      reward = xi.item.PUMPKIN_HEAD_II },
}

local function say(player, message)
    player:printToPlayer(message, xi.msg.channel.SAY, npcName)
end

local function giveAsagReward(player)
    if player:getFreeSlotsCount() < 3 then
        say(player, 'You must have at least 3 free slots to turn in this quest.')
        return
    end

    say(player, '*licks blood off of you*...What!? You killed him? Oh..mm delicious. oh god, yes..mm.. take my.. staff..and some eggs I guess...')
    say(player, 'You feel cleaner and yet dirty at the same time...')

    npcUtil.giveItem(player, { randomEggs[math.randomInt(1, #randomEggs)], xi.item.V_EGG })

    if math.randomInt(1, 25) == 5 then
        npcUtil.giveItem(player, xi.item.D_EGG)
        say(player, 'Bonus!')
    end

    player:setCharVar('asagKiller', 0)
    player:setCharVar('asagKilled', 1)
    player:setCharVar('asagWait', NextConquestTally())
end

m:addOverride('xi.zones.Lower_Jeuno.npcs.Venika.onTrade', function(player, npc, trade)
    for _, costume in ipairs(costumeTrades) do
        if npcUtil.tradeHasExactly(trade, costume.trade) then
            if player:getFreeSlotsCount() < 2 then
                say(player, 'You must have at least 2 free slots to turn in this quest.')
            elseif npcUtil.giveItem(player, costume.reward) then
                player:confirmTrade()
            end

            return
        end
    end
end)

m:addOverride('xi.zones.Lower_Jeuno.npcs.Venika.onTrigger', function(player, npc)
    local killer = player:getCharVar('asagKiller')

    if killer == 1 and player:getCharVar('asagWait') >= GetSystemTime() then
        say(player, 'What, you want another reward already? I\'m trying to run a business here...')
    elseif killer == 1 then
        giveAsagReward(player)
    elseif player:getCharVar('asagKilled') == 1 then
        say(player, 'Seems we have scared Lord Asag off for now...but I have a feeling he will show back up. Keep your eye out')
    else
        say(player, 'There\'s a demon that shows up in Meriphataud, scaring off my freight drivers. Can you help me out?')
        say(player, 'I normally also deal in eggs but some lamers have choked my supply. For now, I can reward some costume gear for Magicked Skulls and Bloody Robes.')
    end
end)

return m
