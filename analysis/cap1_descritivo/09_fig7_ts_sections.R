# =============================================================================
# 09_fig7_ts_sections.R  –  Figura 7: cortes de temperatura e salinidade
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: cada transecto "fatiado" verticalmente (0–500 m), com a
#   cor indicando a temperatura (coluna da esquerda) e a salinidade (direita).
#   As linhas pretas marcam os limites da Água Polar (T < 0 °C e S < 34,4),
#   critério usado por Hirche et al. (1991) para o mesmo cruzeiro.
#   Assim se vê onde está a água polar (Corrente da Groenlândia Oriental, EGC)
#   e onde está a água atlântica (Corrente de Spitsbergen Ocidental, WSC).
# ENTRA : data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab
#         data/processed/arkv_with_coordinates.csv  (passo 02)
# SAI   : data/processed/ctd_profiles_study_stations.csv
#         output/cap1/figures/fig7_ts_sections.png
# =============================================================================

source("R/setup.R")

PROF_MAX <- 500   # profundidade máxima mostrada (m); a camada de interesse é a superior

# BLOCO 1. Ler os perfis de CTD -------------------------------------------------------
# O arquivo tem um cabeçalho de texto entre /* e */ e depois uma tabela separada por TAB.
arq <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"
pula <- which(readLines(arq, warn = FALSE) == "*/")[1]
ctd <- read.delim(arq, skip = pula, check.names = FALSE)
ctd <- data.frame(station = as.integer(substr(ctd$Event, 6, 8)),  # "PS13/039-1" -> 39
                  depth   = ctd[["Depth water [m]"]],
                  temp    = ctd[["Temp [°C]"]],
                  sal     = ctd[["Sal"]])
cat("Medições de CTD no arquivo:", nrow(ctd), "\n")

# BLOCO 2. Ficar só com as estações do estudo, até 500 m ------------------------------------
est <- load_stations()
ctd <- merge(ctd, est[ , c("station", "transect", "dist_km")], by = "station")
ctd <- ctd[ctd$depth <= PROF_MAX & !is.na(ctd$temp) & !is.na(ctd$sal), ]
write.csv(ctd, "data/processed/ctd_profiles_study_stations.csv", row.names = FALSE)
cat("Estações do estudo com perfil de CTD:", length(unique(ctd$station)), "de 48\n")
cat("Sem perfil de CTD no PANGAEA:", setdiff(est$station, ctd$station), "\n")   # esperado: 105
# (o relatório, Spindler 1989, Tab. 9, lista um lance de CTD na 105, mas o perfil não foi publicado)

# BLOCO 3. Interpolar para uma grade regular ------------------------------------------------
# Os perfis são medidos em pontos isolados (as estações). Para desenhar um "corte"
# contínuo, estimamos os valores entre as estações por interpolação LINEAR:
#   (1) cada perfil é levado a profundidades fixas, de 5 em 5 m;
#   (2) em cada profundidade, os valores são interpolados ao longo da distância, de 2 em 2 km.
# Não extrapolamos: fora da primeira e da última estação, nada é desenhado.
grade_z <- seq(5, PROF_MAX, by = 5)

interpola_transecto <- function(d, var) {
  # (1) perfil de cada estação na grade vertical
  perfis <- sapply(split(d, d$dist_km), function(p) {
    p <- p[order(p$depth), ]
    approx(p$depth, p[[var]], xout = grade_z, rule = 1)$y
  })
  x_est   <- as.numeric(colnames(perfis))
  grade_x <- seq(min(x_est), max(x_est), by = 2)
  # (2) ao longo da distância, profundidade por profundidade
  valores <- t(apply(perfis, 1, function(linha) {
    ok <- !is.na(linha)
    if (sum(ok) < 2) return(rep(NA, length(grade_x)))
    approx(x_est[ok], linha[ok], xout = grade_x, rule = 1)$y
  }))
  data.frame(transect = d$transect[1],
             dist_km  = rep(grade_x, each = length(grade_z)),
             depth    = rep(grade_z, times = length(grade_x)),
             value    = as.vector(valores))
}

grade <- function(var) do.call(rbind, lapply(split(ctd, ctd$transect), interpola_transecto, var = var))
g_temp <- grade("temp")
g_sal  <- grade("sal")

# Fundo do mar (profundidade de cada estação), para mascarar o que está abaixo dele
fundo <- do.call(rbind, lapply(split(est, est$transect), function(d) {
  data.frame(transect = d$transect[1],
             dist_km = c(d$dist_km, max(d$dist_km), min(d$dist_km)),
             depth   = c(pmin(d$bottom_depth_m, PROF_MAX), PROF_MAX, PROF_MAX))
}))
# Posição das estações (marcas no topo de cada painel)
marcas <- est[ , c("transect", "dist_km", "station")]
marcas$sem_ctd <- !marcas$station %in% ctd$station

# BLOCO 4. Uma função para um corte ----------------------------------------------------------
corte <- function(g, escala, titulo, isolinha) {
  ggplot(g[!is.na(g$value), ], aes(dist_km, depth)) +
    geom_raster(aes(fill = value)) +
    geom_contour(aes(z = value), breaks = isolinha, colour = "black", linewidth = 0.5) +
    geom_polygon(data = fundo, fill = "grey55", colour = NA) +
    geom_point(data = marcas, aes(y = -12, shape = sem_ctd), size = 1.4, show.legend = FALSE) +
    scale_shape_manual(values = c(`FALSE` = 25, `TRUE` = 4)) +
    facet_wrap(~ transect, ncol = 1, strip.position = "right") +
    scale_y_reverse(limits = c(PROF_MAX, -25), breaks = seq(0, 500, 100), expand = c(0, 0)) +
    scale_x_continuous(limits = c(-5, 320), breaks = seq(0, 300, 100), expand = c(0, 0)) +
    escala +
    labs(title = titulo, x = "Distância à estação mais a oeste (km)", y = "Profundidade (m)") +
    theme(legend.position = "bottom", legend.key.width = unit(1.3, "cm"),
          legend.key.height = unit(0.3, "cm"), panel.grid = element_blank(),
          plot.title = element_text(size = 10, face = "bold"))
}

# Temperatura: escala divergente centrada em 0 °C (azul = água polar, vermelho = atlântica)
p_temp <- corte(g_temp,
                scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                                     midpoint = 0, name = "Temperatura (°C)"),
                "a  Temperatura (linha preta: 0 °C)", isolinha = 0)
# Salinidade: quase toda a água fica entre 34 e 35, então as cores são "esticadas"
# nessa faixa (argumento values); amarelo = água doce (degelo), roxo = água atlântica.
p_sal <- corte(g_sal,
               scale_fill_gradientn(colours = c("#FDE725", "#7AD151", "#22A884", "#2A788E",
                                                "#414487", "#440154"),
                                    values = scales::rescale(c(32, 33.5, 34.2, 34.5, 34.8, 35.1)),
                                    limits = c(32, 35.1), oob = scales::squish,
                                    breaks = c(32, 33, 34, 35), name = "Salinidade"),
               "b  Salinidade (linha preta: 34,4)", isolinha = 34.4)

# BLOCO 5. Montar e salvar -------------------------------------------------------------------
fig7 <- (p_temp | p_sal) +
  plot_annotation(
    title = "Figura 7. Temperatura e salinidade nos 500 m superiores",
    caption = wrap(paste(
      "Perfis de CTD (Neil Brown Mark III B; Fahrbach 2010, doi:10.1594/PANGAEA.742613) em 47 das",
      "48 estações, interpolados linearmente numa grade de 2 km x 5 m entre estações (sem extrapolação).",
      "A estação 105 (T4) não tem perfil de CTD publicado e está marcada com x; triângulos marcam as demais.",
      "Distância 0 km = estação mais a oeste (lado da Groenlândia); posições e profundidades do relatório",
      "do cruzeiro (Spindler 1989, Anexo A.2). Cinza: fundo do mar abaixo da profundidade registrada nas estações. Linhas pretas: isoterma de 0 °C e isohalina de 34,4; água mais fria que",
      "0 °C e menos salina que 34,4 é Água Polar (definição de Hirche et al. 1991), trazida pela",
      "Corrente da Groenlândia Oriental. Água mais quente e salina é de origem atlântica: a Corrente de Spitsbergen Ocidental na",
      "parte leste de T4, e a Água Atlântica Intermediária abaixo da Água Polar em T1-T3.",
      "As cores de salinidade são esticadas entre 34 e 35 e limitadas a 32 e 35,1.", SOURCE_NOTE)))

save_fig(fig7, "fig7_ts_sections", height = 8.6)
