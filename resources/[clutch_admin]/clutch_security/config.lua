--[[ Paramètres de sécurité (section 19). Centralisé : toutes les ressources
     passent par les exports de clutch_security. Ces valeurs sont des SEUILS ;
     l'autorité reste le serveur. On NE bannit JAMAIS automatiquement : on
     compte, on journalise, on alerte les admins pour revue humaine. ]]
Security = Security or {}

-- Limites par "clé" d'action : max occurrences par fenêtre glissante (ms).
-- Pensées pour du jeu NORMAL : au-delà = comportement anormal (spam/forge).
Security.Limits = {
    ['ffa:death']  = { max = 8,  window = 10000 },  -- mourir 8x/10s = anormal
    ['ffa:kill']   = { max = 14, window = 10000 },  -- enchaîner les kills trop vite
    ['duel:death'] = { max = 6,  window = 10000 },
    ['team:death'] = { max = 6,  window = 10000 },
    ['cmd:queue']  = { max = 12, window = 10000 },  -- spam de file d'attente
    ['cmd:invite'] = { max = 10, window = 10000 },  -- spam d'invitations
    ['cmd:admin']  = { max = 6,  window = 10000 },
    ['generic']    = { max = 40, window = 10000 },  -- repli pour clé inconnue
}

-- Gestion des signalements ("flags").
Security.AlertThreshold = 5       -- nb de flags récents avant alerte RENFORCÉE
Security.FlagWindow     = 60000   -- durée de vie d'un flag (ms) — ils retombent
Security.AlertCooldown  = 15000   -- anti-spam d'alertes admin pour un même joueur

-- Grade minimum qui reçoit les alertes de sécurité en jeu.
Security.AlertGrade = 'moderator'
