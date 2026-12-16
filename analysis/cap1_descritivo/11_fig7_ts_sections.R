# =============================================================================
# 11_fig7_ts_sections.R  –  Figura 7: cortes de temperatura e salinidade
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: cada transecto "fatiado" na vertical (0–500 m), com a
#   cor mostrando a temperatura (coluna da esquerda) e a salinidade (direita).
#   As linhas pretas marcam os limites da Água Polar (T < 0 °C e S < 34,4),
#   critério de Hirche et al. (1991) para o mesmo cruzeiro. Assim se vê onde
#   está a água polar (Corrente da Groenlândia Oriental) e a atlântica.
# ENTRA : data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab
#         data/processed/arkv_with_coordinates.csv  (passo 02)
# SAI   : data/processed/ctd_profiles_study_stations.csv
#         output/cap1/figures/fig7_ts_sections.png
# PACOTES: ggplot2, patchwork, scales, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("data/processed",      recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap1/figures", recursive = TRUE, showWarnings = FALSE)

PROF_MAX <- 500   # profundidade máxima mostrada (m)
arquivo_ctd <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))


# 1. Ler os perfis de CTD ------------------------------------------------------
linhas <- readLines(arquivo_ctd, warn = FALSE)
pula   <- which(linhas == "*/")[1]                 # fim do cabeçalho de texto
bruto  <- read.delim(arquivo_ctd, skip = pula, check.names = FALSE)

ctd <- data.frame(station = as.integer(substr(bruto$Event, 6, 8)),   # "PS13/039-1" -> 39
                  depth   = bruto[["Depth water [m]"]],
                  temp    = bruto[["Temp [°C]"]],
                  sal     = bruto[["Sal"]])
cat("Medições de CTD no arquivo:", nrow(ctd), "\n")


# 2. Ficar só com as estações do estudo, até 500 m ------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")

ctd <- merge(ctd, est[, c("station", "transect", "dist_km")], by = "station")
ctd <- ctd[ctd$depth <= PROF_MAX & !is.na(ctd$temp) & !is.na(ctd$sal), ]
write.csv(ctd, "data/processed/ctd_profiles_study_stations.csv", row.names = FALSE)

cat("Estações do estudo com perfil de CTD:", length(unique(ctd$station)), "de 48\n")
cat("Sem perfil de CTD no PANGAEA:", setdiff(est$station, ctd$station), "\n")   # esperado: 105
# (o relatório, Spindler 1989, Tab. 9, lista um lance de CTD na 105, mas o perfil não foi publicado)


# 3. Interpolar para uma grade regular -----------------------------------------
# As medições existem só nas estações. Para desenhar um corte contínuo,
# estimamos os valores entre elas por interpolação LINEAR, em duas etapas:
#   (1) cada perfil é levado a profundidades fixas, de 5 em 5 m;
#   (2) em cada profundidade, interpolamos ao longo da distância, de 2 em 2 km.
# Não extrapolamos: fora da primeira e da última estação, nada é desenhado.
grade_z <- seq(5, PROF_MAX, by = 5)

interpola_transecto <- function(dados, variavel) {
  # (1) uma coluna por estação, uma linha por profundidade da grade
  distancias <- sort(unique(dados$dist_km))
  perfis <- matrix(NA, nrow = length(grade_z), ncol = length(distancias))
  for (j in seq_along(distancias)) {
    p <- dados[dados$dist_km == distancias[j], ]
    p <- p[order(p$depth), ]
    perfis[, j] <- approx(p$depth, p[[variavel]], xout = grade_z, rule = 1)$y
  }

  # (2) ao longo da distância, uma profundidade de cada vez
  grade_x <- seq(min(distancias), max(distancias), by = 2)
  valores <- matrix(NA, nrow = length(grade_z), ncol = length(grade_x))
  for (i in seq_along(grade_z)) {
    linha <- perfis[i, ]
    tem   <- !is.na(linha)
    if (sum(tem) >= 2) {
      valores[i, ] <- approx(distancias[tem], linha[tem], xout = grade_x, rule = 1)$y
    }
  }

  # Tabela "longa": uma linha por ponto da grade (distância, profundidade, valor)
  data.frame(transect = dados$transect[1],
             dist_km  = rep(grade_x, each  = length(grade_z)),
             depth    = rep(grade_z, times = length(grade_x)),
             value    = as.vector(valores))
}

g_temp <- data.frame()
g_sal  <- data.frame()
for (tr in c("T1", "T2", "T3", "T4")) {
  dados_tr <- ctd[ctd$transect == tr, ]
  g_temp <- rbind(g_temp, interpola_transecto(dados_tr, "temp"))
  g_sal  <- rbind(g_sal,  interpola_transecto(dados_tr, "sal"))
}
g_temp <- g_temp[!is.na(g_temp$value), ]
g_sal  <- g_sal[!is.na(g_sal$value), ]


# 4. Fundo do mar e marcas das estações -----------------------------------------
# Polígono cinza abaixo da profundidade de cada estação (esconde o que é rocha)
fundo <- data.frame()
for (tr in c("T1", "T2", "T3", "T4")) {
  d <- est[est$transect == tr, ]
  d <- d[order(d$dist_km), ]
  poligono <- data.frame(transect = tr,
                         dist_km  = c(d$dist_km, max(d$dist_km), min(d$dist_km)),
                         depth    = c(pmin(d$bottom_depth_m, PROF_MAX), PROF_MAX, PROF_MAX))
  fundo <- rbind(fundo, poligono)
}

# Triângulo no topo = estação com CTD; "x" = estação sem CTD (a 105)
marcas <- est[, c("transect", "dist_km", "station")]
marcas$sem_ctd <- !(marcas$station %in% ctd$station)


# 5. Função: um corte (uma variável, quatro transectos) -------------------------
desenha_corte <- function(grade, escala_de_cor, titulo, isolinha) {
  ggplot(grade, aes(x = dist_km, y = depth)) +
    geom_raster(aes(fill = value)) +                               # cores da grade
    geom_contour(aes(z = value), breaks = isolinha, colour = "black", linewidth = 0.5) +
    geom_polygon(data = fundo, fill = "grey55", colour = NA) +     # fundo do mar
    geom_point(data = marcas, aes(y = -12, shape = sem_ctd), size = 1.4, show.legend = FALSE) +
    scale_shape_manual(values = c(`FALSE` = 25, `TRUE` = 4)) +
    facet_wrap(~ transect, ncol = 1, strip.position = "right") +
    scale_y_reverse(limits = c(PROF_MAX, -25), breaks = seq(0, 500, 100), expand = c(0, 0)) +
    scale_x_continuous(limits = c(-5, 320), breaks = seq(0, 300, 100), expand = c(0, 0)) +
    escala_de_cor +
    labs(title = titulo, x = "Distância à estação mais a oeste (km)", y = "Profundidade (m)") +
    theme(legend.position   = "bottom",
          legend.key.width  = unit(1.3, "cm"),
          legend.key.height = unit(0.3, "cm"),
          panel.grid        = element_blank(),
          plot.title        = element_text(size = 10, face = "bold"))
}

# Temperatura: azul = água polar fria, vermelho = atlântica, branco em 0 °C
p_temp <- desenha_corte(g_temp,
                        scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                                             midpoint = 0, name = "Temperatura (°C)"),
                        "a  Temperatura (linha preta: 0 °C)", isolinha = 0)

# Salinidade: quase toda a água fica entre 34 e 35, então as cores são
# "esticadas" nessa faixa (argumento values). Amarelo = degelo, roxo = atlântica.
cores_sal   <- c("#FDE725", "#7AD151", "#22A884", "#2A788E", "#414487", "#440154")
valores_sal <- c(32, 33.5, 34.2, 34.5, 34.8, 35.1)
p_sal <- desenha_corte(g_sal,
                       scale_fill_gradientn(colours = cores_sal,
                                            values  = scales::rescale(valores_sal),
                                            limits  = c(32, 35.1), oob = scales::squish,
                                            breaks  = c(32, 33, 34, 35), name = "Salinidade"),
                       "b  Salinidade (linha preta: 34,4)", isolinha = 34.4)


# 6. Legenda, montagem e gravação ----------------------------------------------
legenda <- paste(
  "Perfis de CTD (Neil Brown Mark III B; Fahrbach 2010, doi:10.1594/PANGAEA.742613) em 47 das",
  "48 estações, interpolados linearmente numa grade de 2 km x 5 m entre estações (sem extrapolação).",
  "A estação 105 (T4) não tem perfil de CTD publicado e está marcada com x; triângulos marcam as demais.",
  "Distância 0 km = estação mais a oeste (lado da Groenlândia); posições e profundidades do relatório",
  "do cruzeiro (Spindler 1989, Anexo A.2). Cinza: fundo do mar abaixo da profundidade registrada nas estações.",
  "Linhas pretas: isoterma de 0 °C e isohalina de 34,4; água mais fria que 0 °C e menos salina que 34,4 é",
  "Água Polar (definição de Hirche et al. 1991), trazida pela Corrente da Groenlândia Oriental. Água mais",
  "quente e salina é de origem atlântica: a Corrente de Spitsbergen Ocidental na parte leste de T4, e a Água",
  "Atlântica Intermediária abaixo da Água Polar em T1-T3.",
  "As cores de salinidade são esticadas entre 34 e 35 e limitadas a 32 e 35,1.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

# "|" põe os dois cortes lado a lado
fig7 <- (p_temp | p_sal) +
  plot_annotation(title   = "Figura 7. Temperatura e salinidade nos 500 m superiores",
                  caption = legenda)

ggsave("output/cap1/figures/fig7_ts_sections.png", fig7,
       width = 7.2, height = 8.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig7_ts_sections.png\n")
