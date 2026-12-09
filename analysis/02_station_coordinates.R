# =============================================================================
# 02_station_coordinates.R  –  onde fica cada estação?
# -----------------------------------------------------------------------------
# PROBLEMA : o ARKV.csv não tem latitude e longitude.
# SOLUÇÃO  : o número da estação no ARKV.csv (39 a 114) é o mesmo número usado
#            pelo navio Polarstern (PS13/039 ... PS13/114). O banco PANGAEA
#            guarda a posição de cada estação de CTD dessa expedição.
#            Basta "casar" (fazer o join) pelos números.
# ENTRA : data/processed/arkv_clean.csv                      (passo 01)
#         data/raw/pangaea/Fahrbach_2010_..._PANGAEA-742613.tab   (posições CTD)
#         data/raw/pangaea/Miller_2015_..._PANGAEA-855904.tab     (rota do navio)
#         data/raw/cruise_report/station105_Spindler1989_annexA2.csv
# SAI   : data/processed/arkv_with_coordinates.csv
#         data/processed/cruise_track.csv
# =============================================================================

source("R/setup.R")

arkv <- read.csv("data/processed/arkv_clean.csv")
arkv$transect <- factor(arkv$transect, levels = c("T1", "T2", "T3", "T4"))

# 1. Ler as posições das estações no cabeçalho do arquivo PANGAEA -----------------
# O arquivo .tab do PANGAEA começa com um cabeçalho de texto entre /* e */.
# Dentro dele, cada estação ("evento") aparece assim:
#   PS13/039-1 * LATITUDE: 71.658330 * LONGITUDE: -13.318330 * DATE/TIME: ... * ELEVATION: -1737.0 m
linhas <- readLines("data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab",
                    warn = FALSE)
fim_cabecalho <- which(linhas == "*/")[1]
cabecalho <- paste(linhas[1:fim_cabecalho], collapse = " ")

# Uma "expressão regular" é um molde de texto. Os parênteses ( ) marcam
# os pedaços que queremos guardar: estação, latitude, longitude, data, profundidade.
molde <- paste0("PS13/(\\d{3})-\\d \\* LATITUDE: ([-0-9.]+) \\* LONGITUDE: ([-0-9.]+)",
                " \\* DATE/TIME: ([0-9T:-]+) \\* ELEVATION: ([-0-9.]+) m")
achados <- regmatches(cabecalho, gregexpr(molde, cabecalho))[[1]]
partes  <- regmatches(achados, regexec(molde, achados))     # lista com os 5 pedaços

ctd <- data.frame(
  station        = as.integer(sapply(partes, `[`, 2)),
  lat            = as.numeric(sapply(partes, `[`, 3)),
  lon            = as.numeric(sapply(partes, `[`, 4)),
  date_time_utc  = sapply(partes, `[`, 5),
  bottom_depth_m = -as.numeric(sapply(partes, `[`, 6)),   # elevação negativa = profundidade
  position_source = "PANGAEA 742613 (CTD cast)"
)
ctd <- ctd[!duplicated(ctd$station), ]          # um registro por estação
cat("Estações de CTD encontradas no PANGAEA:", nrow(ctd), "\n")

# 2. A estação 105 não teve CTD: a posição vem do relatório do navio ------------------
st105 <- read.csv("data/raw/cruise_report/station105_Spindler1989_annexA2.csv")
st105$position_source <- "Spindler (1989) Annex A.2"
posicoes <- rbind(ctd, st105[ , names(ctd)])

# 3. Juntar posições + dados biológicos -----------------------------------------
# merge() casa as duas tabelas pela coluna "station".
# all.x = TRUE mantém todas as 48 estações, mesmo se faltar posição (aí viria NA).
arkv_geo <- merge(arkv, posicoes, by = "station", all.x = TRUE)
arkv_geo <- arkv_geo[order(arkv_geo$transect, arkv_geo$station), ]
stopifnot(!anyNA(arkv_geo$lat))                 # todas as 48 têm posição
cat("Estações com posição:", sum(!is.na(arkv_geo$lat)), "de", nrow(arkv_geo), "\n")

# 4. Distância ao longo do transecto ---------------------------------------------
# Em todos os transectos o navio andou de LESTE (mar aberto) para OESTE (Groenlândia).
# Medimos a distância de cada estação até a estação mais a oeste (lado da Groenlândia).
pontos <- st_as_sf(arkv_geo, coords = c("lon", "lat"), crs = 4326, remove = FALSE)
arkv_geo$dist_km <- NA
for (tr in levels(arkv_geo$transect)) {
  linhas_tr <- which(arkv_geo$transect == tr)
  mais_oeste <- linhas_tr[which.min(arkv_geo$lon[linhas_tr])]
  arkv_geo$dist_km[linhas_tr] <- as.numeric(st_distance(pontos[linhas_tr, ],
                                                         pontos[mais_oeste, ])) / 1000
}
arkv_geo$dist_km <- round(arkv_geo$dist_km, 1)

write.csv(arkv_geo, "data/processed/arkv_with_coordinates.csv", row.names = FALSE)

# 5. Rota do navio (para o mapa) ---------------------------------------------------
# Aqui o cabeçalho termina na linha "*/"; depois vem uma tabela comum, separada por TAB.
linhas_rota <- readLines("data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab",
                         warn = FALSE)
pula <- which(linhas_rota == "*/")[1]
rota <- read.delim("data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab",
                   skip = pula, check.names = FALSE)
rota <- data.frame(date_time_utc = rota[["Date/Time"]],
                   lat = rota[["Latitude"]], lon = rota[["Longitude"]])
write.csv(rota, "data/processed/cruise_track.csv", row.names = FALSE)

# 6. Conferir na tela ----------------------------------------------------------------
print(aggregate(cbind(lat, lon, dist_km) ~ transect, data = arkv_geo,
                FUN = function(x) round(range(x), 2)))
cat("\nPasso 2 concluído: 48 estações com coordenadas reais.\n")
