# =============================================================================
# 11_nutrients_by_station.R  –  nutrientes de cada estação (0–80 m)
# -----------------------------------------------------------------------------
# PARA QUE SERVE: descrever, estação por estação, quanto nutriente havia na camada
#   superior. Os nutrientes inorgânicos (nitrato, silicato, fosfato) são o "adubo"
#   do fitoplâncton. Onde eles se esgotam, o fitoplâncton já cresceu e os consumiu;
#   onde sobram (por exemplo, sob o gelo), algo mais limita o crescimento, em geral
#   a luz. Nesta fase os nutrientes são apenas DESCRITOS (Figuras 3, 4, 6 e 8);
#   não entram como variável explicativa da produção de ovos.
# CAMADA 0–80 m: é a camada em que as fêmeas de copépodes foram coletadas na ARK V/2
#   (rede bongo, 0–80 m; Hirche et al. 1991) e a que melhor reproduz a coluna
#   temp_mean do ARKV.csv (tabela 3, passo 10).
# O QUE É CALCULADO, para nitrato (NO3), silicato (Si(OH)4) e fosfato (PO4):
#   média na camada 0–80 m = integral do perfil (regra do trapézio) / 80 m.
#   O perfil é interpolado linearmente entre as garrafas; acima da garrafa mais rasa
#   e abaixo da mais funda, repete-se o valor da garrafa mais próxima.
#   Profundidade da nitraclina: primeira profundidade (perfil interpolado de metro
#   em metro, até 300 m) em que o nitrato passa de 1 µmol/l acima do valor da
#   garrafa mais rasa. Sem nitraclina até 300 m: NA (coluna sem gradiente).
# ENTRA : data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab
#         data/processed/arkv_with_coordinates.csv  (passo 02; lista das 48 estações)
# SAI   : data/processed/nutrients_0_80m.csv
#         data/processed/nutrient_profiles_study_stations.csv  (0–300 m, para a Fig. 8)
# =============================================================================

source("R/setup.R")

CAMADA_M     <- 80    # camada superior (m)
LIMIAR_NO3   <- 1     # µmol/l acima do valor de superfície (nitraclina)
PROF_BUSCA_M <- 300   # profundidade máxima de busca da nitraclina e dos perfis (m)

# BLOCO 1. Ler o arquivo do PANGAEA ------------------------------------------------------
arq  <- "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab"
pula <- which(readLines(arq, warn = FALSE, encoding = "UTF-8") == "*/")[1]
bruto <- read.delim(arq, skip = pula, check.names = FALSE, encoding = "UTF-8")
nut <- data.frame(station = as.integer(substr(bruto$Event, 6, 8)),   # "PS13/039-1" -> 39
                  depth   = bruto[["Depth water [m]"]],
                  no3     = bruto[["[NO3]- [µmol/l]"]],
                  si      = bruto[["Si(OH)4 [µmol/l]"]],
                  po4     = bruto[["[PO4]3- [µmol/l]"]])
est <- load_stations()
nut <- nut[nut$station %in% est$station, ]
cat("Amostras de nutrientes nas estações do estudo:", nrow(nut),
    "| estações:", length(unique(nut$station)), "de 48\n")
stopifnot(setequal(unique(nut$station), est$station))
cat("Valores ausentes: NO3", sum(is.na(nut$no3)), "| Si", sum(is.na(nut$si)),
    "| PO4", sum(is.na(nut$po4)), "\n")

perfis <- nut[nut$depth <= PROF_BUSCA_M, ]
perfis <- merge(perfis, est[, c("station", "transect", "dist_km")], by = "station")
write.csv(perfis[order(perfis$station, perfis$depth), ],
          "data/processed/nutrient_profiles_study_stations.csv", row.names = FALSE)

# BLOCO 2. Funções ---------------------------------------------------------------------------
# Média de 0 a 'camada' metros pela regra do trapézio, num perfil interpolado de 1 em 1 m.
media_camada <- function(z, v, camada = CAMADA_M) {
  ok <- !is.na(v); z <- z[ok]; v <- v[ok]
  if (length(v) < 2) return(NA_real_)
  g <- 0:camada
  y <- approx(z, v, xout = g, rule = 2, ties = mean)$y   # rule = 2: repete o valor da ponta;
                                                        # ties = mean: garrafas repetidas na mesma
                                                        # profundidade entram pela média
  sum(diff(g) * (head(y, -1) + tail(y, -1)) / 2) / camada
}
nitraclina <- function(z, v) {
  ok <- !is.na(v); z <- z[ok]; v <- v[ok]
  o <- order(z); z <- z[o]; v <- v[o]
  g <- 0:PROF_BUSCA_M
  y <- approx(z, v, xout = g, rule = 2, ties = mean)$y
  acima <- which(y >= y[1] + LIMIAR_NO3)        # y[1]: valor na garrafa mais rasa
  if (length(acima) == 0) NA_real_ else g[acima[1]]
}

# BLOCO 3. Um valor por estação --------------------------------------------------------------
por_estacao <- lapply(split(nut, nut$station), function(d) {
  d <- d[order(d$depth), ]
  data.frame(station        = d$station[1],
             no3_0_80       = round(media_camada(d$depth, d$no3), 2),
             si_0_80        = round(media_camada(d$depth, d$si), 2),
             po4_0_80       = round(media_camada(d$depth, d$po4), 3),
             nitracline_m   = nitraclina(d$depth, d$no3),
             n_samples_0_80 = sum(d$depth <= CAMADA_M),
             shallowest_m   = min(d$depth),
             deepest_m      = max(d$depth))
})
nut_est <- do.call(rbind, por_estacao)
stopifnot(nrow(nut_est) == 48, !anyNA(nut_est[, c("no3_0_80", "si_0_80", "po4_0_80")]))
write.csv(nut_est, "data/processed/nutrients_0_80m.csv", row.names = FALSE)

# BLOCO 4. Conferir na tela --------------------------------------------------------------------
cat("Garrafas na camada 0–80 m por estação: de", min(nut_est$n_samples_0_80),
    "a", max(nut_est$n_samples_0_80), "\n")
cat("Estações sem nitraclina até", PROF_BUSCA_M, "m:", sum(is.na(nut_est$nitracline_m)), "\n")
resumo <- merge(est[, c("station", "transect")], nut_est, by = "station")
print(aggregate(cbind(no3_0_80, si_0_80, po4_0_80) ~ transect, data = resumo,
                FUN = function(x) round(median(x), 2)))
cat("\nPasso 11 concluído: nutrientes médios de 0–80 m nas 48 estações.\n")
