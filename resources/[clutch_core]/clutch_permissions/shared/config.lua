--[[ Définition des grades. L'ordre = la hiérarchie (poids croissant).
     IMPORTANT : la source de vérité est le serveur. Un grade annoncé par le
     client n'est JAMAIS pris en compte (anti-triche, section 18 du cahier). ]]
Perms = Perms or {}

-- weight : plus le nombre est élevé, plus le grade a de pouvoir.
Perms.Grades = {
    support   = { label = 'Support',       weight = 10 },
    moderator = { label = 'Modérateur',    weight = 20 },
    admin     = { label = 'Administrateur', weight = 30 },
    manager   = { label = 'Responsable',   weight = 40 },
    founder   = { label = 'Fondateur',     weight = 50 },
}

-- Grade par défaut d'un joueur sans attribution.
Perms.DefaultGrade = 'player'
