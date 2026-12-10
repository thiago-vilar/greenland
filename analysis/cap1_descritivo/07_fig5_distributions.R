# =============================================================================
# 07_fig5_distributions.R  –  Figura 5: distribuição de cada variável por transecto
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: para cada variável, um "boxplot" por transecto com todos
#   os pontos por cima. O boxplot resume: a linha do meio é a MEDIANA, a caixa
#   contém a metade central dos dados, e as hastes vão até os valores típicos.
#   Os pontos mostram cada estação, para ninguém se enganar com o resumo.
# ENTRA : data/processed/arkv_with_coordinates.csv
# SAI   : output/cap1/figures/fig5_distributions.png
# =============================================================================

source("R/setup.R")

est <- load_stations()
set.seed(1)   # o "espalhamento" (jitter) dos pontos é aleatório; a semente fixa o desenho

caixa <- function(variavel, log_y = FALSE) {
  g <- ggplot(est, aes(transect, .data[[variavel]])) +
    geom_boxplot(aes(fill = transect), alpha = 0.35, outlier.shape = NA, width = 0.6) +
    geom_jitter(aes(colour = transect), width = 0.12, height = 0, size = 1.9) +
    scale_fill_manual(values = COL_TRANSECT, guide = "none") +
    scale_colour_manual(values = COL_TRANSECT, guide = "none") +
    labs(x = NULL, y = LAB[[variavel]])
  if (log_y) g <- g + scale_y_log10()
  g
}

fig5 <- (caixa("egg_production") + caixa("ice_cover")) /
        (caixa("chl_integrated", log_y = TRUE) + caixa("temp_mean")) +
  plot_annotation(
    title = "Figura 5. Distribuição de cada variável por transecto",
    tag_levels = "a",
    caption = wrap(paste(
      "Caixas: mediana (linha grossa) e intervalo interquartil; as hastes vão até o valor mais extremo",
      "dentro de 1,5 vez esse intervalo. Cada estação aparece também como ponto (o espalhamento horizontal só",
      "evita sobreposição). n = 10, 11, 8 e 19 estações em T1-T4. (c) está em escala log.",
      "Apenas descritivo: nenhum teste estatístico é aplicado.", SOURCE_NOTE), 130))

save_fig(fig5, "fig5_distributions", height = 6)
