# =============================================================================
# 06_fig4_along_transects.R  –  Figura 4: como as variáveis mudam ao longo do transecto
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: 6 gráficos empilhados, um por variável, todos com o mesmo
#   eixo x (distância a partir do lado da Groenlândia). Cada linha colorida é um
#   transecto. Permite ver os GRADIENTES: do gelo (oeste) para o mar aberto (leste).
#   (e) e (f): nitrato e silicato médios de 0–80 m (descritivos; passo 11).
# ENTRA : data/processed/arkv_with_coordinates.csv, data/processed/nutrients_0_80m.csv
# SAI   : output/cap1/figures/fig4_along_transects.png
# =============================================================================

source("R/setup.R")

est <- load_stations(nutrients = TRUE)

# Função para um gráfico de linha + pontos de uma variável
perfil <- function(variavel, log_y = FALSE, mostra_x = FALSE) {
  g <- ggplot(est, aes(dist_km, .data[[variavel]], colour = transect)) +
    geom_line(linewidth = 0.7) +
    geom_point(size = 1.9) +
    scale_colour_manual(values = COL_TRANSECT, name = "Transect") +
    labs(x = if (mostra_x) "Distance from the westernmost (Greenland-side) station (km)" else NULL,
         y = LAB[[variavel]])
  if (log_y) g <- g + scale_y_log10()
  if (!mostra_x) g <- g + theme(axis.text.x = element_blank())
  g
}

fig4 <- perfil("egg_production") /
        perfil("ice_cover") /
        perfil("chl_integrated", log_y = TRUE) /
        perfil("temp_mean") /
        perfil("no3_0_80") /
        perfil("si_0_80", mostra_x = TRUE) +
  plot_layout(guides = "collect") +            # uma legenda só, para os 4 gráficos
  plot_annotation(
    title = "Figure 4. Egg production and environmental variables along each transect",
    tag_levels = "a",
    caption = wrap(paste(
      "x axis: distance of each station from the westernmost station of its transect, so 0 km is the",
      "Greenland (ice-covered) side and larger distances are towards the open sea. Lines join neighbouring",
      "stations of the same transect. (a) egg production; (b) ice cover; (c) integrated chlorophyll a,",
      "log scale; (d) mean water-column temperature; (e) nitrate and (f) silicate, mean of the upper 80 m",
      "(Kattner et al. 2016, doi:10.1594/PANGAEA.867129), described here, not used as explanatory variables.",
      SOURCE_NOTE), 130))

save_fig(fig4, "fig4_along_transects", height = 10.2)
