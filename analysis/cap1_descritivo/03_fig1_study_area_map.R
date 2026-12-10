# =============================================================================
# 03_fig1_study_area_map.R  –  Figura 1: mapa da área de estudo
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: o relevo do fundo do mar, a rota do navio, as 48
#   estações organizadas em 4 transectos e as duas correntes principais.
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
#         data/processed/cruise_track.csv           (passo 02)
#         data/raw/basemap/*.gpkg                   (batimetria e geleiras)
# SAI   : output/cap1/figures/fig1_study_area_map.png
# =============================================================================

source("R/setup.R")
library(ggspatial)
suppressMessages(sf_use_s2(FALSE))   # recortes simples em lat/lon

# BLOCO 1. Dados --------------------------------------------------------------------
est  <- load_stations()
rota <- read.csv("data/processed/cruise_track.csv")
base <- load_basemap()               # lista com land, bathy e glaciers

# Tabela -> objeto espacial (sf). crs = 4326 quer dizer "coordenadas lon/lat em graus".
est_sf  <- st_as_sf(est, coords = c("lon", "lat"), crs = 4326)
rota_sf <- st_sfc(st_linestring(as.matrix(rota[ , c("lon", "lat")])), crs = 4326)

# Uma linha por transecto, ligando as estações em ordem
linhas_tr <- do.call(rbind, lapply(split(est, est$transect), function(d) {
  d <- d[order(d$station), ]
  st_sf(transect = d$transect[1],
        geometry = st_sfc(st_linestring(as.matrix(d[ , c("lon", "lat")])), crs = 4326))
}))

# BLOCO 2. Rótulos -------------------------------------------------------------------
# Posições escolhidas à mão (lon/lat) para não cobrir as estações.
lugares <- data.frame(
  nome = c("GROENLÂNDIA", "SVALBARD", "Estreito de Fram", "Mar da Groenlândia"),
  lon  = c(-27, 17.5, -1, -4.5),
  lat  = c(78.0, 78.6, 80.3, 72.4),
  tipo = c("land", "land", "sea", "sea"))
lugares_sf <- st_as_sf(lugares, coords = c("lon", "lat"), crs = 4326)

# T1–T4 ao lado da estação mais a leste de cada transecto
rot_tr <- do.call(rbind, lapply(split(est, est$transect), function(d) d[which.max(d$lon), ]))
rot_tr$lon <- rot_tr$lon + 1.8
rot_tr_sf <- st_as_sf(rot_tr, coords = c("lon", "lat"), crs = 4326)

# Correntes (esquema simplificado, segundo Hirche et al. 1991, Fig. 1)
seta <- function(lon, lat) st_sfc(st_linestring(cbind(lon, lat)), crs = 4326)
correntes <- st_sf(nome = c("EGC", "WSC"),
                   geometry = c(seta(c(-9, -12.5, -16, -19.5), c(80.0, 77.6, 75.2, 73.0)),
                                seta(c(10, 9.5, 8.5),        c(76.0, 77.8, 79.6))))
rot_corr <- st_as_sf(data.frame(nome = c("EGC", "WSC"), lon = c(-13.3, 12),
                                lat = c(78.9, 77.0)), coords = c("lon", "lat"), crs = 4326)

# BLOCO 3. Mapa principal --------------------------------------------------------------
lim <- LIM_STUDY   # retângulo do mapa, definido em R/setup.R
n_classes <- nlevels(base$bathy$depth_class)

# Paralelos (de 2 em 2°) e meridianos (de 10 em 10°), desenhados POR CIMA da batimetria.
# Nesta projeção os paralelos são curvos: o número no eixo da esquerda vale só na borda.
# As linhas mostram que, no centro do mapa, T4 está em ~79 °N.
grade_geo <- st_graticule(lat = seq(68, 82, 2), lon = seq(-40, 30, 10), crs = 4326)

mapa <- ggplot() +
  # camada 1: profundidade (cores do claro = raso ao escuro = fundo)
  geom_sf(data = base$bathy, aes(fill = depth_class), colour = NA) +
  scale_fill_manual(values = BATHY_BLUE(n_classes), name = "Profundidade (m)") +
  # camada 2: continentes e geleiras
  geom_sf(data = base$land, fill = "#E3DCCB", colour = "grey45", linewidth = 0.2) +
  geom_sf(data = base$glaciers, fill = "white", colour = NA) +
  # camada 2b: paralelos e meridianos
  geom_sf(data = grade_geo, colour = alpha("white", 0.55), linewidth = 0.25) +
  # camada 3: rota do navio
  geom_sf(data = rota_sf, colour = "grey15", linewidth = 0.3, linetype = "22") +
  # camada 4: correntes
  geom_sf(data = correntes, colour = c("#7FB3E8", "#E8544A"), linewidth = 1.1,
          arrow = arrow(length = unit(2.5, "mm"), type = "closed")) +
  geom_sf_label(data = rot_corr, aes(label = nome), colour = c("#1F4E8C", "#B0281E"),
                size = 3, fontface = "bold", linewidth = 0, fill = alpha("white", 0.75)) +
  # camada 5: transectos e estações (a nova escala de cor 'fill' exige o pacote ggnewscale;
  # para evitar mais um pacote, as estações usam 'colour' e um círculo preto por baixo)
  geom_sf(data = linhas_tr, colour = "black", linewidth = 0.7) +
  geom_sf(data = est_sf, colour = "black", size = 2.9) +
  geom_sf(data = est_sf, aes(colour = transect), size = 2.2) +
  geom_sf_label(data = rot_tr_sf, aes(label = transect, colour = transect),
                fontface = "bold", size = 3.6, linewidth = 0, fill = alpha("white", 0.8),
                show.legend = FALSE) +
  scale_colour_manual(values = COL_TRANSECT, name = "Transecto") +
  # camada 6: nomes de lugares
  geom_sf_text(data = lugares_sf[lugares$tipo == "land", ], aes(label = nome),
               size = 3.2, fontface = "bold", colour = "grey20") +
  geom_sf_text(data = lugares_sf[lugares$tipo == "sea", ], aes(label = nome),
               size = 3.2, fontface = "italic", colour = "white") +
  # escala e norte
  annotation_scale(location = "bl", width_hint = 0.22, text_cex = 0.75,
                   height = unit(2, "mm"), bar_cols = c("grey15", "white")) +
  annotation_north_arrow(location = "tl", height = unit(9, "mm"), width = unit(7, "mm"),
                         style = north_arrow_fancy_orienteering(text_size = 7)) +
  coord_sf(crs = PROJ, xlim = lim$x, ylim = lim$y, expand = FALSE,
           label_axes = list(left = "N", bottom = "E")) +
  scale_x_continuous(breaks = seq(-40, 30, 10)) +
  scale_y_continuous(breaks = seq(68, 82, 2)) +
  guides(colour = guide_legend(order = 1, override.aes = list(size = 3)),
         fill   = guide_legend(order = 2)) +
  labs(x = NULL, y = NULL) +
  # fundo do painel na cor de mar profundo: preenche pequenas falhas entre polígonos
  theme(panel.background = element_rect(fill = BATHY_BLUE(n_classes)[n_classes - 1]),
        legend.key = element_rect(fill = "white", colour = NA),
        panel.grid.major = element_line(colour = alpha("white", 0.35), linewidth = 0.3))

# BLOCO 4. Mapa de localização (canto inferior direito) -----------------------------------
polar <- "+proj=stere +lat_0=90 +lon_0=-5 +datum=WGS84 +units=m"
terra_polar <- suppressMessages(suppressWarnings(st_crop(st_make_valid(
  rnaturalearth::ne_countries(scale = "small", returnclass = "sf")),
  xmin = -180, xmax = 180, ymin = 45, ymax = 90)))
caixa <- st_as_sfc(st_bbox(c(xmin = lim$x[1], xmax = lim$x[2],
                             ymin = lim$y[1], ymax = lim$y[2]), crs = st_crs(PROJ)))
inset <- ggplot() +
  geom_sf(data = terra_polar, fill = "grey65", colour = NA) +
  geom_sf(data = caixa, fill = NA, colour = "#D55E00", linewidth = 0.8) +
  coord_sf(crs = polar, xlim = c(-3.5e6, 3.5e6), ylim = c(-3.5e6, 3.5e6), expand = FALSE) +
  theme_void() +
  theme(panel.background = element_rect(fill = "white", colour = "grey30", linewidth = 0.4))

# BLOCO 5. Montar, legendar e salvar ---------------------------------------------------------
legenda <- wrap(paste(
  "Pontos: as 48 estações onde a produção de ovos de Calanus finmarchicus foi medida, em quatro",
  "transectos hidrobiológicos (T1, ~72 °N, 9-10 de junho de 1988, a T4, ~79 °N no Estreito de Fram, 25-29 de junho",
  "de 1988); em cada transecto o navio trabalhou de leste (mar aberto) para oeste (Groenlândia). Linha tracejada: rota",
  "do RV Polarstern no cruzeiro ARK V/2 a partir de 8 de junho de 1988 (Miller 2015, doi:10.1594/PANGAEA.855904).",
  "Setas: correntes principais, esquemáticas, segundo Hirche et al. (1991): EGC = Corrente da Groenlândia Oriental (água",
  "Polar fria); WSC = Corrente de Spitsbergen Ocidental (água Atlântica quente). Tons de azul: classes de profundidade",
  "(ETOPO 2022, via ggOceanMapsLargeData); branco em terra: geleiras e manto de gelo (Natural Earth).",
  "Linhas brancas finas: paralelos a cada 2° e meridianos a cada 10° (os paralelos são curvos nesta",
  "projeção, por isso os rótulos valem na borda do mapa). Detalhe: localização no Ártico. Projeção azimutal",
  "equivalente de Lambert.", SOURCE_NOTE))

fig1 <- mapa + inset_element(inset, left = 0.70, bottom = 0.02, right = 0.98, top = 0.29) +
  plot_annotation(title = "Figura 1. Área de estudo: cruzeiro ARK V/2 (RV Polarstern), junho de 1988",
                  caption = legenda)

save_fig(fig1, "fig1_study_area_map", height = 7.0)
