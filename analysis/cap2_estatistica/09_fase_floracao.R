# =============================================================================
# 09_fase_floracao.R  –  sazonalidade: a fase da floração explica a desova
#                        melhor que a clorofila do momento?
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2/tabela_analise.csv
# SAI   : output/cap2/tables/table_c2_09_fase_floracao.csv
#         output/cap2/tables/table_c2_09_correlacoes_tempo.csv
#         output/cap2/tables/table_c2_09_producao_primaria_T4.csv
#
# Base: a produção de ovos responde ao alimento com cerca de 2 dias de atraso
# (Hirche 1990, p. 53), e Hirche et al. (1991, p. 489) atribuem produção baixa
# em estações com muita clorofila a escalas de tempo diferentes entre a
# floração e a maturação das gônadas. A clorofila é uma fotografia do momento;
# o consumo de nitrato (1 - nitrato superficial / nitrato de 100-300 m) mede
# quanto a floração já produziu, ou seja, em que fase sazonal a estação está.
#
# Compara, pelo erro de previsão deixando uma estação de fora (LOO):
#   ocorrência da desova (Firth): log-perda média (quanto menor, melhor);
#   quantidade entre as que desovam (Gamma): RMSE em ovos fêmea-1 d-1.
# Preditores: clorofila; consumo de nitrato; os dois; dia do ano (data).
# O dia do ano é mostrado só como referência: ele está confundido com o
# transecto (cada transecto foi feito numa semana diferente).
# =============================================================================
source("R/cap2_setup.R")
d <- dados_cap2()

# 1. Como data, fase da floração e clorofila se relacionam ---------------------
vars <- c("day_of_year", "no3_drawdown", "lchl", "ice_cover", "s80")
cr <- cor(d[, vars], method = "spearman", use = "pairwise.complete.obs")
save_tab2(data.frame(variable = rownames(cr), round(cr, 2), row.names = NULL), "table_c2_09_correlacoes_tempo")

# 2. Comparação dos preditores ------------------------------------------------
logperda <- function(f) {
  p <- loo_pred(d, function(D) logistf::logistf(f, data = D, control = CTRL_FIRTH, plcontrol = CTRL_FIRTH_PL),
                function(m, nova) plogis(sum(coef(m) * model.matrix(f, nova)[1, ])))
  p <- pmin(pmax(p, 1e-6), 1 - 1e-6)
  -mean(d$spawn * log(p) + (1 - d$spawn) * log(1 - p), na.rm = TRUE)
}
p2 <- d[d$spawn == 1, ]
rmse_qtd <- function(f) {
  pr <- vapply(seq_len(nrow(p2)), function(i) {
    m <- glm(f, data = p2[-i, ], family = Gamma("log"), control = glm.control(maxit = 100))
    as.numeric(predict(m, p2[i, , drop = FALSE], type = "response"))
  }, numeric(1))
  sqrt(mean((p2$egg_production - pr)^2))
}
forms <- list("chlorophyll (log)"           = ~ lchl,
              "NO3 drawdown (bloom phase)"  = ~ no3_drawdown,
              "chlorophyll + NO3 drawdown"  = ~ lchl + no3_drawdown,
              "day of year (reference)"     = ~ day_of_year)
tab <- do.call(rbind, lapply(names(forms), function(nm) {
  rhs <- deparse(forms[[nm]][[2]])
  data.frame(predictors = nm,
             spawning_LOO_logloss = round(logperda(as.formula(paste("spawn ~", rhs))), 3),
             amount_LOO_RMSE_eggs = round(rmse_qtd(as.formula(paste("egg_production ~", rhs))), 2),
             n_spawning_model = nrow(d), n_amount_model = nrow(p2))
}))
tab <- rbind(tab, data.frame(predictors = "no predictor (constant)",
  spawning_LOO_logloss = round(-mean(d$spawn * log(mean(d$spawn)) + (1 - d$spawn) * log(1 - mean(d$spawn))), 3),
  amount_LOO_RMSE_eggs = round(sqrt(mean((p2$egg_production - mean(p2$egg_production))^2)), 2),
  n_spawning_model = nrow(d), n_amount_model = nrow(p2)))
save_tab2(tab, "table_c2_09_fase_floracao")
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
save_tab2(pp, "table_c2_09_producao_primaria_T4")
print(pp, row.names = FALSE)
cat("Passo 09 concluído.\n")
