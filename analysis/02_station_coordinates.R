# =============================================================================
# 02_station_coordinates.R  –  onde fica cada estação?
# -----------------------------------------------------------------------------
# PROBLEMA : o ARKV.csv não tem latitude e longitude.
# SOLUÇÃO  : o número da estação no ARKV.csv (39 a 114) é o mesmo número usado
#            pelo navio Polarstern (PS13/039 ... PS13/114). O banco PANGAEA
#            guarda a posição de cada estação dessa expedição.
#            Basta "casar" (fazer o join) pelos números.
# FONTES DE POSIÇÃO (todas do PANGAEA):
#   - Fahrbach (2010), perfis CTD: 47 das 48 estações;
#   - Kattner et al. (2016), nutrientes: as 48 estações, inclusive a 105, que não
#     teve CTD. Deste arquivo usamos SÓ as posições (cabeçalho); os valores de
#     nutrientes ficam em espera para uma fase futura.
#   As 47 estações presentes nos dois arquivos são conferidas: posição, data e
#   profundidade precisam ser idênticas.
# ENTRA : data/processed/arkv_clean.csv                                   (passo 01)
#         data/raw/pangaea/Fahrbach_2010_..._PANGAEA-742613.tab   (posições CTD)
#         data/raw/pangaea/Kattner_2016_..._PANGAEA-867129.tab    (posições; estação 105)
#         data/raw/pangaea/Miller_2015_..._PANGAEA-855904.tab     (rota do navio)
#         data/raw/cruise_report/station105_Spindler1989_annexA2.csv (conferência da 105)
# SAI   : data/processed/arkv_with_coordinates.csv
#         data/processed/cruise_track.csv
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

# 3. Posições finais: CTD para 47 estações; nutrientes para a que falta (105) -----------
falta <- setdiff(arkv$station, ctd$station)
cat("Estações sem CTD, posicionadas pelo arquivo de nutrientes:", falta, "\n")
posicoes <- rbind(ctd, nut[nut$station %in% falta, ])

# Conferência da 105 com o relatório da expedição (Spindler 1989, Anexo A.2):
# o relatório dá a posição de INÍCIO da estação; o PANGAEA, a de FIM (78°57,8'N, 00°17,7'E).
rel <- read.csv("data/raw/cruise_report/station105_Spindler1989_annexA2.csv")
p105 <- posicoes[posicoes$station == 105, ]
d105 <- as.numeric(st_distance(st_as_sf(p105, coords = c("lon", "lat"), crs = 4326),
                               st_as_sf(rel,  coords = c("lon", "lat"), crs = 4326))) / 1000
cat(sprintf("Estação 105: PANGAEA vs. início no relatório = %.1f km; profundidade %g m (relatório: %g m)\n",
            d105, p105$bottom_depth_m, rel$bottom_depth_m))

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
cat("\nPasso 2 concluído: 48 estações com coordenadas reais.\n")
