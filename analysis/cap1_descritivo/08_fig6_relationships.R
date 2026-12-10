# =============================================================================
# 08_fig6_relationships.R  –  Figura 6: as variáveis andam juntas?
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: gráficos de dispersão (um ponto = uma estação).
#   (a)–(c): produção de ovos contra cada variável explicativa
#   (d)    : gelo contra clorofila – as explicativas também podem estar ligadas
#            entre si, e isso importa para as hipóteses.
#   (e)    : gelo contra nitrato – sob o gelo sobra nutriente?
#   (f)    : nitrato contra clorofila – onde há mais fitoplâncton, o nitrato foi consumido?
#            (e) e (f) descrevem a hipótese H5: luz ou nutriente limitam a clorofila.
#   É uma figura de OLHAR: nenhuma reta ajustada, nenhum valor de p.
# ENTRA : data/processed/arkv_with_coordinates.csv, data/processed/nutrients_0_80m.csv
# SAI   : output/cap1/figures/fig6_relationships.png
# =============================================================================

source("R/setup.R")

est <- load_stations(nutrients = TRUE)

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
         disp("ice_cover",      "chl_integrated") + scale_y_log10()) /
        (disp("ice_cover",      "no3_0_80") +
         disp("no3_0_80",       "chl_integrated") + scale_y_log10()) +
  plot_layout(guides = "collect") +
  plot_annotation(
    title = "Figure 6. Egg production, explanatory variables and nutrients",
    tag_levels = "a",
    caption = wrap(paste(
      "Each point is one station, coloured by transect. (a-c) egg production against integrated",
      "chlorophyll a (log scale), mean temperature and ice cover; (d) ice cover against chlorophyll a",
      "(log scale), to show how two explanatory variables relate to each other; (e) ice cover against",
      "nitrate and (f) nitrate against chlorophyll a (log scale), nitrate as the mean of the upper 80 m",
      "(Kattner et al. 2016, doi:10.1594/PANGAEA.867129). No lines are fitted and no test is applied at",
      "this stage.", SOURCE_NOTE), 130))

save_fig(fig6, "fig6_relationships", height = 8.6)
