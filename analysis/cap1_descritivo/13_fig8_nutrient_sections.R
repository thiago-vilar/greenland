# =============================================================================
# 13_fig8_nutrient_sections.R  –  Figura 8: cortes de nitrato e silicato
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: cada transecto "fatiado" na vertical (0–200 m), com a
#   cor mostrando o nitrato (esquerda) e o silicato (direita), medidos em
#   garrafas (Kattner et al. 2016). Onde a camada de cima está pobre em
#   nutriente (amarelo), o fitoplâncton já o consumiu; onde está rica até a
#   superfície, o crescimento ainda não começou ou está limitado por outra
#   coisa (luz, sob o gelo). Círculos brancos: profundidade da nitraclina
#   (passo 03). Figura DESCRITIVA; nenhum teste é aplicado.
# ENTRA : data/processed/nutrient_profiles_study_stations.csv  (passo 03)
#         data/processed/nutrients_0_80m.csv                    (passo 03)
#         data/processed/arkv_with_coordinates.csv              (passo 02)
# SAI   : output/cap1/figures/fig8_nutrient_sections.png
# PACOTES: ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("output/cap1/figures", recursive = TRUE, showWarnings = FALSE)

PROF_MAX <- 200   # profundidade máxima mostrada (m)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))


# 1. Ler os dados --------------------------------------------------------------
perf <- read.csv("data/processed/nutrient_profiles_study_stations.csv")
perf <- perf[perf$depth <= PROF_MAX, ]

est <- read.csv("data/processed/arkv_with_coordinates.csv")
nut <- read.csv("data/processed/nutrients_0_80m.csv")
est <- merge(est, nut, by = "station")


# 2. Interpolar para uma grade regular (mesmo método da Figura 7) ---------------
#   (1) cada perfil vai a profundidades fixas, de 5 em 5 m. Acima da garrafa
#       mais rasa repetimos o valor dela (rule = c(2, 1)), para a cor chegar à
#       superfície; abaixo da mais funda, nada (NA).
#   (2) em cada profundidade, interpolação linear ao longo da distância (2 km).
grade_z <- seq(0, PROF_MAX, by = 5)

interpola_transecto <- function(dados, variavel) {
  dados <- dados[!is.na(dados[[variavel]]), ]

  # (1) perfis na grade vertical: uma coluna por estação
  distancias <- sort(unique(dados$dist_km))
  perfis <- matrix(NA, nrow = length(grade_z), ncol = length(distancias))
  for (j in seq_along(distancias)) {
    p <- dados[dados$dist_km == distancias[j], ]
    perfis[, j] <- approx(p$depth, p[[variavel]], xout = grade_z, rule = c(2, 1), ties = mean)$y
  }

  # (2) ao longo da distância, profundidade por profundidade
  grade_x <- seq(min(distancias), max(distancias), by = 2)
  valores <- matrix(NA, nrow = length(grade_z), ncol = length(grade_x))
  for (i in seq_along(grade_z)) {
    linha <- perfis[i, ]
    tem   <- !is.na(linha)
    if (sum(tem) >= 2) {
      valores[i, ] <- approx(distancias[tem], linha[tem], xout = grade_x, rule = 1)$y
    }
  }

  data.frame(transect = dados$transect[1],
             dist_km  = rep(grade_x, each  = length(grade_z)),
             depth    = rep(grade_z, times = length(grade_x)),
             value    = as.vector(valores))
}

g_no3 <- data.frame()
g_si  <- data.frame()
for (tr in c("T1", "T2", "T3", "T4")) {
  dados_tr <- perf[perf$transect == tr, ]
  g_no3 <- rbind(g_no3, interpola_transecto(dados_tr, "no3"))
  g_si  <- rbind(g_si,  interpola_transecto(dados_tr, "si"))
}
g_no3 <- g_no3[!is.na(g_no3$value), ]
g_si  <- g_si[!is.na(g_si$value), ]

# Marcas das estações (triângulos no topo) e da nitraclina (círculos)
marcas     <- est[, c("transect", "dist_km", "station", "nitracline_m")]
nitraclina <- marcas[!is.na(marcas$nitracline_m), ]


# 3. Função: um corte (uma variável, quatro transectos) -------------------------
desenha_corte <- function(grade, titulo, nome_legenda, isolinhas) {
  ggplot(grade, aes(x = dist_km, y = depth)) +
    geom_raster(aes(fill = value)) +
    geom_contour(aes(z = value), breaks = isolinhas, colour = "grey20", linewidth = 0.25) +
    geom_point(data = marcas, aes(y = -8), shape = 25, size = 1.4, fill = "black") +
    facet_wrap(~ transect, ncol = 1, strip.position = "right") +
    scale_fill_distiller(palette = "YlGnBu", direction = 1, name = nome_legenda) +
    # +2.5 m: meia célula da grade, para a última linha (200 m) caber no desenho
    scale_y_reverse(limits = c(PROF_MAX + 2.5, -16), breaks = seq(0, 200, 50), expand = c(0, 0)) +
    scale_x_continuous(limits = c(-5, 320), breaks = seq(0, 300, 100), expand = c(0, 0)) +
    labs(title = titulo, x = "Distância à estação mais a oeste (km)", y = "Profundidade (m)") +
    theme(legend.position   = "bottom",
          legend.key.width  = unit(1.0, "cm"),
          legend.key.height = unit(0.3, "cm"),
          panel.grid        = element_blank(),
          plot.title        = element_text(size = 10, face = "bold"))
}

p_no3 <- desenha_corte(g_no3, "a  Nitrato (círculos brancos: nitraclina)", "Nitrato (µmol L⁻¹)",
                       isolinhas = seq(2, 14, 2))
# Só o nitrato ganha os círculos da nitraclina
p_no3 <- p_no3 + geom_point(data = nitraclina, aes(y = nitracline_m), shape = 21, size = 1.6,
                            fill = "white", colour = "black", stroke = 0.3)

p_si <- desenha_corte(g_si, "b  Silicato", "Silicato (µmol L⁻¹)", isolinhas = seq(1, 12, 1))


# 4. Legenda, montagem e gravação ----------------------------------------------
legenda <- paste(
  "Amostras de garrafa de nutrientes inorgânicos nas 48 estações (Kattner et al. 2016,",
  "doi:10.1594/PANGAEA.867129), interpoladas linearmente numa grade de 2 km x 5 m entre estações",
  "(sem extrapolação lateral; acima da garrafa mais rasa seu valor é repetido). Linhas finas: isolinhas",
  "a cada 2 µmol L⁻¹ (nitrato) e 1 µmol L⁻¹ (silicato). Triângulos marcam as estações.",
  "Círculos brancos: profundidade da nitraclina, a primeira em que o nitrato passa o valor da garrafa mais",
  "rasa em 1 µmol L⁻¹. Valores baixos perto da superfície indicam consumo de nutrientes pelo fitoplâncton.",
  "Distância 0 km = estação mais a oeste (lado da Groenlândia). Apenas descrito, não testado.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

fig8 <- (p_no3 | p_si) +
  plot_annotation(title   = "Figura 8. Seções de nitrato e silicato nos 200 m superiores de cada transecto",
                  caption = legenda)

ggsave("output/cap1/figures/fig8_nutrient_sections.png", fig8,
       width = 7.2, height = 8.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig8_nutrient_sections.png\n")
