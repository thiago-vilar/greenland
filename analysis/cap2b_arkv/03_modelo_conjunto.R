# =============================================================================
# 03_modelo_conjunto.R  –  Capítulo 2b, passo 3: as três variáveis juntas
# -----------------------------------------------------------------------------
# O QUE FAZ : ajusta UM modelo com as três variáveis ao mesmo tempo e testa a
#             hipótese do capítulo:
#               H1  mais alimento (clorofila) -> mais ovos;
#               H2  água mais quente -> mais ovos;
#               H3  mais gelo -> menos ovos;
#               e o alimento é o fator que mais explica a produção de ovos.
# POR QUÊ   : as variáveis explicativas não são independentes: onde há gelo, a
#             água é mais fria. Na análise de uma variável por vez (passo 2), o
#             efeito do gelo pode ser, na verdade, o da temperatura, ou o
#             contrário. O modelo conjunto estima o efeito de cada variável com
#             as outras duas mantidas constantes (efeito "parcial").
# COMO      : regressão linear múltipla, com todas as 48 estações:
#                 log(ovos + c) = b0 + b1·log(clorofila) + b2·temperatura + b3·gelo + erro
#   - coeficientes com IC 95% (teoria normal) e, para conferir, IC por bootstrap
#     (sorteio das estações com reposição, N_BOOT vezes);
#   - coeficientes padronizados: efeito de +1 desvio-padrão de cada variável,
#     em desvios-padrão de log(ovos); servem para comparar variáveis com
#     unidades diferentes;
#   - teste F de cada variável (ela melhora o modelo que já tem as outras duas?);
#   - partição de Shapley do R2: divide a variância explicada entre as três
#     variáveis, inclusive a parte que elas compartilham;
#   - colinearidade (VIF: acima de 5 seria preocupante);
#   - interações (o efeito do alimento depende da temperatura ou do gelo?).
#     A interação alimento x temperatura foi significativa; por não estar na
#     hipótese inicial, ela é tratada como resultado EXPLORATÓRIO (seção 5b),
#     com testes de robustez;
#   - diagnóstico dos resíduos (normalidade, variância constante, estações
#     influentes) e sensibilidade à constante c do log.
#   Os três testes de hipótese são corrigidos por Holm (comparações múltiplas).
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap2b/tables/table_c2b_03_coeficientes.csv
#             output/cap2b/tables/table_c2b_03_testes.csv
#             output/cap2b/tables/table_c2b_03_shapley.csv
#             output/cap2b/tables/table_c2b_03_sensibilidade_c.csv
#             output/cap2b/tables/table_c2b_03_hipoteses.csv
#             output/cap2b/tables/table_c2b_03_interacao.csv
#             output/cap2b/figures/fig_c2b_03_modelo_conjunto.png
#             output/cap2b/figures/fig_c2b_04_diagnostico.png
#             output/cap2b/figures/fig_c2b_05_interacao.png
# =============================================================================
source("R/cap2b_setup.R")
d  <- arkv()
cc <- attr(d, "c_log")
V  <- names(NOMES)                                  # lchl, temp_mean, ice_cover
FORM <- y ~ lchl + temp_mean + ice_cover

# 1. O modelo conjunto ---------------------------------------------------------------
m  <- lm(FORM, data = d)
print(summary(m))

# Bootstrap dos coeficientes: sorteia as 48 estações com reposição e reajusta.
set.seed(SEMENTE)
boot <- t(replicate(N_BOOT, coef(lm(FORM, data = d[sample.int(nrow(d), replace = TRUE), ]))))
# Coeficientes padronizados: o mesmo modelo com todas as variáveis em escala z
mz <- lm(scale(y) ~ scale(lchl) + scale(temp_mean) + scale(ice_cover), data = d)
cz <- confint(mz)[-1, ]

cf <- summary(m)$coefficients; ic <- confint(m)
coefs <- data.frame(term = rownames(cf),
                    variable = c("(Intercept)", NAMES_EN[V]),
                    estimate = round(cf[, 1], 3), se = round(cf[, 2], 3),
                    ci_low = round(ic[, 1], 3), ci_high = round(ic[, 2], 3),
                    boot_low  = round(apply(boot, 2, quantile, 0.025), 3),
                    boot_high = round(apply(boot, 2, quantile, 0.975), 3),
                    p = signif(cf[, 4], 3),
                    factor_per_unit = c(NA, round(exp(cf[-1, 1]), 2)),
                    standardized = c(NA, round(coef(mz)[-1], 2)),
                    std_low = c(NA, round(cz[, 1], 2)), std_high = c(NA, round(cz[, 2], 2)),
                    row.names = NULL)
salva_tab(coefs, "table_c2b_03_coeficientes")
print(coefs, row.names = FALSE)
cat("R2 =", round(summary(m)$r.squared, 3), "| R2 ajustado =", round(summary(m)$adj.r.squared, 3),
    "| teste F global p =", signif(pf(summary(m)$fstatistic[1], 3, df.residual(m), lower.tail = FALSE), 3), "\n")

# 2. Testes: cada variável, interações, colinearidade, resíduos --------------------
drop <- drop1(m, test = "F")                       # tira uma variável de cada vez
vif  <- diag(solve(cor(d[, V])))                   # fator de inflação da variância
f_temp <- anova(m, lm(y ~ lchl * temp_mean + ice_cover, data = d))   # alimento x temperatura
f_gelo <- anova(m, lm(y ~ lchl * ice_cover + temp_mean, data = d))   # alimento x gelo
sw <- shapiro.test(resid(m))
# Breusch-Pagan (studentizado), escrito à mão: a variância dos resíduos muda
# com as variáveis? Regride os resíduos ao quadrado nas variáveis; n·R2 ~ qui².
aux <- lm(resid(m)^2 ~ lchl + temp_mean + ice_cover, data = d)
bp_stat <- nrow(d) * summary(aux)$r.squared
bp_p <- pchisq(bp_stat, df = 3, lower.tail = FALSE)
cook <- cooks.distance(m)
# Teste RESET de Ramsey: o modelo deixou de fora alguma curvatura? Acrescenta o
# quadrado e o cubo dos valores ajustados; se melhoram o modelo (p < 0,05), a
# relação não é bem descrita por retas.
reset_p <- function(mod) { D <- d; D$f2 <- fitted(mod)^2; D$f3 <- fitted(mod)^3
  anova(mod, update(mod, . ~ . + f2 + f3, data = D))$`Pr(>F)`[2] }
quad_chl <- summary(lm(y ~ lchl + I(lchl^2) + temp_mean + ice_cover, data = d))$coefficients["I(lchl^2)", ]
testes <- rbind(
  data.frame(test = paste("Partial F:", NAMES_EN[V]), statistic = round(drop$`F value`[-1], 2),
             df = paste0("1, ", df.residual(m)), p = signif(drop$`Pr(>F)`[-1], 3),
             reading = "does the variable improve the model that already has the other two?"),
  data.frame(test = paste("VIF:", NAMES_EN[V]), statistic = round(vif, 2), df = NA, p = NA,
             reading = "collinearity; above 5 would be a concern"),
  data.frame(test = "Interaction log(Chl) x temperature", statistic = round(f_temp$F[2], 2),
             df = paste0(f_temp$Df[2], ", ", f_temp$Res.Df[2]), p = signif(f_temp$`Pr(>F)`[2], 3),
             reading = "does the food effect depend on temperature? (exploratory)"),
  data.frame(test = "Interaction log(Chl) x ice", statistic = round(f_gelo$F[2], 2),
             df = paste0(f_gelo$Df[2], ", ", f_gelo$Res.Df[2]), p = signif(f_gelo$`Pr(>F)`[2], 3),
             reading = "does the food effect depend on ice?"),
  data.frame(test = "Shapiro-Wilk on residuals", statistic = round(sw$statistic, 3), df = NA,
             p = signif(sw$p.value, 3), reading = "p > 0.05: residuals compatible with a normal distribution"),
  data.frame(test = "Breusch-Pagan (residual variance)", statistic = round(bp_stat, 2), df = "3",
             p = signif(bp_p, 3), reading = "p > 0.05: residual variance compatible with constant"),
  data.frame(test = "RESET (unmodelled curvature)", statistic = NA, df = "2", p = signif(reset_p(m), 3),
             reading = "p < 0.05: curvature the linear model does not capture"),
  data.frame(test = "Quadratic term of log(Chl)", statistic = round(quad_chl[["t value"]], 2), df = paste0("1, ", df.residual(m) - 1),
             p = signif(quad_chl[["Pr(>|t|)"]], 3), reading = "negative and significant: the food response saturates"),
  data.frame(test = "Influential stations (Cook > 4/n)", statistic = sum(cook > 4 / nrow(d)), df = NA, p = NA,
             reading = paste(ifelse(sum(cook > 4 / nrow(d)) == 1, "station", "stations"),
                             paste(d$station[cook > 4 / nrow(d)], collapse = ", "))))
rownames(testes) <- NULL
salva_tab(testes, "table_c2b_03_testes")
print(testes, row.names = FALSE)

# 3. Partição de Shapley do R2 ---------------------------------------------------------
# Com 3 variáveis há 3! = 6 ordens de entrada no modelo. Em cada ordem, cada
# variável recebe o ganho de R2 que traz ao entrar; a média nas 6 ordens é a
# sua parcela. As parcelas somam o R2 do modelo completo.
r2 <- function(S) if (!length(S)) 0 else summary(lm(as.formula(paste("y ~", paste(S, collapse = "+"))), d))$r.squared
ordens <- list(c(1,2,3), c(1,3,2), c(2,1,3), c(2,3,1), c(3,1,2), c(3,2,1))
shap <- setNames(numeric(3), V)
for (o in ordens) for (k in seq_along(o)) {
  antes <- V[o[seq_len(k - 1)]]; v <- V[o[k]]
  shap[v] <- shap[v] + (r2(c(antes, v)) - r2(antes)) / length(ordens)
}
sh <- data.frame(variable = NAMES_EN[V], shapley_R2 = round(shap, 3),
                 share_pct = round(100 * shap / sum(shap), 1), row.names = NULL)
salva_tab(sh, "table_c2b_03_shapley")
print(sh, row.names = FALSE)

# 4. Sensibilidade à constante c do log -----------------------------------------------
# O valor de c muda a distância entre as estações sem ovos e as demais. Se as
# conclusões dependessem de c, não seriam confiáveis.
sens <- do.call(rbind, lapply(c(cc, 0.1, 1), function(k) {
  mk <- lm(log(egg_production + k) ~ lchl + temp_mean + ice_cover, data = d)
  s  <- summary(mk)$coefficients
  data.frame(c = k, variable = NAMES_EN[V], estimate = round(s[V, 1], 3), p = signif(s[V, 4], 3),
             R2 = round(summary(mk)$r.squared, 3), row.names = NULL)
}))
salva_tab(sens, "table_c2b_03_sensibilidade_c")

# 5. Hipóteses: decisão com correção de Holm --------------------------------------------
# Testes unilaterais (a hipótese diz a direção): H1 e H2 esperam efeito > 0,
# H3 espera efeito < 0. p unilateral = metade do p bilateral se o sinal concorda.
p_uni <- function(v, sinal) { t <- cf[v, 3]; pt(sinal * t, df.residual(m), lower.tail = FALSE) }
hip <- data.frame(
  hypothesis = c("H1: more chlorophyll (food) -> more eggs",
                 "H2: warmer water -> more eggs",
                 "H3: more ice -> fewer eggs"),
  expected_sign = c("+", "+", "-"),
  estimate = round(cf[V, 1], 3),
  standardized = round(coef(mz)[-1], 2),
  p_one_sided = signif(c(p_uni("lchl", 1), p_uni("temp_mean", 1), p_uni("ice_cover", -1)), 3))
hip$p_holm <- signif(p.adjust(hip$p_one_sided, "holm"), 3)
hip$decision <- ifelse(hip$p_holm < ALFA, "supported",
                ifelse(sign(hip$estimate) != ifelse(hip$expected_sign == "+", 1, -1),
                       "not supported (sign opposite to expected, not significant)", "not supported"))
lider <- sh$variable[which.max(sh$shapley_R2)]
hip <- rbind(hip, data.frame(hypothesis = "H4: food is the factor that explains egg production most",
                             expected_sign = NA, estimate = NA, standardized = NA, p_one_sided = NA, p_holm = NA,
                             decision = ifelse(lider == NAMES_EN[["lchl"]],
                                               sprintf("supported (%s%% of explained R2)", sh$share_pct[sh$variable == lider]),
                                               paste("not supported: the largest share belongs to", lider))))
rownames(hip) <- NULL
salva_tab(hip, "table_c2b_03_hipoteses")
print(hip, row.names = FALSE)

# 5b. Interação exploratória: o efeito do alimento muda com a temperatura? ------------
# Modelo com o termo log(Chl) x temperatura: a inclinação da clorofila passa a
# ser b1 + b_int · temperatura, isto é, muda conforme a temperatura da água.
# Como esta interação não fazia parte da hipótese, conferimos se ela resiste a:
# outros valores de c, retirada das 6 estações sem ovos e retirada das
# estações influentes. A tabela guarda o p e o coeficiente em cada caso.
FORM_INT <- y ~ lchl * temp_mean + ice_cover
mi <- lm(FORM_INT, data = d)
teste_int <- function(D, rotulo) {
  a <- anova(lm(FORM, data = D), lm(FORM_INT, data = D))
  mm <- lm(FORM_INT, data = D)
  data.frame(check = rotulo, n = nrow(D), interaction = round(coef(mm)[["lchl:temp_mean"]], 3),
             p_F = signif(a$`Pr(>F)`[2], 3),
             delta_AIC = round(AIC(mm) - AIC(lm(FORM, data = D)), 1))
}
inter <- rbind(
  teste_int(d, sprintf("all stations, c = %s", cc)),
  do.call(rbind, lapply(c(0.1, 0.5, 1), function(k) { D <- d; D$y <- log(D$egg_production + k)
                                                      teste_int(D, paste("all stations, c =", k)) })),
  teste_int(d[d$egg_production > 0, ], "without the 6 stations with no eggs"),
  teste_int(d[cooks.distance(mi) <= 4 / nrow(d), ], "without the influential stations of the interaction model"))
# Inclinação da clorofila em temperaturas típicas (quartis), com IC 95%
V_int <- vcov(mi); bi <- coef(mi)
temps <- quantile(d$temp_mean, c(0.10, 0.25, 0.50, 0.75, 0.90))
incl <- data.frame(check = paste0("slope of log(Chl) at ", formatC(temps, format = "f", digits = 1), " degC (percentile ",
                                  c(10, 25, 50, 75, 90), ")"),
                   n = nrow(d),
                   interaction = round(bi[["lchl"]] + temps * bi[["lchl:temp_mean"]], 3),
                   p_F = signif(2 * pt(-abs((bi[["lchl"]] + temps * bi[["lchl:temp_mean"]]) /
                       sqrt(V_int["lchl", "lchl"] + temps^2 * V_int["lchl:temp_mean", "lchl:temp_mean"] +
                            2 * temps * V_int["lchl", "lchl:temp_mean"])), df.residual(mi)), 3),
                   delta_AIC = NA, row.names = NULL)
inter <- rbind(inter, incl)
print(inter, row.names = FALSE)          # a tabela é gravada na seção 8, junto com os estratos

# 6. Figura 3: o modelo conjunto em três painéis ----------------------------------------
# a) efeitos padronizados com IC 95%: sinal, tamanho e incerteza de cada efeito;
# b) parcela do R2 de cada variável (Shapley);
# c) efeito parcial de cada variável na escala de ovos: produção de ovos prevista
#    ao variar uma variável com as outras duas fixas na mediana.
ef <- coefs[-1, ]; ef$v <- V
ef$variable <- factor(NOMES[ef$v], levels = rev(NOMES[V]))
pa <- ggplot(ef, aes(standardized, variable, colour = v)) +
  geom_vline(xintercept = 0, colour = "grey40") +
  geom_errorbar(aes(xmin = std_low, xmax = std_high), width = 0.18, linewidth = 0.8, orientation = "y") +
  geom_point(size = 3.2) +
  geom_text(aes(label = paste0(ifelse(standardized > 0, "+", ""), virgula(standardized), "\n", fmt_p(p))),
            vjust = -0.55, size = 2.6, colour = "grey15", lineheight = 0.9) +
  scale_colour_manual(values = COR_VAR, guide = "none") +
  scale_y_discrete(expand = expansion(add = c(0.6, 1))) +
  labs(x = "Efeito de +1 desvio-padrão da variável\n(em desvios-padrão de log ovos)", y = NULL,
       title = "a) Efeito de cada variável,\ncom as outras fixas")
sh$v <- V; sh$variable <- factor(NOMES[V], levels = rev(NOMES[V]))
pb <- ggplot(sh, aes(share_pct, variable, fill = v)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = paste0(virgula(share_pct, 1), "%")), hjust = -0.15, size = 3) +
  scale_fill_manual(values = COR_VAR, guide = "none") +
  scale_x_continuous(limits = c(0, 100), expand = expansion(mult = c(0, 0.02))) +
  labs(x = sprintf("Parcela do R² (total = %s)", virgula(summary(m)$r.squared)), y = NULL,
       title = "b) Quanto cada variável\nexplica")
# c) Gráfico de resíduos parciais (componente + resíduo): para cada variável,
#    o eixo y mostra log(ovos + c) já descontado o efeito das outras duas
#    variáveis (resíduo do modelo + efeito estimado da própria variável). A reta
#    tem a inclinação do coeficiente do modelo conjunto. Assim se vê o efeito
#    PARCIAL de cada variável, com as estações que o sustentam.
pc_list <- lapply(V, function(v) {
  dd <- data.frame(x = d[[v]], parcial = resid(m) + coef(m)[[v]] * (d[[v]] - mean(d[[v]])))
  if (v == "lchl") dd$x <- exp(dd$x)
  g <- ggplot(dd, aes(x, parcial)) +
    geom_hline(yintercept = 0, colour = "grey80") +
    geom_point(shape = 21, size = 2, fill = COR_VAR[[v]], colour = "grey15", stroke = 0.3, alpha = 0.85) +
    geom_smooth(method = "lm", formula = y ~ x, colour = COR_VAR[[v]], fill = COR_VAR[[v]], alpha = 0.18,
                linewidth = 1.1) +
    labs(x = sub(" \\(.*", "", ROTULO_X[[v]]),
         y = if (v == "lchl") "log(ovos + c), descontado o\nefeito das outras variáveis" else NULL,
         title = if (v == "lchl") "c) Efeito parcial de cada variável (resíduos parciais)" else NULL)
  if (v == "lchl") g <- g + scale_x_log10(breaks = c(10, 30, 100))
  g
})
fig <- (pa | pb) / (pc_list[[1]] | pc_list[[2]] | pc_list[[3]]) + plot_layout(heights = c(1, 1)) +
  plot_annotation(
    title = "As três variáveis juntas: alimento domina, temperatura soma, gelo sem efeito próprio",
    caption = wrap(paste(
      sprintf("Regressão linear múltipla de log(ovos + c) com log(clorofila), temperatura e gelo, ajustada com as 48 estações (R² = %s).",
              virgula(summary(m)$r.squared)),
      "a) Coeficientes padronizados com intervalo de confiança de 95%; o valor-p testa efeito igual a zero.",
      "b) Partição de Shapley: a variância explicada dividida entre as variáveis, incluindo a parte compartilhada.",
      "c) Resíduos parciais: cada ponto é uma estação, com o efeito das outras duas variáveis descontado; a reta tem a inclinação",
      "do modelo conjunto (faixa: IC 95%). Inclinação plana (gelo) = sem efeito próprio. Tabelas: table_c2b_03_coeficientes,",
      "table_c2b_03_shapley e table_c2b_03_testes.", NOTA_ARKV), 125)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
salva_fig(fig, "fig_c2b_03_modelo_conjunto", height = 7.6)

# Conferência citada na legenda d) da Figura 4: o modelo sem as estações influentes
sem <- lm(FORM, data = d[cook <= 4 / nrow(d), ])

# 7. Figura 4: diagnóstico do modelo ------------------------------------------------------
# Um modelo só merece confiança se os resíduos (observado - ajustado) se
# comportam como o modelo supõe. Quatro verificações clássicas:
dg <- data.frame(ajustado = fitted(m), residuo = resid(m), padr = rstandard(m), cook = cook,
                 obs = d$y, station = d$station)
q1 <- ggplot(dg, aes(ajustado, obs)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey40") +
  geom_point(shape = 21, fill = "#CC79A7", colour = "grey15", size = 2.2, stroke = 0.3) +
  labs(x = "Ajustado pelo modelo, log(ovos + c)", y = "Observado, log(ovos + c)",
       title = sprintf("a) Observado x ajustado (R² = %s)", virgula(summary(m)$r.squared)))
q2 <- ggplot(dg, aes(ajustado, residuo)) +
  geom_hline(yintercept = 0, colour = "grey40") +
  geom_point(shape = 21, fill = "grey60", colour = "grey15", size = 2.2, stroke = 0.3) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, colour = "#D55E00", linewidth = 0.8, span = 0.9) +
  labs(x = "Ajustado, log(ovos + c)", y = "Resíduo",
       title = "b) Resíduos x ajustado: há curvatura")
q3 <- ggplot(dg, aes(sample = padr)) +
  stat_qq_line(colour = "grey40", linetype = "dashed") +
  stat_qq(shape = 21, fill = "grey60", colour = "grey15", size = 2.2, stroke = 0.3) +
  labs(x = "Quantis teóricos da normal", y = "Resíduo padronizado",
       title = "c) Normalidade dos resíduos")
q4 <- ggplot(dg, aes(seq_along(cook), cook)) +
  geom_hline(yintercept = 4 / nrow(d), linetype = "dashed", colour = "#D55E00") +
  geom_segment(aes(xend = seq_along(cook), y = 0, yend = cook), colour = "grey50") +
  geom_point(size = 1.6) +
  geom_text(data = dg[dg$cook > 4 / nrow(d), ], aes(label = paste("estação", station)), hjust = 0, nudge_x = 1.2, size = 2.6) +
  scale_y_continuous(expand = expansion(mult = c(0.02, 0.12))) +
  labs(x = "Estações, na ordem do arquivo", y = "Distância de Cook",
       title = "d) Estações influentes (acima da linha)")
fig4 <- (q1 | q2) / (q3 | q4) +
  plot_annotation(
    title = "Diagnóstico do modelo conjunto: resíduos normais, mas com curvatura",
    caption = wrap(paste(
      "a) Pontos perto da diagonal: o modelo reproduz bem as estações; os 6 pontos alinhados na base são as estações sem ovos.",
      "b) Os resíduos formam um arco (linha: tendência suavizada): o modelo de retas subestima as estações do meio e superestima",
      sprintf("as dos extremos. O teste RESET confirma (%s). A causa é a saturação da resposta ao alimento (termo quadrático de log Chl, %s)",
              fmt_p(reset_p(m)), fmt_p(quad_chl[["Pr(>|t|)"]])),
      sprintf("e a interação com a temperatura (Figura 5). A variância é constante (Breusch-Pagan %s).", fmt_p(bp_p)),
      sprintf("c) Resíduos sobre a reta: compatíveis com a distribuição normal (Shapiro-Wilk %s).", fmt_p(sw$p.value)),
      sprintf("d) Distância de Cook: quanto cada estação muda o ajuste; linha = 4/n. Sem a(s) estação(ões) marcada(s) (%s), a clorofila e a temperatura",
              paste(d$station[cook > 4 / nrow(d)], collapse = ", ")),
      sprintf("mantêm efeito positivo e significativo (%s e %s) e o gelo continua sem efeito (%s).",
              fmt_p(summary(sem)$coefficients["lchl", 4]), fmt_p(summary(sem)$coefficients["temp_mean", 4]),
              fmt_p(summary(sem)$coefficients["ice_cover", 4])),
      NOTA_ARKV), 125)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
salva_fig(fig4, "fig_c2b_04_diagnostico", height = 6.6)

# 8. Figura 5: a interação alimento x temperatura (exploratória) -------------------------
# a) Análise estratificada, a forma mais simples de ver uma interação: as
#    estações são separadas em três classes de temperatura e, DENTRO de cada
#    classe, calcula-se a correlação de Spearman e a regressão simples de
#    log(ovos + c) contra log(clorofila).
# b) Inclinação da clorofila em função da temperatura, pelo modelo com interação,
#    com IC 95%: onde a faixa cruza o zero, o efeito do alimento deixa de ser
#    detectável.
d$classe_t <- cut(d$temp_mean, c(-Inf, -1, 0, Inf),
                  labels = c("Água fria (< -1 °C)", "Intermediária (-1 a 0 °C)", "Água quente (> 0 °C)"))
COR_T <- setNames(c("#2166AC", "#7F7F7F", "#B2182B"), levels(d$classe_t))
EN_CLASSE <- setNames(c("cold (< -1 degC)", "intermediate (-1 to 0 degC)", "warm (> 0 degC)"), levels(d$classe_t))
estr <- do.call(rbind, lapply(levels(d$classe_t), function(k) {
  x <- d[d$classe_t == k, ]
  t <- suppressWarnings(cor.test(x$egg_production, x$chl_integrated, method = "spearman", exact = FALSE))
  mk <- lm(y ~ lchl, data = x)
  data.frame(check = paste("stratum:", EN_CLASSE[[k]]), n = nrow(x), interaction = round(coef(mk)[["lchl"]], 3),
             p_F = signif(summary(mk)$coefficients["lchl", 4], 3), delta_AIC = NA,
             rho = round(unname(t$estimate), 2), p_rho = signif(t$p.value, 3),
             transects = paste(names(table(droplevels(x$transect))), table(droplevels(x$transect)), sep = ":", collapse = " "))
}))
inter2 <- rbind(cbind(inter, rho = NA, p_rho = NA, transects = NA), estr)
salva_tab(inter2, "table_c2b_03_interacao")      # regrava a tabela com os estratos
estr$classe_t <- factor(levels(d$classe_t), levels = levels(d$classe_t))
estr$rotulo <- sprintf("n = %d\nrho = %s (%s)", estr$n, virgula(estr$rho), fmt_p(estr$p_rho))
r5a <- ggplot(d, aes(chl_integrated, egg_production)) +
  geom_smooth(aes(colour = classe_t, fill = classe_t), method = "lm", formula = y ~ x, alpha = 0.15, linewidth = 1) +
  geom_point(aes(fill = classe_t), shape = 21, size = 2.2, colour = "grey15", stroke = 0.3) +
  geom_text(data = estr, aes(x = 7, y = Inf, label = rotulo), hjust = 0, vjust = 1.2, size = 2.6, lineheight = 0.95) +
  facet_wrap(~ classe_t, nrow = 1) +
  scale_x_log10(breaks = c(10, 30, 100)) +
  scale_y_continuous(trans = scales::trans_new("log_c", function(x) log(x + cc), function(x) exp(x) - cc),
                     breaks = c(0, 0.1, 1, 10), labels = c("0", "0,1", "1", "10"),
                     expand = expansion(mult = c(0.04, 0.3))) +
  scale_colour_manual(values = COR_T, guide = "none") + scale_fill_manual(values = COR_T, guide = "none") +
  labs(x = "Clorofila a integrada (mg m⁻², escala log)", y = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹, escala log)",
       title = "a) Ovos x alimento dentro de cada classe de temperatura")
tg <- seq(min(d$temp_mean), max(d$temp_mean), length.out = 200)
se_t <- sqrt(V_int["lchl", "lchl"] + tg^2 * V_int["lchl:temp_mean", "lchl:temp_mean"] + 2 * tg * V_int["lchl", "lchl:temp_mean"])
tq_t <- qt(0.975, df.residual(mi))
inc <- data.frame(t = tg, b = bi[["lchl"]] + tg * bi[["lchl:temp_mean"]])
inc$lo <- inc$b - tq_t * se_t; inc$hi <- inc$b + tq_t * se_t
t_zero <- inc$t[which(inc$lo > 0)[length(which(inc$lo > 0))]]     # última temperatura com IC acima de zero
r5b <- ggplot(inc, aes(t, b)) +
  geom_hline(yintercept = 0, colour = "grey40") +
  geom_ribbon(aes(ymin = lo, ymax = hi), fill = "#009E73", alpha = 0.2) +
  geom_line(colour = "#009E73", linewidth = 1.1) +
  geom_rug(data = d, aes(x = temp_mean), inherit.aes = FALSE, sides = "b", colour = "grey30") +
  geom_vline(xintercept = t_zero, linetype = "dashed", colour = "grey30") +
  annotate("text", x = t_zero, y = max(inc$hi), hjust = -0.05, vjust = 1, size = 2.7,
           label = sprintf("acima de %s °C, o IC\ninclui zero", virgula(t_zero, 1))) +
  labs(x = "Temperatura média da água (°C)", y = "Efeito do alimento\n(inclinação de log ovos por log Chl)",
       title = "b) Efeito do alimento conforme a temperatura")
fig5 <- r5a / r5b + plot_layout(heights = c(1, 0.9)) +
  plot_annotation(
    title = "Resultado exploratório: o efeito do alimento depende da temperatura da água",
    caption = wrap(paste(
      sprintf("Modelo log(ovos + c) ~ log(clorofila) x temperatura + gelo (R² = %s; interação p = %s; AIC %s menor que o modelo sem interação).",
              virgula(summary(mi)$r.squared), virgula(inter$p_F[1], 3), virgula(-inter$delta_AIC[1], 1)),
      "a) Estações separadas por classe de temperatura; em cada classe, regressão simples de log(ovos + c) contra log(clorofila) (faixa:",
      "IC 95%) e correlação de Spearman. Nas águas fria e intermediária, ovos e alimento sobem juntos; na água quente, não.",
      "b) Inclinação da clorofila em cada temperatura, pelo modelo com interação, com IC 95%; traços no eixo: as estações.",
      "A interação não fazia parte da hipótese inicial: é exploratória. Ela se mantém sem as estações sem ovos e sem as influentes,",
      sprintf("mas enfraquece quando c aumenta (p = %s com c = 1). Há poucas estações quentes, todas em T4. Tabela: table_c2b_03_interacao.",
              virgula(inter$p_F[inter$check == "all stations, c = 1"], 2)),
      NOTA_ARKV), 125)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
salva_fig(fig5, "fig_c2b_05_interacao", height = 7.4)

cat("Sem as estações influentes:", paste(names(coef(sem))[-1], round(coef(sem)[-1], 3), collapse = "; "),
    "| p:", paste(signif(summary(sem)$coefficients[-1, 4], 3), collapse = "; "), "\n")
cat("Passo 03 concluído.\n")
