# =============================================================================
# R/setup.R  –  configurações comuns a todos os scripts
# -----------------------------------------------------------------------------
# Todo script em analysis/ começa com  source("R/setup.R").
# Assim, pacotes, cores e estilo das figuras ficam definidos num lugar só:
# mudou aqui, muda em todas as figuras.
# =============================================================================

# 1. Pacotes ------------------------------------------------------------------
# Se faltar algum, o R avisa e instala (só na primeira vez).
pacotes <- c("ggplot2",            # gráficos
             "patchwork",          # juntar vários gráficos numa figura
             "sf",                 # dados espaciais (pontos, linhas, polígonos)
             "rnaturalearth",      # contorno dos continentes
             "rnaturalearthdata",  # ...os dados desse contorno (já vêm no pacote)
             "ggspatial",          # barra de escala e seta do norte
             "ragg")               # salvar PNG com texto nítido

faltando <- pacotes[!vapply(pacotes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltando) > 0) install.packages(faltando)

suppressPackageStartupMessages({
  library(ggplot2)
  library(patchwork)
  library(sf)
})

# Pastas de saída: criadas se ainda não existirem (não apaga nada)
for (pasta in c("data/processed", "output/cap1/figures", "output/cap1/tables")) {
  dir.create(pasta, recursive = TRUE, showWarnings = FALSE)
}

# 2. Cores dos transectos -----------------------------------------------------
# Paleta Okabe-Ito: distinguível por pessoas com daltonismo.
COL_TRANSECT <- c("T1" = "#E69F00",   # laranja   – ~72 °N
                  "T2" = "#56B4E9",   # azul-céu  – ~75 °N
                  "T3" = "#009E73",   # verde     – ~76.5 °N
                  "T4" = "#CC79A7")   # lilás     – ~79 °N (Estreito de Fram)

# 3. Projeção dos mapas -------------------------------------------------------
# Lambert Azimutal de Áreas Iguais, centrada no meio da área de estudo.
# Em latitudes altas, a projeção "lat/lon" comum estica tudo na horizontal;
# esta projeção mantém as áreas e as distâncias próximas da realidade.
PROJ <- "+proj=laea +lat_0=76 +lon_0=-4 +datum=WGS84 +units=m"

# 4. Estilo das figuras -------------------------------------------------------
# Largura de 7.2 polegadas (18,3 cm) = largura de página inteira em revistas.
# As figuras saem em PNG a 300 dpi (qualidade de publicação). Para SVG, troque
# FIG_FORMAT para "svg" (precisa do pacote svglite).
FIG_WIDTH  <- 7.2
FIG_FORMAT <- "png"
FIG_DPI    <- 300

theme_set(
  theme_bw(base_size = 10) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = "grey92", linewidth = 0.3),
          strip.background = element_rect(fill = "grey90", colour = NA),
          strip.text       = element_text(face = "bold"),
          axis.title       = element_text(size = 9.5),
          axis.text        = element_text(size = 8.5, colour = "grey20"),
          plot.title       = element_text(face = "bold", size = 11),
          plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25",
                                          lineheight = 1.1),
          plot.caption.position = "plot",
          legend.title     = element_text(size = 9),
          legend.text      = element_text(size = 8.5),
          legend.key.size  = unit(0.45, "cm"))
)

# Salvar uma figura: um comando só, mesmo tamanho e resolução para todas.
save_fig <- function(fig, nome, height) {
  arquivo <- file.path("output/cap1/figures", paste0(nome, ".", FIG_FORMAT))
  if (FIG_FORMAT == "png") {
    ggsave(arquivo, fig, width = FIG_WIDTH, height = height, dpi = FIG_DPI,
           device = ragg::agg_png, bg = "white")
  } else {
    ggsave(arquivo, fig, width = FIG_WIDTH, height = height, bg = "white")
  }
  cat("Figura salva em", arquivo, "\n")
  invisible(arquivo)
}

# Rodapé padrão com a fonte dos dados (vai em todas as figuras)
SOURCE_NOTE <- paste(
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.",
  "Posições das estações: relatório do cruzeiro (Spindler 1989, Anexo A.2, doi:10.2312/BzP_0059_1989),",
  "conferidas com o PANGAEA (Fahrbach 2010, doi:10.1594/PANGAEA.742613; Kattner et al. 2016,",
  "doi:10.1594/PANGAEA.867129)."
)

# 5. Função para quebrar legendas longas em várias linhas ----------------------
wrap <- function(texto, largura = 125) paste(strwrap(texto, largura), collapse = "\n")

# 6. Limites dos mapas ----------------------------------------------------------
# Em projeções polares, "de -26° a 18° de longitude" não forma um retângulo.
# Por isso damos alguns pontos (lon, lat) que precisam aparecer e calculamos
# o retângulo que os contém JÁ NA PROJEÇÃO, com uma folga (pad, em km).
map_limits <- function(lon, lat, pad_km = 40) {
  pts <- st_transform(st_as_sf(data.frame(lon, lat), coords = c("lon", "lat"), crs = 4326), PROJ)
  bb  <- st_bbox(pts)
  list(x = c(bb[["xmin"]], bb[["xmax"]]) + c(-1, 1) * pad_km * 1000,
       y = c(bb[["ymin"]], bb[["ymax"]]) + c(-1, 1) * pad_km * 1000)
}
# Área de estudo: da costa da Groenlândia (oeste) até Svalbard (leste)
LIM_STUDY <- map_limits(lon = c(-23, -18, 14, 12), lat = c(71, 79.8, 79.8, 70.6))

# 7. Ler a tabela final (dados + coordenadas) -----------------------------------
# Usada por todos os scripts de figura a partir do passo 05.
# Com nutrients = TRUE, junta as médias de nutrientes de 0–80 m (passo 03).
load_stations <- function(nutrients = FALSE, salinity = FALSE) {
  d <- read.csv("data/processed/arkv_with_coordinates.csv")
  if (nutrients) d <- merge(d, read.csv("data/processed/nutrients_0_80m.csv"), by = "station")
  # salinidade (passo 04): só 47 estações; a 105, sem CTD, fica com NA
  if (salinity)  d <- merge(d, read.csv("data/processed/salinity_0_80m.csv"), by = "station",
                            all.x = TRUE)
  d$transect <- factor(d$transect, levels = names(COL_TRANSECT))
  d[order(d$transect, d$dist_km), ]
}

# Rótulos das variáveis (em inglês, como nas figuras)
LAB <- c(egg_production = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)",
         ice_cover      = "Cobertura de gelo\n(fração, 0–1)",
         chl_integrated = "Clorofila a integrada\n(mg m⁻²)",
         temp_mean      = "Temperatura média\n(°C)",
         no3_0_80       = "Nitrato, 0–80 m\n(µmol L⁻¹)",
         si_0_80        = "Silicato, 0–80 m\n(µmol L⁻¹)",
         po4_0_80       = "Fosfato, 0–80 m\n(µmol L⁻¹)",
         nitracline_m   = "Profundidade da nitraclina\n(m)",
         s_0_80         = "Salinidade, 0–80 m\n(escala prática)",
         s_surface      = "Salinidade de superfície\n(5–10 m)")

# 8. Camadas do mapa-base -------------------------------------------------------
# Batimetria (ETOPO 2022) e geleiras (Natural Earth), já recortadas para a área de
# estudo e salvas em data/raw/basemap/ (menos de 1 MB). Não precisa de internet.
# A coluna depth_class traz a faixa de profundidade de cada polígono, em metros.
load_basemap <- function() {
  terra <- rnaturalearth::ne_countries(scale = "medium", returnclass = "sf")
  terra <- suppressMessages(suppressWarnings(
    st_crop(st_make_valid(terra), xmin = -45, xmax = 40, ymin = 62, ymax = 85)))
  bat <- st_read("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg", quiet = TRUE)
  bat$depth_class <- factor(bat$depth_class, levels = bat$depth_class)  # ordem: raso -> fundo
  list(land     = st_transform(terra, PROJ),
       bathy    = bat,
       glaciers = st_read("data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg", quiet = TRUE))
}

# Paletas da batimetria: azul (Figura 1) e cinza (Figura 3, para não competir
# com as cores das variáveis).
BATHY_BLUE <- colorRampPalette(c("#DCEAF7", "#08306B"))
BATHY_GREY <- colorRampPalette(c("#F4F4F4", "#9A9A9A"))
