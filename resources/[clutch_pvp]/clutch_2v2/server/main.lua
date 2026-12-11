--[[ clutch_2v2 — enregistre le mode auprès du moteur et expose les commandes. ]]
exports.clutch_teammatch:registerMode('2v2', Mode2v2)

RegisterCommand('2v2', function(source, args)
    local sub = (args[1] or ''):lower()
    if sub == 'queue' then
        exports.clutch_teammatch:enqueue(source, '2v2')
    elseif sub == 'leave' then
        exports.clutch_teammatch:dequeue(source, '2v2')
    else
        TriggerClientEvent('clutch:notify', source, 'info', '/2v2 queue | leave  (utilise /party pour jouer en équipe)')
    end
end, false)
