# =============================================================================
# 09_fase_floracao.R  –  sazonalidade: a fase da floração explica a desova
#                        melhor que a clorofila do momento?
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_09_fase_floracao.csv
#         output/cap2a/tables/table_c2a_09_correlacoes_tempo.csv
#         output/cap2a/tables/table_c2a_09_producao_primaria_T4.csv
#
# Base: a produção de ovos responde ao alimento com cerca de 2 dias de atraso
# (Hirche 1990, p. 53), e Hirche et al. (1991, p. 489) atribuem produção baixa
# em estações com muita clorofila a escalas de tempo diferentes entre a
# floração e a maturação das gônadas. A clorofila é uma fotografia do momento;
# o consumo de nitrato (1 - nitrato superficial / nitrato de 100-300 m) mede
# quanto a floração já produziu, ou seja, em que fase sazonal a estação está.
#
# Compara os preditores com TODAS as estações (sem treino e teste), pelo AIC
# e pelo teste da razão de verossimilhança contra o modelo sem preditor:
#   ocorrência da desova: regressão logística (binomial);
#   quantidade entre as que desovam: GLM Gamma (ligação log).
# Preditores: clorofila; consumo de nitrato; os dois; dia do ano (data).
# O dia do ano é mostrado só como referência: ele está confundido com o
# transecto (cada transecto foi feito numa semana diferente).
# =============================================================================
source("R/cap2a_setup.R")
d <- dados_cap2a()

# 1. Como data, fase da floração e clorofila se relacionam ---------------------
vars <- c("day_of_year", "no3_drawdown", "lchl", "ice_cover", "s80")
cr <- cor(d[, vars], method = "spearman", use = "pairwise.complete.obs")
save_tab2(data.frame(variable = rownames(cr), round(cr, 2), row.names = NULL), "table_c2a_09_correlacoes_tempo")

# 2. Comparação dos preditores ------------------------------------------------
# AIC: menor = melhor (só entre modelos da mesma parte). R2 de McFadden
# (logística) e deviance explicada (Gamma) dizem quanto cada preditor explica.
# p_LRT: o preditor melhora o modelo sem preditor? (teste da razão de verossimilhança)
p2 <- d[d$spawn == 1, ]
forms <- list("chlorophyll (log)"           = "lchl",
              "NO3 drawdown (bloom phase)"  = "no3_drawdown",
              "chlorophyll + NO3 drawdown"  = "lchl + no3_drawdown",
              "day of year (reference)"     = "day_of_year",
              "no predictor (constant)"     = "1")
tab <- do.call(rbind, lapply(names(forms), function(nm) {
  m1 <- glm(as.formula(paste("spawn ~", forms[[nm]])), data = d, family = binomial)
  m0 <- glm(spawn ~ 1, data = d, family = binomial)
  g1 <- glm(as.formula(paste("egg_production ~", forms[[nm]])), data = p2, family = Gamma("log"),
            control = glm.control(maxit = 100))
  g0 <- glm(egg_production ~ 1, data = p2, family = Gamma("log"))
  lrt <- function(a, b, teste) if (df.residual(a) == df.residual(b)) NA else
    signif(anova(b, a, test = teste)[2, ncol(anova(b, a, test = teste))], 3)
  data.frame(predictors = nm,
             spawning_AIC = round(AIC(m1), 1),
             spawning_R2_McFadden = round(1 - as.numeric(logLik(m1)) / as.numeric(logLik(m0)), 3),
             spawning_p_LRT = lrt(m1, m0, "Chisq"),
             amount_AIC = round(AIC(g1), 1),
             amount_dev_expl = round(1 - deviance(g1) / deviance(g0), 3),
             amount_p_LRT = lrt(g1, g0, "F"),
             n_spawning_model = nrow(d), n_amount_model = nrow(p2))
}))
save_tab2(tab, "table_c2a_09_fase_floracao")
print(tab, row.names = FALSE)

# 3. Produção primária medida em T4 (Hirche et al. 1991, Tabela 2) ------------
# Só há medida em 18 estações de T4. A clorofila é estoque; a produção primária
# é taxa. Se a desova acompanha a taxa mais que o estoque, a correlação com a
# produção primária será maior. Spearman, com IC por bootstrap.
t4 <- d[!is.na(d$pp_hirche1991), ]
rho_ic <- function(x, y) {
  r <- cor(x, y, method = "spearman")
  set.seed(SEMENTE)
  b <- replicate(N_BOOT, { i <- sample.int(length(x), replace = TRUE)
                           suppressWarnings(cor(x[i], y[i], method = "spearman")) })
  q <- quantile(b, c(.025, .975), na.rm = TRUE)
  p <- suppressWarnings(cor.test(x, y, method = "spearman", exact = FALSE))$p.value
  c(rho = round(r, 2), ci_low = round(q[[1]], 2), ci_high = round(q[[2]], 2), p = signif(p, 3))
}
pp <- rbind(
  data.frame(pair = "egg production vs primary production", n = nrow(t4), t(rho_ic(t4$egg_production, t4$pp_hirche1991))),
  data.frame(pair = "egg production vs chlorophyll",        n = nrow(t4), t(rho_ic(t4$egg_production, t4$chl_integrated))),
  data.frame(pair = "primary production vs chlorophyll",    n = nrow(t4), t(rho_ic(t4$pp_hirche1991, t4$chl_integrated))),
  data.frame(pair = "primary production vs NO3 drawdown",   n = nrow(t4), t(rho_ic(t4$pp_hirche1991, t4$no3_drawdown))))
save_tab2(pp, "table_c2a_09_producao_primaria_T4")
print(pp, row.names = FALSE)
cat("Passo 09 concluído.\n")
