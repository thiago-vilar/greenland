# =============================================================================
# 03_nutrients_by_station.R  –  nutrientes de cada estação (camada 0–80 m)
# -----------------------------------------------------------------------------
# PARA QUE SERVE: dizer, estação por estação, quanto nutriente havia na camada
#   superior. Nitrato, silicato e fosfato são o "adubo" do fitoplâncton. Onde
#   eles acabaram, o fitoplâncton já cresceu e os consumiu; onde sobram (por
#   exemplo, sob o gelo), outra coisa limita o crescimento, em geral a luz.
#   Aqui os nutrientes são só DESCRITOS (Figuras 3, 4, 6 e 8).
# POR QUE 0–80 m: é a camada em que as fêmeas foram coletadas (rede bongo,
#   0–80 m; Hirche et al. 1991) e a que melhor reproduz temp_mean (passo 12).
# O QUE É CALCULADO para nitrato (NO3), silicato (Si) e fosfato (PO4):
#   - média de 0 a 80 m: o perfil é interpolado de metro em metro entre as
#     garrafas, integrado pela regra do trapézio e dividido por 80 m;
#   - profundidade da nitraclina: a primeira profundidade em que o nitrato
#     passa de 1 µmol/L acima do valor da garrafa mais rasa (busca até 300 m).
# ENTRA : data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab
#         data/processed/arkv_with_coordinates.csv  (passo 02)
# SAI   : data/processed/nutrients_0_80m.csv
#         data/processed/nutrient_profiles_study_stations.csv  (0–300 m, Figura 8)
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
CAMADA_M     <- 80    # camada superior (m)
LIMIAR_NO3   <- 1     # µmol/L acima do valor de superfície (define a nitraclina)
PROF_BUSCA_M <- 300   # profundidade máxima de busca da nitraclina e dos perfis (m)

arquivo_nut <- "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab"


# 1. Ler o arquivo do PANGAEA --------------------------------------------------
# O arquivo tem um cabeçalho de texto que termina na linha "*/".
linhas <- readLines(arquivo_nut, warn = FALSE, encoding = "UTF-8")
pula   <- which(linhas == "*/")[1]
bruto  <- read.delim(arquivo_nut, skip = pula, check.names = FALSE, encoding = "UTF-8")

# Ficamos só com as colunas úteis, com nomes curtos.
# A estação vem no texto do evento: "PS13/039-1" -> caracteres 6 a 8 -> 39
nut <- data.frame(station = as.integer(substr(bruto$Event, 6, 8)),
                  depth   = bruto[["Depth water [m]"]],
                  no3     = bruto[["[NO3]- [µmol/l]"]],
                  si      = bruto[["Si(OH)4 [µmol/l]"]],
                  po4     = bruto[["[PO4]3- [µmol/l]"]])


# 2. Ficar só com as 48 estações do estudo -------------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")
nut <- nut[nut$station %in% est$station, ]

cat("Amostras de nutrientes nas estações do estudo:", nrow(nut),
    "| estações:", length(unique(nut$station)), "de 48\n")
stopifnot(setequal(unique(nut$station), est$station))
cat("Valores ausentes: NO3", sum(is.na(nut$no3)), "| Si", sum(is.na(nut$si)),
    "| PO4", sum(is.na(nut$po4)), "\n")

# Perfis até 300 m, com transecto e distância (usados na Figura 8)
perfis <- nut[nut$depth <= PROF_BUSCA_M, ]
perfis <- merge(perfis, est[, c("station", "transect", "dist_km")], by = "station")
perfis <- perfis[order(perfis$station, perfis$depth), ]
write.csv(perfis, "data/processed/nutrient_profiles_study_stations.csv", row.names = FALSE)


# 3. Funções de cálculo --------------------------------------------------------
# media_camada(): média de 0 a 'camada' metros.
#   1) approx() interpola o perfil de metro em metro (0, 1, 2, ... 80 m);
#      rule = 2  -> acima da garrafa mais rasa e abaixo da mais funda, repete o
#                   valor da garrafa mais próxima;
#      ties = mean -> duas garrafas na mesma profundidade entram pela média.
#   2) regra do trapézio: área = soma de (largura x altura média) de cada faixa;
#   3) área / 80 m = média na camada.
media_camada <- function(profundidade, valor, camada = CAMADA_M) {
  tem_valor    <- !is.na(valor)
  profundidade <- profundidade[tem_valor]
  valor        <- valor[tem_valor]
  if (length(valor) < 2) return(NA_real_)

  grade <- 0:camada
  y     <- approx(profundidade, valor, xout = grade, rule = 2, ties = mean)$y
  larguras      <- diff(grade)                          # 1 m cada faixa
  alturas_media <- (head(y, -1) + tail(y, -1)) / 2      # média das duas bordas
  area          <- sum(larguras * alturas_media)
  return(area / camada)
}

# nitraclina(): primeira profundidade em que o nitrato fica LIMIAR_NO3 acima
# do valor da garrafa mais rasa. Se não acontecer até 300 m, devolve NA.
nitraclina <- function(profundidade, no3) {
  tem_valor    <- !is.na(no3)
  profundidade <- profundidade[tem_valor]
  no3          <- no3[tem_valor]
  ordem        <- order(profundidade)
  profundidade <- profundidade[ordem]
  no3          <- no3[ordem]

  grade <- 0:PROF_BUSCA_M
  y     <- approx(profundidade, no3, xout = grade, rule = 2, ties = mean)$y
  acima <- which(y >= y[1] + LIMIAR_NO3)                 # y[1] = valor na superfície
  if (length(acima) == 0) return(NA_real_)
  return(grade[acima[1]])
}


# 4. Um valor por estação ------------------------------------------------------
nut_est <- data.frame()
for (estacao in sort(unique(nut$station))) {
  d <- nut[nut$station == estacao, ]
  d <- d[order(d$depth), ]
  linha <- data.frame(station        = estacao,
                      no3_0_80       = round(media_camada(d$depth, d$no3), 2),
                      si_0_80        = round(media_camada(d$depth, d$si), 2),
                      po4_0_80       = round(media_camada(d$depth, d$po4), 3),
                      nitracline_m   = nitraclina(d$depth, d$no3),
                      n_samples_0_80 = sum(d$depth <= CAMADA_M),
                      shallowest_m   = min(d$depth),
                      deepest_m      = max(d$depth))
  nut_est <- rbind(nut_est, linha)
}

stopifnot(nrow(nut_est) == 48)
stopifnot(!anyNA(nut_est[, c("no3_0_80", "si_0_80", "po4_0_80")]))
write.csv(nut_est, "data/processed/nutrients_0_80m.csv", row.names = FALSE)


# 5. Conferir na tela ----------------------------------------------------------
cat("Garrafas na camada 0–80 m por estação: de", min(nut_est$n_samples_0_80),
    "a", max(nut_est$n_samples_0_80), "\n")
cat("Estações sem nitraclina até", PROF_BUSCA_M, "m:", sum(is.na(nut_est$nitracline_m)), "\n")

resumo <- merge(est[, c("station", "transect")], nut_est, by = "station")
cat("Mediana por transecto (µmol/L):\n")
print(aggregate(cbind(no3_0_80, si_0_80, po4_0_80) ~ transect, data = resumo, FUN = median))

cat("\nPasso 3 concluído: nutrientes médios de 0–80 m nas 48 estações.\n")
