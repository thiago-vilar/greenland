# =============================================================================
# 05_fig1_study_area_map.R  –  Figura 1: mapa da área de estudo
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: o relevo do fundo do mar, a rota do navio, as 48
#   estações em 4 transectos e as duas correntes principais.
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
#         data/processed/cruise_track.csv           (passo 02)
#         data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg
#         data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg
# SAI   : output/cap1/figures/fig1_study_area_map.png
# PACOTES: ggplot2 (gráfico), sf (mapas), patchwork (mapa pequeno no canto),
#          ggspatial (barra de escala e seta do norte),
#          rnaturalearth + rnaturalearthdata (contorno dos continentes),
#          ragg (salvar PNG nítido)
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(sf)
library(patchwork)
library(ggspatial)
sf_use_s2(FALSE)   # recortes simples em lat/lon (sem geometria esférica)

dir.create("output/cap1/figures", recursive = TRUE, showWarnings = FALSE)

# Cores dos transectos (paleta Okabe-Ito, legível por pessoas com daltonismo)
cores_transecto <- c(T1 = "#E69F00", T2 = "#56B4E9", T3 = "#009E73", T4 = "#CC79A7")

# Projeção do mapa: Lambert Azimutal de Áreas Iguais, centrada na área de estudo.
# Em latitudes altas, o mapa "lat/lon" comum estica tudo na horizontal; esta
# projeção mantém áreas e distâncias próximas da realidade.
projecao <- "+proj=laea +lat_0=76 +lon_0=-4 +datum=WGS84 +units=m"

# Aparência das figuras: fundo branco, letras tamanho 10, título em negrito,
# legenda explicativa (caption) alinhada à esquerda, em cinza.
theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))


# 1. Ler os dados --------------------------------------------------------------
est  <- read.csv("data/processed/arkv_with_coordinates.csv")
est$transect <- factor(est$transect, levels = c("T1", "T2", "T3", "T4"))
rota <- read.csv("data/processed/cruise_track.csv")

# Tabela -> objeto espacial (sf). crs = 4326 quer dizer "lon/lat em graus".
est_sf <- st_as_sf(est, coords = c("lon", "lat"), crs = 4326)

# A rota é uma única linha que passa por todos os pontos registrados
rota_matriz <- as.matrix(rota[, c("lon", "lat")])
rota_sf     <- st_sfc(st_linestring(rota_matriz), crs = 4326)


# 2. Ler o mapa-base (já recortado para a área; não precisa de internet) --------
# Continentes (pacote rnaturalearth), recortados ao redor da área de estudo
terra <- rnaturalearth::ne_countries(scale = "medium", returnclass = "sf")
terra <- st_make_valid(terra)
terra <- suppressWarnings(st_crop(terra, xmin = -45, xmax = 40, ymin = 62, ymax = 85))
terra <- st_transform(terra, projecao)

# Batimetria (ETOPO 2022): polígonos por faixa de profundidade
batimetria <- st_read("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg", quiet = TRUE)
batimetria$depth_class <- factor(batimetria$depth_class, levels = batimetria$depth_class)
n_classes <- nlevels(batimetria$depth_class)

# Geleiras e manto de gelo (Natural Earth)
geleiras <- st_read("data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg", quiet = TRUE)

# Paleta de azuis da batimetria: do claro (raso) ao escuro (fundo)
azuis <- colorRampPalette(c("#DCEAF7", "#08306B"))(n_classes)


# 3. Linhas dos transectos (uma linha ligando as estações de cada transecto) ----
linhas_tr <- NULL
for (tr in c("T1", "T2", "T3", "T4")) {
  d <- est[est$transect == tr, ]
  d <- d[order(d$station), ]                         # na ordem de amostragem
  linha <- st_sf(transect = tr,
                 geometry = st_sfc(st_linestring(as.matrix(d[, c("lon", "lat")])), crs = 4326))
  linhas_tr <- rbind(linhas_tr, linha)
}
linhas_tr$transect <- factor(linhas_tr$transect, levels = c("T1", "T2", "T3", "T4"))


# 4. Rótulos -------------------------------------------------------------------
# Nomes de lugares, em posições escolhidas à mão para não cobrir as estações
lugares <- data.frame(nome = c("GROENLÂNDIA", "SVALBARD", "Estreito de Fram", "Mar da Groenlândia"),
                      lon  = c(-27, 17.5, -1, -4.5),
                      lat  = c(78.0, 78.6, 80.3, 72.4),
                      tipo = c("terra", "terra", "mar", "mar"))
lugares_terra <- st_as_sf(lugares[lugares$tipo == "terra", ], coords = c("lon", "lat"), crs = 4326)
lugares_mar   <- st_as_sf(lugares[lugares$tipo == "mar", ],   coords = c("lon", "lat"), crs = 4326)

# "T1" a "T4" ao lado da estação mais a leste de cada transecto
rotulos_tr <- data.frame()
for (tr in c("T1", "T2", "T3", "T4")) {
  d <- est[est$transect == tr, ]
  mais_leste <- d[which.max(d$lon), c("transect", "lon", "lat")]
  mais_leste$lon <- mais_leste$lon + 1.8           # um pouco à direita do ponto
  rotulos_tr <- rbind(rotulos_tr, mais_leste)
}
rotulos_tr_sf <- st_as_sf(rotulos_tr, coords = c("lon", "lat"), crs = 4326)

# Correntes (esquema simplificado, segundo Hirche et al. 1991, Fig. 1)
#   EGC = Corrente da Groenlândia Oriental (água polar, fria, desce para o sul)
#   WSC = Corrente de Spitsbergen Ocidental (água atlântica, quente, sobe)
egc <- st_linestring(cbind(c(-9, -12.5, -16, -19.5), c(80.0, 77.6, 75.2, 73.0)))
wsc <- st_linestring(cbind(c(10, 9.5, 8.5),          c(76.0, 77.8, 79.6)))
correntes <- st_sf(nome = c("EGC", "WSC"), geometry = st_sfc(egc, wsc, crs = 4326))
rotulos_corr <- st_as_sf(data.frame(nome = c("EGC", "WSC"), lon = c(-13.3, 12), lat = c(78.9, 77.0)),
                         coords = c("lon", "lat"), crs = 4326)


# 5. Limites do mapa -----------------------------------------------------------
# Em projeções polares, "de -23° a 14° de longitude" não forma um retângulo.
# Por isso projetamos 4 pontos que precisam aparecer e pegamos o retângulo que
# os contém, com 40 km de folga em cada lado.
cantos <- data.frame(lon = c(-23, -18, 14, 12), lat = c(71, 79.8, 79.8, 70.6))
cantos <- st_transform(st_as_sf(cantos, coords = c("lon", "lat"), crs = 4326), projecao)
caixa  <- st_bbox(cantos)
folga  <- 40 * 1000                                   # 40 km em metros
lim_x  <- c(caixa[["xmin"]] - folga, caixa[["xmax"]] + folga)
lim_y  <- c(caixa[["ymin"]] - folga, caixa[["ymax"]] + folga)

# Paralelos (de 2 em 2°) e meridianos (de 10 em 10°) desenhados sobre o mar
grade_geo <- st_graticule(lat = seq(68, 82, 2), lon = seq(-40, 30, 10), crs = 4326)


# 6. Mapa principal, camada por camada ------------------------------------------
mapa <- ggplot() +
  # (a) profundidade do mar
  geom_sf(data = batimetria, aes(fill = depth_class), colour = NA) +
  scale_fill_manual(values = azuis, name = "Profundidade (m)") +
  # (b) terra e geleiras
  geom_sf(data = terra,    fill = "#E3DCCB", colour = "grey45", linewidth = 0.2) +
  geom_sf(data = geleiras, fill = "white",   colour = NA) +
  # (c) paralelos e meridianos
  geom_sf(data = grade_geo, colour = alpha("white", 0.55), linewidth = 0.25) +
  # (d) rota do navio (tracejada)
  geom_sf(data = rota_sf, colour = "grey15", linewidth = 0.3, linetype = "22") +
  # (e) correntes (setas) e seus nomes
  geom_sf(data = correntes, colour = c("#7FB3E8", "#E8544A"), linewidth = 1.1,
          arrow = arrow(length = unit(2.5, "mm"), type = "closed")) +
  geom_sf_label(data = rotulos_corr, aes(label = nome), colour = c("#1F4E8C", "#B0281E"),
                size = 3, fontface = "bold", linewidth = 0, fill = alpha("white", 0.75)) +
  # (f) transectos e estações (círculo preto por baixo dá contorno ao ponto)
  geom_sf(data = linhas_tr, colour = "black", linewidth = 0.7) +
  geom_sf(data = est_sf, colour = "black", size = 2.9) +
  geom_sf(data = est_sf, aes(colour = transect), size = 2.2) +
  geom_sf_label(data = rotulos_tr_sf, aes(label = transect, colour = transect),
                fontface = "bold", size = 3.6, linewidth = 0, fill = alpha("white", 0.8),
                show.legend = FALSE) +
  scale_colour_manual(values = cores_transecto, name = "Transecto") +
  # (g) nomes de lugares
  geom_sf_text(data = lugares_terra, aes(label = nome), size = 3.2, fontface = "bold",   colour = "grey20") +
  geom_sf_text(data = lugares_mar,   aes(label = nome), size = 3.2, fontface = "italic", colour = "white") +
  # (h) barra de escala e seta do norte
  annotation_scale(location = "bl", width_hint = 0.22, text_cex = 0.75,
                   height = unit(2, "mm"), bar_cols = c("grey15", "white")) +
  annotation_north_arrow(location = "tl", height = unit(9, "mm"), width = unit(7, "mm"),
                         style = north_arrow_fancy_orienteering(text_size = 7)) +
  # (i) projeção, limites e rótulos dos eixos
  coord_sf(crs = projecao, xlim = lim_x, ylim = lim_y, expand = FALSE,
           label_axes = list(left = "N", bottom = "E")) +
  scale_x_continuous(breaks = seq(-40, 30, 10)) +
  scale_y_continuous(breaks = seq(68, 82, 2)) +
  guides(colour = guide_legend(order = 1, override.aes = list(size = 3)),
         fill   = guide_legend(order = 2)) +
  labs(x = NULL, y = NULL) +
  theme(panel.background = element_rect(fill = azuis[n_classes - 1]),   # mar profundo
        legend.key       = element_rect(fill = "white", colour = NA),
        panel.grid.major = element_line(colour = alpha("white", 0.35), linewidth = 0.3))


# 7. Mapa de localização (canto inferior direito) ------------------------------
projecao_polar <- "+proj=stere +lat_0=90 +lon_0=-5 +datum=WGS84 +units=m"
terra_polar <- rnaturalearth::ne_countries(scale = "small", returnclass = "sf")
terra_polar <- st_make_valid(terra_polar)
terra_polar <- suppressWarnings(st_crop(terra_polar, xmin = -180, xmax = 180, ymin = 45, ymax = 90))

# Retângulo laranja = área do mapa principal
area_estudo <- st_as_sfc(st_bbox(c(xmin = lim_x[1], xmax = lim_x[2],
                                   ymin = lim_y[1], ymax = lim_y[2]), crs = st_crs(projecao)))
detalhe <- ggplot() +
  geom_sf(data = terra_polar, fill = "grey65", colour = NA) +
  geom_sf(data = area_estudo, fill = NA, colour = "#D55E00", linewidth = 0.8) +
  coord_sf(crs = projecao_polar, xlim = c(-3.5e6, 3.5e6), ylim = c(-3.5e6, 3.5e6), expand = FALSE) +
  theme_void() +
  theme(panel.background = element_rect(fill = "white", colour = "grey30", linewidth = 0.4))


# 8. Legenda explicativa (caption) ----------------------------------------------
legenda <- paste(
  "Pontos: as 48 estações onde a produção de ovos de Calanus finmarchicus foi medida, em quatro",
  "transectos hidrobiológicos (T1, ~72 °N, 9-10 de junho de 1988, a T4, ~79 °N no Estreito de Fram, 25-29 de junho",
  "de 1988); em cada transecto o navio trabalhou de leste (mar aberto) para oeste (Groenlândia). Linha tracejada: rota",
  "do RV Polarstern no cruzeiro ARK V/2 a partir de 8 de junho de 1988 (Miller 2015, doi:10.1594/PANGAEA.855904).",
  "Setas: correntes principais, esquemáticas, segundo Hirche et al. (1991): EGC = Corrente da Groenlândia Oriental (água",
  "Polar fria); WSC = Corrente de Spitsbergen Ocidental (água Atlântica quente). Tons de azul: classes de profundidade",
  "(ETOPO 2022, via ggOceanMapsLargeData); branco em terra: geleiras e manto de gelo (Natural Earth).",
  "Linhas brancas finas: paralelos a cada 2° e meridianos a cada 10° (os paralelos são curvos nesta",
  "projeção, por isso os rótulos valem na borda do mapa). Detalhe: localização no Ártico. Projeção azimutal",
  "equivalente de Lambert.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.",
  "Posições das estações: relatório do cruzeiro (Spindler 1989, Anexo A.2, doi:10.2312/BzP_0059_1989),",
  "conferidas com o PANGAEA (Fahrbach 2010, doi:10.1594/PANGAEA.742613; Kattner et al. 2016,",
  "doi:10.1594/PANGAEA.867129).")
# strwrap() quebra o texto em linhas de até 125 caracteres
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")


# 9. Montar e salvar -----------------------------------------------------------
# inset_element() (patchwork) coloca o mapa pequeno dentro do grande.
# left/bottom/right/top: posição em fração do painel (0 = borda esquerda/baixo).
fig1 <- mapa +
  inset_element(detalhe, left = 0.70, bottom = 0.02, right = 0.98, top = 0.29) +
  plot_annotation(title   = "Figura 1. Área de estudo: cruzeiro ARK V/2 (RV Polarstern), junho de 1988",
                  caption = legenda)

ggsave("output/cap1/figures/fig1_study_area_map.png", fig1,
       width = 7.2, height = 7.0, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig1_study_area_map.png\n")
