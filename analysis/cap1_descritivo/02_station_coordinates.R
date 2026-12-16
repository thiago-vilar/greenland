# =============================================================================
# 02_station_coordinates.R  –  onde fica cada estação?
# -----------------------------------------------------------------------------
# PROBLEMA : o ARKV.csv não tem latitude e longitude.
# SOLUÇÃO  : o número da estação no ARKV.csv (39 a 114) é o mesmo número usado
#            pelo navio Polarstern (PS13/039 ... PS13/114). A posição de cada
#            estação vem do relatório oficial da expedição:
#            Spindler (1989), Anexo A.2 (p. 181–185), transcrito à mão para
#            data/raw/cruise_report/stations_Spindler1989_annexA2.csv.
#            Usamos a posição de INÍCIO de cada estação.
# CONFERÊNCIA (fonte independente, PANGAEA):
#            Fahrbach (2010), perfis CTD: 47 das 48 estações;
#            Kattner et al. (2016), nutrientes: as 48 estações.
#            Se alguma posição do relatório ficar a mais de 10 km da do
#            PANGAEA, o script para com erro.
# ENTRA    : data/processed/arkv_clean.csv                          (passo 01)
#            data/raw/cruise_report/stations_Spindler1989_annexA2.csv
#            data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab
#            data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab
#            data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab
# SAI      : data/processed/arkv_with_coordinates.csv
#            data/processed/cruise_track.csv
#            output/cap1/tables/table4_position_check.csv
# PACOTES  : sf (distâncias sobre a superfície da Terra)
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(sf)
sf_use_s2(TRUE)   # distâncias calculadas sobre a esfera (geodésicas), em metros

dir.create("data/processed",     recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap1/tables", recursive = TRUE, showWarnings = FALSE)

arquivo_ctd  <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"
arquivo_nut  <- "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab"
arquivo_rota <- "data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab"
arquivo_rel  <- "data/raw/cruise_report/stations_Spindler1989_annexA2.csv"

LIMITE_KM <- 10   # distância máxima aceita entre relatório e PANGAEA


# 1. Ler os dados de produção de ovos (passo 01) --------------------------------
arkv <- read.csv("data/processed/arkv_clean.csv")
arkv$transect <- factor(arkv$transect, levels = c("T1", "T2", "T3", "T4"))


# 2. Função que lê as posições no cabeçalho de um arquivo do PANGAEA ------------
# O arquivo .tab do PANGAEA começa com um cabeçalho de texto entre /* e */.
# Dentro dele, cada estação ("evento") aparece assim:
#   PS13/039-1 * LATITUDE: 71.658330 * LONGITUDE: -13.318330 * DATE/TIME: ... * ELEVATION: -1737.0 m
# Usamos uma "expressão regular" (um molde de texto). Os parênteses ( ) marcam
# os 5 pedaços que queremos: estação, latitude, longitude, data e elevação.
le_eventos <- function(arquivo, fonte) {
  linhas        <- readLines(arquivo, warn = FALSE, encoding = "UTF-8")
  fim_cabecalho <- which(linhas == "*/")[1]
  cabecalho     <- paste(linhas[1:fim_cabecalho], collapse = " ")

  molde <- paste0("PS13/(\\d{3})-\\d \\* LATITUDE: ([-0-9.]+) \\* LONGITUDE: ([-0-9.]+)",
                  " \\* DATE/TIME: ([0-9T:-]+) \\* ELEVATION: ([-0-9.]+) m")
  achados <- regmatches(cabecalho, gregexpr(molde, cabecalho))[[1]]

  # Para cada trecho encontrado, separamos os 5 pedaços e montamos uma linha
  tabela <- data.frame()
  for (trecho in achados) {
    pedacos <- regmatches(trecho, regexec(molde, trecho))[[1]]
    # pedacos[1] é o trecho inteiro; pedacos[2] a pedacos[6] são os 5 pedaços
    linha <- data.frame(
      station         = as.integer(pedacos[2]),
      lat             = as.numeric(pedacos[3]),
      lon             = as.numeric(pedacos[4]),
      date_time_utc   = substr(pedacos[5], 1, 16),      # até os minutos
      bottom_depth_m  = -as.numeric(pedacos[6]),        # elevação negativa = profundidade
      position_source = fonte
    )
    tabela <- rbind(tabela, linha)
  }
  tabela <- tabela[!duplicated(tabela$station), ]       # um registro por estação
  return(tabela)
}

ctd <- le_eventos(arquivo_ctd, "PANGAEA 742613 (Fahrbach 2010, CTD)")
nut <- le_eventos(arquivo_nut, "PANGAEA 867129 (Kattner et al. 2016, nutrient sampling)")
cat("Estações no arquivo CTD:", nrow(ctd), "| no arquivo de nutrientes:", nrow(nut), "\n")


# 3. Conferência cruzada: os dois arquivos do PANGAEA concordam? ----------------
# merge() junta as duas tabelas pela coluna "station"; os sufixos _ctd e _nut
# dizem de qual arquivo veio cada coluna.
comuns <- merge(ctd, nut, by = "station", suffixes = c("_ctd", "_nut"))
comuns <- comuns[comuns$station %in% arkv$station, ]

iguais <- comuns$lat_ctd == comuns$lat_nut &
          comuns$lon_ctd == comuns$lon_nut &
          comuns$date_time_utc_ctd  == comuns$date_time_utc_nut &
          comuns$bottom_depth_m_ctd == comuns$bottom_depth_m_nut
cat("Estações do estudo nos dois arquivos:", nrow(comuns),
    "| idênticas em posição, data e profundidade:", sum(iguais), "\n")
stopifnot(all(iguais))


# 4. Posições finais: início de cada estação no relatório ----------------------
# O relatório traz as posições em graus e minutos (ex.: "71 39.7N", "13 19.6W").
# A função abaixo converte para graus decimais. Sul e Oeste ficam negativos.
#   "71 39.7N"  ->  71 + 39.7/60  =  71.66167
gm_para_graus <- function(texto) {
  graus   <- as.numeric(sub("^(\\d+) .*", "\\1", texto))              # número antes do espaço
  minutos <- as.numeric(sub("^\\d+ ([0-9.]+)[NSEW]$", "\\1", texto))  # número depois do espaço
  sinal   <- ifelse(grepl("[SW]$", texto), -1, 1)                     # S e W são negativos
  return(sinal * (graus + minutos / 60))
}

anexo <- read.csv(arquivo_rel, colClasses = "character")
posicoes <- data.frame(
  station         = as.integer(anexo$station),
  lat             = round(gm_para_graus(anexo$lat_start), 5),
  lon             = round(gm_para_graus(anexo$lon_start), 5),
  date_time_utc   = paste0(anexo$date_start, "T", anexo$time_start_gmt),
  bottom_depth_m  = as.numeric(anexo$depth_start_m),
  position_source = "Spindler (1989), Annex A.2: station start"
)
stopifnot(setequal(posicoes$station, arkv$station))
stopifnot(!anyNA(posicoes$lat), !anyNA(posicoes$lon))

# Correção documentada (docs/data_provenance.md, seção 4.1): estação 108.
# O anexo registra 3987 m no início e 2567 m no fim. O valor do início não
# combina com o do fim, com as vizinhas (107: 2741 m; 109: 2250 m) nem com o
# PANGAEA (2681 m). Usamos a profundidade do FIM; posição e hora ficam as do início.
linha_108 <- which(posicoes$station == 108)
prof_inicio_108 <- anexo$depth_start_m[anexo$station == "108"]
prof_fim_108    <- as.numeric(anexo$depth_end_m[anexo$station == "108"])
posicoes$bottom_depth_m[linha_108] <- prof_fim_108
cat("Estação 108: profundidade do início (", prof_inicio_108,
    "m) substituída pela do fim (", prof_fim_108, "m)\n")


# 5. Comparar as posições do relatório com as do PANGAEA ------------------------
# Referência do PANGAEA: CTD para 47 estações; nutrientes para a 105 (sem CTD).
estacoes_sem_ctd <- setdiff(arkv$station, ctd$station)
pangaea <- rbind(ctd, nut[nut$station %in% estacoes_sem_ctd, ])
pangaea <- pangaea[pangaea$station %in% arkv$station, ]

conf <- merge(posicoes[, c("station", "lat", "lon", "date_time_utc")],
              pangaea[,  c("station", "lat", "lon", "date_time_utc", "position_source")],
              by = "station", suffixes = c("_report", "_pangaea"))

# Transformar cada tabela em pontos espaciais (crs = 4326 = lon/lat em graus)
pontos_relatorio <- st_as_sf(conf, coords = c("lon_report",  "lat_report"),  crs = 4326)
pontos_pangaea   <- st_as_sf(conf, coords = c("lon_pangaea", "lat_pangaea"), crs = 4326)

# Distância entre o ponto do relatório e o do PANGAEA, estação por estação (km)
distancia_m <- st_distance(pontos_relatorio, pontos_pangaea, by_element = TRUE)
conf$distance_km <- round(as.numeric(distancia_m) / 1000, 2)
conf <- conf[order(conf$station), ]
write.csv(conf, "output/cap1/tables/table4_position_check.csv", row.names = FALSE)

cat(sprintf("Relatório vs. PANGAEA (48 estações): mediana %.1f km; máximo %.1f km (estação %d)\n",
            median(conf$distance_km), max(conf$distance_km),
            conf$station[which.max(conf$distance_km)]))
cat("Estações a mais de 3 km:\n")
print(conf[conf$distance_km > 3, c("station", "distance_km")], row.names = FALSE)

if (any(conf$distance_km > LIMITE_KM)) {
  longe <- conf$station[conf$distance_km > LIMITE_KM]
  stop("Estação(ões) com mais de ", LIMITE_KM, " km entre relatório e PANGAEA: ",
       paste(longe, collapse = ", "), ". Confira a transcrição do Anexo A.2.")
}


# 6. Juntar posições + dados biológicos ----------------------------------------
# all.x = TRUE mantém as 48 estações do ARKV.csv mesmo se faltar posição (viria NA).
arkv_geo <- merge(arkv, posicoes, by = "station", all.x = TRUE)
arkv_geo <- arkv_geo[order(arkv_geo$transect, arkv_geo$station), ]
stopifnot(!anyNA(arkv_geo$lat))
cat("Estações com posição:", sum(!is.na(arkv_geo$lat)), "de", nrow(arkv_geo), "\n")


# 7. Distância ao longo do transecto -------------------------------------------
# Em todos os transectos o navio andou de LESTE (mar aberto) para OESTE
# (Groenlândia). Medimos a distância de cada estação até a estação mais a oeste
# do seu transecto (o lado da Groenlândia fica em 0 km).
pontos <- st_as_sf(arkv_geo, coords = c("lon", "lat"), crs = 4326, remove = FALSE)
arkv_geo$dist_km <- NA

for (tr in c("T1", "T2", "T3", "T4")) {
  linhas_tr  <- which(arkv_geo$transect == tr)                   # estações do transecto
  mais_oeste <- linhas_tr[which.min(arkv_geo$lon[linhas_tr])]    # a de menor longitude
  distancias <- st_distance(pontos[linhas_tr, ], pontos[mais_oeste, ])
  arkv_geo$dist_km[linhas_tr] <- as.numeric(distancias) / 1000   # metros -> km
}
arkv_geo$dist_km <- round(arkv_geo$dist_km, 1)

write.csv(arkv_geo, "data/processed/arkv_with_coordinates.csv", row.names = FALSE)


# 8. Rota do navio (usada no mapa da Figura 1) ----------------------------------
# Aqui o cabeçalho termina na linha "*/"; depois vem uma tabela comum,
# separada por TAB. skip = pula as linhas do cabeçalho.
linhas_rota <- readLines(arquivo_rota, warn = FALSE)
pula        <- which(linhas_rota == "*/")[1]
rota_bruta  <- read.delim(arquivo_rota, skip = pula, check.names = FALSE)
rota <- data.frame(date_time_utc = rota_bruta[["Date/Time"]],
                   lat           = rota_bruta[["Latitude"]],
                   lon           = rota_bruta[["Longitude"]])
write.csv(rota, "data/processed/cruise_track.csv", row.names = FALSE)


# 9. Conferir na tela: faixa de latitude, longitude e distância de cada transecto
for (tr in c("T1", "T2", "T3", "T4")) {
  d <- arkv_geo[arkv_geo$transect == tr, ]
  cat(sprintf("%s: lat %.2f a %.2f | lon %.2f a %.2f | distância 0 a %.1f km\n",
              tr, min(d$lat), max(d$lat), min(d$lon), max(d$lon), max(d$dist_km)))
}
cat("\nPasso 2 concluído: 48 estações posicionadas pelo relatório e conferidas com o PANGAEA.\n")
