--[[ clutch_2v2 — enregistre le mode auprès du matchmaking central et expose les commandes. ]]
exports.clutch_matchmaking:registerMode('2v2', Mode2v2)

RegisterCommand('2v2', function(source, args)
    local sub = (args[1] or ''):lower()
    if sub == 'queue' then
        exports.clutch_matchmaking:enqueue(source, '2v2')
    elseif sub == 'leave' or sub == 'cancel' then
        exports.clutch_matchmaking:dequeue(source)
    else
        TriggerClientEvent('clutch:notify', source, 'info', '/2v2 queue | leave  (utilise /party pour jouer en équipe)')
    end
end, false)
