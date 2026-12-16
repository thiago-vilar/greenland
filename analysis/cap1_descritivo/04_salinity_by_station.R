# =============================================================================
# 04_salinity_by_station.R  –  salinidade de cada estação (0–80 m e superfície)
# -----------------------------------------------------------------------------
# PARA QUE SERVE: dar a cada estação um valor de salinidade, para descrevê-la nos
#   mapas, gradientes e relações (Figuras 3, 4 e 6). O ARKV.csv não tem
#   salinidade; ela vem dos perfis de CTD (sensor que mede temperatura e
#   salinidade da superfície até o fundo).
#   A salinidade identifica a massa d'água: valores baixos = Água Polar
#   (Corrente da Groenlândia Oriental) e água de degelo; valores altos = água de
#   origem atlântica. O limite de 34,4 é o de Hirche et al. (1991, p. 481).
# O QUE É CALCULADO (47 estações com CTD; a 105 não tem perfil):
#   s_0_80       : salinidade média de 0 a 80 m (o CTD mede a cada ~5 m, então a
#                  média simples equivale à média na profundidade);
#   t_0_80       : temperatura média de 0 a 80 m;
#   s_surface    : salinidade na medição mais rasa (entre 4,9 e 9,9 m);
#   depth_s344_m : primeira profundidade em que a salinidade chega a 34,4.
# ENTRA : data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab
#         data/processed/arkv_with_coordinates.csv  (passo 02)
# SAI   : data/processed/salinity_0_80m.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
CAMADA_M <- 80     # camada superior (m)
S_POLAR  <- 34.4   # limite de salinidade da Água Polar (Hirche et al. 1991)
PROF_MAX <- 500    # profundidade máxima considerada (m)

arquivo_ctd <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"


# 1. Ler os perfis de CTD do PANGAEA -------------------------------------------
linhas <- readLines(arquivo_ctd, warn = FALSE)
pula   <- which(linhas == "*/")[1]                 # fim do cabeçalho de texto
bruto  <- read.delim(arquivo_ctd, skip = pula, check.names = FALSE)

ctd <- data.frame(station = as.integer(substr(bruto$Event, 6, 8)),   # "PS13/039-1" -> 39
                  depth   = bruto[["Depth water [m]"]],
                  temp    = bruto[["Temp [°C]"]],
                  sal     = bruto[["Sal"]])


# 2. Ficar só com as estações do estudo, até 500 m, sem valores ausentes ---------
est <- read.csv("data/processed/arkv_with_coordinates.csv")

manter <- ctd$station %in% est$station &
          ctd$depth <= PROF_MAX &
          !is.na(ctd$temp) &
          !is.na(ctd$sal)
ctd <- ctd[manter, ]

cat("Estações do estudo com perfil de CTD:", length(unique(ctd$station)), "de 48",
    "| sem perfil:", setdiff(est$station, ctd$station), "\n")   # esperado: 105


# 3. Um valor por estação ------------------------------------------------------
sal <- data.frame()
for (estacao in sort(unique(ctd$station))) {
  d   <- ctd[ctd$station == estacao, ]
  d   <- d[order(d$depth), ]                      # do raso para o fundo
  sup <- d[d$depth <= CAMADA_M, ]                 # só a camada 0–80 m

  # primeira profundidade em que a salinidade chega a 34,4 (NA se não chegar)
  primeira_34 <- which(d$sal >= S_POLAR)[1]
  if (is.na(primeira_34)) {
    prof_34 <- NA_real_
  } else {
    prof_34 <- d$depth[primeira_34]
  }

  linha <- data.frame(station         = estacao,
                      s_0_80          = round(mean(sup$sal), 3),
                      t_0_80          = round(mean(sup$temp), 3),
                      s_surface       = round(d$sal[1], 3),     # medição mais rasa
                      depth_surface_m = d$depth[1],
                      depth_s344_m    = prof_34,
                      n_ctd_0_80      = nrow(sup))
  sal <- rbind(sal, linha)
}

stopifnot(nrow(sal) == 47)
stopifnot(!anyNA(sal[, c("s_0_80", "t_0_80", "s_surface")]))
write.csv(sal, "data/processed/salinity_0_80m.csv", row.names = FALSE)


# 4. Conferir na tela ----------------------------------------------------------
cat("Medições de CTD na camada 0–80 m por estação: de", min(sal$n_ctd_0_80),
    "a", max(sal$n_ctd_0_80), "| profundidade da medição mais rasa: de",
    min(sal$depth_surface_m), "a", max(sal$depth_surface_m), "m\n")

resumo <- merge(est[, c("station", "transect")], sal, by = "station")
cat("Mediana por transecto:\n")
for (tr in c("T1", "T2", "T3", "T4")) {
  r <- resumo[resumo$transect == tr, ]
  cat(sprintf("  %s: salinidade 0–80 m %.2f | superfície %.2f | prof. de 34,4 %.0f m\n",
              tr, median(r$s_0_80), median(r$s_surface), median(r$depth_s344_m, na.rm = TRUE)))
}
cat("\nPasso 4 concluído: salinidade de 0–80 m e de superfície em 47 estações.\n")
