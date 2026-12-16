# =============================================================================
# 03_modelos_multivariados.R  –  melhor modelo com várias variáveis e
#                                 importância de cada variável
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_03_comparacao.csv    (14 modelos, AIC e R2)
#         output/cap2a/tables/table_c2a_03_uma_variavel.csv  (cada variável sozinha)
#         output/cap2a/tables/table_c2a_03_shapley.csv       (partição do R2)
#         output/cap2a/tables/table_c2a_03_coeficientes.csv  (melhor modelo, robusto)
#         output/cap2a/tables/table_c2a_03_moran.csv         (I de Moran dos resíduos)
#         output/cap2a/figures/fig_c2a_03_variable_importance.png
#
# O QUE FAZ : avalia o efeito CONJUNTO das variáveis sobre a produção de ovos:
#             compara 14 modelos com várias variáveis, mede quanto cada variável
#             explica e estima o efeito de cada uma no melhor modelo.
# POR QUÊ   : as variáveis ambientais andam juntas (onde há gelo, a água é fria e
#             menos salina). Só um modelo conjunto separa o efeito de cada uma.
# COMO      : todas as estações, sem treino e teste. Modelos com resposta
#             log(EPR + c) são comparados pelo AIC (lm e GAM); os de resposta em
#             ovos (Tweedie, Holling III) entram pela variância explicada, como
#             referência. A importância de cada variável é medida pela partição
#             de Shapley do R2, e os coeficientes do melhor modelo por regressão
#             robusta (pouco sensível a estações extremas), com intervalo de
#             confiança por bootstrap.
# n = 47 (a estação 105 não tem CTD, portanto não tem salinidade nem massa d'água).
# =============================================================================
source("R/cap2a_setup.R")
d  <- dados_cap2a()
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
# AIC: lm e GAM (gaussianos, resposta em log) são comparáveis entre si. O robusto
# (MM) não tem verossimilhança, e os modelos em ovos usam outra resposta ou outra
# distribuição: ficam sem AIC no ranking e entram pelo R2 (ou deviance explicada).
compara <- function(lista, log_resp) do.call(rbind, lapply(names(lista), function(nm) {
  m <- suppressWarnings(lista[[nm]](s))
  data.frame(model = nm, response_scale = ifelse(log_resp, "log(EPR + c)", "EPR"),
             R2_or_dev_expl = round(ajuste_r2(m), 3),
             AIC = if (log_resp && !inherits(m, "lmrob")) round(AIC(m), 1) else NA,
             R2_eggs = round(r2_ovos(s$E, prev(m, s, log_resp)), 3))
}))
tab <- rbind(compara(em_log, TRUE), compara(em_ovos, FALSE))
tab$delta_AIC <- round(tab$AIC - min(tab$AIC, na.rm = TRUE), 1)
tab$akaike_weight <- NA
tab$akaike_weight[!is.na(tab$AIC)] <- round(pesos_aic(tab$AIC[!is.na(tab$AIC)]), 3)
tab <- tab[order(is.na(tab$AIC), tab$delta_AIC, -tab$R2_or_dev_expl), ]
save_tab2(tab, "table_c2a_03_comparacao")
print(tab, row.names = FALSE)

# 2. Cada variável sozinha ----------------------------------------------------
vars <- c(Chlorophyll = "lchl", Temperature = "temp_mean", Salinity = "s80",
          `Ice cover` = "ice_cover", `NO3 drawdown` = "no3_drawdown", `Water mass` = "water_mass",
          Transect = "transect")
# Para cada variável: R2 do modelo log(EPR + c) ~ variável, AIC e o valor-p do
# teste F (a variável explica mais que a média sozinha?).
uma <- do.call(rbind, lapply(names(vars), function(v) {
  m  <- lm(as.formula(paste("y ~", vars[v])), s)
  fs <- summary(m)$fstatistic
  data.frame(variable = v, R2_log = round(summary(m)$r.squared, 3), AIC = round(AIC(m), 1),
             p_F = signif(pf(fs[1], fs[2], fs[3], lower.tail = FALSE), 3))
}))
save_tab2(uma[order(-uma$R2_log), ], "table_c2a_03_uma_variavel")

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
save_tab2(sh, "table_c2a_03_shapley")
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
save_tab2(coefs, "table_c2a_03_coeficientes")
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
save_tab2(mor, "table_c2a_03_moran")
print(mor, row.names = FALSE)

# 5. Figura: melhor modelo, efeito de cada variável e partição do R2 --------
# a) diferença de AIC dos modelos com resposta em log (0 = melhor), por tipo;
# b) efeito padronizado (+1 desvio-padrão da variável) no melhor modelo
#    robusto, com IC 95% do bootstrap robusto: sinal e tamanho do efeito;
# c) partição de Shapley do R2 do modelo com as cinco variáveis.
tipo <- function(nm) ifelse(grepl("^Robust", nm), "Linear robusto", ifelse(grepl("^Linear", nm), "Linear",
                     ifelse(grepl("^GAM", nm), "GAM", ifelse(grepl("Tweedie", nm), "Tweedie", "Holling III"))))
COL_TIPO <- c("Linear" = "#999999", "Linear robusto" = "#0072B2", "GAM" = "#CC79A7",
              "Tweedie" = "#009E73", "Holling III" = "#D55E00")
t3 <- tab[!is.na(tab$AIC), ]; t3$tipo <- tipo(t3$model)
t3$lab <- gsub("^(Linear|Robust MM|GAM|Tweedie GAM|Tweedie GLM): ", "", t3$model)
t3$lab <- gsub("salinity", "salinidade", gsub("temp", "temperatura", gsub("ice", "gelo", gsub("water mass", "massa d'água", gsub("transect", "transecto", gsub(" by ", " por ", t3$lab))))))
t3$lab <- gsub("lchl", "log(Chl)", t3$lab)
t3$lab <- paste0(t3$lab, ifelse(duplicated(t3$lab) | duplicated(t3$lab, fromLast = TRUE), paste0(" [", t3$tipo, "]"), ""))
t3$lab <- factor(t3$lab, levels = t3$lab[order(-t3$delta_AIC)])
pa <- ggplot(t3, aes(delta_AIC, lab, colour = tipo)) +
  annotate("rect", xmin = -Inf, xmax = 2, ymin = -Inf, ymax = Inf, fill = "#009E73", alpha = 0.08) +
  geom_segment(aes(x = 0, xend = delta_AIC, yend = lab), linewidth = 0.5) +
  geom_point(size = 2.2) +
  geom_text(aes(label = paste0(formatC(delta_AIC, format = "f", digits = 1, decimal.mark = ","), "  (R² = ",
                               formatC(R2_or_dev_expl, format = "f", digits = 2, decimal.mark = ","), ")")),
            hjust = -0.15, size = 2.5, show.legend = FALSE) +
  scale_colour_manual(values = COL_TIPO, name = NULL) +
  scale_x_continuous(expand = expansion(mult = c(0.02, 0.35))) +
  labs(x = "Diferença de AIC para o melhor modelo (0 = melhor; faixa verde: até 2, empate)", y = NULL,
       title = "a) Três modelos empatados (diferença de AIC < 2)") +
  theme(legend.position = "bottom", axis.text.y = element_text(size = 7))
sdy <- sd(s$y)
ef <- coefs[coefs$term != "(Intercept)", ]
esc <- c(lchl = sd(s$lchl), s80 = sd(s$s80), ice_cover = sd(s$ice_cover)) / sdy
ef$var <- c(lchl = "Clorofila (log)", s80 = "Salinidade 0-80 m", ice_cover = "Cobertura de gelo")[ef$term]
ef$est <- ef$estimate * esc[ef$term]; ef$lo <- ef$frb_low * esc[ef$term]; ef$hi <- ef$frb_high * esc[ef$term]
ef$var <- factor(ef$var, levels = ef$var[order(ef$est)])
pb <- ggplot(ef, aes(est, var)) +
  geom_vline(xintercept = 0, colour = "grey50") +
  geom_errorbar(aes(xmin = lo, xmax = hi), width = 0.2, orientation = "y") +
  geom_point(size = 2.4, colour = "#0072B2") +
  geom_text(aes(label = sprintf("%+.2f", est)), vjust = -0.9, size = 2.7) +
  labs(x = "Efeito por +1 DP (em DP de log ovos)", y = NULL,
       title = "b) Efeitos: todos positivos")
sh$variable <- c(Salinity = "Salinidade", Chlorophyll = "Clorofila", Transect = "Transecto", Temperature = "Temperatura", `Ice cover` = "Cobertura de gelo")[as.character(sh$variable)]
sh$variable <- factor(sh$variable, levels = rev(sh$variable))
pc <- ggplot(sh, aes(share_pct, variable)) +
  geom_col(fill = "grey55", width = 0.6) +
  geom_text(aes(label = paste0(share_pct, "%")), hjust = -0.15, size = 2.7) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.3))) +
  labs(x = "Parcela da variância explicada (%)", y = NULL,
       title = "c) Parcela do R²")
fig <- pa / (pb | pc) + plot_layout(heights = c(1.25, 1)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
fig <- fig + plot_annotation(
  caption = paste("a) Modelos com resposta log(ovos + c), ajustados com todas as estações (n = 47) e comparados pelo AIC; entre parênteses,",
                  "a variância explicada. Os modelos em ovos (Tweedie, Holling III) e o robusto estão na tabela table_c2a_03_comparacao.",
                  "b) Regressão robusta MM log(ovos + c) ~ log(Chl) + salinidade + gelo; barras: intervalo de 95% do bootstrap robusto rápido",
                  "(table_c2a_03_coeficientes). c) Partição de Shapley do R² de log(ovos + c) ~ log(Chl) + temperatura + salinidade",
                  "+ gelo + transecto (table_c2a_03_shapley).\n", SOURCE_NOTE))
save_fig2(fig, "fig_c2a_03_variable_importance", height = 7.4)
cat("Passo 03 concluído.\n")
