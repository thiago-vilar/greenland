# =============================================================================
# 07_fig3_variable_maps.R  –  Figura 3: mapas das variáveis
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: o mesmo mapa 8 vezes; em cada um, a cor das estações
#   mostra uma variável:
#   (a) produção de ovos   (b) gelo          (c) clorofila     (d) temperatura
#   (e) nitrato 0–80 m     (f) silicato 0–80 m (passo 03)
#   (g) salinidade 0–80 m  (h) salinidade de superfície        (passo 04)
#   Lado a lado, dá para comparar os padrões espaciais.
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
#         data/processed/nutrients_0_80m.csv        (passo 03)
#         data/processed/salinity_0_80m.csv         (passo 04)
#         data/raw/basemap/*.gpkg                   (batimetria e geleiras)
# SAI   : output/cap1/figures/fig3_variable_maps.png
# PACOTES: ggplot2, sf, patchwork, rnaturalearth, rnaturalearthdata, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(sf)
library(patchwork)
sf_use_s2(FALSE)

dir.create("output/cap1/figures", recursive = TRUE, showWarnings = FALSE)

projecao <- "+proj=laea +lat_0=76 +lon_0=-4 +datum=WGS84 +units=m"

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))


# 1. Ler e juntar os dados -----------------------------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")
nut <- read.csv("data/processed/nutrients_0_80m.csv")
sal <- read.csv("data/processed/salinity_0_80m.csv")

est <- merge(est, nut, by = "station")
est <- merge(est, sal, by = "station", all.x = TRUE)   # a 105 fica sem salinidade (NA)

est_sf <- st_as_sf(est, coords = c("lon", "lat"), crs = 4326)


# 2. Mapa-base -----------------------------------------------------------------
terra <- rnaturalearth::ne_countries(scale = "medium", returnclass = "sf")
terra <- st_make_valid(terra)
terra <- suppressWarnings(st_crop(terra, xmin = -45, xmax = 40, ymin = 62, ymax = 85))
terra <- st_transform(terra, projecao)

batimetria <- st_read("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg", quiet = TRUE)
batimetria$depth_class <- factor(batimetria$depth_class, levels = batimetria$depth_class)
n_classes <- nlevels(batimetria$depth_class)

geleiras <- st_read("data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg", quiet = TRUE)

# Limites: retângulo (na projeção) que contém só a área amostrada + 30 km
cantos <- data.frame(lon = c(-19, -18, 10, 10), lat = c(71.3, 79.4, 79.4, 71.3))
cantos <- st_transform(st_as_sf(cantos, coords = c("lon", "lat"), crs = 4326), projecao)
caixa  <- st_bbox(cantos)
folga  <- 30 * 1000
lim_x  <- c(caixa[["xmin"]] - folga, caixa[["xmax"]] + folga)
lim_y  <- c(caixa[["ymin"]] - folga, caixa[["ymax"]] + folga)

# "T1" a "T4" ao lado da estação mais a leste de cada transecto
rotulos_tr <- data.frame()
for (tr in c("T1", "T2", "T3", "T4")) {
  d <- est[est$transect == tr, ]
  mais_leste <- d[which.max(d$lon), c("transect", "lon", "lat")]
  mais_leste$lon <- mais_leste$lon + 2.2
  rotulos_tr <- rbind(rotulos_tr, mais_leste)
}
rotulos_tr_sf <- st_as_sf(rotulos_tr, coords = c("lon", "lat"), crs = 4326)


# 3. Função que desenha UM painel ----------------------------------------------
# Os 8 painéis só diferem em três coisas: a variável, a escala de cor e o título.
# Por isso escrevemos o desenho uma vez, dentro de uma função, e a chamamos 8 vezes.
# O fundo é cinza (profundidade em tons de cinza) para não competir com as cores.
desenha_painel <- function(variavel, escala_de_cor, titulo) {
  # pontos ordenados: os valores mais altos são desenhados por último (por cima)
  pontos <- est_sf[order(est_sf[[variavel]]), ]

  ggplot() +
    geom_sf(data = batimetria, aes(alpha = depth_class), fill = "grey35", colour = NA,
            show.legend = FALSE) +
    scale_alpha_manual(values = seq(0.05, 0.45, length.out = n_classes)) +
    geom_sf(data = terra,    fill = "#E3DCCB", colour = "grey50", linewidth = 0.15) +
    geom_sf(data = geleiras, fill = "white",   colour = NA) +
    geom_sf(data = pontos, aes(fill = .data[[variavel]]),       # .data[[ ]] = coluna pelo nome
            shape = 21, size = 2.6, stroke = 0.3, colour = "black") +
    geom_sf_text(data = rotulos_tr_sf, aes(label = transect), size = 3, fontface = "bold") +
    escala_de_cor +
    coord_sf(crs = projecao, xlim = lim_x, ylim = lim_y, expand = FALSE) +
    labs(title = titulo, x = NULL, y = NULL) +
    theme(panel.background  = element_rect(fill = "#B8B8B8"),     # mar profundo
          panel.grid.major  = element_line(colour = "white", linewidth = 0.2),
          axis.text         = element_text(size = 7),
          plot.title        = element_text(size = 10, face = "bold"),
          legend.key.height = unit(0.9, "cm"),
          legend.key.width  = unit(0.3, "cm"))
}


# 4. Os 8 painéis, cada um com a sua escala de cor ------------------------------
# (a) ovos: escala em raiz quadrada, para os valores baixos não "sumirem"
pa <- desenha_painel("egg_production",
                     scale_fill_viridis_c(option = "magma", trans = "sqrt", breaks = c(0, 1, 4, 9),
                                          name = "ovos\nfêmea⁻¹\ndia⁻¹"),
                     "a  Produção de ovos")
# (b) gelo: azul-escuro (mar aberto) até branco (gelo fechado)
pb <- desenha_painel("ice_cover",
                     scale_fill_gradient(low = "#08519C", high = "white", limits = c(0, 1), name = "fração"),
                     "b  Cobertura de gelo")
# (c) clorofila: escala logarítmica (os valores vão de 7 a 210 mg m-2)
pc <- desenha_painel("chl_integrated",
                     scale_fill_viridis_c(option = "viridis", trans = "log10", breaks = c(10, 30, 100),
                                          name = "mg m⁻²\n(log)"),
                     "c  Clorofila a integrada")
# (d) temperatura: azul = frio, vermelho = quente, branco em 0 °C
pd <- desenha_painel("temp_mean",
                     scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                                          midpoint = 0, name = "°C"),
                     "d  Temperatura média da água")
# (e) e (f) nutrientes: amarelo (pouco, consumido) a azul-escuro (muito)
pe <- desenha_painel("no3_0_80",
                     scale_fill_distiller(palette = "YlGnBu", direction = 1, name = "µmol L⁻¹"),
                     "e  Nitrato, média 0–80 m")
pf <- desenha_painel("si_0_80",
                     scale_fill_distiller(palette = "YlGnBu", direction = 1, name = "µmol L⁻¹"),
                     "f  Silicato, média 0–80 m")
# (g) e (h) salinidade: branco em 34,4 (limite da Água Polar); marrom = menos
# salina (polar, degelo); verde-azulado = mais salina (atlântica).
# A estação 105 não tem CTD e aparece em cinza-claro (na.value).
pg <- desenha_painel("s_0_80",
                     scale_fill_gradient2(low = "#8C510A", mid = "#F5F5F5", high = "#01665E",
                                          midpoint = 34.4, breaks = c(33.5, 34, 34.4, 34.8),
                                          na.value = "grey85", name = "salinidade"),
                     "g  Salinidade, média 0–80 m")
ph <- desenha_painel("s_surface",
                     scale_fill_gradient2(low = "#8C510A", mid = "#F5F5F5", high = "#01665E",
                                          midpoint = 34.4, breaks = c(32, 33, 34, 34.4),
                                          na.value = "grey85", name = "salinidade"),
                     "h  Salinidade de superfície (5–10 m)")


# 5. Legenda explicativa ---------------------------------------------------------
legenda <- paste(
  "Mesmo mapa em todos os painéis, ampliado na área amostrada (ver Figura 1); a cor mostra",
  "o valor medido em cada estação. (a) Taxa de produção de ovos de Calanus finmarchicus, escala de cor",
  "em raiz quadrada; (b) fração da superfície coberta por gelo (0 = água aberta, 1 = gelo fechado);",
  "(c) clorofila a integrada na coluna d'água, escala log; (d) temperatura média da coluna",
  "d'água, escala centrada em 0 °C; (e) nitrato e (f) silicato, média dos 80 m superiores",
  "(integral trapezoidal / 80 m) das garrafas (Kattner et al. 2016, doi:10.1594/PANGAEA.867129);",
  "só descritos, não usados como variáveis explicativas; (g) salinidade média dos 80 m superiores e",
  "(h) salinidade na medição mais rasa do CTD (5–10 m), escala centrada em 34,4, limite da Água Polar",
  "(Hirche et al. 1991), cada painel com a sua faixa de valores (Fahrbach 2010, doi:10.1594/PANGAEA.742613);",
  "a estação 105 não tem perfil de CTD (cinza-claro). Tons de cinza: profundidade (mais escuro = mais fundo, ETOPO 2022).",
  "Pontos com valores maiores ficam por cima.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.",
  "Posições: Spindler (1989), Anexo A.2, conferidas com o PANGAEA.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")


# 6. Montar (2 colunas x 4 linhas) e salvar -------------------------------------
# No patchwork:  "+" põe lado a lado;  "/" põe um embaixo do outro.
fig3 <- (pa + pb) / (pc + pd) / (pe + pf) / (pg + ph) +
  plot_annotation(title   = "Figura 3. Mapas da produção de ovos e das variáveis ambientais",
                  caption = legenda)

ggsave("output/cap1/figures/fig3_variable_maps.png", fig3,
       width = 7.2, height = 12.8, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig3_variable_maps.png\n")
