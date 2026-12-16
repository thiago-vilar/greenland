# =============================================================================
# 00_prepare_basemap.R  –  como foram feitas as camadas de data/raw/basemap/
# -----------------------------------------------------------------------------
# OBJETIVO : documentar (e permitir refazer) o recorte da batimetria e das
#            geleiras usadas nos mapas (Figuras 1 e 3).
#            NÃO faz parte do run_cap1.R: precisa de internet e só precisa ser
#            rodado uma vez.
# FONTE    : pacote de dados ggOceanMapsLargeData (M. Vihtakari), GitHub,
#            arquivos dd_bathy.rda (batimetria ETOPO 2022 em classes de
#            profundidade) e dd_glacier.rda (geleiras, Natural Earth 1:10m),
#            obtidos em 2026-12-08 do ramo "master".
# ENTRA    : data/external/dd_bathy.rda, data/external/dd_glacier.rda
#            (baixados automaticamente se não existirem)
# SAI      : por padrão, uma cópia em data/external/rebuild/ e a comparação com
#            os arquivos de data/raw/basemap/. Para SUBSTITUIR os arquivos do
#            projeto, mude SOBRESCREVER para TRUE.
# PACOTES  : sf
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(sf)
sf_use_s2(FALSE)

SOBRESCREVER <- FALSE
projecao <- "+proj=laea +lat_0=76 +lon_0=-4 +datum=WGS84 +units=m"   # mesma dos mapas


# 1. Baixar os arquivos de origem (só se ainda não existirem) -------------------
url_base <- "https://raw.githubusercontent.com/MikkoVihtakari/ggOceanMapsLargeData/master/data/"
dir.create("data/external", showWarnings = FALSE)

for (arquivo in c("dd_bathy.rda", "dd_glacier.rda")) {
  destino <- file.path("data/external", arquivo)
  if (!file.exists(destino)) {
    download.file(paste0(url_base, arquivo), destino, mode = "wb")
  }
}

# Impressão digital (MD5) dos arquivos usados em 2026-12-08. Se o autor do
# pacote atualizar os dados, o MD5 muda e o script avisa.
md5_esperado <- c("a81b73e644c8d1e3009455a3e652b628",    # dd_bathy.rda
                  "cc798ac8ea2058508f5733d1096ef68e")    # dd_glacier.rda
md5_atual <- unname(tools::md5sum(c("data/external/dd_bathy.rda", "data/external/dd_glacier.rda")))
if (!identical(md5_atual, md5_esperado)) {
  warning("Os arquivos de origem diferem dos usados em 2026-12-08 (MD5). ",
          "O recorte pode não ser idêntico ao do repositório.")
}

# load() cria os objetos dd_bathy e dd_glacier no ambiente de trabalho
load("data/external/dd_bathy.rda")
load("data/external/dd_glacier.rda")


# 2. Recortar, projetar e simplificar -------------------------------------------
# Caixa geográfica: 34 °W a 24 °E, 67 a 83 °N (cobre a área de estudo com folga).
caixa <- c(xmin = -34, xmax = 24, ymin = 67, ymax = 83)

batimetria <- suppressWarnings(st_crop(st_make_valid(dd_bathy), caixa))
geleiras   <- suppressWarnings(st_crop(st_make_valid(dd_glacier), caixa))
batimetria <- st_transform(batimetria, projecao)
geleiras   <- st_transform(geleiras, projecao)

# Um polígono por classe de profundidade (junta os pedaços de mesma classe).
# Dentro de cada classe todos têm o mesmo valor de depth, então min() só o repete.
batimetria <- aggregate(batimetria["depth"], by = list(depth_class = batimetria$depth),
                        FUN = min)
# Simplificação (Douglas-Peucker) com tolerância de 800 m: suficiente para um
# mapa de ~1500 km de largura e deixa os arquivos pequenos (< 1 MB)
batimetria <- st_simplify(st_make_valid(batimetria), dTolerance = 800, preserveTopology = TRUE)
batimetria$depth <- NULL

geleiras_unidas <- st_union(geleiras)
geleiras <- st_sf(name = "glacier",
                  geometry = st_simplify(st_make_valid(geleiras_unidas), dTolerance = 800))


# 3. Gravar e comparar com os arquivos do projeto --------------------------------
if (SOBRESCREVER) {
  pasta_saida <- "data/raw/basemap"
} else {
  pasta_saida <- "data/external/rebuild"
}
dir.create(pasta_saida, recursive = TRUE, showWarnings = FALSE)

arq_bat <- file.path(pasta_saida, "bathymetry_ETOPO2022_GreenlandSea.gpkg")
arq_gel <- file.path(pasta_saida, "glaciers_NaturalEarth_GreenlandSea.gpkg")
unlink(c(arq_bat, arq_gel))                  # apaga versões antigas da cópia
st_write(batimetria, arq_bat, quiet = TRUE)
st_write(geleiras,   arq_gel, quiet = TRUE)

if (!SOBRESCREVER) {
  # Compara a GEOMETRIA coordenada por coordenada (forma binária WKB).
  # O arquivo .gpkg pode diferir só nos metadados (data de criação).
  novo_bat   <- st_read(arq_bat, quiet = TRUE)
  antigo_bat <- st_read("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg", quiet = TRUE)
  igual_bat  <- nrow(novo_bat) == nrow(antigo_bat) &&
    identical(unclass(st_as_binary(st_geometry(novo_bat))), unclass(st_as_binary(st_geometry(antigo_bat))))

  novo_gel   <- st_read(arq_gel, quiet = TRUE)
  antigo_gel <- st_read("data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg", quiet = TRUE)
  igual_gel  <- nrow(novo_gel) == nrow(antigo_gel) &&
    identical(unclass(st_as_binary(st_geometry(novo_gel))), unclass(st_as_binary(st_geometry(antigo_gel))))

  cat("Batimetria idêntica à do projeto:", igual_bat, "\n")
  cat("Geleiras idênticas às do projeto:", igual_gel, "\n")
}
cat("Passo 00 concluído.\n")
