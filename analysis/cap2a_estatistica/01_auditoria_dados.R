# =============================================================================
# 01_auditoria_dados.R  –  conferência dos dados antes dos modelos
# -----------------------------------------------------------------------------
# O QUE FAZ : segue o protocolo de Zuur et al. (2010) antes de escolher qualquer
#             modelo: valores extremos, zeros, colinearidade (variáveis que andam
#             juntas) e estações influentes. Também confere a origem do ARKV.csv
#             com uma figura publicada e mede a correlação de cada variável com
#             a produção de ovos, no conjunto e em cada transecto.
# ENTRA : data/processed/cap2a/tabela_analise.csv  (passo 00)
#         data/external/literatura/hirche1991_fig7c_leitura.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_01_resumo.csv       (n, zeros, extremos)
#         output/cap2a/tables/table_c2a_01_correlacoes.csv  (Spearman entre preditores)
#         output/cap2a/tables/table_c2a_01_influencia.csv   (alavancagem e Cook)
#         output/cap2a/tables/table_c2a_01_conferencia_hirche1991.csv
#         output/cap2a/tables/table_c2a_01_correlacao_transecto.csv
#         output/cap2a/figures/fig_c2a_01_correlacoes_transecto.png
# PACOTES: ggplot2, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

# Carbono de um ovo (µg C), usado para converter a figura publicada em ovos
literatura   <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
CARBONO_OVO  <- literatura$value[literatura$id == "egg_carbon_ug"]   # 0,23 µg C


# 1. Ler a tabela de análise ---------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$transect <- factor(d$transect)


# 2. Resumo das variáveis usadas nos modelos -------------------------------------
# "Extremo" = valor além de 3 intervalos interquartis abaixo do 1º quartil ou
# acima do 3º quartil (bem mais rigoroso que o 1,5 do boxplot).
variaveis <- c("egg_production", "chl_integrated", "temp_mean", "s80", "ice_cover", "no3_drawdown")

resumo <- data.frame()
for (v in variaveis) {
  x  <- d[[v]]
  q1 <- quantile(x, 0.25, na.rm = TRUE)
  q3 <- quantile(x, 0.75, na.rm = TRUE)
  iqr <- q3 - q1
  extremo <- x < q1 - 3 * iqr | x > q3 + 3 * iqr

  linha <- data.frame(variable  = v,
                      n         = sum(!is.na(x)),
                      n_missing = sum(is.na(x)),
                      n_zero    = sum(x == 0, na.rm = TRUE),
                      min       = min(x, na.rm = TRUE),
                      median    = median(x, na.rm = TRUE),
                      max       = max(x, na.rm = TRUE),
                      n_extreme = sum(extremo, na.rm = TRUE))
  resumo <- rbind(resumo, linha)
}
write.csv(resumo, "output/cap2a/tables/table_c2a_01_resumo.csv", row.names = FALSE)


# 3. Colinearidade entre os preditores (correlação de Spearman) -------------------
# use = "pairwise.complete.obs": cada par usa as estações que têm os dois valores.
preditores <- c("lchl", "temp_mean", "s80", "ice_cover", "no3_drawdown")
matriz_cor <- cor(d[, preditores], method = "spearman", use = "pairwise.complete.obs")
tabela_cor <- data.frame(variable = rownames(matriz_cor), round(matriz_cor, 2), row.names = NULL)
write.csv(tabela_cor, "output/cap2a/tables/table_c2a_01_correlacoes.csv", row.names = FALSE)


# 4. Estações influentes no modelo linear de referência ---------------------------
# Modelo: log(ovos + c) ~ log(clorofila) + salinidade + gelo  (47 estações: a 105 não tem CTD)
#   alavancagem (leverage): o quanto a estação é "diferente" nas variáveis X;
#   distância de Cook: o quanto o ajuste muda se a estação for retirada.
s <- d[!is.na(d$s80), ]
modelo <- lm(y ~ lchl + s80 + ice_cover, data = s)

influencia <- data.frame(station  = s$station,
                         transect = s$transect,
                         leverage = round(hatvalues(modelo), 3),
                         cooks_d  = round(cooks.distance(modelo), 3))
influencia$high_leverage  <- influencia$leverage > 2 * mean(influencia$leverage)
influencia$high_influence <- influencia$cooks_d > 4 / nrow(s)
write.csv(influencia, "output/cap2a/tables/table_c2a_01_influencia.csv", row.names = FALSE)

# VIF (fator de inflação da variância): acima de 5 indicaria colinearidade forte.
# É a diagonal da inversa da matriz de correlação dos preditores.
vif <- diag(solve(cor(s[, c("lchl", "s80", "ice_cover")])))
cat("VIF (lchl, s80, ice):", round(vif, 2), "\n")
cat("Estações de alta influência (Cook > 4/n):",
    paste(influencia$station[influencia$high_influence], collapse = ", "), "\n")


# 5. Conferência da origem do ARKV.csv com a literatura ---------------------------
# A Figura 7c de Hirche et al. (1991, p. 488) mostra a produção de ovos de T4 em
# CARBONO (µg C fêmea-1 dia-1). Lida em pixels, ela deve corresponder ao ARKV.csv
# multiplicado por 0,23 µg C por ovo. Então ARKV / figura ≈ 1 / 0,23 = 4,35
# onde a barra é legível (>= 0,1).
fig7c <- read.csv("data/external/literatura/hirche1991_fig7c_leitura.csv")
conf  <- merge(fig7c, d[, c("station", "egg_production", "chl_integrated")], by = "station")

conf$eggs_from_fig_carbon <- round(conf$epr_fig7c / CARBONO_OVO, 2)
conf$ratio_arkv_to_fig    <- NA
legivel <- conf$epr_fig7c >= 0.1
conf$ratio_arkv_to_fig[legivel] <- round(conf$egg_production[legivel] / conf$epr_fig7c[legivel], 2)
conf$ratio_chl_fig_to_arkv <- round(conf$chl_fig7c_mg_m2 / conf$chl_integrated, 2)
write.csv(conf, "output/cap2a/tables/table_c2a_01_conferencia_hirche1991.csv", row.names = FALSE)

cat("Razão ARKV/Fig. 7c (barras >= 0,1): média", round(mean(conf$ratio_arkv_to_fig, na.rm = TRUE), 2),
    "; 1/0,23 =", round(1 / CARBONO_OVO, 2), "\n")


# 6. Cada variável contra a produção de ovos: no conjunto e em cada transecto ----
# Correlação de Spearman (rho, de -1 a +1): usa a ORDEM dos valores, não depende
# da forma da relação e não é dominada por extremos. O valor-p testa rho = 0.
# Dentro de um transecto há só 8 a 19 estações: o rho precisa ser grande para
# ser significativo. Sem correção para comparações múltiplas (exploratório).
nomes_var <- c(lchl         = "Clorofila (log)",
               temp_mean    = "Temperatura",
               ice_cover    = "Cobertura de gelo",
               s80          = "Salinidade 0-80 m",
               no3_drawdown = "Consumo de nitrato")
grupos <- c("Todas", "T1", "T2", "T3", "T4")

correl <- data.frame()
for (g in grupos) {
  # "Todas" = as 48 estações; senão, só as do transecto g
  if (g == "Todas") {
    dados_g <- d
  } else {
    dados_g <- d[d$transect == g, ]
  }
  for (v in names(nomes_var)) {
    tem   <- !is.na(dados_g[[v]])
    teste <- suppressWarnings(cor.test(dados_g$egg_production[tem], dados_g[[v]][tem],
                                       method = "spearman", exact = FALSE))
    linha <- data.frame(group    = g,
                        variable = nomes_var[[v]],
                        n        = sum(tem),
                        rho      = round(unname(teste$estimate), 2),
                        p        = signif(teste$p.value, 3))
    correl <- rbind(correl, linha)
  }
}
write.csv(correl, "output/cap2a/tables/table_c2a_01_correlacao_transecto.csv", row.names = FALSE)


# 7. Figura: mapa de calor das correlações ---------------------------------------
# Rótulo de cada célula: rho com vírgula decimal, sinal "+" e "*" se p < 0,05
correl$rotulo <- formatC(correl$rho, format = "f", digits = 2, decimal.mark = ",")
correl$rotulo[correl$rho > 0] <- paste0("+", correl$rotulo[correl$rho > 0])
correl$rotulo[correl$p < 0.05] <- paste0(correl$rotulo[correl$p < 0.05], "*")
correl$negrito <- ifelse(correl$p < 0.05, "bold", "plain")

# Ordem das colunas (grupos) e linhas (variáveis) no gráfico
correl$group <- factor(correl$group, levels = grupos,
                       labels = c("Todas\n(n = 47-48)", "T1", "T2", "T3", "T4"))
correl$variable <- factor(correl$variable, levels = rev(nomes_var))

legenda <- paste(
  "Cada célula: correlação de Spearman entre a produção de ovos e a variável, nas estações do grupo; vermelho = as duas sobem juntas,",
  "azul = uma sobe e a outra desce. * e negrito: p < 0,05 (sem correção para comparações múltiplas; leitura exploratória).",
  "Salinidade e consumo de nitrato: 47 estações (a 105 não tem CTD). Tabela: table_c2a_01_correlacao_transecto.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

fig <- ggplot(correl, aes(x = group, y = variable, fill = rho)) +
  geom_tile(colour = "white", linewidth = 1) +
  geom_text(aes(label = rotulo, fontface = negrito), size = 3.2) +
  geom_vline(xintercept = 1.5, colour = "grey20", linewidth = 0.6) +    # separa "Todas" dos transectos
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B", limits = c(-1, 1),
                       name = "rho de\nSpearman") +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = NULL,
       title = "Correlação com a produção de ovos, por transecto",
       caption = legenda) +
  theme(panel.grid = element_blank(), axis.ticks = element_blank(),
        axis.text = element_text(size = 9, colour = "grey10"))

ggsave("output/cap2a/figures/fig_c2a_01_correlacoes_transecto.png", fig,
       width = 7.2, height = 4.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 01 concluído.\n")
