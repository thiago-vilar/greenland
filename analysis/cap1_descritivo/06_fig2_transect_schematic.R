# =============================================================================
# 06_fig2_transect_schematic.R  –  Figura 2: desenho esquemático dos transectos
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: cada transecto visto "de lado", como um corte do mar.
#   - eixo x : distância (km) a partir da estação mais a oeste (Groenlândia)
#   - eixo y : profundidade (m); a área cinza é o fundo do mar
#   - linhas tracejadas: as estações (onde o navio parou)
#   - faixa no topo: cobertura de gelo em cada estação (branco = gelo fechado)
# O fundo do mar é ligado de estação a estação (esquema, sem mapa batimétrico).
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
# SAI   : output/cap1/figures/fig2_transect_schematic.png
# PACOTES: ggplot2, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)

dir.create("output/cap1/figures", recursive = TRUE, showWarnings = FALSE)

cores_transecto <- c(T1 = "#E69F00", T2 = "#56B4E9", T3 = "#009E73", T4 = "#CC79A7")
PROF_MAX <- 3800   # profundidade máxima do desenho (m)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))


# 1. Ler os dados --------------------------------------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")
est <- est[order(est$transect, est$dist_km), ]     # de oeste para leste em cada transecto


# 2. Título de cada painel: transecto, latitudes, datas e número de estações ----
# Exemplo: "T1  ·  71.7–72.0 °N  ·  09 jun a 10 jun 1988  ·  n = 10"
est$painel <- NA
for (tr in c("T1", "T2", "T3", "T4")) {
  linhas_tr <- est$transect == tr
  d <- est[linhas_tr, ]
  datas <- as.Date(substr(d$date_time_utc, 1, 10))          # "1988-06-09T..." -> data
  titulo <- sprintf("%s  ·  %.1f–%.1f °N  ·  %s jun a %s jun 1988  ·  n = %d",
                    tr, min(d$lat), max(d$lat),
                    format(min(datas), "%d"), format(max(datas), "%d"), nrow(d))
  est$painel[linhas_tr] <- titulo
}
# A ordem dos painéis segue T1, T2, T3, T4
est$painel <- factor(est$painel, levels = unique(est$painel))


# 3. O fundo do mar como um polígono, um por transecto --------------------------
# Pontos (distância, profundidade) de cada estação + dois cantos lá embaixo,
# para o polígono "fechar" no fundo da figura.
fundo <- data.frame()
for (p in levels(est$painel)) {
  d <- est[est$painel == p, ]
  poligono <- data.frame(painel  = p,
                         dist_km = c(d$dist_km,        max(d$dist_km), 0),
                         depth   = c(d$bottom_depth_m, PROF_MAX,       PROF_MAX))
  fundo <- rbind(fundo, poligono)
}
fundo$painel <- factor(fundo$painel, levels = levels(est$painel))


# 4. Faixa de gelo: um retângulo por estação, acima da superfície ---------------
# Cada retângulo vai até o meio do caminho entre a estação e a vizinha.
gelo <- data.frame()
for (p in levels(est$painel)) {
  d <- est[est$painel == p, ]
  x <- d$dist_km
  meios <- (head(x, -1) + tail(x, -1)) / 2       # pontos médios entre vizinhas
  retangulos <- data.frame(painel    = p,
                           ice_cover = d$ice_cover,
                           xmin      = c(x[1] - 4, meios),
                           xmax      = c(meios, tail(x, 1) + 4))
  gelo <- rbind(gelo, retangulos)
}
gelo$painel <- factor(gelo$painel, levels = levels(est$painel))

# Números das estações em duas alturas alternadas, para não ficarem encavalados
est$y_rotulo <- NA
for (p in levels(est$painel)) {
  linhas_p <- which(est$painel == p)
  posicao  <- seq_along(linhas_p)                          # 1, 2, 3, ...
  est$y_rotulo[linhas_p] <- ifelse(posicao %% 2 == 0, -900, -1250)
}


# 5. Legenda explicativa --------------------------------------------------------
legenda <- paste(
  "Cada painel é um transecto visto de lado, com a Groenlândia à esquerda (oeste) e o Mar da",
  "Groenlândia aberto ou o Estreito de Fram à direita (leste); todos os painéis têm a mesma escala de distância.",
  "Linhas tracejadas: estações (número acima = estação PS13/xxx do Polarstern). Área cinza: fundo do mar, ligado",
  "linearmente entre as profundidades registradas nas estações (esquemático; sem grade batimétrica).",
  "Barra superior: cobertura de gelo em cada estação (branco = gelo fechado, azul-escuro = água aberta).",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.",
  "Posições e profundidades: relatório do cruzeiro (Spindler 1989, Anexo A.2, doi:10.2312/BzP_0059_1989).")
legenda <- paste(strwrap(legenda, width = 130), collapse = "\n")


# 6. A figura, camada por camada ------------------------------------------------
fig2 <- ggplot(est) +
  # fundo do mar
  geom_polygon(data = fundo, aes(x = dist_km, y = depth),
               fill = "grey75", colour = "grey45", linewidth = 0.3) +
  # coluna d'água de cada estação
  geom_segment(aes(x = dist_km, xend = dist_km, y = 0, yend = bottom_depth_m, colour = transect),
               linetype = "dashed", linewidth = 0.3) +
  # faixa de gelo
  geom_rect(data = gelo, aes(xmin = xmin, xmax = xmax, ymin = -650, ymax = -150, fill = ice_cover),
            colour = "grey40", linewidth = 0.15) +
  # estação na superfície e seu número
  geom_point(aes(x = dist_km, y = 0, colour = transect), size = 2) +
  geom_text(aes(x = dist_km, y = y_rotulo, label = station), size = 2.4, colour = "grey20") +
  # linha da superfície do mar
  geom_hline(yintercept = 0, colour = "#3B6FB6", linewidth = 0.4) +
  # um painel por transecto, um embaixo do outro
  facet_wrap(~ painel, ncol = 1) +
  # eixos: profundidade cresce para baixo (scale_y_reverse)
  scale_y_reverse(breaks = seq(0, 3500, 1000), limits = c(PROF_MAX, -1450), expand = c(0, 0)) +
  scale_x_continuous(breaks = seq(0, 300, 50), expand = c(0.01, 0)) +
  scale_colour_manual(values = cores_transecto, guide = "none") +
  scale_fill_gradient(low = "#08519C", high = "white", limits = c(0, 1),
                      name = "Cobertura de gelo (fração)",
                      guide = guide_colourbar(barwidth = unit(5, "cm"), title.vjust = 0.8)) +
  labs(x = "Distância à estação mais a oeste, isto é, Groenlândia à esquerda (km)",
       y = "Profundidade (m)",
       title = "Figura 2. Seções esquemáticas dos quatro transectos",
       caption = legenda) +
  theme(strip.text = element_text(hjust = 0, face = "bold"),
        legend.position = "bottom")


# 7. Salvar --------------------------------------------------------------------
ggsave("output/cap1/figures/fig2_transect_schematic.png", fig2,
       width = 7.2, height = 8, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig2_transect_schematic.png\n")
