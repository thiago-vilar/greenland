# =============================================================================
# 12_fig8_nutrient_sections.R  –  Figura 8: cortes de nitrato e silicato
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: cada transecto "fatiado" verticalmente (0–200 m), com a
#   cor indicando o nitrato (coluna da esquerda) e o silicato (direita), medidos em
#   garrafas (Kattner et al. 2016). Onde a camada de cima está pobre em nutriente
#   (amarelo), o fitoplâncton já o consumiu; onde está rica até a superfície, o
#   crescimento ainda não começou ou está limitado por outro fator (luz, sob o gelo).
#   Os círculos brancos marcam a profundidade da nitraclina em cada estação (passo 11).
#   Figura DESCRITIVA, para a hipótese H5; nenhum teste é aplicado.
# ENTRA : data/processed/nutrient_profiles_study_stations.csv  (passo 11)
#         data/processed/nutrients_0_80m.csv                    (passo 11)
#         data/processed/arkv_with_coordinates.csv              (passo 02)
# SAI   : output/cap1/figures/fig8_nutrient_sections.png
# =============================================================================

source("R/setup.R")

PROF_MAX <- 200   # profundidade máxima mostrada (m)

# BLOCO 1. Dados -----------------------------------------------------------------------------
perf <- read.csv("data/processed/nutrient_profiles_study_stations.csv")
perf <- perf[perf$depth <= PROF_MAX, ]
perf$transect <- factor(perf$transect, levels = names(COL_TRANSECT))
est <- load_stations(nutrients = TRUE)

# BLOCO 2. Interpolar para uma grade regular (mesmo método da Figura 7) ----------------------
#   (1) cada perfil é levado a profundidades fixas, de 5 em 5 m (acima da garrafa mais
#       rasa, repete-se o valor dela, para a cor chegar à superfície);
#   (2) em cada profundidade, interpolação linear ao longo da distância, de 2 em 2 km.
# Não extrapolamos lateralmente: fora da primeira e da última estação, nada é desenhado.
grade_z <- seq(0, PROF_MAX, by = 5)

interpola_transecto <- function(d, var) {
  d <- d[!is.na(d[[var]]), ]
  perfis <- sapply(split(d, d$dist_km), function(p) {
    approx(p$depth, p[[var]], xout = grade_z, rule = c(2, 1), ties = mean)$y
  })
  x_est   <- as.numeric(colnames(perfis))
  grade_x <- seq(min(x_est), max(x_est), by = 2)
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
grade <- function(var) do.call(rbind, lapply(split(perf, perf$transect), interpola_transecto, var = var))
g_no3 <- grade("no3")
g_si  <- grade("si")

marcas <- est[, c("transect", "dist_km", "station", "nitracline_m")]

# BLOCO 3. Uma função para um corte ----------------------------------------------------------
corte <- function(g, titulo, nome, quebras, nitraclina = FALSE) {
  p <- ggplot(g[!is.na(g$value), ], aes(dist_km, depth)) +
    geom_raster(aes(fill = value)) +
    geom_contour(aes(z = value), breaks = quebras, colour = "grey20", linewidth = 0.25) +
    geom_point(data = marcas, aes(y = -8), shape = 25, size = 1.4, fill = "black") +
    facet_wrap(~ transect, ncol = 1, strip.position = "right") +
    scale_fill_distiller(palette = "YlGnBu", direction = 1, name = nome) +
    scale_y_reverse(limits = c(PROF_MAX + 2.5, -16), breaks = seq(0, 200, 50), expand = c(0, 0)) +   # +2.5 m: meia célula da grade, para a última linha (200 m) caber
    scale_x_continuous(limits = c(-5, 320), breaks = seq(0, 300, 100), expand = c(0, 0)) +
    labs(title = titulo, x = "Distância à estação mais a oeste (km)", y = "Profundidade (m)") +
    theme(legend.position = "bottom", legend.key.width = unit(1.0, "cm"),
          legend.key.height = unit(0.3, "cm"), panel.grid = element_blank(),
          plot.title = element_text(size = 10, face = "bold"))
  if (nitraclina)
    p <- p + geom_point(data = marcas[!is.na(marcas$nitracline_m), ],
                        aes(y = nitracline_m), shape = 21, size = 1.6,
                        fill = "white", colour = "black", stroke = 0.3)
  p
}

p_no3 <- corte(g_no3, "a  Nitrato (círculos brancos: nitraclina)", "Nitrato (µmol L⁻¹)",
               quebras = seq(2, 14, 2), nitraclina = TRUE)
p_si  <- corte(g_si, "b  Silicato", "Silicato (µmol L⁻¹)", quebras = seq(1, 12, 1))

# BLOCO 4. Montar e salvar -------------------------------------------------------------------
fig8 <- (p_no3 | p_si) +
  plot_annotation(
    title = "Figura 8. Seções de nitrato e silicato nos 200 m superiores de cada transecto",
    caption = wrap(paste(
      "Amostras de garrafa de nutrientes inorgânicos nas 48 estações (Kattner et al. 2016,",
      "doi:10.1594/PANGAEA.867129), interpoladas linearmente numa grade de 2 km x 5 m entre estações",
      "(sem extrapolação lateral; acima da garrafa mais rasa seu valor é repetido). Linhas finas: isolinhas",
      "a cada 2 µmol L⁻¹ (nitrato) e 1 µmol L⁻¹ (silicato). Triângulos marcam as estações.",
      "Círculos brancos: profundidade da nitraclina, a primeira em que o nitrato passa o valor da garrafa mais",
      "rasa em 1 µmol L⁻¹. Valores baixos perto da superfície indicam consumo de nutrientes pelo fitoplâncton.",
      "Distância 0 km = estação mais a oeste (lado da Groenlândia). Apenas descrito, não testado.", SOURCE_NOTE)))

save_fig(fig8, "fig8_nutrient_sections", height = 8.6)
