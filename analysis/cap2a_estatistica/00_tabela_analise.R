# =============================================================================
# 00_tabela_analise.R  –  monta a tabela única de análise do Capítulo 2a
# -----------------------------------------------------------------------------
# O QUE FAZ : junta, numa só tabela (uma linha por estação), tudo o que os
#             passos seguintes usam: dados do ARKV.csv, posição, temperatura e
#             salinidade do CTD, nutrientes e dados da literatura.
# ENTRA : data/processed/arkv_with_coordinates.csv            (Cap. 1, passo 02)
#         data/processed/ctd_profiles_study_stations.csv      (Cap. 1, passo 11)
#         data/processed/nutrient_profiles_study_stations.csv (Cap. 1, passo 03)
#         data/processed/nutrients_0_80m.csv                  (Cap. 1, passo 03)
#         data/external/literatura/hirche1991_tabela2_ARKV2.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : data/processed/cap2a/tabela_analise.csv
#         output/cap2a/tables/table_c2a_00_dicionario.csv (o que é cada coluna e de onde vem)
#
# Nenhum valor é digitado aqui: tudo vem dos arquivos acima. As regras próprias
# do capítulo (capitulo2-a_estatistica.md, seção 2) são:
#   - Água Polar: T < 0 °C e S < 34,4 na média de 0–80 m do CTD
#     (Hirche et al. 1991, p. 481);
#   - fase da floração: consumo de nitrato = 1 − nitrato mínimo em 0–10 m /
#     nitrato médio em 100–300 m da mesma estação;
#   - desova: produção de ovos >= 0,1 ovo fêmea-1 dia-1;
#   - constante do log: metade do menor valor positivo de produção de ovos;
#   - origem dos dados: T4 publicado em Hirche et al. (1991, Fig. 7c);
#     T1, T2 e T3 sem publicação por estação (inéditos);
#   - potencial fisiológico: produção máxima esperada na temperatura da
#     estação, com alimento farto, EPRmax = 20,414 x 10^(0,0735 T)
#     (Hirche et al. 1997, p. 611); fração do potencial = EPR / EPRmax.
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("data/processed/cap2a", recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)

LIMIAR_DESOVA <- 0.1   # ovos fêmea-1 dia-1: abaixo disso, "sem desova"

# Constantes publicadas (valor, fonte e página estão no próprio arquivo)
literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
T_POLAR <- literatura$value[literatura$id == "polar_water_T_max"]   # 0 °C
S_POLAR <- literatura$value[literatura$id == "polar_water_S_max"]   # 34,4
EPR_0C  <- literatura$value[literatura$id == "temp_intercept_eggs"] # 20,414 ovos a 0 °C
B_TEMP  <- literatura$value[literatura$id == "temp_slope_log10"]    # 0,0735 por °C (log10)


# 1. Ler os arquivos -----------------------------------------------------------
arkv <- read.csv("data/processed/arkv_with_coordinates.csv", stringsAsFactors = FALSE)
ctd  <- read.csv("data/processed/ctd_profiles_study_stations.csv")
nut  <- read.csv("data/processed/nutrient_profiles_study_stations.csv")
n80  <- read.csv("data/processed/nutrients_0_80m.csv")
t2   <- read.csv("data/external/literatura/hirche1991_tabela2_ARKV2.csv")


# 2. Resumir o CTD e os nutrientes por estação ----------------------------------
# aggregate(cbind(nome = coluna) ~ station, ..., FUN = mean) = média por estação.

# CTD: temperatura (t80) e salinidade (s80) médias de 0 a 80 m
ctd_80 <- ctd[ctd$depth <= 80, ]
hidro  <- aggregate(cbind(t80 = temp, s80 = sal) ~ station, data = ctd_80, FUN = mean)

# Nutrientes na superfície: o MENOR valor entre 0 e 10 m
nut_sup <- nut[nut$depth <= 10, ]
sup     <- aggregate(cbind(no3_surf = no3, si_surf = si, po4_surf = po4) ~ station,
                     data = nut_sup, FUN = min)

# Nitrato "de reserva": média entre 100 e 300 m (abaixo da camada consumida)
nut_prof <- nut[nut$depth >= 100 & nut$depth <= 300, ]
prof     <- aggregate(cbind(no3_deep = no3) ~ station, data = nut_prof, FUN = mean)

# Produção primária e biomassa de herbívoros medidas em T4 (Hirche et al. 1991)
pp <- data.frame(station                 = t2$station,
                 pp_hirche1991           = t2$PP_mgC_m2_d,
                 herb_biomass_hirche1991 = t2$biomass_mgC_m2)


# 3. Juntar tudo pela coluna "station" -------------------------------------------
# all.x = TRUE mantém as 48 estações mesmo quando falta algum dado (fica NA).
d <- merge(arkv, hidro, by = "station", all.x = TRUE)
d <- merge(d, sup,  by = "station", all.x = TRUE)
d <- merge(d, prof, by = "station", all.x = TRUE)
d <- merge(d, n80[, c("station", "no3_0_80", "si_0_80", "nitracline_m")], by = "station", all.x = TRUE)
d <- merge(d, pp,   by = "station", all.x = TRUE)
d <- d[order(d$station), ]


# 4. Variáveis derivadas ---------------------------------------------------------
# Dia do ano (1 de janeiro = 1) a partir da data e hora da estação
data_hora     <- as.POSIXct(d$date_time_utc, format = "%Y-%m-%dT%H:%M", tz = "UTC")
d$day_of_year <- as.integer(format(data_hora, "%j"))

# Massa d'água: "polar" se t80 < 0 °C E s80 < 34,4; senão "nao_polar"; NA sem CTD
d$water_mass <- NA
d$water_mass[!is.na(d$t80)] <- "nao_polar"
e_polar <- !is.na(d$t80) & d$t80 < T_POLAR & d$s80 < S_POLAR
d$water_mass[e_polar] <- "polar"

# Consumo de nitrato (fase da floração): 0 = nada consumido; 1 = tudo consumido
d$no3_drawdown <- 1 - d$no3_surf / d$no3_deep

# Desova: 1 se a produção de ovos >= 0,1; 0 se menor
d$spawn <- as.integer(d$egg_production >= LIMIAR_DESOVA)

# Constante do log: log(0) não existe, então somamos c = metade do menor valor positivo
menor_positivo <- min(d$egg_production[d$egg_production > 0])
C_LOG   <- menor_positivo / 2
d$c_log <- C_LOG
d$y     <- log(d$egg_production + C_LOG)     # resposta transformada
d$lchl  <- log(d$chl_integrated)             # clorofila em log natural

# Origem da produção de ovos: T4 já publicado (Hirche et al. 1991, Fig. 7c)
d$data_origin <- "unpublished"
d$data_origin[d$transect == "T4"] <- "published_1991"

# Potencial fisiológico na temperatura da estação (alimento farto; Hirche et al. 1997)
# temp_mean é a temperatura do ARKV.csv, a mesma das incubações (temperatura ambiente).
d$epr_max_T      <- EPR_0C * 10^(B_TEMP * d$temp_mean)
d$frac_potential <- d$egg_production / d$epr_max_T     # 0 = nada; 1 = o máximo possível


# 5. Escolher e ordenar as colunas, e salvar --------------------------------------
colunas <- c("station", "transect", "date_time_utc", "day_of_year", "lat", "lon", "dist_km",
             "egg_production", "spawn", "y", "c_log", "chl_integrated", "lchl", "data_origin",
             "temp_mean", "ice_cover", "t80", "s80", "water_mass",
             "no3_surf", "si_surf", "po4_surf", "no3_deep", "no3_drawdown",
             "no3_0_80", "si_0_80", "nitracline_m", "pp_hirche1991", "herb_biomass_hirche1991",
             "epr_max_T", "frac_potential")
d <- d[, colunas]
write.csv(d, "data/processed/cap2a/tabela_analise.csv", row.names = FALSE)
cat("Tabela de análise: data/processed/cap2a/tabela_analise.csv |", nrow(d), "estações\n")


# 6. Dicionário: cada coluna, unidade e origem -------------------------------------
unidade <- c("-", "-", "UTC", "dia do ano", "graus N", "graus E", "km ao longo do transecto",
             "ovos femea-1 d-1", "0/1", "ln(ovos femea-1 d-1)", "ovos femea-1 d-1", "mg m-2", "ln(mg m-2)", "-",
             "degC", "fracao 0-1", "degC", "salinidade pratica", "polar / nao_polar",
             "umol L-1", "umol L-1", "umol L-1", "umol L-1", "fracao",
             "umol L-1", "umol L-1", "m", "mg C m-2 d-1", "mg C m-2",
             "ovos femea-1 d-1", "fracao")
origem <- c(
  "ARKV.csv via data/processed/arkv_with_coordinates.csv (Cap. 1, passos 01-02)",   # station
  "ARKV.csv via data/processed/arkv_with_coordinates.csv (Cap. 1, passos 01-02)",   # transect
  "Spindler (1989), Anexo A.2, via passo 02",                                       # date_time_utc
  "derivado de date_time_utc",                                                       # day_of_year
  "Spindler (1989), Anexo A.2, via passo 02",                                       # lat
  "Spindler (1989), Anexo A.2, via passo 02",                                       # lon
  "passo 02",                                                                        # dist_km
  "ARKV.csv (C. finmarchicus; protocolo em Hirche et al. 1991 e Hirche & Bohrer 1987)",
  paste0("derivado: egg_production >= ", LIMIAR_DESOVA),                            # spawn
  "derivado: log(egg_production + c_log)",                                           # y
  "derivado: metade do menor valor positivo de egg_production",                     # c_log
  "ARKV.csv", "derivado: log(chl_integrated)",
  "derivado: published_1991 para T4 (Hirche et al. 1991, Fig. 7c); unpublished para T1-T3",
  "ARKV.csv", "ARKV.csv",
  "Fahrbach (2010), PANGAEA 742613, media 0-80 m (passo 11)",                       # t80
  "Fahrbach (2010), PANGAEA 742613, media 0-80 m (passo 11)",                       # s80
  "derivado: polar se t80 < 0 e s80 < 34.4 (Hirche et al. 1991, p. 481)",
  "Kattner et al. (2016), PANGAEA 867129, minimo em 0-10 m (passo 03)",             # no3_surf
  "Kattner et al. (2016), PANGAEA 867129, minimo em 0-10 m (passo 03)",             # si_surf
  "Kattner et al. (2016), PANGAEA 867129, minimo em 0-10 m (passo 03)",             # po4_surf
  "Kattner et al. (2016), media em 100-300 m (passo 03)",                            # no3_deep
  "derivado: 1 - no3_surf / no3_deep (indice de fase da floracao)",
  "Kattner et al. (2016), media 0-80 m (passo 03)",                                  # no3_0_80
  "Kattner et al. (2016), media 0-80 m (passo 03)",                                  # si_0_80
  "passo 03",                                                                        # nitracline_m
  "Hirche et al. (1991), Tabela 2, p. 484 (so T4; estacao 98 ausente)",
  "Hirche et al. (1991), Tabela 2, p. 484 (so T4; estacao 98 ausente)",
  "derivado: 20.414 x 10^(0.0735 temp_mean) (Hirche et al. 1997, p. 611)",
  "derivado: egg_production / epr_max_T")

# Quantos valores faltam em cada coluna
faltando <- integer(0)
for (k in colunas) {
  faltando <- c(faltando, sum(is.na(d[[k]])))
}

dicionario <- data.frame(column = colunas, unit = unidade, source = origem, n_missing = faltando)
write.csv(dicionario, "output/cap2a/tables/table_c2a_00_dicionario.csv", row.names = FALSE)


# 7. Conferir na tela ------------------------------------------------------------
cat("Constante do log c =", C_LOG, "| estações sem CTD:", paste(d$station[is.na(d$t80)], collapse = ", "), "\n")
cat("Massa d'água por transecto:\n")
print(table(d$transect, d$water_mass, useNA = "ifany"))
cat("Passo 00 concluído.\n")
