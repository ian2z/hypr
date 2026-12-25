-- =============================================================================
-- Monitor Configuration
-- =============================================================================

-- Tela interna do laptop (resolução nativa e taxa de atualização)
hl.monitor({
    output   = "eDP-1",
    mode     = "highres",
    position = "auto",
    scale    = 1.25,
})

-- Qualquer projetor ou monitor externo (HDMI/DP) espelha automaticamente a tela do laptop
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
    mirror   = "eDP-1",
})
