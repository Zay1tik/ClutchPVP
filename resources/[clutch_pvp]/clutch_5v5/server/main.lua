--[[ clutch_5v5 — enregistre le mode auprès du moteur et expose les commandes. ]]
exports.clutch_teammatch:registerMode('5v5', Mode5v5)

RegisterCommand('5v5', function(source, args)
    local sub = (args[1] or ''):lower()
    if sub == 'queue' then
        exports.clutch_teammatch:enqueue(source, '5v5')
    elseif sub == 'leave' then
        exports.clutch_teammatch:dequeue(source, '5v5')
    else
        TriggerClientEvent('clutch:notify', source, 'info', '/5v5 queue | leave  (utilise /party pour jouer en équipe)')
    end
end, false)
