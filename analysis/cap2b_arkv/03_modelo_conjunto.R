# =============================================================================
# 03_modelo_conjunto.R  –  Capítulo 2b, passo 3: as três variáveis juntas
# -----------------------------------------------------------------------------
# HIPÓTESES : H1 mais alimento (clorofila) -> mais ovos;
#             H2 água mais quente -> mais ovos;
#             H3 mais gelo -> menos ovos;
#             H4 o alimento é o fator que mais explica a produção de ovos.
# POR QUÊ   : as variáveis explicativas não são independentes (onde há gelo, a
#             água é mais fria). Analisando uma de cada vez (passo 2), o efeito
#             do gelo pode ser, na verdade, o da temperatura. O modelo conjunto
#             estima o efeito de cada variável com as outras duas fixas.
# MODELO    : regressão linear múltipla, com as 48 estações:
#               log(ovos + c) = b0 + b1·log(clorofila) + b2·temperatura + b3·gelo + erro
# ETAPAS    : 1. coeficientes (IC teórico e por bootstrap) e padronizados;
#             2. testes: F parcial, VIF, interações, resíduos, curvatura;
#             3. partição de Shapley do R²;
#             4. sensibilidade à constante c do log;
#             5. decisão das hipóteses (correção de Holm);
#             6. interação alimento x temperatura (EXPLORATÓRIA);
#             7-9. Figuras 3 (modelo), 4 (diagnóstico) e 5 (interação).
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
# PACOTES   : ggplot2, patchwork, scales, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("output/cap2b/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2b/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))

ALFA    <- 0.05
SEMENTE <- 20261216
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)

V       <- c("lchl", "temp_mean", "ice_cover")                  # as três variáveis explicativas
nome_en <- c(lchl = "Chlorophyll (log)", temp_mean = "Temperature", ice_cover = "Ice cover")
nome_pt <- c(lchl = "Clorofila (log)",   temp_mean = "Temperatura", ice_cover = "Cobertura de gelo")
eixo_x  <- c(lchl = "Clorofila a integrada", temp_mean = "Temperatura média da água",
             ice_cover = "Cobertura de gelo")
cor_var <- c(lchl = "#009E73", temp_mean = "#D55E00", ice_cover = "#0072B2")

virgula <- function(x, casas = 2) formatC(x, format = "f", digits = casas, decimal.mark = ",")
texto_p <- function(p) ifelse(p < 0.001, "p < 0,001", paste0("p = ", virgula(p, 3)))

fonte_dados <- paste("Dados: ARKV.csv, 48 estações em 4 transectos, cruzeiro ARK V/2 do RV Polarstern,",
                     "junho de 1988 (H.-J. Hirche, dados não publicados).")


# 1. Ler o ARKV.csv e criar as variáveis em log --------------------------------
d <- read.csv("data/raw/ARKV.csv", check.names = FALSE)
names(d) <- c("transect", "station", "egg_production", "ice_cover", "chl_integrated", "temp_mean")
d$transect <- factor(paste0("T", d$transect))
cc     <- min(d$egg_production[d$egg_production > 0]) / 2   # constante do log
d$y    <- log(d$egg_production + cc)
d$lchl <- log(d$chl_integrated)
n      <- nrow(d)


# =============================================================================
# ETAPA 1. O modelo conjunto e seus coeficientes
# =============================================================================
FORMULA <- y ~ lchl + temp_mean + ice_cover
m <- lm(FORMULA, data = d)
print(summary(m))

# IC por bootstrap: sorteia as 48 estações com reposição e reajusta o modelo
set.seed(SEMENTE)
boot <- matrix(NA, nrow = N_BOOT, ncol = 4)
for (i in 1:N_BOOT) {
  sorteio <- d[sample.int(n, replace = TRUE), ]
  boot[i, ] <- coef(lm(FORMULA, data = sorteio))
}

# Coeficientes padronizados: mesmo modelo com tudo em escala z (média 0, DP 1).
# Servem para comparar variáveis com unidades diferentes.
mz <- lm(scale(y) ~ scale(lchl) + scale(temp_mean) + scale(ice_cover), data = d)
ic_z <- confint(mz)[-1, ]                              # [-1, ] tira o intercepto

cf <- summary(m)$coefficients                          # estimativa, EP, t, p
ic <- confint(m)                                       # IC 95% teórico

coefs <- data.frame(term            = rownames(cf),
                    variable        = c("(Intercept)", nome_en[V]),
                    estimate        = round(cf[, 1], 3),
                    se              = round(cf[, 2], 3),
                    ci_low          = round(ic[, 1], 3),
                    ci_high         = round(ic[, 2], 3),
                    boot_low        = round(apply(boot, 2, quantile, 0.025), 3),   # por coluna
                    boot_high       = round(apply(boot, 2, quantile, 0.975), 3),
                    p               = signif(cf[, 4], 3),
                    factor_per_unit = c(NA, round(exp(cf[-1, 1]), 2)),   # exp(b): fator multiplicativo
                    standardized    = c(NA, round(coef(mz)[-1], 2)),
                    std_low         = c(NA, round(ic_z[, 1], 2)),
                    std_high        = c(NA, round(ic_z[, 2], 2)),
                    row.names       = NULL)
write.csv(coefs, "output/cap2b/tables/table_c2b_03_coeficientes.csv", row.names = FALSE)
print(coefs, row.names = FALSE)

r2_modelo <- summary(m)$r.squared
f_global  <- summary(m)$fstatistic
cat("R2 =", round(r2_modelo, 3), "| R2 ajustado =", round(summary(m)$adj.r.squared, 3),
    "| teste F global p =", signif(pf(f_global[1], 3, df.residual(m), lower.tail = FALSE), 3), "\n")


# =============================================================================
# ETAPA 2. Testes do modelo
# =============================================================================
# (a) F parcial: tirar cada variável piora o modelo que tem as outras duas?
f_parcial <- drop1(m, test = "F")

# (b) VIF (colinearidade): diagonal da inversa da matriz de correlação; > 5 preocupa
vif <- diag(solve(cor(d[, V])))

# (c) Interações: o efeito do alimento depende da temperatura? Do gelo?
f_temp <- anova(m, lm(y ~ lchl * temp_mean + ice_cover, data = d))
f_gelo <- anova(m, lm(y ~ lchl * ice_cover + temp_mean, data = d))

# (d) Normalidade dos resíduos (Shapiro-Wilk)
sw <- shapiro.test(resid(m))

# (e) Breusch-Pagan, à mão: a variância dos resíduos muda com as variáveis?
#     Regride os resíduos ao quadrado nas variáveis; n·R² segue qui-quadrado com 3 gl.
auxiliar <- lm(resid(m)^2 ~ lchl + temp_mean + ice_cover, data = d)
bp_estat <- n * summary(auxiliar)$r.squared
bp_p     <- pchisq(bp_estat, df = 3, lower.tail = FALSE)

# (f) Estações influentes (distância de Cook > 4/n)
cook <- cooks.distance(m)
influentes <- d$station[cook > 4 / n]

# (g) Teste RESET de Ramsey: faltou curvatura? Acrescenta o quadrado e o cubo dos
#     valores ajustados; se melhoram o modelo (p < 0,05), retas não bastam.
d_reset    <- d
d_reset$f2 <- fitted(m)^2
d_reset$f3 <- fitted(m)^3
m_reset    <- lm(y ~ lchl + temp_mean + ice_cover + f2 + f3, data = d_reset)
reset_p    <- anova(m, m_reset)$`Pr(>F)`[2]

# (h) Termo quadrático da clorofila: negativo e significativo = a resposta satura
quad_chl <- summary(lm(y ~ lchl + I(lchl^2) + temp_mean + ice_cover, data = d))$coefficients["I(lchl^2)", ]

testes <- rbind(
  data.frame(test = paste("Partial F:", nome_en[V]), statistic = round(f_parcial$`F value`[-1], 2),
             df = paste0("1, ", df.residual(m)), p = signif(f_parcial$`Pr(>F)`[-1], 3),
             reading = "does the variable improve the model that already has the other two?"),
  data.frame(test = paste("VIF:", nome_en[V]), statistic = round(vif, 2), df = NA, p = NA,
             reading = "collinearity; above 5 would be a concern"),
  data.frame(test = "Interaction log(Chl) x temperature", statistic = round(f_temp$F[2], 2),
             df = paste0(f_temp$Df[2], ", ", f_temp$Res.Df[2]), p = signif(f_temp$`Pr(>F)`[2], 3),
             reading = "does the food effect depend on temperature? (exploratory)"),
  data.frame(test = "Interaction log(Chl) x ice", statistic = round(f_gelo$F[2], 2),
             df = paste0(f_gelo$Df[2], ", ", f_gelo$Res.Df[2]), p = signif(f_gelo$`Pr(>F)`[2], 3),
             reading = "does the food effect depend on ice?"),
  data.frame(test = "Shapiro-Wilk on residuals", statistic = round(sw$statistic, 3), df = NA,
             p = signif(sw$p.value, 3), reading = "p > 0.05: residuals compatible with a normal distribution"),
  data.frame(test = "Breusch-Pagan (residual variance)", statistic = round(bp_estat, 2), df = "3",
             p = signif(bp_p, 3), reading = "p > 0.05: residual variance compatible with constant"),
  data.frame(test = "RESET (unmodelled curvature)", statistic = NA, df = "2", p = signif(reset_p, 3),
             reading = "p < 0.05: curvature the linear model does not capture"),
  data.frame(test = "Quadratic term of log(Chl)", statistic = round(quad_chl[["t value"]], 2),
             df = paste0("1, ", df.residual(m) - 1), p = signif(quad_chl[["Pr(>|t|)"]], 3),
             reading = "negative and significant: the food response saturates"),
  data.frame(test = "Influential stations (Cook > 4/n)", statistic = length(influentes), df = NA, p = NA,
             reading = paste(ifelse(length(influentes) == 1, "station", "stations"),
                             paste(influentes, collapse = ", "))))
rownames(testes) <- NULL
write.csv(testes, "output/cap2b/tables/table_c2b_03_testes.csv", row.names = FALSE)
print(testes, row.names = FALSE)


# =============================================================================
# ETAPA 3. Partição de Shapley do R²
# =============================================================================
# Com 3 variáveis há 3! = 6 ordens de entrada no modelo. Em cada ordem, cada
# variável ganha o aumento de R² que traz ao entrar; a parcela da variável é a
# média nas 6 ordens. As parcelas somam o R² do modelo completo.
r2_de <- function(variaveis) {
  if (length(variaveis) == 0) return(0)
  formula_v <- as.formula(paste("y ~", paste(variaveis, collapse = "+")))
  summary(lm(formula_v, data = d))$r.squared
}

ordens <- list(c(1, 2, 3), c(1, 3, 2), c(2, 1, 3), c(2, 3, 1), c(3, 1, 2), c(3, 2, 1))
shapley <- c(lchl = 0, temp_mean = 0, ice_cover = 0)
for (ordem in ordens) {
  for (posicao in 1:3) {
    antes <- V[ordem[seq_len(posicao - 1)]]          # variáveis que já entraram
    v     <- V[ordem[posicao]]                       # a que entra agora
    ganho <- r2_de(c(antes, v)) - r2_de(antes)
    shapley[v] <- shapley[v] + ganho / length(ordens)
  }
}
sh <- data.frame(variable   = nome_en[V],
                 shapley_R2 = round(shapley, 3),
                 share_pct  = round(100 * shapley / sum(shapley), 1),
                 row.names  = NULL)
write.csv(sh, "output/cap2b/tables/table_c2b_03_shapley.csv", row.names = FALSE)
print(sh, row.names = FALSE)


# =============================================================================
# ETAPA 4. Sensibilidade à constante c do log
# =============================================================================
# O valor de c muda a distância entre as estações sem ovos e as demais. Se as
# conclusões dependessem de c, não seriam confiáveis.
sens <- data.frame()
for (k in c(cc, 0.1, 1)) {
  mk <- lm(log(egg_production + k) ~ lchl + temp_mean + ice_cover, data = d)
  ck <- summary(mk)$coefficients
  linha <- data.frame(c = k, variable = nome_en[V], estimate = round(ck[V, 1], 3),
                      p = signif(ck[V, 4], 3), R2 = round(summary(mk)$r.squared, 3), row.names = NULL)
  sens <- rbind(sens, linha)
}
write.csv(sens, "output/cap2b/tables/table_c2b_03_sensibilidade_c.csv", row.names = FALSE)


# =============================================================================
# ETAPA 5. Hipóteses: decisão com correção de Holm
# =============================================================================
# Testes UNILATERAIS (a hipótese diz a direção): H1 e H2 esperam efeito > 0;
# H3 espera efeito < 0. Usa a estatística t do modelo conjunto.
gl <- df.residual(m)
p_h1 <- pt( cf["lchl", 3],      gl, lower.tail = FALSE)      # esperado: positivo
p_h2 <- pt( cf["temp_mean", 3], gl, lower.tail = FALSE)      # esperado: positivo
p_h3 <- pt(-cf["ice_cover", 3], gl, lower.tail = FALSE)      # esperado: negativo

hip <- data.frame(hypothesis    = c("H1: more chlorophyll (food) -> more eggs",
                                    "H2: warmer water -> more eggs",
                                    "H3: more ice -> fewer eggs"),
                  expected_sign = c("+", "+", "-"),
                  estimate      = round(cf[V, 1], 3),
                  standardized  = round(coef(mz)[-1], 2),
                  p_one_sided   = signif(c(p_h1, p_h2, p_h3), 3))
hip$p_holm <- signif(p.adjust(hip$p_one_sided, method = "holm"), 3)

# Decisão: apoiada se p corrigido < 0,05; se não, diz se o sinal foi o contrário
hip$decision <- "not supported"
hip$decision[hip$p_holm < ALFA] <- "supported"
sinal_esperado <- ifelse(hip$expected_sign == "+", 1, -1)
contrario <- hip$p_holm >= ALFA & sign(hip$estimate) != sinal_esperado
hip$decision[contrario] <- "not supported (sign opposite to expected, not significant)"

# H4: a clorofila tem a maior parcela do R²?
lider <- sh$variable[which.max(sh$shapley_R2)]
if (lider == nome_en[["lchl"]]) {
  decisao_h4 <- sprintf("supported (%s%% of explained R2)", sh$share_pct[sh$variable == lider])
} else {
  decisao_h4 <- paste("not supported: the largest share belongs to", lider)
}
hip <- rbind(hip, data.frame(hypothesis = "H4: food is the factor that explains egg production most",
                             expected_sign = NA, estimate = NA, standardized = NA,
                             p_one_sided = NA, p_holm = NA, decision = decisao_h4))
rownames(hip) <- NULL
write.csv(hip, "output/cap2b/tables/table_c2b_03_hipoteses.csv", row.names = FALSE)
print(hip, row.names = FALSE)


# =============================================================================
# ETAPA 6. Interação exploratória: o efeito do alimento muda com a temperatura?
# =============================================================================
# Com o termo log(Chl) x temperatura, a inclinação da clorofila passa a ser
#   b1 + b_int · temperatura
# isto é, muda conforme a temperatura da água. Como essa interação não estava
# na hipótese, conferimos se ela resiste a outros valores de c, à retirada das
# 6 estações sem ovos e à retirada das estações influentes.
FORMULA_INT <- y ~ lchl * temp_mean + ice_cover
mi <- lm(FORMULA_INT, data = d)

testa_interacao <- function(D, rotulo) {
  sem_int <- lm(FORMULA, data = D)
  com_int <- lm(FORMULA_INT, data = D)
  teste   <- anova(sem_int, com_int)
  data.frame(check       = rotulo,
             n           = nrow(D),
             interaction = round(coef(com_int)[["lchl:temp_mean"]], 3),
             p_F         = signif(teste$`Pr(>F)`[2], 3),
             delta_AIC   = round(AIC(com_int) - AIC(sem_int), 1))
}

inter <- testa_interacao(d, sprintf("all stations, c = %s", cc))
for (k in c(0.1, 0.5, 1)) {
  D <- d
  D$y <- log(D$egg_production + k)
  inter <- rbind(inter, testa_interacao(D, paste("all stations, c =", k)))
}
inter <- rbind(inter, testa_interacao(d[d$egg_production > 0, ], "without the 6 stations with no eggs"))
inter <- rbind(inter, testa_interacao(d[cooks.distance(mi) <= 4 / n, ],
                                      "without the influential stations of the interaction model"))

# Inclinação da clorofila em temperaturas típicas (percentis), com teste t.
# Variância de (b1 + T·b_int) = Var(b1) + T²·Var(b_int) + 2·T·Cov(b1, b_int)
b_int <- coef(mi)
V_int <- vcov(mi)
temperaturas <- quantile(d$temp_mean, c(0.10, 0.25, 0.50, 0.75, 0.90))
inclinacao   <- b_int[["lchl"]] + temperaturas * b_int[["lchl:temp_mean"]]
ep_inclin    <- sqrt(V_int["lchl", "lchl"] + temperaturas^2 * V_int["lchl:temp_mean", "lchl:temp_mean"] +
                     2 * temperaturas * V_int["lchl", "lchl:temp_mean"])
p_inclin     <- 2 * pt(-abs(inclinacao / ep_inclin), df.residual(mi))

inclinacoes <- data.frame(check = paste0("slope of log(Chl) at ", formatC(temperaturas, format = "f", digits = 1),
                                         " degC (percentile ", c(10, 25, 50, 75, 90), ")"),
                          n = n,
                          interaction = round(inclinacao, 3),
                          p_F = signif(p_inclin, 3),
                          delta_AIC = NA,
                          row.names = NULL)
inter <- rbind(inter, inclinacoes)
print(inter, row.names = FALSE)     # a tabela é gravada na etapa 9, junto com os estratos


# =============================================================================
# ETAPA 7. Figura 3: o modelo conjunto em três painéis
# =============================================================================
# a) efeitos padronizados com IC 95%
ef <- coefs[-1, ]
ef$v <- V
ef$variavel <- factor(nome_pt[V], levels = rev(nome_pt[V]))
ef$texto <- paste0(ifelse(ef$standardized > 0, "+", ""), virgula(ef$standardized), "\n", texto_p(ef$p))

pa <- ggplot(ef, aes(x = standardized, y = variavel, colour = v)) +
  geom_vline(xintercept = 0, colour = "grey40") +
  geom_errorbar(aes(xmin = std_low, xmax = std_high), width = 0.18, linewidth = 0.8, orientation = "y") +
  geom_point(size = 3.2) +
  geom_text(aes(label = texto), vjust = -0.55, size = 2.6, colour = "grey15", lineheight = 0.9) +
  scale_colour_manual(values = cor_var, guide = "none") +
  scale_y_discrete(expand = expansion(add = c(0.6, 1))) +
  labs(x = "Efeito de +1 desvio-padrão da variável\n(em desvios-padrão de log ovos)", y = NULL,
       title = "a) Efeito de cada variável,\ncom as outras fixas")

# b) parcela do R² de cada variável (Shapley)
sh$v <- V
sh$variavel <- factor(nome_pt[V], levels = rev(nome_pt[V]))
pb <- ggplot(sh, aes(x = share_pct, y = variavel, fill = v)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = paste0(virgula(share_pct, 1), "%")), hjust = -0.15, size = 3) +
  scale_fill_manual(values = cor_var, guide = "none") +
  scale_x_continuous(limits = c(0, 100), expand = expansion(mult = c(0, 0.02))) +
  labs(x = sprintf("Parcela do R² (total = %s)", virgula(r2_modelo)), y = NULL,
       title = "b) Quanto cada variável\nexplica")

# c) resíduos parciais (componente + resíduo): para cada variável, o eixo y é
#    log(ovos + c) já descontado o efeito das outras duas, isto é,
#    resíduo do modelo + coeficiente x (variável - média da variável).
#    A reta tem a inclinação do modelo conjunto: mostra o efeito PARCIAL.
residuo_parcial <- function(v) {
  dados <- data.frame(x = d[[v]], parcial = resid(m) + coef(m)[[v]] * (d[[v]] - mean(d[[v]])))
  if (v == "lchl") dados$x <- exp(dados$x)                      # eixo em mg m-2
  g <- ggplot(dados, aes(x = x, y = parcial)) +
    geom_hline(yintercept = 0, colour = "grey80") +
    geom_point(shape = 21, size = 2, fill = cor_var[[v]], colour = "grey15", stroke = 0.3, alpha = 0.85) +
    geom_smooth(method = "lm", formula = y ~ x, colour = cor_var[[v]], fill = cor_var[[v]],
                alpha = 0.18, linewidth = 1.1) +
    labs(x = eixo_x[[v]], y = NULL)
  if (v == "lchl") {
    g <- g + scale_x_log10(breaks = c(10, 30, 100)) +
      labs(y = "log(ovos + c), descontado o\nefeito das outras variáveis",
           title = "c) Efeito parcial\n(resíduos parciais)")
  }
  return(g)
}
pc1 <- residuo_parcial("lchl")
pc2 <- residuo_parcial("temp_mean")
pc3 <- residuo_parcial("ice_cover")

legenda3 <- paste(
  sprintf("Regressão linear múltipla de log(ovos + c) com log(clorofila), temperatura e gelo, ajustada com as 48 estações (R² = %s).",
          virgula(r2_modelo)),
  "a) Coeficientes padronizados com intervalo de confiança de 95%; o valor-p testa efeito igual a zero.",
  "b) Partição de Shapley: a variância explicada dividida entre as variáveis, incluindo a parte compartilhada.",
  "c) Resíduos parciais: cada ponto é uma estação, com o efeito das outras duas variáveis descontado; a reta tem a inclinação",
  "do modelo conjunto (faixa: IC 95%). Inclinação plana (gelo) = sem efeito próprio. Tabelas: table_c2b_03_coeficientes,",
  "table_c2b_03_shapley e table_c2b_03_testes.", fonte_dados)
legenda3 <- paste(strwrap(legenda3, width = 125), collapse = "\n")

fig3 <- (pa | pb) / (pc1 | pc2 | pc3) +
  plot_layout(heights = c(1, 1)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
fig3 <- fig3 + plot_annotation(
  title   = "As três variáveis juntas: alimento domina, temperatura soma, gelo sem efeito próprio",
  caption = legenda3)
ggsave("output/cap2b/figures/fig_c2b_03_modelo_conjunto.png", fig3,
       width = 7.2, height = 7.6, dpi = 300, device = ragg::agg_png, bg = "white")


# =============================================================================
# ETAPA 8. Figura 4: diagnóstico do modelo
# =============================================================================
# Um modelo só merece confiança se os resíduos (observado - ajustado) se
# comportam como o modelo supõe. Quatro verificações clássicas:
diag_dados <- data.frame(ajustado = fitted(m), residuo = resid(m), padronizado = rstandard(m),
                         cook = cook, observado = d$y, station = d$station, ordem = 1:n)

# Conferência citada na legenda d): o modelo sem as estações influentes
m_sem <- lm(FORMULA, data = d[cook <= 4 / n, ])
p_sem <- summary(m_sem)$coefficients[, 4]

q1 <- ggplot(diag_dados, aes(x = ajustado, y = observado)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", colour = "grey40") +
  geom_point(shape = 21, fill = "#CC79A7", colour = "grey15", size = 2.2, stroke = 0.3) +
  labs(x = "Ajustado pelo modelo, log(ovos + c)", y = "Observado, log(ovos + c)",
       title = sprintf("a) Observado x ajustado (R² = %s)", virgula(r2_modelo)))

q2 <- ggplot(diag_dados, aes(x = ajustado, y = residuo)) +
  geom_hline(yintercept = 0, colour = "grey40") +
  geom_point(shape = 21, fill = "grey60", colour = "grey15", size = 2.2, stroke = 0.3) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, colour = "#D55E00", linewidth = 0.8, span = 0.9) +
  labs(x = "Ajustado, log(ovos + c)", y = "Resíduo", title = "b) Resíduos x ajustado: há curvatura")

q3 <- ggplot(diag_dados, aes(sample = padronizado)) +
  stat_qq_line(colour = "grey40", linetype = "dashed") +
  stat_qq(shape = 21, fill = "grey60", colour = "grey15", size = 2.2, stroke = 0.3) +
  labs(x = "Quantis teóricos da normal", y = "Resíduo padronizado", title = "c) Normalidade dos resíduos")

q4 <- ggplot(diag_dados, aes(x = ordem, y = cook)) +
  geom_hline(yintercept = 4 / n, linetype = "dashed", colour = "#D55E00") +
  geom_segment(aes(xend = ordem, y = 0, yend = cook), colour = "grey50") +
  geom_point(size = 1.6) +
  geom_text(data = diag_dados[diag_dados$cook > 4 / n, ], aes(label = paste("estação", station)),
            hjust = 0, nudge_x = 1.2, size = 2.6) +
  scale_y_continuous(expand = expansion(mult = c(0.02, 0.12))) +
  labs(x = "Estações, na ordem do arquivo", y = "Distância de Cook",
       title = "d) Estações influentes (acima da linha)")

legenda4 <- paste(
  "a) Pontos perto da diagonal: o modelo reproduz bem as estações; os 6 pontos alinhados na base são as estações sem ovos.",
  "b) Os resíduos formam um arco (linha: tendência suavizada): o modelo de retas subestima as estações do meio e superestima",
  sprintf("as dos extremos. O teste RESET confirma (%s). A causa é a saturação da resposta ao alimento (termo quadrático de log Chl, %s)",
          texto_p(reset_p), texto_p(quad_chl[["Pr(>|t|)"]])),
  sprintf("e a interação com a temperatura (Figura 5). A variância é constante (Breusch-Pagan %s).", texto_p(bp_p)),
  sprintf("c) Resíduos sobre a reta: compatíveis com a distribuição normal (Shapiro-Wilk %s).", texto_p(sw$p.value)),
  sprintf("d) Distância de Cook: quanto cada estação muda o ajuste; linha = 4/n. Sem a(s) estação(ões) marcada(s) (%s), a clorofila e a temperatura",
          paste(influentes, collapse = ", ")),
  sprintf("mantêm efeito positivo e significativo (%s e %s) e o gelo continua sem efeito (%s).",
          texto_p(p_sem[["lchl"]]), texto_p(p_sem[["temp_mean"]]), texto_p(p_sem[["ice_cover"]])),
  fonte_dados)
legenda4 <- paste(strwrap(legenda4, width = 125), collapse = "\n")

fig4 <- (q1 | q2) / (q3 | q4) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
fig4 <- fig4 + plot_annotation(title   = "Diagnóstico do modelo conjunto: resíduos normais, mas com curvatura",
                               caption = legenda4)
ggsave("output/cap2b/figures/fig_c2b_04_diagnostico.png", fig4,
       width = 7.2, height = 6.6, dpi = 300, device = ragg::agg_png, bg = "white")


# =============================================================================
# ETAPA 9. Figura 5: a interação alimento x temperatura (exploratória)
# =============================================================================
# a) Análise estratificada, a forma mais simples de ver uma interação: as
#    estações são separadas em três classes de temperatura e, DENTRO de cada
#    classe, calcula-se a correlação de Spearman e a regressão simples de
#    log(ovos + c) contra log(clorofila).
# b) Inclinação da clorofila em cada temperatura, pelo modelo com interação,
#    com IC 95%: onde a faixa cruza o zero, o efeito do alimento deixa de ser detectável.
classes <- c("Água fria (< -1 °C)", "Intermediária (-1 a 0 °C)", "Água quente (> 0 °C)")
classes_en <- c("cold (< -1 degC)", "intermediate (-1 to 0 degC)", "warm (> 0 degC)")
d$classe_t <- cut(d$temp_mean, breaks = c(-Inf, -1, 0, Inf), labels = classes)
cor_classe <- c("#2166AC", "#7F7F7F", "#B2182B")
names(cor_classe) <- classes

estratos <- data.frame()
for (i in 1:3) {
  x  <- d[d$classe_t == classes[i], ]
  sp <- suppressWarnings(cor.test(x$egg_production, x$chl_integrated, method = "spearman", exact = FALSE))
  mk <- lm(y ~ lchl, data = x)
  por_transecto <- table(droplevels(x$transect))
  linha <- data.frame(check       = paste("stratum:", classes_en[i]),
                      n           = nrow(x),
                      interaction = round(coef(mk)[["lchl"]], 3),          # aqui: inclinação no estrato
                      p_F         = signif(summary(mk)$coefficients["lchl", 4], 3),
                      delta_AIC   = NA,
                      rho         = round(unname(sp$estimate), 2),
                      p_rho       = signif(sp$p.value, 3),
                      transects   = paste(names(por_transecto), por_transecto, sep = ":", collapse = " "))
  estratos <- rbind(estratos, linha)
}

# Tabela final da interação: testes da etapa 6 + estratos
inter$rho <- NA
inter$p_rho <- NA
inter$transects <- NA
write.csv(rbind(inter, estratos), "output/cap2b/tables/table_c2b_03_interacao.csv", row.names = FALSE)

# Painel a
estratos$classe_t <- factor(classes, levels = classes)
estratos$rotulo   <- sprintf("n = %d\nrho = %s (%s)", estratos$n, virgula(estratos$rho), texto_p(estratos$p_rho))
escala_log_c <- scales::trans_new("log_c", transform = function(x) log(x + cc), inverse = function(x) exp(x) - cc)

r5a <- ggplot(d, aes(x = chl_integrated, y = egg_production)) +
  geom_smooth(aes(colour = classe_t, fill = classe_t), method = "lm", formula = y ~ x, alpha = 0.15, linewidth = 1) +
  geom_point(aes(fill = classe_t), shape = 21, size = 2.2, colour = "grey15", stroke = 0.3) +
  geom_text(data = estratos, aes(x = 7, y = Inf, label = rotulo), hjust = 0, vjust = 1.2, size = 2.6, lineheight = 0.95) +
  facet_wrap(~ classe_t, nrow = 1) +
  scale_x_log10(breaks = c(10, 30, 100)) +
  scale_y_continuous(trans = escala_log_c, breaks = c(0, 0.1, 1, 10), labels = c("0", "0,1", "1", "10"),
                     expand = expansion(mult = c(0.04, 0.3))) +
  scale_colour_manual(values = cor_classe, guide = "none") +
  scale_fill_manual(values = cor_classe, guide = "none") +
  labs(x = "Clorofila a integrada (mg m⁻², escala log)", y = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹, escala log)",
       title = "a) Ovos x alimento dentro de cada classe de temperatura")

# Painel b: inclinação da clorofila numa grade de temperaturas, com IC 95%
grade_t <- data.frame(t = seq(min(d$temp_mean), max(d$temp_mean), length.out = 200))
grade_t$b  <- b_int[["lchl"]] + grade_t$t * b_int[["lchl:temp_mean"]]
grade_t$ep <- sqrt(V_int["lchl", "lchl"] + grade_t$t^2 * V_int["lchl:temp_mean", "lchl:temp_mean"] +
                   2 * grade_t$t * V_int["lchl", "lchl:temp_mean"])
t_critico <- qt(0.975, df.residual(mi))
grade_t$baixo <- grade_t$b - t_critico * grade_t$ep
grade_t$alto  <- grade_t$b + t_critico * grade_t$ep
# última temperatura em que o IC ainda está todo acima de zero
t_zero <- max(grade_t$t[grade_t$baixo > 0])

r5b <- ggplot(grade_t, aes(x = t, y = b)) +
  geom_hline(yintercept = 0, colour = "grey40") +
  geom_ribbon(aes(ymin = baixo, ymax = alto), fill = "#009E73", alpha = 0.2) +
  geom_line(colour = "#009E73", linewidth = 1.1) +
  geom_rug(data = d, aes(x = temp_mean), inherit.aes = FALSE, sides = "b", colour = "grey30") +
  geom_vline(xintercept = t_zero, linetype = "dashed", colour = "grey30") +
  annotate("text", x = t_zero, y = max(grade_t$alto), hjust = -0.05, vjust = 1, size = 2.7,
           label = sprintf("acima de %s °C, o IC\ninclui zero", virgula(t_zero, 1))) +
  labs(x = "Temperatura média da água (°C)", y = "Efeito do alimento\n(inclinação de log ovos por log Chl)",
       title = "b) Efeito do alimento conforme a temperatura")

p_c1 <- inter$p_F[inter$check == "all stations, c = 1"]
legenda5 <- paste(
  sprintf("Modelo log(ovos + c) ~ log(clorofila) x temperatura + gelo (R² = %s; interação p = %s; AIC %s menor que o modelo sem interação).",
          virgula(summary(mi)$r.squared), virgula(inter$p_F[1], 3), virgula(-inter$delta_AIC[1], 1)),
  "a) Estações separadas por classe de temperatura; em cada classe, regressão simples de log(ovos + c) contra log(clorofila) (faixa:",
  "IC 95%) e correlação de Spearman. Nas águas fria e intermediária, ovos e alimento sobem juntos; na água quente, não.",
  "b) Inclinação da clorofila em cada temperatura, pelo modelo com interação, com IC 95%; traços no eixo: as estações.",
  "A interação não fazia parte da hipótese inicial: é exploratória. Ela se mantém sem as estações sem ovos e sem as influentes,",
  sprintf("mas enfraquece quando c aumenta (p = %s com c = 1). Há poucas estações quentes, todas em T4. Tabela: table_c2b_03_interacao.",
          virgula(p_c1, 2)),
  fonte_dados)
legenda5 <- paste(strwrap(legenda5, width = 125), collapse = "\n")

fig5 <- r5a / r5b +
  plot_layout(heights = c(1, 0.9)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
fig5 <- fig5 + plot_annotation(
  title   = "Resultado exploratório: o efeito do alimento depende da temperatura da água",
  caption = legenda5)
ggsave("output/cap2b/figures/fig_c2b_05_interacao.png", fig5,
       width = 7.2, height = 7.4, dpi = 300, device = ragg::agg_png, bg = "white")

cat("Sem as estações influentes:", paste(names(coef(m_sem))[-1], round(coef(m_sem)[-1], 3), collapse = "; "),
    "| p:", paste(signif(p_sem[-1], 3), collapse = "; "), "\n")
cat("Passo 03 concluído.\n")
