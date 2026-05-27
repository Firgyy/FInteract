return {
    Style = 'default', -- Nom du dossier dans assets/
    
    Textures = {
        pin = 'pin',
        interact = 'interact',
        selected = 'selected',
        unselected = 'unselected',
        select_opt = 'select_opt',
        unselect_opt = 'unselect_opt',
    },
    
    -- Taille des sprites (ajuste selon tes images pour éviter la déformation)
    SpriteSizes = {
        pin = { width = 0.013, height = 0.020 },      -- Pin : ajuste selon le ratio de ton image pin.png
        interact = { width = 0.0185, height = 0.0333 }, -- Icône principale
        selectDot = { width = 0.015, height = 0.025 },  -- Point de sélection : cercle parfait (width = height)
    },
    
    -- Configuration des points de sélection (select_opt / unselect_opt)
    SelectDot = {
        -- Position relative (X, Y) - ajuste pour positionner le point à gauche des options
        position = { x = 0.018, y = 0.0 },  -- Position X = 0.018 (à gauche), Y = 0.0 (centré verticalement)
        -- Offset vertical par ligne (ajuste selon l'espacement entre les options)
        rowOffset = 0.03,  -- Espacement entre chaque option
        -- Offset vertical du point (ajuste pour aligner avec le texte)
        verticalOffset = -0.015,  -- Décalage vertical pour aligner avec le texte
        -- Position Y relative dans le sprite (0.014 = légèrement en dessous du centre)
        spriteY = 0.014,
    },
    
    Disable = {
        onDeath = true,
        onNuiFocus = true,
        onVehicle = false,
        onHandCuff = true,
    },
}

