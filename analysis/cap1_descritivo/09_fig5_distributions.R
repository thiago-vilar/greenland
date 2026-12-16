# =============================================================================
# 09_fig5_distributions.R  –  Figura 5: distribuição de cada variável por transecto
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: para cada variável, um "boxplot" por transecto, com
#   todas as estações em pontos por cima.
#   Como ler um boxplot: a linha do meio é a MEDIANA; a caixa contém a metade
#   central dos dados (do 1º ao 3º quartil); as hastes vão até os valores mais
#   extremos que não fogem demais (1,5 vez a altura da caixa).
#   Os pontos mostram cada estação, para ninguém se enganar com o resumo.
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
# SAI   : output/cap1/figures/fig5_distributions.png
# PACOTES: ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("output/cap1/figures", recursive = TRUE, showWarnings = FALSE)

cores_transecto <- c(T1 = "#E69F00", T2 = "#56B4E9", T3 = "#009E73", T4 = "#CC79A7")

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))


# 1. Ler os dados --------------------------------------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")
est$transect <- factor(est$transect, levels = c("T1", "T2", "T3", "T4"))

# O "espalhamento" horizontal dos pontos (jitter) é sorteado.
# set.seed() fixa o sorteio: a figura sai igual toda vez que o script roda.
set.seed(1)


# 2. Função: boxplot + pontos de uma variável -----------------------------------
grafico_caixa <- function(variavel, rotulo_y, log_y = FALSE) {
  g <- ggplot(est, aes(x = transect, y = .data[[variavel]])) +
    geom_boxplot(aes(fill = transect), alpha = 0.35, outlier.shape = NA, width = 0.6) +
    geom_jitter(aes(colour = transect), width = 0.12, height = 0, size = 1.9) +
    scale_fill_manual(values = cores_transecto, guide = "none") +
    scale_colour_manual(values = cores_transecto, guide = "none") +
    labs(x = "Transecto", y = rotulo_y)
  if (log_y) {
    g <- g + scale_y_log10()
  }
  return(g)
}


# 3. Os 4 gráficos -------------------------------------------------------------
g_ovos <- grafico_caixa("egg_production", "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)")
g_gelo <- grafico_caixa("ice_cover",      "Cobertura de gelo\n(fração, 0–1)")
g_chl  <- grafico_caixa("chl_integrated", "Clorofila a integrada\n(mg m⁻², escala log)", log_y = TRUE)
g_temp <- grafico_caixa("temp_mean",      "Temperatura média\n(°C)")


# 4. Legenda, montagem e gravação ----------------------------------------------
legenda <- paste(
  "Caixas: mediana (linha grossa) e intervalo interquartil; as hastes vão até o valor mais extremo",
  "dentro de 1,5 vez esse intervalo. Cada estação aparece também como ponto (o espalhamento horizontal só",
  "evita sobreposição). n = 10, 11, 8 e 19 estações em T1-T4. (c) está em escala log.",
  "Apenas descritivo: nenhum teste estatístico é aplicado.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 130), collapse = "\n")

fig5 <- (g_ovos + g_gelo) / (g_chl + g_temp) +
  plot_annotation(title      = "Figura 5. Distribuição de cada variável por transecto",
                  tag_levels = "a",
                  caption    = legenda)

ggsave("output/cap1/figures/fig5_distributions.png", fig5,
       width = 7.2, height = 6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig5_distributions.png\n")
