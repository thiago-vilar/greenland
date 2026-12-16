# =============================================================================
# 01_descricao.R  –  Capítulo 2b, passo 1: conhecer as quatro variáveis
# -----------------------------------------------------------------------------
# O Capítulo 2b usa SOMENTE data/raw/ARKV.csv: produção de ovos, clorofila
# integrada, cobertura de gelo e temperatura média em 48 estações.
#
# O QUE FAZ : resume as quatro variáveis (n, média, desvio-padrão, mediana,
#             quartis, mínimo, máximo, zeros, assimetria) e desenha a
#             distribuição de cada uma.
# POR QUÊ   : antes de qualquer teste é preciso conhecer a forma dos dados. Se
#             uma variável é muito assimétrica (poucos valores muito altos), a
#             média e a regressão comum ficam dominadas por esses poucos valores.
#             É isso que justifica analisar ovos e clorofila em log.
# ASSIMETRIA: 0 = simétrica; acima de 1 = cauda longa à direita.
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap2b/tables/table_c2b_01_resumo.csv
#             output/cap2b/figures/fig_c2b_01_distribuicoes.png
# PACOTES   : ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("output/cap2b/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2b/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

# Cores de cada variável nas figuras do capítulo
cor_ovos <- "#CC79A7"; cor_chl <- "#009E73"; cor_temp <- "#D55E00"; cor_gelo <- "#0072B2"


# 1. Ler o ARKV.csv e criar as variáveis em log --------------------------------
d <- read.csv("data/raw/ARKV.csv", check.names = FALSE)
names(d) <- c("transect", "station", "egg_production", "ice_cover", "chl_integrated", "temp_mean")
d$transect <- factor(paste0("T", d$transect))

# log(0) não existe: somamos c = metade do menor valor positivo de ovos
cc <- min(d$egg_production[d$egg_production > 0]) / 2
d$y    <- log(d$egg_production + cc)    # ovos em log
d$lchl <- log(d$chl_integrated)         # clorofila em log

cat("Estações:", nrow(d), "| constante do log c =", cc, "\n")
print(table(d$transect))


# 2. Coeficiente de assimetria -------------------------------------------------
# média dos desvios ao cubo, dividida pelo desvio-padrão ao cubo
assimetria <- function(x) {
  mean((x - mean(x))^3) / sd(x)^3
}


# 3. Tabela-resumo (nomes em inglês, como em todas as tabelas do projeto) ---------
variaveis <- c(egg_production = "Egg production (eggs female-1 d-1)",
               chl_integrated = "Integrated chlorophyll a (mg m-2)",
               temp_mean      = "Mean temperature (degC)",
               ice_cover      = "Ice cover (fraction 0-1)",
               y              = "log(egg production + c)",
               lchl           = "log(chlorophyll)")

resumo <- data.frame()
for (v in names(variaveis)) {
  x <- d[[v]]
  # zeros só fazem sentido nas variáveis originais (as em log ficam NA)
  if (v %in% c("y", "lchl")) {
    zeros <- NA
  } else {
    zeros <- sum(x == 0)
  }
  linha <- data.frame(variable = variaveis[[v]],
                      n        = length(x),
                      mean     = round(mean(x), 2),
                      sd       = round(sd(x), 2),
                      median   = round(median(x), 2),
                      q25      = round(quantile(x, 0.25)[[1]], 2),
                      q75      = round(quantile(x, 0.75)[[1]], 2),
                      min      = round(min(x), 2),
                      max      = round(max(x), 2),
                      n_zero   = zeros,
                      skewness = round(assimetria(x), 2))
  resumo <- rbind(resumo, linha)
}
write.csv(resumo, "output/cap2b/tables/table_c2b_01_resumo.csv", row.names = FALSE)
print(resumo, row.names = FALSE)


# 4. Figura: histograma de cada variável ---------------------------------------
# Linha cheia = média; tracejada = mediana. Longe uma da outra = assimetria.
histograma <- function(x, titulo, rotulo_x, cor, n_barras = 14) {
  texto <- paste0("assimetria = ", formatC(assimetria(x), format = "f", digits = 2, decimal.mark = ","))
  ggplot(data.frame(x = x), aes(x = x)) +
    geom_histogram(bins = n_barras, fill = cor, colour = "white", alpha = 0.85) +
    geom_vline(xintercept = mean(x),   linewidth = 0.7) +
    geom_vline(xintercept = median(x), linewidth = 0.7, linetype = "dashed") +
    annotate("text", x = Inf, y = Inf, hjust = 1.05, vjust = 1.5, size = 2.8, label = texto) +
    labs(title = titulo, x = rotulo_x, y = "Nº de estações")
}

h1 <- histograma(d$egg_production, "a) Produção de ovos",          "ovos fêmea⁻¹ dia⁻¹", cor_ovos)
h2 <- histograma(d$y,              "b) Produção de ovos, em log",  "log(ovos + c)",      cor_ovos)
h3 <- histograma(d$chl_integrated, "c) Clorofila a integrada",     "mg m⁻²",             cor_chl)
h4 <- histograma(d$lchl,           "d) Clorofila, em log",         "log(mg m⁻²)",        cor_chl)
h5 <- histograma(d$temp_mean,      "e) Temperatura média",         "°C",                 cor_temp)
h6 <- histograma(d$ice_cover,      "f) Cobertura de gelo",
                 "fração (0 = sem gelo, 1 = gelo fechado)", cor_gelo, n_barras = 11)


# 5. Montar, legendar e salvar ------------------------------------------------------
legenda <- paste(
  "Barras: número de estações em cada faixa de valores. Linha cheia: média; tracejada: mediana.",
  "Produção de ovos e clorofila têm cauda longa à direita (assimetria > 1): poucas estações com valores",
  "muito altos. Em log (b, d) as distribuições ficam mais equilibradas; por isso as análises usam log.",
  sprintf("c = %s ovo fêmea⁻¹ dia⁻¹ (metade do menor valor positivo), para incluir as %d estações sem ovos.",
          formatC(cc, format = "f", digits = 3, decimal.mark = ","), sum(d$egg_production == 0)),
  "Dados: ARKV.csv, 48 estações em 4 transectos, cruzeiro ARK V/2 do RV Polarstern, junho de 1988",
  "(H.-J. Hirche, dados não publicados). Nenhuma outra fonte de dados é usada neste capítulo.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")

fig <- (h1 + h2) / (h3 + h4) / (h5 + h6) &
  theme(plot.title = element_text(size = 9.5))
fig <- fig + plot_annotation(title   = "Distribuição das quatro variáveis do ARKV.csv (48 estações)",
                             caption = legenda)

ggsave("output/cap2b/figures/fig_c2b_01_distribuicoes.png", fig,
       width = 7.2, height = 8, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 01 concluído.\n")
