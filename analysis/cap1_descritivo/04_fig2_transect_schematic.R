# =============================================================================
# 04_fig2_transect_schematic.R  –  Figura 2: desenho esquemático dos transectos
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: cada transecto visto "de lado", como um corte do mar.
#   - eixo x : distância (km) a partir da estação mais a oeste (lado da Groenlândia)
#   - eixo y : profundidade (m); o fundo cinza vem da profundidade de cada estação
#   - linhas tracejadas: as estações (onde o navio parou)
#   - faixa no topo: cobertura de gelo em cada estação (branco = gelo fechado)
# Não usamos mapa de batimetria: o fundo é ligado de estação a estação (esquema).
# ENTRA : data/processed/arkv_with_coordinates.csv
# SAI   : output/cap1/figures/fig2_transect_schematic.png
# =============================================================================

source("R/setup.R")

est <- load_stations()

# 1. Nome de cada painel: transecto, latitude e datas ---------------------------------
info <- do.call(rbind, lapply(split(est, est$transect), function(d) {
  datas <- format(as.Date(substr(d$date_time_utc, 1, 10)), "%d %b")
  data.frame(transect = d$transect[1],
             painel = sprintf("%s  ·  %.1f–%.1f °N  ·  %s to %s 1988  ·  n = %d",
                              d$transect[1], min(d$lat), max(d$lat),
                              min(datas), max(datas), nrow(d)))
}))
est$painel <- factor(info$painel[match(est$transect, info$transect)], levels = info$painel)

# 2. O fundo do mar como um polígono ----------------------------------------------
# Para cada transecto: pontos (distância, profundidade) + dois cantos lá embaixo.
PROF_MAX <- 3800
fundo <- do.call(rbind, lapply(split(est, est$painel), function(d) {
  data.frame(painel = d$painel[1],
             dist_km = c(d$dist_km, max(d$dist_km), 0),
             depth   = c(d$bottom_depth_m, PROF_MAX, PROF_MAX))
}))

# 3. Faixa de gelo: um retângulo por estação, acima da superfície -----------------
# A largura vai até o meio do caminho entre uma estação e a vizinha.
gelo <- do.call(rbind, lapply(split(est, est$painel), function(d) {
  x  <- d$dist_km
  meio <- (head(x, -1) + tail(x, -1)) / 2
  data.frame(painel = d$painel[1], ice_cover = d$ice_cover,
             xmin = c(x[1] - 4, meio), xmax = c(meio, tail(x, 1) + 4))
}))

# Números das estações em duas alturas alternadas, para não encavalarem
est$y_rotulo <- ifelse(ave(est$dist_km, est$transect, FUN = seq_along) %% 2 == 0, -900, -1250)

# 4. A figura ----------------------------------------------------------------------
fig2 <- ggplot(est) +
  # fundo do mar
  geom_polygon(data = fundo, aes(dist_km, depth), fill = "grey75", colour = "grey45",
               linewidth = 0.3) +
  # coluna d'água amostrada em cada estação
  geom_segment(aes(x = dist_km, xend = dist_km, y = 0, yend = bottom_depth_m,
                   colour = transect), linetype = "dashed", linewidth = 0.3) +
  # faixa de gelo
  geom_rect(data = gelo, aes(xmin = xmin, xmax = xmax, ymin = -650, ymax = -150,
                             fill = ice_cover), colour = "grey40", linewidth = 0.15) +
  # estação na superfície + número
  geom_point(aes(dist_km, 0, colour = transect), size = 2) +
  geom_text(aes(dist_km, y_rotulo, label = station), size = 2.4, colour = "grey20") +
  geom_hline(yintercept = 0, colour = "#3B6FB6", linewidth = 0.4) +
  facet_wrap(~ painel, ncol = 1) +      # um painel por transecto, mesma escala de x
  scale_y_reverse(breaks = seq(0, 3500, 1000), limits = c(PROF_MAX, -1450),
                  expand = c(0, 0)) +
  scale_x_continuous(breaks = seq(0, 300, 50), expand = c(0.01, 0)) +
  scale_colour_manual(values = COL_TRANSECT, guide = "none") +
  scale_fill_gradient(low = "#08519C", high = "white", limits = c(0, 1),
                      name = "Ice cover (fraction)",
                      guide = guide_colourbar(barwidth = unit(5, "cm"), title.vjust = 0.8)) +
  labs(x = "Distance from the westernmost station, i.e. towards Greenland on the left (km)",
       y = "Depth (m)",
       title = "Figure 2. Schematic cross-sections of the four transects",
       caption = wrap(paste(
         "Each panel is one transect seen from the side, with Greenland to the left (west) and the open",
         "Greenland Sea or Fram Strait to the right (east); all panels share the same distance scale.",
         "Dashed lines: stations (number above, = Polarstern station PS13/xxx). Grey area: sea floor, joined",
         "linearly between the bottom depths recorded at the stations (schematic; no bathymetric grid used).",
         "Top bar: sea-ice cover at each station (white = closed ice, dark blue = open water).",
         SOURCE_NOTE), 130)) +
  theme(strip.text = element_text(hjust = 0, face = "bold"),
        legend.position = "bottom", panel.grid.major.y = element_line(colour = "grey92"))

save_fig(fig2, "fig2_transect_schematic", height = 8)
