# =============================================================================
# 08_fig4_along_transects.R  –  Figura 4: como as variáveis mudam ao longo do transecto
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: 7 gráficos empilhados, um por variável, todos com o mesmo
#   eixo x (distância a partir do lado da Groenlândia). Cada linha colorida é um
#   transecto. Permite ver os GRADIENTES: do gelo (oeste) para o mar aberto (leste).
#   (e) e (f): nitrato e silicato médios de 0–80 m (descritivos; passo 03).
#   (g): salinidade média de 0–80 m (passo 04), com o limite da Água Polar (34,4).
# ENTRA : data/processed/arkv_with_coordinates.csv, data/processed/nutrients_0_80m.csv,
#         data/processed/salinity_0_80m.csv
# SAI   : output/cap1/figures/fig4_along_transects.png
# =============================================================================

source("R/setup.R")

est <- load_stations(nutrients = TRUE, salinity = TRUE)

# Função para um gráfico de linha + pontos de uma variável
perfil <- function(variavel, log_y = FALSE, mostra_x = FALSE) {
  # só estações com valor: a 105 não tem salinidade, e a linha de T4 liga 104 a 106
  g <- ggplot(est[!is.na(est[[variavel]]), ], aes(dist_km, .data[[variavel]], colour = transect)) +
    geom_line(linewidth = 0.7) +
    geom_point(size = 1.9) +
    scale_colour_manual(values = COL_TRANSECT, name = "Transecto") +
    labs(x = if (mostra_x) "Distância à estação mais a oeste, lado da Groenlândia (km)" else NULL,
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
        perfil("si_0_80") /
        (perfil("s_0_80", mostra_x = TRUE) +
           geom_hline(yintercept = 34.4, linetype = "dashed", colour = "grey40")) +
  plot_layout(guides = "collect") +            # uma legenda só, para os 4 gráficos
  plot_annotation(
    title = "Figura 4. Produção de ovos e variáveis ambientais ao longo de cada transecto",
    tag_levels = "a",
    caption = wrap(paste(
      "Eixo x: distância de cada estação à estação mais a oeste do seu transecto; 0 km é o lado",
      "da Groenlândia (com gelo) e distâncias maiores vão para o mar aberto. As linhas ligam estações vizinhas",
      "do mesmo transecto. (a) produção de ovos; (b) cobertura de gelo; (c) clorofila a integrada,",
      "escala log; (d) temperatura média da coluna d'água; (e) nitrato e (f) silicato, média dos 80 m superiores",
      "(Kattner et al. 2016, doi:10.1594/PANGAEA.867129), só descritos, não usados como variáveis explicativas;",
      "(g) salinidade média dos 80 m superiores (Fahrbach 2010, doi:10.1594/PANGAEA.742613); a linha tracejada",
      "marca 34,4, limite da Água Polar (Hirche et al. 1991). A estação 105 (T4) não tem perfil de CTD.",
      SOURCE_NOTE), 130))

save_fig(fig4, "fig4_along_transects", height = 11.6)
