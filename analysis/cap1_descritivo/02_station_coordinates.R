# =============================================================================
# 02_station_coordinates.R  –  onde fica cada estação?
# -----------------------------------------------------------------------------
# PROBLEMA : o ARKV.csv não tem latitude e longitude.
# SOLUÇÃO  : o número da estação no ARKV.csv (39 a 114) é o mesmo número usado
#            pelo navio Polarstern (PS13/039 ... PS13/114). A posição de cada
#            estação é tomada do relatório oficial da expedição.
# FONTE DAS POSIÇÕES:
#   - Spindler (1989), Anexo A.2 (p. 181–185): lista de estações da ARK V/2, com
#     posição, hora e profundidade no INÍCIO e no FIM de cada estação. Usamos a
#     posição de INÍCIO, para as 48 estações. A tabela foi transcrita à mão para
#     data/raw/cruise_report/stations_Spindler1989_annexA2.csv.
# CONFERÊNCIA (fonte independente, PANGAEA):
#   - Fahrbach (2010), perfis CTD: 47 das 48 estações;
#   - Kattner et al. (2016), nutrientes: as 48 estações.
#   As 47 estações presentes nos dois arquivos do PANGAEA devem ser idênticas
#   entre si. Depois, a distância entre a posição do relatório e a do PANGAEA é
#   calculada para cada estação; se alguma passar de 10 km, o script para.
# ENTRA : data/processed/arkv_clean.csv                                   (passo 01)
#         data/raw/cruise_report/stations_Spindler1989_annexA2.csv (posições)
#         data/raw/pangaea/Fahrbach_2010_..._PANGAEA-742613.tab   (conferência)
#         data/raw/pangaea/Kattner_2016_..._PANGAEA-867129.tab    (conferência)
#         data/raw/pangaea/Miller_2015_..._PANGAEA-855904.tab     (rota do navio)
# SAI   : data/processed/arkv_with_coordinates.csv
#         data/processed/cruise_track.csv
#         output/cap1/tables/table4_position_check.csv
# =============================================================================

source("R/setup.R")
# Distâncias geodésicas (sobre a esfera). Os scripts de mapa desligam essa opção;
# religamos aqui para o script funcionar em qualquer ordem de execução.
suppressMessages(sf_use_s2(TRUE))

arkv <- read.csv("data/processed/arkv_clean.csv")
arkv$transect <- factor(arkv$transect, levels = c("T1", "T2", "T3", "T4"))

# 1. Função que lê as posições das estações no cabeçalho de um arquivo PANGAEA ------
# O arquivo .tab do PANGAEA começa com um cabeçalho de texto entre /* e */.
# Dentro dele, cada estação ("evento") aparece assim:
#   PS13/039-1 * LATITUDE: 71.658330 * LONGITUDE: -13.318330 * DATE/TIME: ... * ELEVATION: -1737.0 m
# Uma "expressão regular" é um molde de texto. Os parênteses ( ) marcam
# os pedaços que queremos guardar: estação, latitude, longitude, data, profundidade.
le_eventos <- function(arquivo, fonte) {
  linhas <- readLines(arquivo, warn = FALSE, encoding = "UTF-8")
  fim_cabecalho <- which(linhas == "*/")[1]
  cabecalho <- paste(linhas[1:fim_cabecalho], collapse = " ")
  molde <- paste0("PS13/(\\d{3})-\\d \\* LATITUDE: ([-0-9.]+) \\* LONGITUDE: ([-0-9.]+)",
                  " \\* DATE/TIME: ([0-9T:-]+) \\* ELEVATION: ([-0-9.]+) m")
  achados <- regmatches(cabecalho, gregexpr(molde, cabecalho))[[1]]
  partes  <- regmatches(achados, regexec(molde, achados))     # lista com os 5 pedaços
  d <- data.frame(
    station         = as.integer(sapply(partes, `[`, 2)),
    lat             = as.numeric(sapply(partes, `[`, 3)),
    lon             = as.numeric(sapply(partes, `[`, 4)),
    date_time_utc   = substr(sapply(partes, `[`, 5), 1, 16),   # até os minutos
    bottom_depth_m  = -as.numeric(sapply(partes, `[`, 6)),     # elevação negativa = profundidade
    position_source = fonte
  )
  d[!duplicated(d$station), ]                                  # um registro por estação
}

ctd <- le_eventos("data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab",
                  "PANGAEA 742613 (Fahrbach 2010, CTD)")
nut <- le_eventos("data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab",
                  "PANGAEA 867129 (Kattner et al. 2016, nutrient sampling)")
cat("Estações no arquivo CTD:", nrow(ctd), "| no arquivo de nutrientes:", nrow(nut), "\n")

# 2. Conferência cruzada: as estações presentes nos dois arquivos devem coincidir -----
comuns <- merge(ctd, nut, by = "station", suffixes = c("_ctd", "_nut"))
comuns <- comuns[comuns$station %in% arkv$station, ]
iguais <- with(comuns, lat_ctd == lat_nut & lon_ctd == lon_nut &
                       date_time_utc_ctd == date_time_utc_nut &
                       bottom_depth_m_ctd == bottom_depth_m_nut)
cat("Estações do estudo nos dois arquivos:", nrow(comuns),
    "| idênticas em posição, data e profundidade:", sum(iguais), "\n")
stopifnot(all(iguais))

# 3. Posições finais: início de cada estação no relatório (Spindler 1989, Anexo A.2) --
# A transcrição guarda as posições como no papel, em graus e minutos decimais
# (ex.: "71 39.7N", "13 19.6W"). gm_para_graus() converte para graus decimais;
# Sul e Oeste ficam negativos.
gm_para_graus <- function(x) {
  graus   <- as.numeric(sub("^(\\d+) .*", "\\1", x))
  minutos <- as.numeric(sub("^\\d+ ([0-9.]+)[NSEW]$", "\\1", x))
  sinal   <- ifelse(grepl("[SW]$", x), -1, 1)
  sinal * (graus + minutos / 60)
}
anexo <- read.csv("data/raw/cruise_report/stations_Spindler1989_annexA2.csv",
                  colClasses = "character")
posicoes <- data.frame(
  station         = as.integer(anexo$station),
  lat             = round(gm_para_graus(anexo$lat_start), 5),
  lon             = round(gm_para_graus(anexo$lon_start), 5),
  date_time_utc   = paste0(anexo$date_start, "T", anexo$time_start_gmt),
  bottom_depth_m  = as.numeric(anexo$depth_start_m),
  position_source = "Spindler (1989), Annex A.2: station start"
)
stopifnot(setequal(posicoes$station, arkv$station), !anyNA(posicoes$lat), !anyNA(posicoes$lon))

# Correção documentada: estação 108. O anexo registra 3987 m no início e 2567 m no fim.
# O valor do início é incompatível com o do fim, com as estações vizinhas (107: 2741 m;
# 109: 2250 m) e com o PANGAEA (2681 m); usamos a profundidade do fim da estação.
# A posição e a hora continuam as do início. Ver docs/data_provenance.md, seção 4.1.
i108 <- posicoes$station == 108
posicoes$bottom_depth_m[i108] <- as.numeric(anexo$depth_end_m[anexo$station == "108"])
cat("Estação 108: profundidade do início (", anexo$depth_start_m[anexo$station == "108"],
    "m) substituída pela do fim (", posicoes$bottom_depth_m[i108], "m)\n")

# Conferência com o PANGAEA: CTD para 47 estações; nutrientes para a 105 (sem CTD).
pangaea <- rbind(ctd, nut[nut$station %in% setdiff(arkv$station, ctd$station), ])
pangaea <- pangaea[pangaea$station %in% arkv$station, ]
conf <- merge(posicoes[, c("station", "lat", "lon", "date_time_utc")],
              pangaea[, c("station", "lat", "lon", "date_time_utc", "position_source")],
              by = "station", suffixes = c("_report", "_pangaea"))
p_rel <- st_as_sf(conf, coords = c("lon_report", "lat_report"),  crs = 4326)
p_pan <- st_as_sf(conf, coords = c("lon_pangaea", "lat_pangaea"), crs = 4326)
conf$distance_km <- round(as.numeric(st_distance(p_rel, p_pan, by_element = TRUE)) / 1000, 2)
conf <- conf[order(conf$station), ]
write.csv(conf, "output/cap1/tables/table4_position_check.csv", row.names = FALSE)
cat(sprintf("Relatório vs. PANGAEA (48 estações): mediana %.1f km; máximo %.1f km (estação %d)\n",
            median(conf$distance_km), max(conf$distance_km),
            conf$station[which.max(conf$distance_km)]))
cat("Estações a mais de 3 km:\n")
print(conf[conf$distance_km > 3, c("station", "distance_km")], row.names = FALSE)
LIMITE_KM <- 10
if (any(conf$distance_km > LIMITE_KM))
  stop("Estação(ões) com mais de ", LIMITE_KM, " km entre relatório e PANGAEA: ",
       paste(conf$station[conf$distance_km > LIMITE_KM], collapse = ", "),
       ". Confira a transcrição do Anexo A.2.")

# 4. Juntar posições + dados biológicos -----------------------------------------
# merge() casa as duas tabelas pela coluna "station".
# all.x = TRUE mantém todas as 48 estações, mesmo se faltar posição (aí viria NA).
arkv_geo <- merge(arkv, posicoes, by = "station", all.x = TRUE)
arkv_geo <- arkv_geo[order(arkv_geo$transect, arkv_geo$station), ]
stopifnot(!anyNA(arkv_geo$lat))                 # todas as 48 têm posição
cat("Estações com posição:", sum(!is.na(arkv_geo$lat)), "de", nrow(arkv_geo), "\n")

# 5. Distância ao longo do transecto ---------------------------------------------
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

# 6. Rota do navio (para o mapa) ---------------------------------------------------
# Aqui o cabeçalho termina na linha "*/"; depois vem uma tabela comum, separada por TAB.
linhas_rota <- readLines("data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab",
                         warn = FALSE)
pula <- which(linhas_rota == "*/")[1]
rota <- read.delim("data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab",
                   skip = pula, check.names = FALSE)
rota <- data.frame(date_time_utc = rota[["Date/Time"]],
                   lat = rota[["Latitude"]], lon = rota[["Longitude"]])
write.csv(rota, "data/processed/cruise_track.csv", row.names = FALSE)

# 7. Conferir na tela ----------------------------------------------------------------
print(aggregate(cbind(lat, lon, dist_km) ~ transect, data = arkv_geo,
                FUN = function(x) round(range(x), 2)))
cat("\nPasso 2 concluído: 48 estações posicionadas pelo relatório e conferidas com o PANGAEA.\n")
