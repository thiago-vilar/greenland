# =============================================================================
# 08_fig6_relationships.R  –  Figura 6: as variáveis andam juntas?
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: gráficos de dispersão (um ponto = uma estação).
#   (a)–(c): produção de ovos contra cada variável explicativa
#   (d)    : gelo contra clorofila – as explicativas também podem estar ligadas
#            entre si, e isso importa para as hipóteses.
#   É uma figura de OLHAR: nenhuma reta ajustada, nenhum valor de p.
# ENTRA : data/processed/arkv_with_coordinates.csv
# SAI   : output/figures/fig6_relationships.png
# =============================================================================

source("R/setup.R")

est <- load_stations()

disp <- function(x, y, log_x = FALSE) {
  g <- ggplot(est, aes(.data[[x]], .data[[y]], fill = transect)) +
    geom_point(shape = 21, size = 2.7, colour = "black", stroke = 0.3, alpha = 0.9) +
    scale_fill_manual(values = COL_TRANSECT, name = "Transect") +
    labs(x = LAB[[x]], y = LAB[[y]])
  if (log_x) g <- g + scale_x_log10()
  g
}

fig6 <- (disp("chl_integrated", "egg_production", log_x = TRUE) +
         disp("temp_mean",      "egg_production")) /
        (disp("ice_cover",      "egg_production") +
         disp("ice_cover",      "chl_integrated") + scale_y_log10()) +
  plot_layout(guides = "collect") +
  plot_annotation(
    title = "Figure 6. Egg production versus the explanatory variables",
    tag_levels = "a",
    caption = wrap(paste(
      "Each point is one station, coloured by transect. (a-c) egg production against integrated",
      "chlorophyll a (log scale), mean temperature and ice cover; (d) ice cover against chlorophyll a",
      "(log scale), to show how two explanatory variables relate to each other. No lines are fitted and",
      "no test is applied at this stage.", SOURCE_NOTE), 130))

save_fig(fig6, "fig6_relationships", height = 6)
