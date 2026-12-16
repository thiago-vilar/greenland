# =============================================================================
# 03_modelos_multivariados.R  –  melhor modelo com várias variáveis e
#                                 importância de cada variável
# -----------------------------------------------------------------------------
# O QUE FAZ : avalia o efeito CONJUNTO das variáveis sobre a produção de ovos:
#             (1) compara 14 modelos com várias variáveis;
#             (2) mede quanto cada variável explica sozinha;
#             (3) divide o R² entre as variáveis (partição de Shapley);
#             (4) estima o efeito de cada variável no melhor modelo, com uma
#                 regressão robusta (pouco sensível a estações extremas);
#             (5) verifica se os resíduos de estações vizinhas se parecem
#                 (autocorrelação espacial, I de Moran).
# POR QUÊ   : as variáveis ambientais andam juntas (onde há gelo, a água é fria e
#             menos salina). Só um modelo conjunto separa o efeito de cada uma.
# n = 47: a estação 105 não tem CTD, portanto não tem salinidade nem massa d'água.
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_03_comparacao.csv    (14 modelos, AIC e R²)
#         output/cap2a/tables/table_c2a_03_uma_variavel.csv  (cada variável sozinha)
#         output/cap2a/tables/table_c2a_03_shapley.csv       (partição do R²)
#         output/cap2a/tables/table_c2a_03_coeficientes.csv  (melhor modelo, robusto)
#         output/cap2a/tables/table_c2a_03_moran.csv         (I de Moran dos resíduos)
#         output/cap2a/figures/fig_c2a_03_variable_importance.png
# PACOTES: robustbase, mgcv, ape, ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)
library(robustbase)
library(mgcv)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

controle_mm <- lmrob.control(setting = "KS2014", maxit.scale = 1000)   # regressão robusta MM
SEMENTE <- 20261210                                                     # semente do sorteio
# Réplicas do bootstrap. Para um teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))


# 1. Ler os dados (só as 47 estações com salinidade) ----------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$transect   <- factor(d$transect)
d$water_mass <- factor(d$water_mass, levels = c("nao_polar", "polar"))

s <- d[!is.na(d$s80), ]
s$E   <- s$egg_production
s$chl <- s$chl_integrated
cc    <- s$c_log[1]


# 2. Ajustar os modelos candidatos ------------------------------------------------
# (a) resposta log(EPR + c): lm, regressão robusta e GAM (curvas suaves s())
modelos_log <- list()
modelos_log[["Linear: lchl + temp + ice"]]            <- lm(y ~ lchl + temp_mean + ice_cover, data = s)
modelos_log[["Linear: lchl + temp + ice + transect"]] <- lm(y ~ lchl + temp_mean + ice_cover + transect, data = s)
modelos_log[["Linear: lchl + salinity + ice"]]        <- lm(y ~ lchl + s80 + ice_cover, data = s)
modelos_log[["Linear: lchl + temp + salinity + ice"]] <- lm(y ~ lchl + temp_mean + s80 + ice_cover, data = s)
modelos_log[["Linear: lchl x water mass + ice"]]      <- lm(y ~ lchl * water_mass + ice_cover, data = s)
modelos_log[["Robust MM: lchl + salinity + ice"]]     <- lmrob(y ~ lchl + s80 + ice_cover, data = s, control = controle_mm)
modelos_log[["GAM: s(lchl) + s(temp) + ice"]]         <- gam(y ~ s(lchl, k = 5) + s(temp_mean, k = 5) + ice_cover,
                                                             data = s, method = "REML")
modelos_log[["GAM: s(lchl) + s(salinity) + ice"]]     <- gam(y ~ s(lchl, k = 5) + s(s80, k = 5) + ice_cover,
                                                             data = s, method = "REML")
modelos_log[["GAM: s(lchl, by water mass) + ice"]]    <- gam(y ~ water_mass + s(lchl, by = water_mass, k = 5) + ice_cover,
                                                             data = s, method = "REML")

# (b) resposta em ovos: Tweedie (admite zeros) e curvas de Holling III
modelos_ovos <- list()
modelos_ovos[["Tweedie GLM: lchl + temp + ice"]]           <- gam(E ~ lchl + temp_mean + ice_cover,
                                                                  data = s, family = tw(), method = "REML")
modelos_ovos[["Tweedie GAM: s(lchl) + s(temp) + ice"]]     <- gam(E ~ s(lchl, k = 5) + s(temp_mean, k = 5) + ice_cover,
                                                                  data = s, family = tw(), method = "REML")
modelos_ovos[["Tweedie GAM: s(lchl) + s(salinity) + ice"]] <- gam(E ~ s(lchl, k = 5) + s(s80, k = 5) + ice_cover,
                                                                  data = s, family = tw(), method = "REML")
# Holling III com o máximo (Emax) diferente na Água Polar (Ep) e fora dela (En)
modelos_ovos[["Holling III, Emax by water mass"]] <-
  nls(E ~ ifelse(water_mass == "polar", Ep, En) * chl^2 / (K^2 + chl^2), data = s,
      start = list(Ep = 3, En = 6, K = 20))
# Holling III com o máximo crescendo com a temperatura: Emax = exp(a + b * temp)
modelos_ovos[["Holling III, Emax = exp(a + b temp)"]] <-
  nls(E ~ exp(a + b * temp_mean) * chl^2 / (K^2 + chl^2), data = s,
      start = list(a = log(4), b = 0.2, K = 20))


# 3. Tabela de comparação --------------------------------------------------------
# R2_or_dev_expl: R² (lm), deviance explicada (GAM/Tweedie) ou 1 - SQres/SQtot (nls).
# R2_eggs: R² na escala de ovos (mesma régua para todos).
# AIC: só para lm e GAM com resposta em log (comparáveis entre si).
r2_em_ovos <- function(previsto) {
  1 - sum((s$E - previsto)^2) / sum((s$E - mean(s$E))^2)
}

tabela <- data.frame()
for (nome in names(modelos_log)) {
  m <- modelos_log[[nome]]
  if (inherits(m, "gam")) {
    r2 <- summary(m)$dev.expl
  } else {
    r2 <- summary(m)$r.squared
  }
  if (inherits(m, "lmrob")) {
    aic <- NA                                       # o robusto não tem verossimilhança
  } else {
    aic <- round(AIC(m), 1)
  }
  previsto_ovos <- pmax(exp(as.numeric(predict(m, s))) - cc, 0)
  linha <- data.frame(model = nome, response_scale = "log(EPR + c)",
                      R2_or_dev_expl = round(r2, 3), AIC = aic,
                      R2_eggs = round(r2_em_ovos(previsto_ovos), 3))
  tabela <- rbind(tabela, linha)
}
for (nome in names(modelos_ovos)) {
  m <- modelos_ovos[[nome]]
  if (inherits(m, "gam")) {
    r2 <- summary(m)$dev.expl
    previsto_ovos <- pmax(as.numeric(predict(m, s, type = "response")), 0)
  } else {
    r2 <- 1 - sum(resid(m)^2) / sum((s$E - mean(s$E))^2)
    previsto_ovos <- pmax(as.numeric(predict(m, s)), 0)
  }
  linha <- data.frame(model = nome, response_scale = "EPR",
                      R2_or_dev_expl = round(r2, 3), AIC = NA,
                      R2_eggs = round(r2_em_ovos(previsto_ovos), 3))
  tabela <- rbind(tabela, linha)
}

# delta AIC e peso de Akaike (só entre os modelos com AIC)
tabela$delta_AIC <- round(tabela$AIC - min(tabela$AIC, na.rm = TRUE), 1)
tabela$akaike_weight <- NA
tem_aic <- !is.na(tabela$AIC)
delta   <- tabela$AIC[tem_aic] - min(tabela$AIC[tem_aic])
tabela$akaike_weight[tem_aic] <- round(exp(-delta / 2) / sum(exp(-delta / 2)), 3)

# Ordem: primeiro os que têm AIC (do melhor ao pior), depois os demais por R²
tabela <- tabela[order(is.na(tabela$AIC), tabela$delta_AIC, -tabela$R2_or_dev_expl), ]
write.csv(tabela, "output/cap2a/tables/table_c2a_03_comparacao.csv", row.names = FALSE)
print(tabela, row.names = FALSE)


# 4. Cada variável sozinha ---------------------------------------------------------
# Para cada variável: R² do modelo log(EPR + c) ~ variável, AIC e o valor-p do
# teste F (a variável explica mais que a média sozinha?).
variaveis <- c("Chlorophyll" = "lchl", "Temperature" = "temp_mean", "Salinity" = "s80",
               "Ice cover" = "ice_cover", "NO3 drawdown" = "no3_drawdown",
               "Water mass" = "water_mass", "Transect" = "transect")

uma <- data.frame()
for (rotulo in names(variaveis)) {
  formula_v <- as.formula(paste("y ~", variaveis[[rotulo]]))
  m  <- lm(formula_v, data = s)
  fs <- summary(m)$fstatistic                                 # valor F e graus de liberdade
  p  <- pf(fs[1], fs[2], fs[3], lower.tail = FALSE)
  linha <- data.frame(variable = rotulo,
                      R2_log   = round(summary(m)$r.squared, 3),
                      AIC      = round(AIC(m), 1),
                      p_F      = signif(p, 3))
  uma <- rbind(uma, linha)
}
uma <- uma[order(-uma$R2_log), ]
write.csv(uma, "output/cap2a/tables/table_c2a_03_uma_variavel.csv", row.names = FALSE)


# 5. Partição de Shapley do R² (escala log) ----------------------------------------
# Ideia: as variáveis "dividem" o R². Para cada ordem possível de entrada das
# variáveis no modelo, anotamos quanto o R² sobe quando cada uma entra; a parcela
# de uma variável é a média desses ganhos. Assim a parte compartilhada é
# dividida de forma justa, e as parcelas somam o R² do modelo completo.
# Na prática, calculamos o R² de todos os 2^5 = 32 subconjuntos de variáveis.
P       <- c("lchl", "temp_mean", "s80", "ice_cover", "transect")
rotulos <- c("Chlorophyll", "Temperature", "Salinity", "Ice cover", "Transect")
k       <- length(P)

# R² de cada subconjunto, guardado com uma "chave" de texto (nomes em ordem alfabética)
chave <- function(S) paste0("k:", paste(sort(S), collapse = "|"))
R2_sub <- c()
R2_sub[chave(character(0))] <- 0                           # modelo sem variáveis: R² = 0
for (tamanho in 1:k) {
  combinacoes <- combn(P, tamanho)                         # uma coluna por subconjunto
  for (j in 1:ncol(combinacoes)) {
    S <- combinacoes[, j]
    formula_S <- as.formula(paste("y ~", paste(S, collapse = "+")))
    R2_sub[chave(S)] <- summary(lm(formula_S, data = s))$r.squared
  }
}

# Parcela de cada variável p: soma ponderada dos ganhos de R² ao acrescentar p
# a cada subconjunto S das outras variáveis. Peso = |S|! (k-|S|-1)! / k!
shapley <- c()
for (p in P) {
  outras <- setdiff(P, p)
  contribuicoes <- c()
  for (tamanho in 0:(k - 1)) {
    combinacoes <- combn(outras, tamanho)
    for (j in 1:ncol(combinacoes)) {
      S <- combinacoes[, j]
      if (tamanho == 0) S <- character(0)        # subconjunto vazio (nenhuma outra variável)
      peso  <- factorial(length(S)) * factorial(k - length(S) - 1) / factorial(k)
      ganho <- R2_sub[[chave(c(S, p))]] - R2_sub[[chave(S)]]
      contribuicoes <- c(contribuicoes, peso * ganho)
    }
  }
  shapley[p] <- sum(contribuicoes)
}

sh <- data.frame(variable   = rotulos,
                 shapley_R2 = round(shapley, 3),
                 share_pct  = round(100 * shapley / sum(shapley), 1))
sh <- sh[order(-sh$shapley_R2), ]
write.csv(sh, "output/cap2a/tables/table_c2a_03_shapley.csv", row.names = FALSE)
cat("R2 total (5 variáveis) =", round(R2_sub[[chave(P)]], 3), "\n")
print(sh, row.names = FALSE)


# 6. Coeficientes do melhor modelo simples, com estimador robusto ---------------------
# Modelo: log(EPR + c) ~ log(Chl) + salinidade + gelo, regressão robusta MM.
# Valor-p: teste de Wald (Koller & Stahel 2011).
# Intervalo de confiança: "bootstrap robusto rápido" (Salibián-Barrera & Zamar 2002).
#   Em vez de reajustar o modelo robusto em cada sorteio (lento e instável),
#   reaproveita os pesos robustos do ajuste original e corrige a variação com
#   uma matriz linear. A escala dos resíduos fica fixa. As estações são
#   sorteadas DENTRO de cada estrato (aqui, cada massa d'água).
bootstrap_robusto <- function(modelo, estrato, B = N_BOOT, semente = SEMENTE) {
  X  <- model.matrix(modelo)                       # matriz das variáveis explicativas
  y  <- model.response(model.frame(modelo))        # resposta
  b  <- coef(modelo)                               # coeficientes estimados
  u  <- as.numeric(y - X %*% b) / modelo$scale     # resíduos padronizados
  cc_psi <- modelo$control$tuning.psi
  psi    <- modelo$control$psi
  w  <- robustbase::Mpsi(u, cc_psi, psi) / u       # pesos robustos psi(u)/u
  w[!is.finite(w)] <- 1
  dp <- robustbase::Mpsi(u, cc_psi, psi, deriv = 1)                # derivada psi'(u)
  M  <- solve(crossprod(X, dp * X), crossprod(X, w * X))           # matriz de correção

  grupos <- split(seq_along(y), estrato)           # linhas de cada estrato
  replicas <- matrix(NA, nrow = B, ncol = length(b))
  set.seed(semente)
  for (i in 1:B) {
    # sorteio com reposição dentro de cada estrato
    id <- c()
    for (g in grupos) {
      id <- c(id, g[sample.int(length(g), length(g), TRUE)])
    }
    # mínimos quadrados ponderados com os pesos robustos fixos
    b1 <- try(solve(crossprod(X[id, ], w[id] * X[id, ]), crossprod(X[id, ], w[id] * y[id])),
              silent = TRUE)
    if (!inherits(b1, "try-error")) {
      replicas[i, ] <- as.numeric(b + M %*% (b1 - b))
    }
  }

  baixo <- c()
  alto  <- c()
  for (j in 1:length(b)) {
    baixo <- c(baixo, quantile(replicas[, j], 0.025, na.rm = TRUE))
    alto  <- c(alto,  quantile(replicas[, j], 0.975, na.rm = TRUE))
  }
  data.frame(term = names(b), estimate = unname(b), frb_low = unname(baixo),
             frb_high = unname(alto), n_valid = colSums(!is.na(replicas)), row.names = NULL)
}

mm  <- lmrob(y ~ lchl + s80 + ice_cover, data = s, control = controle_mm)
cf  <- summary(mm)$coefficients
frb <- bootstrap_robusto(mm, estrato = s$water_mass)

# Coeficientes padronizados: o mesmo modelo com todas as variáveis em escala z
# (média 0, desvio-padrão 1), para comparar variáveis de unidades diferentes.
mm_padr <- lmrob(scale(y) ~ scale(lchl) + scale(s80) + scale(ice_cover), data = s, control = controle_mm)
padronizado <- coef(mm_padr)[-1]                   # [-1] tira o intercepto

coefs <- data.frame(term         = rownames(cf),
                    estimate     = round(cf[, 1], 3),
                    se           = round(cf[, 2], 3),
                    p_wald       = signif(cf[, 4], 3),
                    frb_low      = round(frb$frb_low, 3),
                    frb_high     = round(frb$frb_high, 3),
                    standardized = round(c(NA, padronizado), 2),
                    row.names    = NULL)
write.csv(coefs, "output/cap2a/tables/table_c2a_03_coeficientes.csv", row.names = FALSE)
print(coefs, row.names = FALSE)


# 7. Autocorrelação espacial dos resíduos (I de Moran) ------------------------------
# Estações vizinhas no mesmo transecto podem ter resíduos parecidos; isso deixaria
# os valores-p otimistas. Peso entre duas estações = 1 / distância entre elas
# (ao longo do transecto, mínimo 1 km); peso 0 entre transectos diferentes.
n <- nrow(s)
pesos <- matrix(0, nrow = n, ncol = n)
for (i in 1:n) {
  for (j in 1:n) {
    if (i != j && s$transect[i] == s$transect[j]) {
      distancia  <- max(abs(s$dist_km[i] - s$dist_km[j]), 1)
      pesos[i, j] <- 1 / distancia
    }
  }
}

moran_robusto <- ape::Moran.I(residuals(mm), pesos)
moran_mqo     <- ape::Moran.I(residuals(lm(y ~ lchl + s80 + ice_cover, data = s)), pesos)
mor <- data.frame(model       = c("robust MM: log(EPR + c) ~ log(Chl) + salinity + ice",
                                  "OLS: log(EPR + c) ~ log(Chl) + salinity + ice"),
                  n           = n,
                  observed_I  = round(c(moran_robusto$observed, moran_mqo$observed), 3),
                  expected_I  = round(c(moran_robusto$expected, moran_mqo$expected), 3),
                  p_two_sided = signif(c(moran_robusto$p.value, moran_mqo$p.value), 3))
write.csv(mor, "output/cap2a/tables/table_c2a_03_moran.csv", row.names = FALSE)
print(mor, row.names = FALSE)


# 8. Figura, painel a: delta AIC dos modelos em log ----------------------------------
t3 <- tabela[!is.na(tabela$AIC), ]

# Tipo de cada modelo (cor no gráfico)
t3$tipo <- "Linear"
t3$tipo[grepl("^Robust", t3$model)] <- "Linear robusto"
t3$tipo[grepl("^GAM", t3$model)]    <- "GAM"
cores_tipo <- c("Linear" = "#999999", "Linear robusto" = "#0072B2", "GAM" = "#CC79A7",
                "Tweedie" = "#009E73", "Holling III" = "#D55E00")

# Rótulo curto em português: tira o prefixo e traduz os termos
t3$rotulo <- sub("^(Linear|Robust MM|GAM): ", "", t3$model)
t3$rotulo <- gsub(" by ", " por ", t3$rotulo)
t3$rotulo <- gsub("transect", "transecto", t3$rotulo)
t3$rotulo <- gsub("water mass", "massa d'água", t3$rotulo)
t3$rotulo <- gsub("ice", "gelo", t3$rotulo)
t3$rotulo <- gsub("temp", "temperatura", t3$rotulo)
t3$rotulo <- gsub("salinity", "salinidade", t3$rotulo)
t3$rotulo <- gsub("lchl", "log(Chl)", t3$rotulo)
# Se dois modelos ficaram com o mesmo rótulo, acrescenta o tipo entre colchetes
repetido <- duplicated(t3$rotulo) | duplicated(t3$rotulo, fromLast = TRUE)
t3$rotulo[repetido] <- paste0(t3$rotulo[repetido], " [", t3$tipo[repetido], "]")
t3$rotulo <- factor(t3$rotulo, levels = t3$rotulo[order(-t3$delta_AIC)])
t3$texto  <- paste0(formatC(t3$delta_AIC, format = "f", digits = 1, decimal.mark = ","),
                    "  (R² = ", formatC(t3$R2_or_dev_expl, format = "f", digits = 2, decimal.mark = ","), ")")

pa <- ggplot(t3, aes(x = delta_AIC, y = rotulo, colour = tipo)) +
  annotate("rect", xmin = -Inf, xmax = 2, ymin = -Inf, ymax = Inf, fill = "#009E73", alpha = 0.08) +
  geom_segment(aes(x = 0, xend = delta_AIC, yend = rotulo), linewidth = 0.5) +
  geom_point(size = 2.2) +
  geom_text(aes(label = texto), hjust = -0.15, size = 2.5, show.legend = FALSE) +
  scale_colour_manual(values = cores_tipo, name = NULL) +
  scale_x_continuous(expand = expansion(mult = c(0.02, 0.35))) +
  labs(x = "Diferença de AIC para o melhor modelo (0 = melhor; faixa verde: até 2, empate)", y = NULL,
       title = "a) Três modelos empatados (diferença de AIC < 2)") +
  theme(legend.position = "bottom", axis.text.y = element_text(size = 7))


# 9. Figura, painel b: efeito padronizado de cada variável no modelo robusto ----------
# Efeito de +1 desvio-padrão (DP) da variável, em DP de log(ovos):
#   coeficiente x DP(variável) / DP(y). O mesmo vale para os limites do IC.
ef <- coefs[coefs$term != "(Intercept)", ]
fator_escala <- c(lchl      = sd(s$lchl)      / sd(s$y),
                  s80       = sd(s$s80)       / sd(s$y),
                  ice_cover = sd(s$ice_cover) / sd(s$y))
ef$efeito <- ef$estimate * fator_escala[ef$term]
ef$baixo  <- ef$frb_low  * fator_escala[ef$term]
ef$alto   <- ef$frb_high * fator_escala[ef$term]
nomes_pt  <- c(lchl = "Clorofila (log)", s80 = "Salinidade 0-80 m", ice_cover = "Cobertura de gelo")
ef$variavel <- nomes_pt[ef$term]
ef$variavel <- factor(ef$variavel, levels = ef$variavel[order(ef$efeito)])

pb <- ggplot(ef, aes(x = efeito, y = variavel)) +
  geom_vline(xintercept = 0, colour = "grey50") +
  geom_errorbar(aes(xmin = baixo, xmax = alto), width = 0.2, orientation = "y") +
  geom_point(size = 2.4, colour = "#0072B2") +
  geom_text(aes(label = sprintf("%+.2f", efeito)), vjust = -0.9, size = 2.7) +
  labs(x = "Efeito por +1 DP (em DP de log ovos)", y = NULL,
       title = "b) Efeitos: todos positivos")


# 10. Figura, painel c: parcela do R² (Shapley) --------------------------------------
nomes_sh <- c(Salinity = "Salinidade", Chlorophyll = "Clorofila", Transect = "Transecto",
              Temperature = "Temperatura", `Ice cover` = "Cobertura de gelo")
sh$variavel <- nomes_sh[as.character(sh$variable)]
sh$variavel <- factor(sh$variavel, levels = rev(sh$variavel))     # maior no topo

pc <- ggplot(sh, aes(x = share_pct, y = variavel)) +
  geom_col(fill = "grey55", width = 0.6) +
  geom_text(aes(label = paste0(share_pct, "%")), hjust = -0.15, size = 2.7) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.3))) +
  labs(x = "Parcela da variância explicada (%)", y = NULL, title = "c) Parcela do R²")


# 11. Montar, legendar e salvar ------------------------------------------------------
legenda <- paste(
  "a) Modelos com resposta log(ovos + c), ajustados com todas as estações (n = 47) e comparados pelo AIC; entre parênteses,",
  "a variância explicada. Os modelos em ovos (Tweedie, Holling III) e o robusto estão na tabela table_c2a_03_comparacao.",
  "b) Regressão robusta MM log(ovos + c) ~ log(Chl) + salinidade + gelo; barras: intervalo de 95% do bootstrap robusto rápido",
  "(table_c2a_03_coeficientes). c) Partição de Shapley do R² de log(ovos + c) ~ log(Chl) + temperatura + salinidade",
  "+ gelo + transecto (table_c2a_03_shapley).",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

fig <- pa / (pb | pc) +
  plot_layout(heights = c(1.25, 1)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
fig <- fig + plot_annotation(title = "Produção de ovos: várias variáveis juntas", caption = legenda)

ggsave("output/cap2a/figures/fig_c2a_03_variable_importance.png", fig,
       width = 7.2, height = 7.4, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 03 concluído.\n")
