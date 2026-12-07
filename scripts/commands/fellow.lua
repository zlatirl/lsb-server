-----------------------------------
-- func: fellow
-- desc: Creates, summons, dismisses, edits or deletes the player's Adventuring Fellow
-----------------------------------
---@type TCommand
local commandObj = {}

commandObj.cmdprops =
{
    permission = 1,
    parameters = 'sss'
}

local function usage(player)
    player:printToPlayer('!fellow create | spawn | despawn | info | delete', xi.msg.channel.SYSTEM_3)
    player:printToPlayer('!fellow set <field> <value>   e.g. !fellow set level 50', xi.msg.channel.SYSTEM_3)
end

local function info(player)
    local data = player:getFellowData()
    if data == nil then
        player:printToPlayer('You have no fellow. Use !fellow create.', xi.msg.channel.SYSTEM_3)
        return
    end

    local keys = {}
    for key in pairs(data) do
        table.insert(keys, key)
    end

    table.sort(keys)

    for _, key in ipairs(keys) do
        player:printToPlayer(string.format('%s = %s', key, tostring(data[key])), xi.msg.channel.SYSTEM_3)
    end

    player:printToPlayer(string.format('Summoned: %s', player:getFellow() ~= nil and 'yes' or 'no'), xi.msg.channel.SYSTEM_3)
end

commandObj.onTrigger = function(player, action, field, value)
    if action == 'create' then
        if player:hasFellow() then
            player:printToPlayer('You already have a fellow.', xi.msg.channel.SYSTEM_3)
            return
        end

        player:setFellowData({ race = player:getRace() - 1, nameId = 0, size = 2, personality = 1 })
        player:printToPlayer('Fellow created.', xi.msg.channel.SYSTEM_3)
    elseif action == 'spawn' then
        if not player:hasFellow() then
            player:printToPlayer('You have no fellow. Use !fellow create.', xi.msg.channel.SYSTEM_3)
        elseif not player:spawnFellow() then
            player:printToPlayer('Your fellow could not be summoned. It may already be out, your party may be full, or fellows cannot be called here.', xi.msg.channel.SYSTEM_3)
        end
    elseif action == 'despawn' then
        player:despawnFellow()
    elseif action == 'info' then
        info(player)
    elseif action == 'delete' then
        player:deleteFellow()
        player:printToPlayer('Fellow deleted.', xi.msg.channel.SYSTEM_3)
    elseif action == 'set' and field ~= nil and tonumber(value) ~= nil then
        if not player:hasFellow() then
            player:printToPlayer('You have no fellow. Use !fellow create.', xi.msg.channel.SYSTEM_3)
            return
        end

        player:setFellowData({ [field] = tonumber(value) })
        player:printToPlayer(string.format('Fellow %s set to %s.', field, value), xi.msg.channel.SYSTEM_3)
    else
        usage(player)
    end
end

return commandObj
