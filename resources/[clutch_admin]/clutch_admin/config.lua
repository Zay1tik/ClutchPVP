--[[ Paramètres du panel admin (section 18).
     RAPPEL SÉCURITÉ : ce fichier ne définit QUE des seuils. L'autorité reste
     100% serveur : chaque action re-vérifie le grade via clutch_permissions.
     Le client ne peut jamais s'auto-attribuer un droit. ]]
Admin = Admin or {}

Admin.Command = 'admin'          -- /admin ouvre le panel (si autorisé)

-- Grade MINIMUM requis par action. Modifier ici = re-vérifié serveur.
Admin.Perms = {
    open       = 'support',      -- ouvrir le panel + voir la liste des joueurs
    info       = 'support',      -- consulter la fiche détaillée d'un joueur
    teleport   = 'moderator',    -- se TP vers un joueur / le ramener
    heal       = 'moderator',    -- soigner un joueur
    kick       = 'moderator',
    banTemp    = 'admin',
    banPerm    = 'manager',
    unban      = 'admin',
    setElo     = 'admin',        -- gestion du classement
    currency   = 'admin',        -- gestion des récompenses (monnaie)
    resetStats = 'manager',
    setGrade   = 'manager',      -- gestion des grades (responsable+)
    logs       = 'admin',        -- lire les logs admin
}

Admin.MaxBanMinutes = 60 * 24 * 365     -- plafond ban temporaire (1 an)
Admin.LogLimit      = 40                -- entrées de logs affichées

-- Grades attribuables depuis le panel (l'ordre = affichage).
Admin.AssignableGrades = { 'player', 'support', 'moderator', 'admin', 'manager', 'founder' }
