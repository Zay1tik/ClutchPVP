--[[ clutch_5v5 — enregistre le mode auprès du matchmaking central et expose les commandes. ]]
exports.clutch_matchmaking:registerMode('5v5', Mode5v5)

RegisterCommand('5v5', function(source, args)
    local sub = (args[1] or ''):lower()
    if sub == 'queue' then
        exports.clutch_matchmaking:enqueue(source, '5v5')
    elseif sub == 'leave' or sub == 'cancel' then
        exports.clutch_matchmaking:dequeue(source)
    else
        TriggerClientEvent('clutch:notify', source, 'info', '/5v5 queue | leave  (utilise /party pour jouer en équipe)')
    end
end, false)
