# =============================================================================
# 02_modelos_univariados.R  –  qual a melhor forma de ligar ovos e clorofila?
# -----------------------------------------------------------------------------
# O QUE FAZ : ajusta 10 modelos que ligam a produção de ovos (EPR, ovos por
#             fêmea por dia) a UMA variável, a clorofila integrada (alimento),
#             nas 48 estações, e escolhe o melhor.
# POR QUÊ   : o desafio pede para relacionar cada variável explicativa com a
#             produção de ovos. A clorofila é a candidata principal (alimento),
#             e a forma da relação importa: reta (sempre mais ovos com mais
#             alimento) ou curva que satura (a fêmea tem um limite fisiológico)?
# COMO      : todos os modelos são ajustados com TODAS as estações (sem treino e
#             teste) e comparados pelo AIC dentro da mesma escala da resposta:
#               - escala de ovos (ovos fêmea-1 d-1), com erro normal;
#               - escala log, log(EPR + c), onde as estações quase sem ovos
#                 deixam de ser comprimidas perto de zero.
#             O AIC só compara modelos com a mesma resposta; por isso cada
#             escala tem o seu ranking. Para comparar todos na mesma régua,
#             calcula-se também o R2 em ovos (quanto da variação dos ovos os
#             valores ajustados reproduzem).
# ENTRA     : data/processed/cap2a/tabela_analise.csv
# SAI       : output/cap2a/tables/table_c2a_02_univariados.csv
#             output/cap2a/figures/fig_c2a_02_food_response_models.png
# =============================================================================
source("R/cap2a_setup.R")
d  <- dados_cap2a()
cc <- d$c_log[1]                       # constante do log (metade do menor valor > 0)
d$E <- d$egg_production; d$chl <- d$chl_integrated

# 1. Os 10 modelos -------------------------------------------------------------
# f   = como ajustar;  log = a resposta está em log(EPR + c)?
# Modelos saturantes (literatura sobre copépodes): a produção sobe com o alimento
# e se aproxima de um máximo Emax. Diferem na forma da subida.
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
  # GLM Tweedie (ligação log): distribuição que admite zeros e valores positivos
  "Tweedie GLM: EPR ~ log Chl"          = list(f = function(D) gam(E ~ lchl, data = D, family = tw(), method = "REML"), log = FALSE))

# Valores ajustados na escala de ovos (modelos em log voltam por exp(.) - c)
ajustado_ovos <- function(m, em_log) {
  p <- as.numeric(if (inherits(m, "gam")) fitted(m) else fitted(m))
  pmax(if (em_log) exp(p) - cc else p, 0)
}

# 2. Tabela de comparação ----------------------------------------------------
# AIC: só para modelos de erro normal ajustados por máxima verossimilhança
# (lm e nls). O robusto (MM) e o Tweedie não têm AIC comparável com eles:
# entram na tabela pelo R2, como referência.
tab <- do.call(rbind, lapply(names(modelos), function(nm) {
  mo  <- modelos[[nm]]
  fit <- mo$f(d)
  aj  <- ajustado_ovos(fit, mo$log)
  aic <- if (inherits(fit, c("lmrob", "gam"))) NA else AIC(fit)
  r2_propria <- if (mo$log) r2_ovos(d$y, as.numeric(fitted(fit))) else r2_ovos(d$E, aj)
  data.frame(model = nm, response_scale = ifelse(mo$log, "log(EPR + c)", "EPR"),
             n_par = length(coef(fit)), AIC = round(aic, 1),
             R2_own_scale = round(r2_propria, 3),
             R2_eggs = round(r2_ovos(d$E, aj), 3))
}))
# delta AIC e peso de Akaike dentro de cada escala
tab$delta_AIC <- NA; tab$akaike_weight <- NA
for (esc in unique(tab$response_scale)) {
  i <- tab$response_scale == esc & !is.na(tab$AIC)
  tab$delta_AIC[i]     <- round(tab$AIC[i] - min(tab$AIC[i]), 1)
  tab$akaike_weight[i] <- round(pesos_aic(tab$AIC[i]), 3)
}
tab <- tab[order(tab$response_scale, tab$delta_AIC), ]
save_tab2(tab, "table_c2a_02_univariados")
print(tab, row.names = FALSE)

# 3. Diagnóstico: os resíduos são aproximadamente normais? --------------------
# O teste de Shapiro-Wilk avalia a hipótese de normalidade dos resíduos
# (p < 0,05 indica afastamento da normal). Isso justifica olhar também a escala log.
cat("Shapiro-Wilk dos resíduos: EPR ~ Chl p =", signif(shapiro.test(resid(lm(E ~ chl, d)))$p.value, 3),
    "| log-log p =", signif(shapiro.test(resid(lm(y ~ lchl, d)))$p.value, 3), "\n")

# 4. Figura ------------------------------------------------------------------
# a) Os dados e as curvas ajustadas de quatro modelos: mostra, no gráfico, a
#    diferença entre reta e curva que satura.
# b) delta AIC dos modelos na escala de ovos: qual é o mais apoiado pelos dados.
grade <- data.frame(chl = exp(seq(log(min(d$chl)), log(max(d$chl)), length.out = 300)))
grade$lchl <- log(grade$chl)
CURVAS <- c("Linear: EPR ~ Chl"                    = "Reta (linear em Chl)",
            "Linear: EPR ~ log Chl"                = "Reta em log(Chl)",
            "Holling type III (Moller et al. 2016)" = "Holling tipo III (satura)",
            "Logistic in log Chl (free slope)"     = "Logística (satura)")
COL_CURVA <- c("Reta (linear em Chl)" = "grey55", "Reta em log(Chl)" = "#56B4E9",
               "Holling tipo III (satura)" = "#D55E00", "Logística (satura)" = "#009E73")
cur <- do.call(rbind, lapply(names(CURVAS), function(nm) {
  m <- modelos[[nm]]$f(d)
  data.frame(grade, E = pmax(as.numeric(predict(m, grade)), 0), modelo = CURVAS[[nm]])
}))
cur$modelo <- factor(cur$modelo, levels = CURVAS)
pa <- ggplot(d, aes(chl, E)) +
  geom_point(aes(fill = transect), shape = 21, size = 2.4, colour = "grey15", stroke = 0.3) +
  geom_line(data = cur, aes(colour = modelo, linetype = modelo), linewidth = 0.9) +
  scale_x_log10() +
  scale_fill_manual(values = COL_TRANSECT, name = "Transecto") +
  scale_colour_manual(values = COL_CURVA, name = "Modelo") +
  scale_linetype_manual(values = c("dashed", "dashed", "solid", "solid"), name = "Modelo") +
  labs(x = expression("Clorofila " * italic(a) * " integrada (mg m"^-2 * ", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1 ~ "dia"^-1 * ")"),
       title = "a) As curvas que saturam acompanham melhor os dados que a reta")

t2 <- tab[tab$response_scale == "EPR" & !is.na(tab$AIC), ]
CURTO <- c("Linear: EPR ~ Chl" = "Reta em Chl", "Linear: EPR ~ log Chl" = "Reta em log(Chl)",
           "Michaelis-Menten (Runge 1985)" = "Michaelis-Menten", "Ivlev (Melle et al. 2014)" = "Ivlev",
           "Holling type III (Moller et al. 2016)" = "Holling tipo III", "Logistic in log Chl (free slope)" = "Logística")
t2$lab <- factor(CURTO[t2$model], levels = CURTO[t2$model][order(-t2$delta_AIC)])
t2$satura <- ifelse(grepl("^Linear", t2$model), "Reta", "Curva que satura")
pb <- ggplot(t2, aes(delta_AIC, lab, fill = satura)) +
  annotate("rect", xmin = -Inf, xmax = 2, ymin = -Inf, ymax = Inf, fill = "#009E73", alpha = 0.08) +
  geom_col(width = 0.6) +
  geom_text(aes(label = paste0(formatC(delta_AIC, format = "f", digits = 1, decimal.mark = ","), "  (R² = ",
                               formatC(R2_eggs, format = "f", digits = 2, decimal.mark = ","), ")")), hjust = -0.08, size = 2.7) +
  scale_fill_manual(values = c("Reta" = "grey60", "Curva que satura" = "#D55E00"), name = NULL) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.45))) +
  labs(x = "Diferença de AIC para o melhor modelo (0 = melhor; faixa verde: até 2, empate)", y = NULL,
       title = "b) Comparação pelo AIC, na escala de ovos")
fig <- (pa / pb) + plot_layout(heights = c(1.5, 1)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5),
        legend.position = "right")
fig <- fig + plot_annotation(
  title = "Produção de ovos e clorofila: a resposta satura",
  caption = paste("a) Cada ponto é uma estação (n = 48); linhas: valores ajustados de quatro dos modelos, com todas as estações.",
                  "O eixo x está em escala log; por isso a reta em Chl aparece curva.",
                  "b) Modelos de erro normal na escala de ovos, comparados pelo AIC (critério de Akaike: ajuste penalizado pelo número de parâmetros);",
                  "entre parênteses, o R² em ovos. A logística e o Holling tipo III ficam empatados (diferença < 2); o Holling III tem um parâmetro",
                  sprintf("a menos e é o preferido. As retas ficam %.0f a %.0f unidades de AIC atrás. Tabela completa, com os modelos em log: table_c2a_02_univariados.\n",
                          min(t2$delta_AIC[t2$satura == "Reta"]), max(t2$delta_AIC[t2$satura == "Reta"])),
                  SOURCE_NOTE))
save_fig2(fig, "fig_c2a_02_food_response_models", height = 8)
cat("Passo 02 concluído.\n")
