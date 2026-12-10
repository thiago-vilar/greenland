# =============================================================================
# 05_fig3_variable_maps.R  –  Figura 3: mapas das quatro variáveis
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: o mesmo mapa 6 vezes; em cada um, a cor das estações
#   mostra uma variável: (a) produção de ovos, (b) gelo, (c) clorofila, (d) temperatura,
#   (e) nitrato e (f) silicato médios de 0–80 m (descritivos; passo 11).
#   Lado a lado, dá para comparar os padrões espaciais.
# ENTRA : data/processed/arkv_with_coordinates.csv, data/processed/nutrients_0_80m.csv,
#         data/raw/basemap/*.gpkg
# SAI   : output/cap1/figures/fig3_variable_maps.png
# =============================================================================

source("R/setup.R")
suppressMessages(sf_use_s2(FALSE))

# BLOCO 1. Dados e mapa-base ---------------------------------------------------------
est    <- load_stations(nutrients = TRUE)
est_sf <- st_as_sf(est, coords = c("lon", "lat"), crs = 4326)
base   <- load_basemap()
n_classes <- nlevels(base$bathy$depth_class)

# Recorte mais próximo das estações (cada painel é pequeno): só onde há dados
lim <- map_limits(lon = c(-19, -18, 10, 10), lat = c(71.3, 79.4, 79.4, 71.3), pad_km = 30)

# T1–T4 ao lado da estação mais a leste
rot <- do.call(rbind, lapply(split(est, est$transect), function(d) d[which.max(d$lon), ]))
rot$lon <- rot$lon + 2.2
rot_sf <- st_as_sf(rot, coords = c("lon", "lat"), crs = 4326)

# BLOCO 2. Uma função que desenha UM painel ---------------------------------------------
# Só mudam a variável, a escala de cor e o título. Uma função evita repetir o código 6 vezes.
# O fundo é cinza (batimetria em tons de cinza) para não competir com as cores dos dados.
painel <- function(variavel, escala, titulo) {
  ggplot() +
    geom_sf(data = base$bathy, aes(alpha = depth_class), fill = "grey35", colour = NA,
            show.legend = FALSE) +
    scale_alpha_manual(values = seq(0.05, 0.45, length.out = n_classes)) +
    geom_sf(data = base$land, fill = "#E3DCCB", colour = "grey50", linewidth = 0.15) +
    geom_sf(data = base$glaciers, fill = "white", colour = NA) +
    # pontos ordenados: valores altos desenhados por cima
    geom_sf(data = est_sf[order(est_sf[[variavel]]), ], aes(fill = .data[[variavel]]),
            shape = 21, size = 2.6, stroke = 0.3, colour = "black") +
    geom_sf_text(data = rot_sf, aes(label = transect), size = 3, fontface = "bold") +
    escala +
    coord_sf(crs = PROJ, xlim = lim$x, ylim = lim$y, expand = FALSE) +
    labs(title = titulo, x = NULL, y = NULL) +
    theme(panel.background = element_rect(fill = "#B8B8B8"),   # cor do mar profundo
          panel.grid.major = element_line(colour = "white", linewidth = 0.2),
          axis.text  = element_text(size = 7),
          plot.title = element_text(size = 10, face = "bold"),
          legend.position = "right",
          legend.key.height = unit(0.9, "cm"), legend.key.width = unit(0.3, "cm"))
}

# BLOCO 3. Escalas de cor (cada variável tem a sua) ---------------------------------------
# - ovos: raiz quadrada, para os valores baixos não "sumirem" (muitas estações perto de 0)
# - gelo: azul-escuro (mar aberto) até branco (gelo)
# - clorofila: logarítmica (os valores vão de 7 a 210 mg m-2)
# - temperatura: divergente, centrada em 0 °C (azul = frio, vermelho = quente)
# - nitrato e silicato: amarelo (pouco, esgotado) a azul-escuro (muito)
pa <- painel("egg_production",
             scale_fill_viridis_c(option = "magma", trans = "sqrt", breaks = c(0, 1, 4, 9),
                                  name = "eggs\nfemale⁻¹\nd⁻¹"),
             "a  Egg production")
pb <- painel("ice_cover",
             scale_fill_gradient(low = "#08519C", high = "white", limits = c(0, 1),
                                 name = "fraction"),
             "b  Sea-ice cover")
pc <- painel("chl_integrated",
             scale_fill_viridis_c(option = "viridis", trans = "log10",
                                  breaks = c(10, 30, 100), name = "mg m⁻²\n(log)"),
             "c  Integrated chlorophyll a")
pd <- painel("temp_mean",
             scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                                  midpoint = 0, name = "°C"),
             "d  Mean water temperature")
pe <- painel("no3_0_80",
             scale_fill_distiller(palette = "YlGnBu", direction = 1, name = "µmol L⁻¹"),
             "e  Nitrate, 0–80 m mean")
pf <- painel("si_0_80",
             scale_fill_distiller(palette = "YlGnBu", direction = 1, name = "µmol L⁻¹"),
             "f  Silicate, 0–80 m mean")

# BLOCO 4. Montar e salvar -----------------------------------------------------------------
fig3 <- (pa + pb) / (pc + pd) / (pe + pf) +
  plot_annotation(
    title = "Figure 3. Maps of egg production and environmental variables",
    caption = wrap(paste(
      "Same map in every panel, zoomed to the sampled area (see Figure 1 for context); colour shows",
      "the value measured at each station. (a) Egg production rate of Calanus finmarchicus, square-root",
      "colour scale; (b) fraction of the sea surface covered by ice (0 = open water, 1 = closed ice);",
      "(c) chlorophyll a integrated over the water column, log colour scale; (d) mean water-column",
      "temperature, colour scale centred at 0 °C; (e) nitrate and (f) silicate, mean of the upper 80 m",
      "(trapezoidal integral / 80 m) from bottle samples (Kattner et al. 2016, doi:10.1594/PANGAEA.867129);",
      "described here, not used as explanatory variables. Grey shades: depth (darker = deeper, ETOPO 2022).",
      "Points with higher values are drawn on top.", SOURCE_NOTE)))

save_fig(fig3, "fig3_variable_maps", height = 9.8)
