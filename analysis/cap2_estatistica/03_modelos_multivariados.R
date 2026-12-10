# =============================================================================
# 03_modelos_multivariados.R  –  melhor modelo com várias variáveis e
#                                 importância de cada variável
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2/tabela_analise.csv
# SAI   : output/cap2/tables/table_c2_03_comparacao.csv    (14 modelos, erro LOO)
#         output/cap2/tables/table_c2_03_uma_variavel.csv  (cada variável sozinha)
#         output/cap2/tables/table_c2_03_shapley.csv       (partição do R2)
#         output/cap2/tables/table_c2_03_coeficientes.csv  (melhor modelo, robusto)
#         output/cap2/tables/table_c2_03_moran.csv         (I de Moran dos resíduos)
#         output/cap2/figures/fig_c2_03_variable_importance.png
#
# n = 47 (a estação 105 não tem CTD, portanto não tem salinidade nem massa d'água).
# Critério de comparação: erro LOO nas duas escalas, como no passo 02.
# =============================================================================
source("R/cap2_setup.R")
d  <- dados_cap2()
s  <- d[!is.na(d$s80), ]
cc <- s$c_log[1]
s$E <- s$egg_production; s$chl <- s$chl_integrated

# 1. Modelos candidatos -------------------------------------------------------
em_log <- list(   # resposta log(EPR + c)
  "Linear: lchl + temp + ice"              = function(D) lm(y ~ lchl + temp_mean + ice_cover, D),
  "Linear: lchl + temp + ice + transect"   = function(D) lm(y ~ lchl + temp_mean + ice_cover + transect, D),
  "Linear: lchl + salinity + ice"          = function(D) lm(y ~ lchl + s80 + ice_cover, D),
  "Linear: lchl + temp + salinity + ice"   = function(D) lm(y ~ lchl + temp_mean + s80 + ice_cover, D),
  "Linear: lchl x water mass + ice"        = function(D) lm(y ~ lchl * water_mass + ice_cover, D),
  "Robust MM: lchl + salinity + ice"       = function(D) lmrob(y ~ lchl + s80 + ice_cover, D, control = CTRL_MM),
  "GAM: s(lchl) + s(temp) + ice"           = function(D) gam(y ~ s(lchl, k = 5) + s(temp_mean, k = 5) + ice_cover, data = D, method = "REML"),
  "GAM: s(lchl) + s(salinity) + ice"       = function(D) gam(y ~ s(lchl, k = 5) + s(s80, k = 5) + ice_cover, data = D, method = "REML"),
  "GAM: s(lchl, by water mass) + ice"      = function(D) gam(y ~ water_mass + s(lchl, by = water_mass, k = 5) + ice_cover, data = D, method = "REML"))
em_ovos <- list(  # resposta em ovos fêmea-1 d-1
  "Tweedie GLM: lchl + temp + ice"         = function(D) gam(E ~ lchl + temp_mean + ice_cover, data = D, family = tw(), method = "REML"),
  "Tweedie GAM: s(lchl) + s(temp) + ice"   = function(D) gam(E ~ s(lchl, k = 5) + s(temp_mean, k = 5) + ice_cover, data = D, family = tw(), method = "REML"),
  "Tweedie GAM: s(lchl) + s(salinity) + ice" = function(D) gam(E ~ s(lchl, k = 5) + s(s80, k = 5) + ice_cover, data = D, family = tw(), method = "REML"),
  "Holling III, Emax by water mass"        = function(D) nls(E ~ ifelse(water_mass == "polar", Ep, En) * chl^2 / (K^2 + chl^2), D, start = list(Ep = 3, En = 6, K = 20)),
  "Holling III, Emax = exp(a + b temp)"    = function(D) nls(E ~ exp(a + b * temp_mean) * chl^2 / (K^2 + chl^2), D, start = list(a = log(4), b = 0.2, K = 20)))

prev <- function(m, nova, log_resp) {
  p <- as.numeric(if (inherits(m, c("glm", "gam")) && !log_resp) predict(m, nova, type = "response") else predict(m, nova))
  pmax(if (log_resp) exp(p) - cc else p, 0)
}
ajuste_r2 <- function(m) {
  if (inherits(m, "gam")) return(summary(m)$dev.expl)
  if (inherits(m, "nls")) return(1 - sum(resid(m)^2) / sum((s$E - mean(s$E))^2))
  summary(m)$r.squared
}
compara <- function(lista, log_resp) do.call(rbind, lapply(names(lista), function(nm) {
  f <- lista[[nm]]; m <- suppressWarnings(f(s))
  loo <- loo_pred(s, f, function(mm, nova) prev(mm, nova, log_resp))
  data.frame(model = nm, response_scale = ifelse(log_resp, "log(EPR + c)", "EPR"),
             R2_or_dev_expl = round(ajuste_r2(m), 3),
             AIC_within_scale = if (inherits(m, c("lm", "nls")) && !inherits(m, "lmrob")) round(AIC(m), 1) else NA,
             LOO_RMSE_log  = round(sqrt(mean((s$y - log(loo + cc))^2, na.rm = TRUE)), 2),
             LOO_RMSE_eggs = round(sqrt(mean((s$E - loo)^2, na.rm = TRUE)), 2),
             LOO_MAE_eggs  = round(mean(abs(s$E - loo), na.rm = TRUE), 2),
             LOO_failed = sum(is.na(loo)))
}))
tab <- rbind(compara(em_log, TRUE), compara(em_ovos, FALSE))
save_tab2(tab, "table_c2_03_comparacao")
print(tab[order(tab$LOO_RMSE_log), ], row.names = FALSE)

# 2. Cada variável sozinha ----------------------------------------------------
vars <- c(Chlorophyll = "lchl", Temperature = "temp_mean", Salinity = "s80",
          `Ice cover` = "ice_cover", `NO3 drawdown` = "no3_drawdown", `Water mass` = "water_mass",
          Transect = "transect")
uma <- do.call(rbind, lapply(names(vars), function(v) {
  f  <- function(D) lm(as.formula(paste("y ~", vars[v])), D)
  loo <- loo_pred(s, f, function(m, nova) predict(m, nova))
  data.frame(variable = v, R2_log = round(summary(f(s))$r.squared, 3),
             LOO_RMSE_log = round(sqrt(mean((s$y - loo)^2)), 2))
}))
save_tab2(uma[order(-uma$R2_log), ], "table_c2_03_uma_variavel")

# 3. Partição de Shapley do R2 (escala log) ----------------------------------
# Cada variável recebe a média do ganho de R2 que traz, sobre todas as ordens
# possíveis de entrada no modelo. Divide de forma justa a parte compartilhada.
P   <- c("lchl", "temp_mean", "s80", "ice_cover", "transect")
lab <- c("Chlorophyll", "Temperature", "Salinity", "Ice cover", "Transect")
chave <- function(S) paste0("k:", paste(sort(S), collapse = "|"))
subconj <- unlist(lapply(0:length(P), function(k) combn(P, k, simplify = FALSE)), recursive = FALSE)
R2 <- setNames(vapply(subconj, function(S) if (!length(S)) 0 else
        summary(lm(as.formula(paste("y ~", paste(S, collapse = "+"))), s))$r.squared, 0),
        vapply(subconj, chave, ""))
k <- length(P)
shap <- vapply(P, function(p) {
  outros <- setdiff(P, p)
  sum(vapply(unlist(lapply(0:(k - 1), function(m) combn(outros, m, simplify = FALSE)), recursive = FALSE), function(S)
    factorial(length(S)) * factorial(k - length(S) - 1) / factorial(k) * (R2[chave(c(S, p))] - R2[chave(S)]), 0))
}, 0)
sh <- data.frame(variable = lab, shapley_R2 = round(shap, 3), share_pct = round(100 * shap / sum(shap), 1))
sh <- sh[order(-sh$shapley_R2), ]
save_tab2(sh, "table_c2_03_shapley")
cat("R2 total (5 variáveis) =", round(R2[chave(P)], 3), "\n"); print(sh, row.names = FALSE)

# 4. Coeficientes do melhor modelo simples, com estimador robusto -------------
# lmrob (MM, KS2014): Wald de Koller & Stahel (2011) e IC por bootstrap robusto
# rápido (Salibián-Barrera & Zamar 2002), estratificado por massa d'água.
mm <- lmrob(y ~ lchl + s80 + ice_cover, data = s, control = CTRL_MM)
cf <- summary(mm)$coefficients
frb <- frb_lmrob(mm, estrato = s$water_mass)
padr <- coef(lmrob(scale(y) ~ scale(lchl) + scale(s80) + scale(ice_cover), data = s, control = CTRL_MM))[-1]
coefs <- data.frame(term = rownames(cf), estimate = round(cf[, 1], 3), se = round(cf[, 2], 3),
                    p_wald = signif(cf[, 4], 3), frb_low = round(frb$frb_low, 3), frb_high = round(frb$frb_high, 3),
                    standardized = round(c(NA, padr), 2), row.names = NULL)
save_tab2(coefs, "table_c2_03_coeficientes")
print(coefs, row.names = FALSE)

# 4b. Autocorrelação espacial dos resíduos (I de Moran) -----------------------
# Estações vizinhas no mesmo transecto podem ter resíduos parecidos, o que
# tornaria os valores-p otimistas. Pesos = 1 / distância ao longo do transecto
# (dist_km), só entre estações do mesmo transecto (peso 0 entre transectos).
moran <- function(res, D) {
  w <- outer(seq_len(nrow(D)), seq_len(nrow(D)), Vectorize(function(i, j)
    if (i != j && D$transect[i] == D$transect[j]) 1 / max(abs(D$dist_km[i] - D$dist_km[j]), 1) else 0))
  r <- ape::Moran.I(res, w)
  data.frame(observed_I = round(r$observed, 3), expected_I = round(r$expected, 3),
             p_two_sided = signif(r$p.value, 3))
}
mor <- rbind(cbind(model = "robust MM: log(EPR + c) ~ log(Chl) + salinity + ice", n = nrow(s), moran(residuals(mm), s)),
             cbind(model = "OLS: log(EPR + c) ~ log(Chl) + salinity + ice", n = nrow(s),
                   moran(residuals(lm(y ~ lchl + s80 + ice_cover, data = s)), s)))
save_tab2(mor, "table_c2_03_moran")
print(mor, row.names = FALSE)

# 5. Figura: partição do R2 ---------------------------------------------------
sh$variable <- factor(sh$variable, levels = rev(sh$variable))
fig <- ggplot(sh, aes(share_pct, variable)) +
  geom_col(fill = "grey55", width = 0.6) +
  geom_text(aes(label = paste0(share_pct, "%")), hjust = -0.15, size = 3) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.15))) +
  labs(x = "Share of explained variance (%)", y = NULL,
       title = "Which variable explains egg production",
       caption = paste0("Shapley decomposition of R2 = ", round(R2[chave(P)], 2),
                        " for log(EPR + c) ~ log(Chl a) + temperature + salinity + ice + transect (n = 47).\n",
                        SOURCE_NOTE))
save_fig2(fig, "fig_c2_03_variable_importance", height = 3.2)
cat("Passo 03 concluído.\n")
