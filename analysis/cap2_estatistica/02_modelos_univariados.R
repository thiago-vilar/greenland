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

# Figura: qual modelo prevê melhor? -----------------------------------------
# Erro de previsão LOO de cada modelo, nas duas escalas. Barras horizontais
# ordenadas; cor = família do modelo; o melhor de cada escala em destaque.
fam <- function(nm) ifelse(grepl("^Linear", nm), "Linear (ovos)",
                    ifelse(grepl("Tweedie", nm), "GLM Tweedie (ovos)",
                    ifelse(grepl("^Log-|^Robust", nm), "Linear em log(ovos)", "Não linear, saturante (ovos)")))
curto <- c("Linear: EPR ~ Chl" = "Linear, Chl", "Linear: EPR ~ log Chl" = "Linear, log Chl",
           "Log-linear: log EPR ~ Chl" = "log ovos ~ Chl", "Log-log: log EPR ~ log Chl" = "log ovos ~ log Chl",
           "Robust MM: log EPR ~ log Chl" = "log ovos ~ log Chl, robusto", "Michaelis-Menten (Runge 1985)" = "Michaelis-Menten",
           "Ivlev (Melle et al. 2014)" = "Ivlev", "Holling type III (Moller et al. 2016)" = "Holling tipo III",
           "Logistic in log Chl (free slope)" = "Logística (log Chl)", "Tweedie GLM: EPR ~ log Chl" = "GLM Tweedie, log Chl")
COL_FAM <- c("Linear (ovos)" = "#999999", "Linear em log(ovos)" = "#56B4E9",
             "Não linear, saturante (ovos)" = "#D55E00", "GLM Tweedie (ovos)" = "#009E73")
painel <- function(col, titulo, xlab) {
  t2 <- tab[!is.na(tab[[col]]), ]
  t2$lab <- curto[t2$model]; t2$fam <- fam(t2$model); t2$val <- t2[[col]]
  t2$lab <- factor(t2$lab, levels = t2$lab[order(-t2$val)])
  t2$best <- t2$val == min(t2$val)
  ggplot(t2, aes(val, lab, fill = fam)) +
    geom_col(width = 0.65, aes(alpha = best)) +
    geom_text(aes(label = sprintf("%.2f", val)), hjust = -0.15, size = 2.7) +
    scale_alpha_manual(values = c(`TRUE` = 1, `FALSE` = 0.55), guide = "none") +
    scale_fill_manual(values = COL_FAM, name = "Família do modelo") +
    scale_x_continuous(expand = expansion(mult = c(0, 0.18))) +
    labs(x = xlab, y = NULL, title = titulo)
}
pa <- painel("LOO_RMSE_eggs", "a) Erro em ovos: as curvas saturantes preveem melhor",
             expression("Erro de previsão (ovos fêmea"^-1~dia^-1*"); menor = melhor"))
pb <- painel("LOO_RMSE_log", "b) Erro em escala log: log-log só é melhor para estações quase sem ovos",
             "Erro de previsão em log(ovos + c); menor = melhor")
fig <- (pa / pb) + plot_layout(guides = "collect") &
  theme(legend.position = "bottom", plot.title = element_text(size = 9.5),
        axis.title = element_text(size = 8.5)) &
  guides(fill = guide_legend(nrow = 2))
fig <- fig + plot_annotation(
  title = "Melhor modelo univariado: Holling tipo III (saturante) na clorofila",
  caption = paste("Cada barra: raiz do erro quadrático médio ao prever cada estação com o modelo ajustado nas outras 47 (validação deixando uma de fora).",
                  "Modelos com resposta em log voltam para ovos por exp(previsão) - c. A logística de inclinação livre erra 0,03 a menos que",
                  "Holling III em ovos, mas falhou em um ajuste da validação; por isso Holling III (2 parâmetros) é o preferido. Tabela completa:",
                  "table_c2_02_univariados.\n", SOURCE_NOTE))
save_fig2(fig, "fig_c2_02_food_response_models", height = 7.2)
cat("Passo 02 concluído.\n")
