# =============================================================================
# 06_temperatura_fisiologia.R  –  o efeito da temperatura passa do fisiológico?
# -----------------------------------------------------------------------------
# REFERÊNCIA: em laboratório, com alimento ótimo, a produção de ovos de
#   C. finmarchicus cresce 10^0,0735 = 1,18 vez por °C (Hirche et al. 1997,
#   p. 611), isto é, 0,169 por °C em escala ln. Este é o efeito fisiológico máximo.
# PERGUNTA : nos dados de campo, o efeito da temperatura é compatível com ele?
# MODELOS (coeficiente da temperatura em escala ln):
#   a) todas as estações: log(EPR + c) ~ log(Chl) + temperatura + gelo (lm);
#   b) estações com desova: EPR ~ log(Chl) + temperatura (GLM Gama, ligação log);
#   c) como (b), só na água não Polar, onde a temperatura varia (-1,6 a 2,9 °C).
# TESTES (t unilaterais contra 0,169):
#   p_above : H0 beta <= 0,169 contra beta > 0,169 (o efeito passa do fisiológico?)
#   p_below : H0 beta >= 0,169 contra beta < 0,169 (fica abaixo? é o teste de H3)
#   TOST    : teste de equivalência (Schuirmann 1987) com margem ±0,169:
#             p < 0,05 mostra que o efeito fica entre -0,169 e +0,169 por °C.
#             Equivale a verificar se o IC de 90% cabe dentro da margem.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_06_temperatura.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)

literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
inclinacao_log10 <- literatura$value[literatura$id == "temp_slope_log10"]   # 0,0735 por °C (log10)
b_fis <- inclinacao_log10 * log(10)                                         # 0,169 por °C (ln)


# 1. Ler os dados --------------------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
p2 <- d[d$spawn == 1, ]                                                    # estações com desova
q  <- p2[!is.na(p2$water_mass) & p2$water_mass == "nao_polar", ]            # ... e fora da Água Polar


# 2. Ajustar os três modelos ----------------------------------------------------
modelos <- list()
modelos[["a) all stations, log(EPR + c), lm"]] <-
  lm(y ~ lchl + temp_mean + ice_cover, data = d)
modelos[["b) spawning stations, Gamma GLM"]] <-
  glm(egg_production ~ lchl + temp_mean, data = p2, family = Gamma("log"))
modelos[["c) spawning stations, non-Polar water, Gamma GLM"]] <-
  glm(egg_production ~ lchl + temp_mean, data = q, family = Gamma("log"))
tamanhos <- c(nrow(d), nrow(p2), nrow(q))


# 3. Testes do coeficiente da temperatura contra o valor fisiológico ---------------
tabela <- data.frame()
for (i in 1:length(modelos)) {
  m  <- modelos[[i]]
  cf <- summary(m)$coefficients["temp_mean", ]
  beta <- cf[[1]]                                    # coeficiente estimado
  ep   <- cf[[2]]                                    # erro-padrão
  gl   <- df.residual(m)                             # graus de liberdade
  ic95 <- suppressMessages(confint(m))["temp_mean", ]

  t_fis <- (beta - b_fis) / ep                       # distância ao fisiológico, em erros-padrão
  p_acima  <- pt(t_fis, gl, lower.tail = FALSE)
  p_abaixo <- pt(t_fis, gl)

  # TOST: dois testes unilaterais; o valor-p é o maior dos dois
  p_tost <- max(pt((beta + b_fis) / ep, gl, lower.tail = FALSE),
                pt((beta - b_fis) / ep, gl))

  linha <- data.frame(model              = names(modelos)[i],
                      n                  = tamanhos[i],
                      beta_temp          = round(beta, 3),
                      se                 = round(ep, 3),
                      ci_low             = round(ic95[[1]], 3),
                      ci_high            = round(ic95[[2]], 3),
                      factor_per_degC    = round(exp(beta), 2),     # fator multiplicativo por °C
                      physiological_beta = round(b_fis, 3),
                      p_one_sided_above_physiology = signif(p_acima, 3),
                      p_one_sided_below_physiology = signif(p_abaixo, 3),
                      ci90_low           = round(beta - qt(0.95, gl) * ep, 3),
                      ci90_high          = round(beta + qt(0.95, gl) * ep, 3),
                      p_tost_equivalence = signif(p_tost, 3))
  tabela <- rbind(tabela, linha)
}

write.csv(tabela, "output/cap2a/tables/table_c2a_06_temperatura.csv", row.names = FALSE)
print(tabela, row.names = FALSE)
cat("Passo 06 concluído.\n")
