Identity = Identity or {}

-- Type d'identifiant utilisé comme clé primaire du joueur en base.
-- 'license' est stable et recommandé (lié au compte Rockstar/Cfx).
Identity.PrimaryIdentifier = 'license'

-- Nom par défaut si le pseudo du joueur est illisible.
Identity.DefaultName = 'Joueur'

-- Division de départ (doit correspondre au premier palier de clutch_ranked).
Identity.DefaultDivision = 'Silver'

-- Champs du profil envoyés au CLIENT (sous-ensemble sûr, lecture seule côté client).
-- Les valeurs restent autoritaires côté serveur ; le client ne fait que les afficher.
Identity.PublicFields = {
    'name', 'kills', 'deaths', 'wins', 'losses',
    'elo', 'division', 'playtime', 'currency', 'grade',
}

-- Intervalle (secondes) d'écriture groupée des stats en base (anti-spam SQL).
Identity.FlushInterval = 30
