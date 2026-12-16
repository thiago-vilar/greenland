# =============================================================================
# 02_modelos_univariados.R  –  qual a melhor forma de ligar ovos e clorofila?
# -----------------------------------------------------------------------------
# O QUE FAZ : ajusta 10 modelos que ligam a produção de ovos (EPR, ovos por
#             fêmea por dia) a UMA variável, a clorofila integrada (alimento),
#             nas 48 estações, e compara os modelos.
# POR QUÊ   : a forma da relação importa. Uma reta diz "sempre mais ovos com
#             mais alimento"; uma curva que satura diz "a fêmea tem um limite".
# COMO      : todos os modelos usam TODAS as estações (sem treino e teste) e são
#             comparados pelo AIC dentro da mesma escala da resposta:
#               - escala de ovos (ovos fêmea-1 dia-1);
#               - escala log, log(EPR + c).
#             AIC (critério de Akaike) = ajuste penalizado pelo número de
#             parâmetros; menor AIC = melhor. Só compara modelos com a mesma
#             resposta. Para pôr todos na mesma régua, calculamos também o R²
#             em ovos (quanto da variação dos ovos os valores ajustados reproduzem).
# ENTRA     : data/processed/cap2a/tabela_analise.csv
# SAI       : output/cap2a/tables/table_c2a_02_univariados.csv
#             output/cap2a/figures/fig_c2a_02_food_response_models.png
# PACOTES   : robustbase (regressão robusta), mgcv (Tweedie), ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)
library(robustbase)
library(mgcv)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

cores_transecto <- c(T1 = "#E69F00", T2 = "#56B4E9", T3 = "#009E73", T4 = "#CC79A7")

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

# Configuração do estimador robusto MM (Koller & Stahel 2014)
controle_mm <- lmrob.control(setting = "KS2014", maxit.scale = 1000)


# 1. Ler os dados --------------------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$transect <- factor(d$transect)
d$E   <- d$egg_production       # nomes curtos para as fórmulas
d$chl <- d$chl_integrated
cc    <- d$c_log[1]             # constante do log (metade do menor valor > 0)


# 2. Ajustar os 10 modelos -----------------------------------------------------
# Cada modelo fica guardado numa lista, com um nome.
# em_log[nome] diz se a resposta do modelo está em log(EPR + c).
modelos <- list()
em_log  <- c()

# Retas (regressão linear)
modelos[["Linear: EPR ~ Chl"]]          <- lm(E ~ chl,  data = d);  em_log["Linear: EPR ~ Chl"] <- FALSE
modelos[["Linear: EPR ~ log Chl"]]      <- lm(E ~ lchl, data = d);  em_log["Linear: EPR ~ log Chl"] <- FALSE
modelos[["Log-linear: log EPR ~ Chl"]]  <- lm(y ~ chl,  data = d);  em_log["Log-linear: log EPR ~ Chl"] <- TRUE
modelos[["Log-log: log EPR ~ log Chl"]] <- lm(y ~ lchl, data = d);  em_log["Log-log: log EPR ~ log Chl"] <- TRUE

# Reta robusta (pouco sensível a estações extremas)
modelos[["Robust MM: log EPR ~ log Chl"]] <- lmrob(y ~ lchl, data = d, control = controle_mm)
em_log["Robust MM: log EPR ~ log Chl"] <- TRUE

# Curvas que saturam (literatura de copépodes): sobem e se aproximam de um máximo.
# nls() = mínimos quadrados não lineares; precisa de valores iniciais (start).
#   Michaelis-Menten : EPR = Em * Chl / (K + Chl)
#   Ivlev            : EPR = a * (1 - exp(-b * Chl))
#   Holling tipo III : EPR = Em * Chl² / (K² + Chl²)   (forma de "S")
#   Logística em log : EPR = Em / (1 + exp(-(log Chl - x0) / s))
modelos[["Michaelis-Menten (Runge 1985)"]] <-
  nls(E ~ Em * chl / (K + chl), data = d, start = list(Em = 7, K = 30))
modelos[["Ivlev (Melle et al. 2014)"]] <-
  nls(E ~ a * (1 - exp(-b * chl)), data = d, start = list(a = 6, b = 0.03))
modelos[["Holling type III (Moller et al. 2016)"]] <-
  nls(E ~ Em * chl^2 / (K^2 + chl^2), data = d, start = list(Em = 6, K = 20))
modelos[["Logistic in log Chl (free slope)"]] <-
  nls(E ~ Em / (1 + exp(-(lchl - x0) / s)), data = d,
      start = list(Em = 5, x0 = log(20), s = 0.5), control = nls.control(maxiter = 500))
em_log["Michaelis-Menten (Runge 1985)"]         <- FALSE
em_log["Ivlev (Melle et al. 2014)"]             <- FALSE
em_log["Holling type III (Moller et al. 2016)"] <- FALSE
em_log["Logistic in log Chl (free slope)"]      <- FALSE

# GLM Tweedie (ligação log): distribuição que admite zeros e valores positivos
modelos[["Tweedie GLM: EPR ~ log Chl"]] <- gam(E ~ lchl, data = d, family = tw(), method = "REML")
em_log["Tweedie GLM: EPR ~ log Chl"] <- FALSE


# 3. Tabela de comparação ------------------------------------------------------
# R² = 1 - (soma dos quadrados dos resíduos) / (soma dos quadrados totais)
# Modelos em log voltam à escala de ovos por exp(ajustado) - c.
# AIC só para lm e nls (erro normal); o robusto e o Tweedie ficam sem AIC.
tabela <- data.frame()
for (nome in names(modelos)) {
  m <- modelos[[nome]]
  ajustado <- as.numeric(fitted(m))

  # valores ajustados na escala de ovos (nunca negativos)
  if (em_log[[nome]]) {
    ajustado_ovos <- pmax(exp(ajustado) - cc, 0)
  } else {
    ajustado_ovos <- pmax(ajustado, 0)
  }

  # R² na própria escala do modelo
  if (em_log[[nome]]) {
    r2_propria <- 1 - sum((d$y - ajustado)^2) / sum((d$y - mean(d$y))^2)
  } else {
    r2_propria <- 1 - sum((d$E - ajustado_ovos)^2) / sum((d$E - mean(d$E))^2)
  }
  r2_em_ovos <- 1 - sum((d$E - ajustado_ovos)^2) / sum((d$E - mean(d$E))^2)

  if (inherits(m, "lmrob") || inherits(m, "gam")) {
    aic <- NA
  } else {
    aic <- AIC(m)
  }

  linha <- data.frame(model          = nome,
                      response_scale = ifelse(em_log[[nome]], "log(EPR + c)", "EPR"),
                      n_par          = length(coef(m)),
                      AIC            = round(aic, 1),
                      R2_own_scale   = round(r2_propria, 3),
                      R2_eggs        = round(r2_em_ovos, 3))
  tabela <- rbind(tabela, linha)
}

# delta AIC (diferença para o melhor) e peso de Akaike, dentro de cada escala.
# Peso de Akaike = chance relativa de cada modelo ser o melhor do grupo.
tabela$delta_AIC     <- NA
tabela$akaike_weight <- NA
for (escala in unique(tabela$response_scale)) {
  i <- tabela$response_scale == escala & !is.na(tabela$AIC)
  delta <- tabela$AIC[i] - min(tabela$AIC[i])
  peso  <- exp(-delta / 2) / sum(exp(-delta / 2))
  tabela$delta_AIC[i]     <- round(delta, 1)
  tabela$akaike_weight[i] <- round(peso, 3)
}
tabela <- tabela[order(tabela$response_scale, tabela$delta_AIC), ]
write.csv(tabela, "output/cap2a/tables/table_c2a_02_univariados.csv", row.names = FALSE)
print(tabela, row.names = FALSE)


# 4. Diagnóstico: os resíduos são aproximadamente normais? -----------------------
# Shapiro-Wilk: p < 0,05 indica que os resíduos se afastam da normal. Isso
# justifica olhar também a escala log.
p_reta    <- shapiro.test(resid(modelos[["Linear: EPR ~ Chl"]]))$p.value
p_loglog  <- shapiro.test(resid(modelos[["Log-log: log EPR ~ log Chl"]]))$p.value
cat("Shapiro-Wilk dos resíduos: EPR ~ Chl p =", signif(p_reta, 3),
    "| log-log p =", signif(p_loglog, 3), "\n")


# 5. Figura, painel a: dados e curvas de quatro modelos ---------------------------
# Grade de 300 valores de clorofila, igualmente espaçados em escala log
grade <- data.frame(chl = exp(seq(log(min(d$chl)), log(max(d$chl)), length.out = 300)))
grade$lchl <- log(grade$chl)

curvas_escolhidas <- c("Linear: EPR ~ Chl"                     = "Reta (linear em Chl)",
                       "Linear: EPR ~ log Chl"                 = "Reta em log(Chl)",
                       "Holling type III (Moller et al. 2016)" = "Holling tipo III (satura)",
                       "Logistic in log Chl (free slope)"      = "Logística (satura)")
cores_curva <- c("Reta (linear em Chl)"      = "grey55",
                 "Reta em log(Chl)"          = "#56B4E9",
                 "Holling tipo III (satura)" = "#D55E00",
                 "Logística (satura)"        = "#009E73")

curvas <- data.frame()
for (nome in names(curvas_escolhidas)) {
  previsto <- as.numeric(predict(modelos[[nome]], grade))
  curvas <- rbind(curvas, data.frame(grade, E = pmax(previsto, 0), modelo = curvas_escolhidas[[nome]]))
}
curvas$modelo <- factor(curvas$modelo, levels = curvas_escolhidas)

pa <- ggplot(d, aes(x = chl, y = E)) +
  geom_point(aes(fill = transect), shape = 21, size = 2.4, colour = "grey15", stroke = 0.3) +
  geom_line(data = curvas, aes(colour = modelo, linetype = modelo), linewidth = 0.9) +
  scale_x_log10() +
  scale_fill_manual(values = cores_transecto, name = "Transecto") +
  scale_colour_manual(values = cores_curva, name = "Modelo") +
  scale_linetype_manual(values = c("dashed", "dashed", "solid", "solid"), name = "Modelo") +
  labs(x = expression("Clorofila " * italic(a) * " integrada (mg m"^-2 * ", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1 ~ "dia"^-1 * ")"),
       title = "a) As curvas que saturam acompanham melhor os dados que a reta")


# 6. Figura, painel b: delta AIC dos modelos na escala de ovos -------------------
t2 <- tabela[tabela$response_scale == "EPR" & !is.na(tabela$AIC), ]
nomes_curtos <- c("Linear: EPR ~ Chl"                     = "Reta em Chl",
                  "Linear: EPR ~ log Chl"                 = "Reta em log(Chl)",
                  "Michaelis-Menten (Runge 1985)"         = "Michaelis-Menten",
                  "Ivlev (Melle et al. 2014)"             = "Ivlev",
                  "Holling type III (Moller et al. 2016)" = "Holling tipo III",
                  "Logistic in log Chl (free slope)"      = "Logística")
t2$rotulo <- nomes_curtos[t2$model]
t2$rotulo <- factor(t2$rotulo, levels = t2$rotulo[order(-t2$delta_AIC)])   # melhor no topo
t2$tipo   <- ifelse(grepl("^Linear", t2$model), "Reta", "Curva que satura")
t2$texto  <- paste0(formatC(t2$delta_AIC, format = "f", digits = 1, decimal.mark = ","),
                    "  (R² = ", formatC(t2$R2_eggs, format = "f", digits = 2, decimal.mark = ","), ")")

pb <- ggplot(t2, aes(x = delta_AIC, y = rotulo, fill = tipo)) +
  annotate("rect", xmin = -Inf, xmax = 2, ymin = -Inf, ymax = Inf, fill = "#009E73", alpha = 0.08) +
  geom_col(width = 0.6) +
  geom_text(aes(label = texto), hjust = -0.08, size = 2.7) +
  scale_fill_manual(values = c("Reta" = "grey60", "Curva que satura" = "#D55E00"), name = NULL) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.45))) +
  labs(x = "Diferença de AIC para o melhor modelo (0 = melhor; faixa verde: até 2, empate)", y = NULL,
       title = "b) Comparação pelo AIC, na escala de ovos")


# 7. Montar, legendar e salvar --------------------------------------------------
delta_retas <- t2$delta_AIC[t2$tipo == "Reta"]
legenda <- paste(
  "a) Cada ponto é uma estação (n = 48); linhas: valores ajustados de quatro dos modelos, com todas as estações.",
  "O eixo x está em escala log; por isso a reta em Chl aparece curva.",
  "b) Modelos de erro normal na escala de ovos, comparados pelo AIC (critério de Akaike: ajuste penalizado pelo número de parâmetros);",
  "entre parênteses, o R² em ovos. A logística e o Holling tipo III ficam empatados (diferença < 2); o Holling III tem um parâmetro",
  sprintf("a menos e é o preferido. As retas ficam %.0f a %.0f unidades de AIC atrás.", min(delta_retas), max(delta_retas)),
  "Tabela completa, com os modelos em log: table_c2a_02_univariados.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

# "/" empilha os painéis; "&" aplica o mesmo ajuste de tema aos dois
fig <- (pa / pb) +
  plot_layout(heights = c(1.5, 1)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5),
        legend.position = "right")
fig <- fig + plot_annotation(title = "Produção de ovos e clorofila: a resposta satura", caption = legenda)

ggsave("output/cap2a/figures/fig_c2a_02_food_response_models.png", fig,
       width = 7.2, height = 8, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 02 concluído.\n")
