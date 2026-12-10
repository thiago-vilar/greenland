# =============================================================================
# 00_prepare_basemap.R  –  como foram feitas as camadas de data/raw/basemap/
# -----------------------------------------------------------------------------
# OBJETIVO : documentar e permitir refazer o recorte da batimetria e das geleiras
#            usadas nos mapas (Figuras 1 e 3). NÃO faz parte do run_cap1.R, porque
#            precisa de internet e só precisa ser rodado uma vez.
# FONTE    : pacote de dados ggOceanMapsLargeData (M. Vihtakari), GitHub,
#            arquivos dd_bathy.rda (batimetria ETOPO 2022 vetorizada em classes de
#            profundidade) e dd_glacier.rda (geleiras, Natural Earth 1:10m).
#            Obtidos em 2026-12-08 do ramo "master".
# ENTRA    : data/external/dd_bathy.rda, data/external/dd_glacier.rda
#            (baixados automaticamente se não existirem; a pasta data/external/
#            fica fora do GitHub por ser grande)
# SAI      : por padrão, uma cópia em data/external/rebuild/ e a comparação com
#            os arquivos de data/raw/basemap/. Para SUBSTITUIR os arquivos do
#            projeto, mude SOBRESCREVER para TRUE.
# =============================================================================

source("R/setup.R")
suppressMessages(sf_use_s2(FALSE))

SOBRESCREVER <- FALSE

# 1. Obter os arquivos de origem ---------------------------------------------------
url_base <- "https://raw.githubusercontent.com/MikkoVihtakari/ggOceanMapsLargeData/master/data/"
dir.create("data/external", showWarnings = FALSE)
for (f in c("dd_bathy.rda", "dd_glacier.rda")) {
  destino <- file.path("data/external", f)
  if (!file.exists(destino)) download.file(paste0(url_base, f), destino, mode = "wb")
}

# Impressões digitais (MD5) dos arquivos usados em 2026-12-08. Se o autor do pacote
# atualizar os dados, o MD5 muda e o script avisa (o recorte pode então diferir).
md5_esperado <- c(dd_bathy.rda   = "a81b73e644c8d1e3009455a3e652b628",
                  dd_glacier.rda = "cc798ac8ea2058508f5733d1096ef68e")
md5_atual <- tools::md5sum(file.path("data/external", names(md5_esperado)))
names(md5_atual) <- names(md5_esperado)
if (!identical(unname(md5_atual), unname(md5_esperado))) {
  warning("Os arquivos de origem diferem dos usados em 2026-12-08 (MD5). ",
          "O recorte pode não ser idêntico ao do repositório.")
}

e <- new.env()
load("data/external/dd_bathy.rda", envir = e)
load("data/external/dd_glacier.rda", envir = e)

# 2. Recortar, projetar e simplificar --------------------------------------------------
# Caixa geográfica: 34 °W a 24 °E, 67 a 83 °N (cobre a área de estudo com folga).
caixa <- c(xmin = -34, xmax = 24, ymin = 67, ymax = 83)

bat <- suppressMessages(suppressWarnings(st_crop(st_make_valid(e$dd_bathy), caixa)))
gel <- suppressMessages(suppressWarnings(st_crop(st_make_valid(e$dd_glacier), caixa)))
bat <- st_transform(bat, PROJ)
gel <- st_transform(gel, PROJ)

# Um polígono por classe de profundidade; simplificação com tolerância de 800 m
# (algoritmo de Douglas-Peucker), suficiente para mapas de ~1500 km de largura.
bat <- aggregate(bat["depth"], by = list(depth_class = bat$depth), FUN = function(x) x[1])
bat <- st_simplify(st_make_valid(bat), dTolerance = 800, preserveTopology = TRUE)
bat$depth <- NULL
gel <- st_sf(name = "glacier",
             geometry = st_simplify(st_make_valid(st_union(gel)), dTolerance = 800))

# 3. Gravar e comparar com os arquivos do projeto ----------------------------------------
pasta_saida <- if (SOBRESCREVER) "data/raw/basemap" else "data/external/rebuild"
dir.create(pasta_saida, recursive = TRUE, showWarnings = FALSE)
arq_bat <- file.path(pasta_saida, "bathymetry_ETOPO2022_GreenlandSea.gpkg")
arq_gel <- file.path(pasta_saida, "glaciers_NaturalEarth_GreenlandSea.gpkg")
unlink(c(arq_bat, arq_gel))
st_write(bat, arq_bat, quiet = TRUE)
st_write(gel, arq_gel, quiet = TRUE)

if (!SOBRESCREVER) {
  # Compara a GEOMETRIA, coordenada por coordenada, na forma binária padrão (WKB).
  # O arquivo .gpkg em si pode diferir só nos metadados (data de criação).
  compara <- function(novo, antigo) {
    a <- st_read(novo, quiet = TRUE); b <- st_read(antigo, quiet = TRUE)
    nrow(a) == nrow(b) &&
      identical(unclass(st_as_binary(st_geometry(a))), unclass(st_as_binary(st_geometry(b))))
  }
  cat("Batimetria idêntica à do projeto:",
      compara(arq_bat, "data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg"), "\n")
  cat("Geleiras idênticas às do projeto:",
      compara(arq_gel, "data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg"), "\n")
}
cat("Passo 00 concluído.\n")
