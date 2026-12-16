# =============================================================================
# 10_fig6_relationships.R  –  Figura 6: as variáveis andam juntas?
# -----------------------------------------------------------------------------
# O QUE A FIGURA MOSTRA: gráficos de dispersão (um ponto = uma estação).
#   (a)–(c): produção de ovos contra clorofila, temperatura e gelo
#   (d)    : gelo contra clorofila (as explicativas também se ligam entre si)
#   (e)    : gelo contra nitrato (sob o gelo sobra nutriente?)
#   (f)    : nitrato contra clorofila (onde há mais fitoplâncton, falta nitrato?)
#   (g)    : produção de ovos contra salinidade (a massa d'água importa?)
#   (h)    : gelo contra salinidade (o gelo está na água polar, menos salina?)
#   É uma figura de OLHAR: nenhuma reta ajustada, nenhum valor-p.
# ENTRA : data/processed/arkv_with_coordinates.csv  (passo 02)
#         data/processed/nutrients_0_80m.csv        (passo 03)
#         data/processed/salinity_0_80m.csv         (passo 04)
# SAI   : output/cap1/figures/fig6_relationships.png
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

# Rótulos dos eixos de cada variável
rotulo <- c(egg_production = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)",
            ice_cover      = "Cobertura de gelo\n(fração, 0–1)",
            chl_integrated = "Clorofila a integrada\n(mg m⁻²)",
            temp_mean      = "Temperatura média\n(°C)",
            no3_0_80       = "Nitrato, 0–80 m\n(µmol L⁻¹)",
            s_0_80         = "Salinidade, 0–80 m\n(escala prática)")


# 1. Ler e juntar os dados -----------------------------------------------------
est <- read.csv("data/processed/arkv_with_coordinates.csv")
nut <- read.csv("data/processed/nutrients_0_80m.csv")
sal <- read.csv("data/processed/salinity_0_80m.csv")

est <- merge(est, nut, by = "station")
est <- merge(est, sal, by = "station", all.x = TRUE)
est$transect <- factor(est$transect, levels = c("T1", "T2", "T3", "T4"))


# 2. Função: gráfico de dispersão de y contra x ---------------------------------
grafico_dispersao <- function(x, y, log_x = FALSE, log_y = FALSE) {
  g <- ggplot(est, aes(x = .data[[x]], y = .data[[y]], fill = transect)) +
    geom_point(shape = 21, size = 2.7, colour = "black", stroke = 0.3, alpha = 0.9,
               na.rm = TRUE) +                    # na.rm: a 105 não tem salinidade
    scale_fill_manual(values = cores_transecto, name = "Transecto") +
    labs(x = rotulo[[x]], y = rotulo[[y]])
  if (log_x) g <- g + scale_x_log10()
  if (log_y) g <- g + scale_y_log10()
  return(g)
}


# 3. Os 8 gráficos -------------------------------------------------------------
ga <- grafico_dispersao("chl_integrated", "egg_production", log_x = TRUE)
gb <- grafico_dispersao("temp_mean",      "egg_production")
gc <- grafico_dispersao("ice_cover",      "egg_production")
gd <- grafico_dispersao("ice_cover",      "chl_integrated", log_y = TRUE)
ge <- grafico_dispersao("ice_cover",      "no3_0_80")
gf <- grafico_dispersao("no3_0_80",       "chl_integrated", log_y = TRUE)
gg <- grafico_dispersao("s_0_80",         "egg_production")
gh <- grafico_dispersao("s_0_80",         "ice_cover")

# Linha tracejada em 34,4 (limite da Água Polar) nos gráficos de salinidade
gg <- gg + geom_vline(xintercept = 34.4, linetype = "dashed", colour = "grey40")
gh <- gh + geom_vline(xintercept = 34.4, linetype = "dashed", colour = "grey40")


# 4. Legenda, montagem e gravação ----------------------------------------------
legenda <- paste(
  "Cada ponto é uma estação, colorida por transecto. (a-c) produção de ovos contra clorofila a",
  "integrada (escala log), temperatura média e cobertura de gelo; (d) cobertura de gelo contra clorofila a",
  "(escala log), para mostrar como duas variáveis explicativas se relacionam; (e) cobertura de gelo contra",
  "nitrato e (f) nitrato contra clorofila a (escala log), nitrato como média dos 80 m superiores",
  "(Kattner et al. 2016, doi:10.1594/PANGAEA.867129); (g) produção de ovos e (h) cobertura de gelo contra",
  "salinidade média dos 80 m superiores (Fahrbach 2010, doi:10.1594/PANGAEA.742613; 47 estações, a 105 não",
  "tem CTD); a linha tracejada marca 34,4, limite da Água Polar (Hirche et al. 1991). Nenhuma linha é ajustada",
  "e nenhum teste é aplicado nesta etapa.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 130), collapse = "\n")

fig6 <- (ga + gb) / (gc + gd) / (ge + gf) / (gg + gh) +
  plot_layout(guides = "collect") +
  plot_annotation(title      = "Figura 6. Produção de ovos, variáveis explicativas, nutrientes e salinidade",
                  tag_levels = "a",
                  caption    = legenda)

ggsave("output/cap1/figures/fig6_relationships.png", fig6,
       width = 7.2, height = 11.2, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Figura salva em output/cap1/figures/fig6_relationships.png\n")
