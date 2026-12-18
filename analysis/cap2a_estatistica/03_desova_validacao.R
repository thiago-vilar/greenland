# =============================================================================
# 03_desova_validacao.R  –  H2: o que decide se as fêmeas desovam?
# -----------------------------------------------------------------------------
# HIPÓTESE (H2): a desova depende da influência da água atlântica (medida pela
#   salinidade de 0-80 m) além do alimento. Base na literatura:
#   - Hirche & Kosobokova (2007): C. finmarchicus é expatriada (trazida de fora)
#     no Ártico; desova melhor onde há água atlântica de retorno;
#   - Hirche et al. (1991): a Água Polar teria fome longa (floração atrasada).
# MODELOS CANDIDATOS (definidos pela literatura, antes de comparar):
#   1 alimento                        desova ~ log(clorofila)
#   2 alimento + Água Polar (0/1)     desova ~ log(clorofila) + Polar
#   3 alimento + salinidade           desova ~ log(clorofila) + salinidade
#   4 alimento + temperatura          desova ~ log(clorofila) + temperatura 0-80 m
#   5 alimento + fase da floração     desova ~ log(clorofila) + consumo de nitrato
#   6 alimento + gelo                 desova ~ log(clorofila) + gelo
#   7 só salinidade                   desova ~ salinidade
# COMO :
#   - regressão logística com correção de Firth (pacote logistf). A correção
#     evita estimativas infinitas quando um grupo nunca falha ("separação");
#   - VALIDAÇÃO CRUZADA DEIXANDO UM TRANSECTO DE FORA: ajusta o modelo com três
#     transectos e prevê o quarto, que o modelo nunca viu. Repete para os quatro.
#     Mede o erro das previsões (escore de Brier: média de (previsto - observado)^2,
#     0 = perfeito, 0,25 = chutar 50%). É o teste mais honesto com 4 transectos;
#   - TRANSFERÊNCIA: ajusta só com T4 (publicado) e prevê T1-T3 (inéditos);
#   - para o melhor modelo: coeficientes, IC por verossimilhança perfilada e teste
#     da razão de verossimilhança da salinidade (o p de H2).
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_03_validacao.csv      (erro de cada modelo)
#         output/cap2a/tables/table_c2a_03_transferencia.csv  (T4 -> T1-T3)
#         output/cap2a/tables/table_c2a_03_coeficientes.csv   (coeficientes de todos os modelos)
#         output/cap2a/tables/table_c2a_03_h2.csv             (teste de H2 e salinidade de 50%)
#         output/cap2a/figures/fig_c2a_03_desova_salinidade.png
# PACOTES: logistf, ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(logistf)
library(ggplot2)
library(patchwork)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 9) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(size = 9),
                  plot.caption     = element_text(hjust = 0, size = 7, colour = "grey25")))

# Mais iterações: há separação quase completa nos dados
controle_firth    <- logistf.control(maxit = 1000, maxstep = 1)
controle_firth_pl <- logistpl.control(maxit = 2000)

cores_transecto  <- c(T1 = "#009E73", T2 = "#56B4E9", T3 = "#CC79A7", T4 = "#D55E00")
formas_transecto <- c(T1 = 21, T2 = 22, T3 = 24, T4 = 23)


# 1. Ler os dados (47 estações com salinidade; a 105 não tem CTD) -------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
s <- d[!is.na(d$s80), ]
s$polar <- as.integer(s$water_mass == "polar")
cat("Estações com CTD:", nrow(s), "| com desova:", sum(s$spawn), "| sem desova:", sum(s$spawn == 0), "\n")


# 2. Os sete modelos candidatos -------------------------------------------------------
modelos <- list("1 alimento"                    = spawn ~ lchl,
                "2 alimento + Água Polar (0/1)" = spawn ~ lchl + polar,
                "3 alimento + salinidade"       = spawn ~ lchl + s80,
                "4 alimento + temperatura"      = spawn ~ lchl + t80,
                "5 alimento + fase da floração" = spawn ~ lchl + no3_drawdown,
                "6 alimento + gelo"             = spawn ~ lchl + ice_cover,
                "7 só salinidade"               = spawn ~ s80)


# 3. Validação cruzada deixando um transecto de fora ----------------------------------
transectos <- sort(unique(s$transect))
validacao  <- data.frame()
previsoes  <- data.frame(station = s$station, transect = s$transect, spawn = s$spawn)

for (nome in names(modelos)) {
  formula_m <- modelos[[nome]]
  prob <- rep(NA, nrow(s))                              # probabilidade prevista de cada estação

  for (tr in transectos) {
    treino <- s[s$transect != tr, ]                      # três transectos
    teste  <- s[s$transect == tr, ]                      # o quarto, nunca visto
    m <- logistf(formula_m, data = treino, control = controle_firth, pl = FALSE)
    # Previsão: matriz do modelo vezes coeficientes, depois plogis() (log-chance -> probabilidade)
    X <- model.matrix(formula_m, data = teste)
    prob[s$transect == tr] <- plogis(as.numeric(X %*% coef(m)))
  }

  # Limitar a 0,001 e 0,999 para o log não dar infinito
  prob <- pmin(pmax(prob, 0.001), 0.999)
  previsoes[[nome]] <- round(prob, 4)

  # Erro de Brier e log-perda (quanto menor, melhor)
  brier <- mean((prob - s$spawn)^2)
  logp  <- -mean(s$spawn * log(prob) + (1 - s$spawn) * log(1 - prob))

  # AUC: chance de uma estação COM desova receber probabilidade maior que uma SEM desova
  # (0,5 = acaso; 1 = separação perfeita). Calculada par a par.
  com <- prob[s$spawn == 1]
  sem <- prob[s$spawn == 0]
  pontos <- 0
  for (a in com) {
    for (b in sem) {
      if (a > b)  pontos <- pontos + 1
      if (a == b) pontos <- pontos + 0.5
    }
  }
  auc <- pontos / (length(com) * length(sem))

  # Acerto com o corte de 0,5
  acerto <- mean(as.integer(prob >= 0.5) == s$spawn)

  # Não usamos o AIC: na regressão de Firth a verossimilhança tem uma penalidade
  # que muda de modelo para modelo, e o AIC deixa de ser comparável.

  linha <- data.frame(model           = nome,
                      brier_cv        = round(brier, 3),
                      logloss_cv      = round(logp, 3),
                      auc_cv          = round(auc, 3),
                      accuracy_cv     = round(acerto, 3),
                      n               = nrow(s))
  validacao <- rbind(validacao, linha)
}
validacao <- validacao[order(validacao$brier_cv), ]
write.csv(validacao, "output/cap2a/tables/table_c2a_03_validacao.csv", row.names = FALSE)
cat("\nValidação cruzada (menor Brier = melhor):\n")
print(validacao, row.names = FALSE)


# 4. Transferência: do publicado (T4) para os inéditos (T1-T3) -------------------------
treino <- s[s$transect == "T4", ]
teste  <- s[s$transect != "T4", ]
transferencia <- data.frame()
for (nome in names(modelos)) {
  formula_m <- modelos[[nome]]
  m    <- logistf(formula_m, data = treino, control = controle_firth, pl = FALSE)
  X    <- model.matrix(formula_m, data = teste)
  prob <- pmin(pmax(plogis(as.numeric(X %*% coef(m))), 0.001), 0.999)
  linha <- data.frame(model                 = nome,
                      n_test                = nrow(teste),
                      observed_not_spawning = sum(teste$spawn == 0),
                      predicted_not_spawning = sum(prob < 0.5),
                      accuracy              = round(mean(as.integer(prob >= 0.5) == teste$spawn), 3),
                      brier                 = round(mean((prob - teste$spawn)^2), 3))
  transferencia <- rbind(transferencia, linha)
}
write.csv(transferencia, "output/cap2a/tables/table_c2a_03_transferencia.csv", row.names = FALSE)
cat("\nTransferência T4 -> T1-T3:\n")
print(transferencia, row.names = FALSE)


# 5. Coeficientes de todos os modelos (todas as 47 estações) ----------------------------
coeficientes <- data.frame()
for (nome in names(modelos)) {
  m <- logistf(modelos[[nome]], data = s, control = controle_firth, plcontrol = controle_firth_pl)
  linha <- data.frame(model     = nome,
                      term      = names(coef(m)),
                      estimate  = round(coef(m), 3),
                      ci_low    = round(m$ci.lower, 3),
                      ci_high   = round(m$ci.upper, 3),
                      p_profile = signif(m$prob, 3),
                      row.names = NULL)
  coeficientes <- rbind(coeficientes, linha)
}
write.csv(coeficientes, "output/cap2a/tables/table_c2a_03_coeficientes.csv", row.names = FALSE)


# 6. Teste de H2: a salinidade acrescenta algo ao alimento? ------------------------------
# Razão de verossimilhança penalizada entre "alimento + salinidade" e "alimento".
m_cheio   <- logistf(spawn ~ lchl + s80, data = s, control = controle_firth, plcontrol = controle_firth_pl)
m_reduzido <- logistf(spawn ~ lchl,      data = s, control = controle_firth, plcontrol = controle_firth_pl)
teste_h2  <- anova(m_cheio, m_reduzido)
print(teste_h2)

# Salinidade em que a chance de desova é 50%, com a clorofila na mediana das estações:
# 0 = b0 + b1 * log(chl mediana) + b2 * S50   ->   S50 = -(b0 + b1 * log(chl)) / b2
b   <- coef(m_cheio)
chl_mediana <- median(s$chl_integrated)
s50 <- -(b[1] + b[2] * log(chl_mediana)) / b[3]

h2 <- data.frame(test                = "salinity added to chlorophyll (penalized likelihood ratio)",
                 chisq               = round(teste_h2$chisq, 2),
                 df                  = teste_h2$df,
                 p                   = signif(teste_h2$pval, 3),
                 b_salinity          = round(b[3], 2),
                 b_salinity_ci_low   = round(m_cheio$ci.lower[3], 2),
                 b_salinity_ci_high  = round(m_cheio$ci.upper[3], 2),
                 b_log_chl           = round(b[2], 2),
                 b_log_chl_ci_low    = round(m_cheio$ci.lower[2], 2),
                 b_log_chl_ci_high   = round(m_cheio$ci.upper[2], 2),
                 chl_median_mg_m2    = round(chl_mediana, 1),
                 s50_at_median_chl   = round(unname(s50), 2),
                 n                   = nrow(s),
                 row.names = NULL)
write.csv(h2, "output/cap2a/tables/table_c2a_03_h2.csv", row.names = FALSE)
print(h2, row.names = FALSE)


# 7. Figura, painel a: erro de previsão de cada modelo ---------------------------------
validacao$model <- factor(validacao$model, levels = rev(validacao$model))   # melhor no alto
pa <- ggplot(validacao, aes(x = brier_cv, y = model)) +
  geom_segment(aes(x = 0, xend = brier_cv, yend = model), colour = "grey70", linewidth = 0.5) +
  geom_point(size = 2.2, colour = "grey15") +
  geom_vline(xintercept = 0.25, linetype = "dotted", colour = "grey50") +
  annotate("text", x = 0.245, y = 0.6, label = "acaso (0,25)", hjust = 1, size = 2.4, colour = "grey35") +
  scale_x_continuous(limits = c(0, 0.27), expand = expansion(mult = c(0, 0.02))) +
  labs(x = "Erro de Brier no transecto deixado de fora (menor = melhor)", y = NULL,
       title = "a) Erro de previsão de cada modelo")


# 8. Figura, painel b: probabilidade de desova contra a salinidade ------------------------
# Curva: modelo "alimento + salinidade" com a clorofila fixa na mediana.
grade <- data.frame(s80 = seq(min(s$s80), max(s$s80), length.out = 200))
grade$lchl <- log(chl_mediana)
X <- model.matrix(~ lchl + s80, data = grade)
grade$prob <- plogis(as.numeric(X %*% coef(m_cheio)))

s$y_ponto <- ifelse(s$spawn == 1, 1.04, -0.04)
pb <- ggplot() +
  geom_line(data = grade, aes(x = s80, y = prob), linewidth = 0.8, colour = "grey15") +
  geom_point(data = s, aes(x = s80, y = y_ponto, fill = transect, shape = transect),
             position = position_jitter(height = 0.02, width = 0, seed = 20261210),
             size = 2, colour = "grey15", stroke = 0.3, alpha = 0.9) +
  scale_fill_manual(values = cores_transecto, name = NULL) +
  scale_shape_manual(values = formas_transecto, name = NULL) +
  scale_y_continuous(breaks = c(0, 0.5, 1), labels = c("0 (não)", "0,5", "1 (sim)")) +
  labs(x = "Salinidade média de 0–80 m", y = "Probabilidade de desova",
       title = "b) Desova contra a salinidade")


# 9. Montar, legendar e salvar -------------------------------------------------------
legenda <- paste(
  "a) Regressão logística de Firth; cada modelo foi ajustado com três transectos e previu o quarto (validação cruzada,",
  "47 estações com CTD). b) Pontos: estações com desova (alto, >= 0,1 ovo fêmea-1 dia-1) e sem desova (baixo); curva:",
  paste0("modelo alimento + salinidade, com a clorofila fixa na mediana (", format(round(chl_mediana, 1), decimal.mark = ","),
         " mg m-2); chance de desova de 50% com salinidade ", format(round(s50, 2), decimal.mark = ","), "."),
  "ARK V/2, RV Polarstern, junho de 1988. Tabelas table_c2a_03_*.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")

fig <- (pa | pb) + plot_layout(widths = c(1, 1)) +
  plot_annotation(title = "A salinidade prevê a desova em transectos que o modelo não viu",
                  caption = legenda) &
  theme(legend.position = "bottom")
ggsave("output/cap2a/figures/fig_c2a_03_desova_salinidade.png", fig,
       width = 7.2, height = 3.8, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 03 concluído.\n")
