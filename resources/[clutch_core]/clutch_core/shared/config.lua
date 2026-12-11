--[[ Configuration PARTAGÉE du noyau. Valeurs lisibles côté client ET serveur.
     Ne JAMAIS mettre de secret ici (pas de mot de passe, pas de clé). ]]

Config = Config or {}

Config.ServerName   = 'CLUTCH PVP'
Config.Locale       = 'fr'            -- langue par défaut
Config.Debug        = false           -- true = logs verbeux en console (dev uniquement)

-- Préfixe utilisé pour tous les événements réseau, évite les collisions.
Config.EventPrefix  = 'clutch'

-- Couleurs de la charte (réutilisées par les notifications serveur/console).
Config.Colors = {
    primary   = '#7C3AED', -- violet électrique
    secondary = '#2563EB', -- bleu électrique
    danger    = '#EF4444',
    success   = '#22C55E',
}
