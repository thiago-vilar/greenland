# =============================================================================
# 02_modelos_univariados.R  –  qual o melhor modelo de ovos x clorofila?
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2/tabela_analise.csv
# SAI   : output/cap2/tables/table_c2_02_univariados.csv
#         output/cap2/figures/fig_c2_02_food_response_models.png
#
# Compara 10 formas de relacionar a produção de ovos (EPR) com a clorofila
# integrada (n = 48). Critério: erro de previsão deixando uma estação de fora
# (LOO), em duas escalas:
#   - escala de ovos (ovos fêmea-1 d-1): o que se quer prever;
#   - escala log, log(EPR + c): onde ficam as estações de produção quase nula.
# Modelos com resposta em log voltam para a escala de ovos pela mediana,
# exp(previsão) - c. O AIC não é comparado entre escalas diferentes.
# =============================================================================
source("R/cap2_setup.R")
d  <- dados_cap2()
cc <- d$c_log[1]
d$E <- d$egg_production; d$chl <- d$chl_integrated

# Cada modelo: como ajustar, e se a resposta está em log (TRUE) ou em ovos (FALSE)
modelos <- list(
  "Linear: EPR ~ Chl"                   = list(f = function(D) lm(E ~ chl, D), log = FALSE),
  "Linear: EPR ~ log Chl"               = list(f = function(D) lm(E ~ lchl, D), log = FALSE),
  "Log-linear: log EPR ~ Chl"           = list(f = function(D) lm(y ~ chl, D), log = TRUE),
  "Log-log: log EPR ~ log Chl"          = list(f = function(D) lm(y ~ lchl, D), log = TRUE),
  "Robust MM: log EPR ~ log Chl"        = list(f = function(D) lmrob(y ~ lchl, D, control = CTRL_MM), log = TRUE),
  "Michaelis-Menten (Runge 1985)"       = list(f = function(D) nls(E ~ Em * chl / (K + chl), D, start = list(Em = 7, K = 30)), log = FALSE),
  "Ivlev (Melle et al. 2014)"           = list(f = function(D) nls(E ~ a * (1 - exp(-b * chl)), D, start = list(a = 6, b = 0.03)), log = FALSE),
  "Holling type III (Moller et al. 2016)" = list(f = function(D) nls(E ~ Em * chl^2 / (K^2 + chl^2), D, start = list(Em = 6, K = 20)), log = FALSE),
  "Logistic in log Chl (free slope)"    = list(f = function(D) nls(E ~ Em / (1 + exp(-(lchl - x0) / s)), D,
                                                 start = list(Em = 5, x0 = log(20), s = 0.5), control = nls.control(maxiter = 500)), log = FALSE),
  # GLM Tweedie (ligação log) ajustado pelo mgcv, que estima o índice de potência p
  "Tweedie GLM: EPR ~ log Chl"          = list(f = function(D) gam(E ~ lchl, data = D, family = tw(), method = "REML"), log = FALSE))

prev_ovos <- function(m, nova, em_log) {
  p <- if (inherits(m, c("glm", "gam"))) predict(m, nova, type = "response") else predict(m, nova)
  p <- as.numeric(p)
  pmax(if (em_log) exp(p) - cc else p, 0)
}

tab <- do.call(rbind, lapply(names(modelos), function(nm) {
  mo  <- modelos[[nm]]
  fit <- mo$f(d)
  loo <- loo_pred(d, mo$f, function(m, nova) prev_ovos(m, nova, mo$log))
  aic <- if (inherits(fit, c("lmrob", "gam"))) NA else AIC(fit)
  data.frame(model = nm, response_scale = ifelse(mo$log, "log(EPR + c)", "EPR"),
             n_par = length(coef(fit)),
             AIC_within_scale = round(aic, 1),
             LOO_RMSE_eggs = round(sqrt(mean((d$E - loo)^2, na.rm = TRUE)), 2),
             LOO_MAE_eggs  = round(mean(abs(d$E - loo), na.rm = TRUE), 2),
             LOO_RMSE_log  = round(sqrt(mean((d$y - log(loo + cc))^2, na.rm = TRUE)), 2),
             LOO_failed = sum(is.na(loo)))
}))
tab <- tab[order(tab$LOO_RMSE_eggs), ]
save_tab2(tab, "table_c2_02_univariados")
print(tab, row.names = FALSE)

# Diagnóstico simples dos resíduos: normalidade na escala de ovos e na escala log
cat("Shapiro-Wilk dos resíduos: EPR ~ Chl p =", signif(shapiro.test(resid(lm(E ~ chl, d)))$p.value, 3),
    "| log-log p =", signif(shapiro.test(resid(lm(y ~ lchl, d)))$p.value, 3), "\n")

# Figura: dados e as quatro curvas principais --------------------------------
grade <- data.frame(chl = exp(seq(log(min(d$chl)), log(max(d$chl)), length.out = 200)))
grade$lchl <- log(grade$chl)
curvas <- do.call(rbind, lapply(c("Linear: EPR ~ Chl", "Michaelis-Menten (Runge 1985)",
                                  "Ivlev (Melle et al. 2014)", "Holling type III (Moller et al. 2016)"), function(nm)
  data.frame(model = nm, chl = grade$chl, E = prev_ovos(modelos[[nm]]$f(d), grade, FALSE))))
fig <- ggplot(d, aes(chl, E)) +
  geom_point(aes(colour = transect), size = 1.8) +
  geom_line(data = curvas, aes(linetype = model), linewidth = 0.6) +
  scale_x_log10() +
  scale_colour_manual(values = COL_TRANSECT) +
  scale_linetype_manual(values = c("Holling type III (Moller et al. 2016)" = "solid",
                                   "Ivlev (Melle et al. 2014)" = "dotted",
                                   "Michaelis-Menten (Runge 1985)" = "longdash",
                                   "Linear: EPR ~ Chl" = "dotdash")) +
  labs(x = expression("Integrated chlorophyll a (mg m"^-2*", log scale)"),
       y = expression("Egg production (eggs female"^-1~d^-1*")"),
       colour = "Transect", linetype = "Model",
       title = "Egg production against food: four candidate curves",
       caption = paste("Curves fitted by least squares to all 48 stations; model comparison by leave-one-out error in table_c2_02.\n",
                       SOURCE_NOTE))
save_fig2(fig, "fig_c2_02_food_response_models", height = 4.6)
cat("Passo 02 concluído.\n")
