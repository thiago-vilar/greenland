# =============================================================================
# 08_fig4_along_transects.R  –  Figura 4: as variáveis ao longo dos transectos
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: 7 gráficos empilhados, um por variável, todos com o
#   mesmo eixo x (distância a partir do lado da Groenlândia). Cada linha colorida
#   é um transecto. Mostra os GRADIENTES: do gelo (oeste) ao mar aberto (leste).
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
#         data/processed/nutrients_0_80m.csv        (passo 03)
#         data/processed/salinity_0_80m.csv         (passo 04)
# SAI   : output/cap1/figures/fig4_along_transects.png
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


# 1. Ler e juntar os dados -----------------------------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")
nut <- read.csv("data/processed/nutrients_0_80m.csv")
sal <- read.csv("data/processed/salinity_0_80m.csv")

est <- merge(est, nut, by = "station")
est <- merge(est, sal, by = "station", all.x = TRUE)    # a 105 fica sem salinidade
est$transect <- factor(est$transect, levels = c("T1", "T2", "T3", "T4"))
est <- est[order(est$transect, est$dist_km), ]         # para as linhas ligarem vizinhas


# 2. Função: um gráfico de linha + pontos para uma variável ---------------------
# variavel : nome da coluna (texto)
# rotulo_y : texto do eixo y
# log_y    : TRUE para eixo y em escala log
# mostra_x : TRUE só no último gráfico (os outros escondem o eixo x)
grafico_linha <- function(variavel, rotulo_y, log_y = FALSE, mostra_x = FALSE) {
  # só as estações com valor (a 105 não tem salinidade; a linha liga 104 a 106)
  dados <- est[!is.na(est[[variavel]]), ]

  g <- ggplot(dados, aes(x = dist_km, y = .data[[variavel]], colour = transect)) +
    geom_line(linewidth = 0.7) +
    geom_point(size = 1.9) +
    scale_colour_manual(values = cores_transecto, name = "Transecto") +
    labs(x = NULL, y = rotulo_y)

  if (log_y) {
    g <- g + scale_y_log10()
  }
  if (mostra_x) {
    g <- g + labs(x = "Distância à estação mais a oeste, lado da Groenlândia (km)")
  } else {
    g <- g + theme(axis.text.x = element_blank())
  }
  return(g)
}


# 3. Os 7 gráficos -------------------------------------------------------------
g_ovos  <- grafico_linha("egg_production", "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)")
g_gelo  <- grafico_linha("ice_cover",      "Cobertura de gelo\n(fração, 0–1)")
g_chl   <- grafico_linha("chl_integrated", "Clorofila a integrada\n(mg m⁻²)", log_y = TRUE)
g_temp  <- grafico_linha("temp_mean",      "Temperatura média\n(°C)")
g_no3   <- grafico_linha("no3_0_80",       "Nitrato, 0–80 m\n(µmol L⁻¹)")
g_si    <- grafico_linha("si_0_80",        "Silicato, 0–80 m\n(µmol L⁻¹)")
g_sal   <- grafico_linha("s_0_80",         "Salinidade, 0–80 m\n(escala prática)", mostra_x = TRUE)

# Na salinidade, uma linha tracejada marca 34,4 (limite da Água Polar)
g_sal <- g_sal + geom_hline(yintercept = 34.4, linetype = "dashed", colour = "grey40")


# 4. Legenda explicativa --------------------------------------------------------
legenda <- paste(
  "Eixo x: distância de cada estação à estação mais a oeste do seu transecto; 0 km é o lado",
  "da Groenlândia (com gelo) e distâncias maiores vão para o mar aberto. As linhas ligam estações vizinhas",
  "do mesmo transecto. (a) produção de ovos; (b) cobertura de gelo; (c) clorofila a integrada,",
  "escala log; (d) temperatura média da coluna d'água; (e) nitrato e (f) silicato, média dos 80 m superiores",
  "(Kattner et al. 2016, doi:10.1594/PANGAEA.867129), só descritos, não usados como variáveis explicativas;",
  "(g) salinidade média dos 80 m superiores (Fahrbach 2010, doi:10.1594/PANGAEA.742613); a linha tracejada",
  "marca 34,4, limite da Água Polar (Hirche et al. 1991). A estação 105 (T4) não tem perfil de CTD.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.",
  "Posições: Spindler (1989), Anexo A.2, conferidas com o PANGAEA.")
legenda <- paste(strwrap(legenda, width = 130), collapse = "\n")


# 5. Montar e salvar -----------------------------------------------------------
# "/" empilha os gráficos; guides = "collect" junta as 7 legendas de cor em uma;
# tag_levels = "a" escreve a), b), c) ... no canto de cada gráfico.
fig4 <- g_ovos / g_gelo / g_chl / g_temp / g_no3 / g_si / g_sal +
  plot_layout(guides = "collect") +
  plot_annotation(title      = "Figura 4. Produção de ovos e variáveis ambientais ao longo de cada transecto",
                  tag_levels = "a",
                  caption    = legenda)

ggsave("output/cap1/figures/fig4_along_transects.png", fig4,
       width = 7.2, height = 11.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig4_along_transects.png\n")
