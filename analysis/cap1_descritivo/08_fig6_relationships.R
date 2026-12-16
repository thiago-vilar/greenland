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
#   (g)    : produção de ovos contra salinidade – a massa d'água importa?
#   (h)    : gelo contra salinidade – o gelo está na água polar, menos salina?
#   É uma figura de OLHAR: nenhuma reta ajustada, nenhum valor de p.
# ENTRA : data/processed/arkv_with_coordinates.csv, data/processed/nutrients_0_80m.csv,
#         data/processed/salinity_0_80m.csv
# SAI   : output/cap1/figures/fig6_relationships.png
# =============================================================================

source("R/setup.R")

est <- load_stations(nutrients = TRUE, salinity = TRUE)

disp <- function(x, y, log_x = FALSE) {
  g <- ggplot(est, aes(.data[[x]], .data[[y]], fill = transect)) +
    geom_point(shape = 21, size = 2.7, colour = "black", stroke = 0.3, alpha = 0.9,
               na.rm = TRUE) +                 # a 105 não tem salinidade
    scale_fill_manual(values = COL_TRANSECT, name = "Transecto") +
    labs(x = LAB[[x]], y = LAB[[y]])
  if (log_x) g <- g + scale_x_log10()
  g
}

fig6 <- (disp("chl_integrated", "egg_production", log_x = TRUE) +
         disp("temp_mean",      "egg_production")) /
        (disp("ice_cover",      "egg_production") +
         disp("ice_cover",      "chl_integrated") + scale_y_log10()) /
        (disp("ice_cover",      "no3_0_80") +
         disp("no3_0_80",       "chl_integrated") + scale_y_log10()) /
        (disp("s_0_80",         "egg_production") +
           geom_vline(xintercept = 34.4, linetype = "dashed", colour = "grey40") +
         disp("s_0_80",         "ice_cover") +
           geom_vline(xintercept = 34.4, linetype = "dashed", colour = "grey40")) +
  plot_layout(guides = "collect") +
  plot_annotation(
    title = "Figura 6. Produção de ovos, variáveis explicativas, nutrientes e salinidade",
    tag_levels = "a",
    caption = wrap(paste(
      "Cada ponto é uma estação, colorida por transecto. (a-c) produção de ovos contra clorofila a",
      "integrada (escala log), temperatura média e cobertura de gelo; (d) cobertura de gelo contra clorofila a",
      "(escala log), para mostrar como duas variáveis explicativas se relacionam; (e) cobertura de gelo contra",
      "nitrato e (f) nitrato contra clorofila a (escala log), nitrato como média dos 80 m superiores",
      "(Kattner et al. 2016, doi:10.1594/PANGAEA.867129); (g) produção de ovos e (h) cobertura de gelo contra",
      "salinidade média dos 80 m superiores (Fahrbach 2010, doi:10.1594/PANGAEA.742613; 47 estações, a 105 não",
      "tem CTD); a linha tracejada marca 34,4, limite da Água Polar (Hirche et al. 1991). Nenhuma linha é ajustada e nenhum teste é aplicado",
      "nesta etapa.", SOURCE_NOTE), 130))

save_fig(fig6, "fig6_relationships", height = 11.2)
