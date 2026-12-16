# =============================================================================
# 04_salinity_by_station.R  –  salinidade de cada estação (0–80 m e superfície)
# -----------------------------------------------------------------------------
# PARA QUE SERVE: dar a cada estação um valor de salinidade, para que ela possa ser
#   descrita nos mapas, nos gradientes e nas relações (Figuras 3, 4 e 6), como as
#   demais variáveis. O ARKV.csv não tem salinidade; ela vem dos perfis de CTD.
#   A salinidade identifica a massa d'água: valores baixos indicam Água Polar
#   (Corrente da Groenlândia Oriental) e água de degelo; valores altos, água de
#   origem atlântica. O limite de 34,4 é o usado por Hirche et al. (1991, p. 481).
# O QUE É CALCULADO (somente para as 47 estações com perfil de CTD; a 105 não tem):
#   s_0_80    : média simples das medições de CTD entre a superfície e 80 m
#               (o CTD registra de ~5 em ~5 m, então a média simples equivale à média
#               na profundidade). Mesma camada da rede bongo (0–80 m) e mesma
#               definição usada no Capítulo 2 (s80, passo 00).
#   t_0_80    : temperatura média de 0–80 m, pelo mesmo critério.
#   s_surface : salinidade na medição mais rasa do perfil (entre 4,9 e 9,9 m), que
#               mostra a água de degelo da camada superficial.
#   depth_s344_m : primeira profundidade em que a salinidade chega a 34,4 (NA se
#               não chegar até 500 m); aproxima a espessura da camada menos salina.
# ENTRA : data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab
#         data/processed/arkv_with_coordinates.csv  (passo 02; lista das 48 estações)
# SAI   : data/processed/salinity_0_80m.csv
# =============================================================================

source("R/setup.R")

CAMADA_M <- 80     # camada superior (m)
S_POLAR  <- 34.4   # limite de salinidade da Água Polar (Hirche et al. 1991)
PROF_MAX <- 500    # profundidade máxima considerada (m), igual à Figura 7

# BLOCO 1. Ler os perfis de CTD do PANGAEA (mesma leitura do passo 11) ------------------------
arq  <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"
pula <- which(readLines(arq, warn = FALSE) == "*/")[1]
bruto <- read.delim(arq, skip = pula, check.names = FALSE)
ctd <- data.frame(station = as.integer(substr(bruto$Event, 6, 8)),  # "PS13/039-1" -> 39
                  depth   = bruto[["Depth water [m]"]],
                  temp    = bruto[["Temp [°C]"]],
                  sal     = bruto[["Sal"]])
est <- load_stations()
ctd <- ctd[ctd$station %in% est$station & ctd$depth <= PROF_MAX &
             !is.na(ctd$temp) & !is.na(ctd$sal), ]
cat("Estações do estudo com perfil de CTD:", length(unique(ctd$station)), "de 48",
    "| sem perfil:", setdiff(est$station, ctd$station), "\n")   # esperado: 105

# BLOCO 2. Um valor por estação --------------------------------------------------------------
por_estacao <- lapply(split(ctd, ctd$station), function(d) {
  d   <- d[order(d$depth), ]
  sup <- d[d$depth <= CAMADA_M, ]
  i34 <- which(d$sal >= S_POLAR)[1]
  data.frame(station      = d$station[1],
             s_0_80       = round(mean(sup$sal), 3),
             t_0_80       = round(mean(sup$temp), 3),
             s_surface    = round(d$sal[1], 3),
             depth_surface_m = d$depth[1],
             depth_s344_m = if (is.na(i34)) NA_real_ else d$depth[i34],
             n_ctd_0_80   = nrow(sup))
})
sal <- do.call(rbind, por_estacao)
stopifnot(nrow(sal) == 47, !anyNA(sal[, c("s_0_80", "t_0_80", "s_surface")]))
write.csv(sal, "data/processed/salinity_0_80m.csv", row.names = FALSE)

# BLOCO 3. Conferir na tela --------------------------------------------------------------------
resumo <- merge(est[, c("station", "transect")], sal, by = "station")
cat("Medições de CTD na camada 0–80 m por estação: de", min(sal$n_ctd_0_80),
    "a", max(sal$n_ctd_0_80), "| profundidade da medição mais rasa: de",
    min(sal$depth_surface_m), "a", max(sal$depth_surface_m), "m\n")
print(aggregate(cbind(s_0_80, s_surface, depth_s344_m) ~ transect, data = resumo,
                FUN = function(x) round(median(x, na.rm = TRUE), 2), na.action = na.pass))
cat("\nPasso 13 concluído: salinidade de 0–80 m e de superfície em 47 estações.\n")
