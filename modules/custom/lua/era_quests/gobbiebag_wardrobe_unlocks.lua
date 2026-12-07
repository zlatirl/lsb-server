-----------------------------------
-- Unlock Mog Wardrobe slots with Gobbiebag quests
-- Each Gobbiebag quest adds 40 slots to Mog Wardrobe 4-8 instead of 5 inventory slots.
-----------------------------------
require('modules/module_utils')
require('scripts/globals/player')
require('scripts/quests/jeuno/helpers')
-----------------------------------
local m = Module:new('wardrobe_gobbiebags')

local bagIncrease = 40

local wardrobes =
{
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_I   ] = { container = xi.inv.WARDROBE_4, startSize = 0,  wardrobeNum = 4 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_II  ] = { container = xi.inv.WARDROBE_4, startSize = 40, wardrobeNum = 4 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_III ] = { container = xi.inv.WARDROBE_5, startSize = 0,  wardrobeNum = 5 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_IV  ] = { container = xi.inv.WARDROBE_5, startSize = 40, wardrobeNum = 5 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_V   ] = { container = xi.inv.WARDROBE_6, startSize = 0,  wardrobeNum = 6 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VI  ] = { container = xi.inv.WARDROBE_6, startSize = 40, wardrobeNum = 6 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VII ] = { container = xi.inv.WARDROBE_7, startSize = 0,  wardrobeNum = 7 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VIII] = { container = xi.inv.WARDROBE_7, startSize = 40, wardrobeNum = 7 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_IX  ] = { container = xi.inv.WARDROBE_8, startSize = 0,  wardrobeNum = 8 },
    [xi.quest.id.jeuno.THE_GOBBIEBAG_PART_X   ] = { container = xi.inv.WARDROBE_8, startSize = 40, wardrobeNum = 8 },
}

-- Override character creation to lock wardrobes 4-8
m:addOverride('xi.player.charCreate', function(player)
    super(player)

    -- Lock wardrobes 4-8 at creation as they will be unlocked via quests
    -- Wardrobes 1-3 will remain available from character creation
    player:changeContainerSize(xi.inv.WARDROBE_4, -80)
    player:changeContainerSize(xi.inv.WARDROBE_5, -80)
    player:changeContainerSize(xi.inv.WARDROBE_6, -80)
    player:changeContainerSize(xi.inv.WARDROBE_7, -80)
    player:changeContainerSize(xi.inv.WARDROBE_8, -80)
end)

m:addOverride('xi.jeuno.helpers.GobbiebagQuest.new', function(self, params)
    local quest    = super(self, params)
    local wardrobe = wardrobes[params.questId]

    local pendingDialogueId  = params.startInventorySize + 1
    local completeDialogueId = params.startInventorySize + 5 + 1

    local getReqsMet = function(player)
        return  player:getFameLevel(xi.fameArea.JEUNO) >= params.fame and
                player:getContainerSize(wardrobe.container) == wardrobe.startSize and
                (params.prerequisite == nil or player:hasCompletedQuest(xi.questLog.JEUNO, params.prerequisite))
    end

    quest.sections =
    {
        {
            check = function(player, status, vars)
                return status == xi.questStatus.QUEST_AVAILABLE and getReqsMet(player)
            end,

            [xi.zone.LOWER_JEUNO] =
            {
                ['Bluffnix'] =
                {
                    onTrigger = function(player, npc)
                        return quest:progressEvent(43, pendingDialogueId, xi.questStatus.QUEST_AVAILABLE, getReqsMet(player) and 1 or 0)
                    end
                },

                onEventFinish =
                {
                    [43] = function(player, csid, option, npc)
                        if option == 0 then
                            quest:begin(player)
                        end
                    end
                },
            },
        },

        {
            check = function(player, status, vars)
                return status == xi.questStatus.QUEST_ACCEPTED
            end,

            [xi.zone.LOWER_JEUNO] =
            {
                ['Bluffnix'] =
                {
                    onTrade = function(player, npc, trade)
                        if
                            npcUtil.tradeHasExactly(trade, params.tradeItems) or
                            npcUtil.tradeHasExactly(trade, params.tradeStew)
                        then
                            return quest:progressEvent(73, completeDialogueId)
                        else
                            return quest:progressEvent(43, pendingDialogueId, xi.questStatus.QUEST_ACCEPTED, 1)
                        end
                    end,

                    onTrigger = function(player, npc)
                        return quest:progressEvent(43, pendingDialogueId, xi.questStatus.QUEST_ACCEPTED, 1)
                    end,
                },

                onEventFinish =
                {
                    [73] = function(player, csid, option, npc)
                        if quest:complete(player) then
                            player:changeContainerSize(wardrobe.container, bagIncrease)
                            player:printToPlayer(string.format('Mog Wardrobe %d expanded to %d slots!', wardrobe.wardrobeNum, wardrobe.startSize + bagIncrease), xi.msg.channel.SYSTEM_3, '')
                            player:messageSpecial(params.message)
                            player:confirmTrade()
                        end
                    end
                },
            },
        },
    }

    return quest
end)

return m
