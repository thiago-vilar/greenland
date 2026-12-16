# =============================================================================
# 00_tabela_analise.R  –  monta a tabela única de análise do Capítulo 2
# -----------------------------------------------------------------------------
# ENTRA : data/processed/arkv_with_coordinates.csv          (Capítulo 1, passo 02)
#         data/processed/ctd_profiles_study_stations.csv    (Capítulo 1, passo 11)
#         data/processed/nutrient_profiles_study_stations.csv (Capítulo 1, passo 03)
#         data/processed/nutrients_0_80m.csv                (Capítulo 1, passo 03)
#         data/external/literatura/hirche1991_tabela2_ARKV2.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : data/processed/cap2a/tabela_analise.csv   (uma linha por estação)
#         output/cap2a/tables/table_c2a_00_dicionario.csv (o que é cada coluna e de onde vem)
#
# Nenhum valor é digitado aqui: tudo vem dos arquivos acima. As únicas regras
# próprias deste capítulo são as definidas no capitulo2-a_estatistica.md (seção 2, Definições):
#   - massa d'água Polar: T < 0 °C e S < 34,4 na média de 0–80 m do CTD
#     (definição de Hirche et al. 1991, p. 481);
#   - fase da floração: consumo de nitrato = 1 − nitrato mínimo em 0–10 m /
#     nitrato médio em 100–300 m da mesma estação;
#   - desova: produção de ovos >= LIMIAR_DESOVA (0,1 ovo fêmea-1 d-1);
#   - constante do log: metade do menor valor positivo de produção de ovos.
# =============================================================================
source("R/cap2a_setup.R")

arkv <- read.csv("data/processed/arkv_with_coordinates.csv", stringsAsFactors = FALSE)
ctd  <- read.csv("data/processed/ctd_profiles_study_stations.csv")
nut  <- read.csv("data/processed/nutrient_profiles_study_stations.csv")
n80  <- read.csv("data/processed/nutrients_0_80m.csv")
t2   <- read.csv("data/external/literatura/hirche1991_tabela2_ARKV2.csv")

# CTD: média de 0–80 m (mesma camada da rede bongo e de temp_mean)
ctd80 <- ctd[ctd$depth <= 80, ]
hid <- aggregate(cbind(t80 = temp, s80 = sal) ~ station, data = ctd80, FUN = mean)

# Nutrientes: superfície (mínimo em 0–10 m) e fundo da camada (média em 100–300 m)
sup  <- aggregate(cbind(no3_surf = no3, si_surf = si, po4_surf = po4) ~ station,
                  data = nut[nut$depth <= 10, ], FUN = min)
prof <- aggregate(cbind(no3_deep = no3) ~ station,
                  data = nut[nut$depth >= 100 & nut$depth <= 300, ], FUN = mean)

d <- merge(arkv, hid, by = "station", all.x = TRUE)
d <- merge(d, sup,  by = "station", all.x = TRUE)
d <- merge(d, prof, by = "station", all.x = TRUE)
d <- merge(d, n80[, c("station", "no3_0_80", "si_0_80", "nitracline_m")], by = "station", all.x = TRUE)
d <- merge(d, data.frame(station = t2$station, pp_hirche1991 = t2$PP_mgC_m2_d,
                         herb_biomass_hirche1991 = t2$biomass_mgC_m2), by = "station", all.x = TRUE)
d <- d[order(d$station), ]

# Variáveis derivadas
d$day_of_year   <- as.integer(format(as.POSIXct(d$date_time_utc, format = "%Y-%m-%dT%H:%M", tz = "UTC"), "%j"))
d$water_mass    <- ifelse(is.na(d$t80), NA,
                          ifelse(d$t80 < lit("polar_water_T_max") & d$s80 < lit("polar_water_S_max"),
                                 "polar", "nao_polar"))
d$no3_drawdown  <- 1 - d$no3_surf / d$no3_deep
d$spawn         <- as.integer(d$egg_production >= LIMIAR_DESOVA)
C_LOG           <- min(d$egg_production[d$egg_production > 0]) / 2
d$c_log         <- C_LOG
d$y             <- log(d$egg_production + C_LOG)
d$lchl          <- log(d$chl_integrated)

cols <- c("station", "transect", "date_time_utc", "day_of_year", "lat", "lon", "dist_km",
          "egg_production", "spawn", "y", "c_log", "chl_integrated", "lchl",
          "temp_mean", "ice_cover", "t80", "s80", "water_mass",
          "no3_surf", "si_surf", "po4_surf", "no3_deep", "no3_drawdown",
          "no3_0_80", "si_0_80", "nitracline_m", "pp_hirche1991", "herb_biomass_hirche1991")
d <- d[, cols]
write.csv(d, TABELA_ANALISE, row.names = FALSE)
cat("Tabela de análise:", TABELA_ANALISE, "|", nrow(d), "estações\n")

# Dicionário: cada coluna, unidade e origem
dic <- data.frame(column = cols, stringsAsFactors = FALSE)
dic$unit <- c("-", "-", "UTC", "dia do ano", "graus N", "graus E", "km ao longo do transecto",
              "ovos femea-1 d-1", "0/1", "ln(ovos femea-1 d-1)", "ovos femea-1 d-1", "mg m-2", "ln(mg m-2)",
              "degC", "fracao 0-1", "degC", "salinidade pratica", "polar / nao_polar",
              "umol L-1", "umol L-1", "umol L-1", "umol L-1", "fracao",
              "umol L-1", "umol L-1", "m", "mg C m-2 d-1", "mg C m-2")
dic$source <- c(rep("ARKV.csv via data/processed/arkv_with_coordinates.csv (Cap. 1, passos 01-02)", 2),
  "Spindler (1989), Anexo A.2, via passo 02", "derivado de date_time_utc",
  rep("Spindler (1989), Anexo A.2, via passo 02", 2), "passo 02",
  "ARKV.csv (C. finmarchicus; protocolo em Hirche et al. 1991 e Hirche & Bohrer 1987)",
  paste0("derivado: egg_production >= ", LIMIAR_DESOVA), "derivado: log(egg_production + c_log)",
  "derivado: metade do menor valor positivo de egg_production",
  "ARKV.csv", "derivado: log(chl_integrated)", "ARKV.csv", "ARKV.csv",
  rep("Fahrbach (2010), PANGAEA 742613, media 0-80 m (passo 11)", 2),
  "derivado: polar se t80 < 0 e s80 < 34.4 (Hirche et al. 1991, p. 481)",
  rep("Kattner et al. (2016), PANGAEA 867129, minimo em 0-10 m (passo 03)", 3),
  "Kattner et al. (2016), media em 100-300 m (passo 03)",
  "derivado: 1 - no3_surf / no3_deep (indice de fase da floracao)",
  rep("Kattner et al. (2016), media 0-80 m (passo 03)", 2), "passo 03",
  rep("Hirche et al. (1991), Tabela 2, p. 484 (so T4; estacao 98 ausente)", 2))
dic$n_missing <- vapply(cols, function(k) sum(is.na(d[[k]])), integer(1))
save_tab2(dic, "table_c2a_00_dicionario")

cat("Constante do log c =", C_LOG, "| estações sem CTD:", paste(d$station[is.na(d$t80)], collapse = ", "), "\n")
cat("Massa d'água:\n"); print(table(d$transect, d$water_mass, useNA = "ifany"))
cat("Passo 00 concluído.\n")
