# =============================================================================
# 01_descricao.R  –  Capítulo 2b, passo 1: conhecer as quatro variáveis
# -----------------------------------------------------------------------------
# O QUE FAZ : resume as quatro variáveis do ARKV.csv (n, média, desvio-padrão,
#             mediana, quartis, mínimo, máximo, zeros) e desenha a distribuição
#             de cada uma.
# POR QUÊ   : antes de qualquer teste é preciso saber a forma dos dados. Se uma
#             variável é muito assimétrica (poucos valores muito altos), a média
#             e a regressão linear comum ficam dominadas por esses poucos valores.
#             É isso que justifica analisar a produção de ovos e a clorofila em log.
# COMO      : estatísticas descritivas com funções básicas do R; histogramas
#             com ggplot2. A assimetria é medida pelo coeficiente de assimetria
#             (0 = simétrica; acima de 1 = cauda longa à direita).
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap2b/tables/table_c2b_01_resumo.csv
#             output/cap2b/figures/fig_c2b_01_distribuicoes.png
# =============================================================================
source("R/cap2b_setup.R")
d  <- arkv()
cc <- attr(d, "c_log")
cat("Estações:", nrow(d), "| por transecto:", paste(names(table(d$transect)), table(d$transect), collapse = ", "),
    "| constante do log c =", cc, "\n")

# 1. Tabela-resumo ---------------------------------------------------------------
assimetria <- function(x) mean((x - mean(x))^3) / sd(x)^3
# Nomes em inglês, como em todas as tabelas do projeto
VARS <- c(egg_production = "Egg production (eggs female-1 d-1)",
          chl_integrated = "Integrated chlorophyll a (mg m-2)",
          temp_mean      = "Mean temperature (degC)",
          ice_cover      = "Ice cover (fraction 0-1)")
res <- do.call(rbind, lapply(names(VARS), function(v) {
  x <- d[[v]]
  data.frame(variable = VARS[[v]], n = length(x), mean = round(mean(x), 2), sd = round(sd(x), 2),
             median = round(median(x), 2), q25 = round(quantile(x, 0.25)[[1]], 2),
             q75 = round(quantile(x, 0.75)[[1]], 2), min = round(min(x), 2), max = round(max(x), 2),
             n_zero = sum(x == 0), skewness = round(assimetria(x), 2))
}))
res <- rbind(res, data.frame(variable = "log(egg production + c)", n = nrow(d), mean = round(mean(d$y), 2),
             sd = round(sd(d$y), 2), median = round(median(d$y), 2), q25 = round(quantile(d$y, .25)[[1]], 2),
             q75 = round(quantile(d$y, .75)[[1]], 2), min = round(min(d$y), 2), max = round(max(d$y), 2),
             n_zero = NA, skewness = round(assimetria(d$y), 2)),
             data.frame(variable = "log(chlorophyll)", n = nrow(d), mean = round(mean(d$lchl), 2),
             sd = round(sd(d$lchl), 2), median = round(median(d$lchl), 2), q25 = round(quantile(d$lchl, .25)[[1]], 2),
             q75 = round(quantile(d$lchl, .75)[[1]], 2), min = round(min(d$lchl), 2), max = round(max(d$lchl), 2),
             n_zero = NA, skewness = round(assimetria(d$lchl), 2)))
salva_tab(res, "table_c2b_01_resumo")
print(res, row.names = FALSE)

# 2. Figura: a distribuição de cada variável ---------------------------------------
# Linha cheia = média; tracejada = mediana. Quando estão longe uma da outra, a
# distribuição é assimétrica.
hist_var <- function(x, titulo, rotulo, cor, bins = 14) {
  ggplot(data.frame(x = x), aes(x)) +
    geom_histogram(bins = bins, fill = cor, colour = "white", alpha = 0.85) +
    geom_vline(xintercept = mean(x), linewidth = 0.7) +
    geom_vline(xintercept = median(x), linewidth = 0.7, linetype = "dashed") +
    annotate("text", x = Inf, y = Inf, hjust = 1.05, vjust = 1.5, size = 2.8,
             label = paste0("assimetria = ", virgula(assimetria(x)))) +
    labs(title = titulo, x = rotulo, y = "Nº de estações")
}
p1 <- hist_var(d$egg_production, "a) Produção de ovos", "ovos fêmea⁻¹ dia⁻¹", "#CC79A7")
p2 <- hist_var(d$y, "b) Produção de ovos, em log", "log(ovos + c)", "#CC79A7")
p3 <- hist_var(d$chl_integrated, "c) Clorofila a integrada", "mg m⁻²", COR_VAR[["lchl"]])
p4 <- hist_var(d$lchl, "d) Clorofila, em log", "log(mg m⁻²)", COR_VAR[["lchl"]])
p5 <- hist_var(d$temp_mean, "e) Temperatura média", "°C", COR_VAR[["temp_mean"]])
p6 <- hist_var(d$ice_cover, "f) Cobertura de gelo", "fração (0 = sem gelo, 1 = gelo fechado)", COR_VAR[["ice_cover"]], bins = 11)
fig <- (p1 + p2) / (p3 + p4) / (p5 + p6) +
  plot_annotation(
    title = "Distribuição das quatro variáveis do ARKV.csv (48 estações)",
    caption = wrap(paste(
      "Barras: número de estações em cada faixa de valores. Linha cheia: média; tracejada: mediana.",
      "Produção de ovos e clorofila têm cauda longa à direita (assimetria > 1): poucas estações com valores",
      "muito altos. Em log (b, d) as distribuições ficam mais equilibradas; por isso as análises usam log.",
      sprintf("c = %s ovo fêmea⁻¹ dia⁻¹ (metade do menor valor positivo), para incluir as %d estações sem ovos.",
              virgula(cc, 3), sum(d$egg_production == 0)),
      NOTA_ARKV), 120)) &
  theme(plot.title = element_text(size = 9.5))
salva_fig(fig, "fig_c2b_01_distribuicoes", height = 8)
cat("Passo 01 concluído.\n")
