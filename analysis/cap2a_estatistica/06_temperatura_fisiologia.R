# =============================================================================
# 06_temperatura_fisiologia.R  –  o efeito da temperatura passa do fisiológico?
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_06_temperatura.csv
#
# Referência externa: em laboratório, com alimento ótimo, a produção de ovos de
# C. finmarchicus cresce 10^0,0735 = 1,18 vez por °C (Hirche et al. 1997, p. 611),
# ou seja, 0,169 por °C em escala ln. Este é o efeito fisiológico máximo.
# Pergunta: nos dados de campo, o efeito da temperatura é compatível com ele?
# Modelos (coeficiente da temperatura em escala ln):
#   a) todas as estações, log(EPR + c) ~ log(Chl) + temperatura + gelo (lm);
#   b) estações com desova, EPR ~ log(Chl) + temperatura (GLM Gamma, ligação log);
#   c) como (b), só na água não Polar, onde a temperatura varia (-1,6 a 2,9 °C).
#      Na Água Polar a temperatura fica toda abaixo de 0 °C e só 12 estações
#      desovam: a inclinação ali não é estimável de forma estável.
# Testes: Wald unilateral de H0: beta_T <= 0,169 contra beta_T > 0,169 (o efeito
# passa do fisiológico?) e o inverso, H0: beta_T >= 0,169 contra beta_T < 0,169
# (o efeito fica abaixo do fisiológico?). O segundo é o teste de H3.
# Um valor-p alto nesse teste não prova que o efeito é pequeno. Por isso há
# também um teste de equivalência (TOST, Schuirmann 1987) com margem ±0,169:
# p_TOST < 0,05 mostra que o efeito fica entre -0,169 e +0,169 por °C, isto é,
# não maior que o fisiológico em módulo. Com IC de 90% dentro da margem.
# =============================================================================
source("R/cap2a_setup.R")
d <- dados_cap2a()
b_fis <- lit("temp_slope_log10") * log(10)        # 0,169 por °C em ln

linha <- function(m, nome, n) {
  cf <- summary(m)$coefficients["temp_mean", ]
  ci <- suppressMessages(confint(m))["temp_mean", ]
  gl <- df.residual(m)
  data.frame(model = nome, n = n, beta_temp = round(cf[1], 3), se = round(cf[2], 3),
             ci_low = round(ci[1], 3), ci_high = round(ci[2], 3),
             factor_per_degC = round(exp(cf[1]), 2),
             physiological_beta = round(b_fis, 3),
             p_one_sided_above_physiology = signif(pt((cf[1] - b_fis) / cf[2], gl, lower.tail = FALSE), 3),
             p_one_sided_below_physiology = signif(pt((cf[1] - b_fis) / cf[2], gl), 3),
             ci90_low = round(cf[1] - qt(0.95, gl) * cf[2], 3), ci90_high = round(cf[1] + qt(0.95, gl) * cf[2], 3),
             p_tost_equivalence = signif(max(pt((cf[1] + b_fis) / cf[2], gl, lower.tail = FALSE),
                                             pt((cf[1] - b_fis) / cf[2], gl)), 3),
             row.names = NULL)
}
p2 <- d[d$spawn == 1, ]
tab <- rbind(
  linha(lm(y ~ lchl + temp_mean + ice_cover, d), "a) all stations, log(EPR + c), lm", nrow(d)),
  linha(glm(egg_production ~ lchl + temp_mean, data = p2, family = Gamma("log")), "b) spawning stations, Gamma GLM", nrow(p2)))
q <- p2[!is.na(p2$water_mass) & p2$water_mass == "nao_polar", ]
tab <- rbind(tab, linha(glm(egg_production ~ lchl + temp_mean, data = q, family = Gamma("log")),
                        "c) spawning stations, non-Polar water, Gamma GLM", nrow(q)))
save_tab2(tab, "table_c2a_06_temperatura")
print(tab, row.names = FALSE)
cat("Passo 06 concluído.\n")
