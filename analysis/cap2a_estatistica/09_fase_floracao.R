# =============================================================================
# 09_fase_floracao.R  –  sazonalidade: a fase da floração explica a desova
#                        melhor que a clorofila do momento?
# -----------------------------------------------------------------------------
# BASE : a produção de ovos responde ao alimento com ~2 dias de atraso
#   (Hirche 1990, p. 53), e Hirche et al. (1991, p. 489) atribuem produção baixa
#   em estações com muita clorofila a escalas de tempo diferentes entre a
#   floração e a maturação das gônadas. A clorofila é uma "fotografia" do
#   momento; o consumo de nitrato (1 - nitrato superficial / nitrato de
#   100-300 m) mede quanto a floração já produziu: a FASE da floração.
# COMO : compara os preditores com TODAS as estações (sem treino e teste), pelo
#   AIC e pelo teste da razão de verossimilhança (LRT) contra o modelo sem preditor:
#     ocorrência da desova: regressão logística (binomial);
#     quantidade entre as que desovam: GLM Gama (ligação log).
#   Preditores: clorofila; consumo de nitrato; os dois; dia do ano (data).
#   O dia do ano é só referência: está confundido com o transecto (cada
#   transecto foi feito numa semana diferente).
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_09_correlacoes_tempo.csv
#         output/cap2a/tables/table_c2a_09_fase_floracao.csv
#         output/cap2a/tables/table_c2a_09_producao_primaria_T4.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)

SEMENTE <- 20261210
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)


# 1. Ler os dados --------------------------------------------------------------
d  <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
p2 <- d[d$spawn == 1, ]                                    # só as estações com desova


# 2. Como data, fase da floração e clorofila se relacionam (Spearman) -------------
variaveis  <- c("day_of_year", "no3_drawdown", "lchl", "ice_cover", "s80")
matriz_cor <- cor(d[, variaveis], method = "spearman", use = "pairwise.complete.obs")
tabela_cor <- data.frame(variable = rownames(matriz_cor), round(matriz_cor, 2), row.names = NULL)
write.csv(tabela_cor, "output/cap2a/tables/table_c2a_09_correlacoes_tempo.csv", row.names = FALSE)


# 3. Comparação dos preditores --------------------------------------------------------
# AIC: menor = melhor (só dentro da mesma parte).
# R² de McFadden (logística) = 1 - logLik(modelo) / logLik(modelo sem preditor).
# Deviance explicada (Gama) = 1 - deviance(modelo) / deviance(modelo sem preditor).
# p_LRT: o preditor melhora o modelo sem preditor? (razão de verossimilhança)
preditores <- c("chlorophyll (log)"          = "lchl",
                "NO3 drawdown (bloom phase)" = "no3_drawdown",
                "chlorophyll + NO3 drawdown" = "lchl + no3_drawdown",
                "day of year (reference)"    = "day_of_year",
                "no predictor (constant)"    = "1")

# Modelos sem preditor (só a média), usados como referência
desova_0     <- glm(spawn ~ 1, data = d, family = binomial)
quantidade_0 <- glm(egg_production ~ 1, data = p2, family = Gamma("log"))

tabela <- data.frame()
for (nome in names(preditores)) {
  f_desova     <- as.formula(paste("spawn ~", preditores[[nome]]))
  f_quantidade <- as.formula(paste("egg_production ~", preditores[[nome]]))

  desova_1     <- glm(f_desova, data = d, family = binomial)
  quantidade_1 <- glm(f_quantidade, data = p2, family = Gamma("log"), control = glm.control(maxit = 100))

  # Teste da razão de verossimilhança (não existe para o modelo sem preditor)
  if (df.residual(desova_1) == df.residual(desova_0)) {
    p_lrt_desova <- NA
  } else {
    teste <- anova(desova_0, desova_1, test = "Chisq")
    p_lrt_desova <- signif(teste[2, ncol(teste)], 3)          # última coluna = valor-p
  }
  if (df.residual(quantidade_1) == df.residual(quantidade_0)) {
    p_lrt_quantidade <- NA
  } else {
    teste <- anova(quantidade_0, quantidade_1, test = "F")
    p_lrt_quantidade <- signif(teste[2, ncol(teste)], 3)
  }

  r2_mcfadden <- 1 - as.numeric(logLik(desova_1)) / as.numeric(logLik(desova_0))
  dev_expl    <- 1 - deviance(quantidade_1) / deviance(quantidade_0)

  linha <- data.frame(predictors           = nome,
                      spawning_AIC         = round(AIC(desova_1), 1),
                      spawning_R2_McFadden = round(r2_mcfadden, 3),
                      spawning_p_LRT       = p_lrt_desova,
                      amount_AIC           = round(AIC(quantidade_1), 1),
                      amount_dev_expl      = round(dev_expl, 3),
                      amount_p_LRT         = p_lrt_quantidade,
                      n_spawning_model     = nrow(d),
                      n_amount_model       = nrow(p2))
  tabela <- rbind(tabela, linha)
}
write.csv(tabela, "output/cap2a/tables/table_c2a_09_fase_floracao.csv", row.names = FALSE)
print(tabela, row.names = FALSE)


# 4. Produção primária medida em T4 (Hirche et al. 1991, Tabela 2) ---------------------
# Só há medida em 18 estações de T4. A clorofila é ESTOQUE; a produção primária
# é TAXA. Se a desova acompanha a taxa mais que o estoque, a correlação com a
# produção primária será maior. Spearman, com IC de 95% por bootstrap.
t4 <- d[!is.na(d$pp_hirche1991), ]

spearman_com_ic <- function(x, y) {
  rho <- cor(x, y, method = "spearman")

  set.seed(SEMENTE)
  replicas <- numeric(N_BOOT)
  for (i in 1:N_BOOT) {
    sorteio <- sample.int(length(x), replace = TRUE)
    replicas[i] <- suppressWarnings(cor(x[sorteio], y[sorteio], method = "spearman"))
  }
  ic <- quantile(replicas, c(0.025, 0.975), na.rm = TRUE)
  p  <- suppressWarnings(cor.test(x, y, method = "spearman", exact = FALSE))$p.value

  data.frame(rho = round(rho, 2), ci_low = round(ic[[1]], 2), ci_high = round(ic[[2]], 2), p = signif(p, 3))
}

pp <- rbind(
  data.frame(pair = "egg production vs primary production", n = nrow(t4),
             spearman_com_ic(t4$egg_production, t4$pp_hirche1991)),
  data.frame(pair = "egg production vs chlorophyll", n = nrow(t4),
             spearman_com_ic(t4$egg_production, t4$chl_integrated)),
  data.frame(pair = "primary production vs chlorophyll", n = nrow(t4),
             spearman_com_ic(t4$pp_hirche1991, t4$chl_integrated)),
  data.frame(pair = "primary production vs NO3 drawdown", n = nrow(t4),
             spearman_com_ic(t4$pp_hirche1991, t4$no3_drawdown)))
write.csv(pp, "output/cap2a/tables/table_c2a_09_producao_primaria_T4.csv", row.names = FALSE)
print(pp, row.names = FALSE)
cat("Passo 09 concluído.\n")
