# =============================================================================
# 07_quadro_hipoteses.R  –  quadro final das seis hipóteses
# -----------------------------------------------------------------------------
# O QUE FAZ : junta, das tabelas dos passos 02 a 04, o efeito principal e o
#   valor-p de cada hipótese e aplica a correção de Holm (1979). Holm protege
#   contra falsos positivos quando se fazem vários testes: o menor p é
#   multiplicado por 6, o segundo por 5, e assim por diante.
#   H1 (Hirche et al. 1991): o limiar de 20 mg m-2 prevê a desova nos transectos inéditos;
#   H2 (influência atlântica): a salinidade explica a desova além do alimento;
#   H3 (fisiologia): a temperatura não age além do efeito fisiológico;
#   H4 (alimento): a fração do potencial cresce com a clorofila;
#   H5 (outro ano): a salinidade também separa a desova em 1987 (ARK IV/1);
#   H6 (não é a floração): a salinidade explica a desova além da fase da floração.
# Roda DEPOIS dos passos 10 e 11 (ver run_cap2a.R).
# ENTRA : output/cap2a/tables/table_c2a_02_regra.csv
#         output/cap2a/tables/table_c2a_03_h2.csv
#         output/cap2a/tables/table_c2a_03_validacao.csv
#         output/cap2a/tables/table_c2a_04_h3_tost.csv
#         output/cap2a/tables/table_c2a_04_holling.csv
#         output/cap2a/tables/table_c2a_10_s50_anos.csv
#         output/cap2a/tables/table_c2a_11_floracao.csv
# SAI   : output/cap2a/tables/table_c2a_07_hipoteses.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)
pasta <- "output/cap2a/tables/"


# 1. Ler os resultados dos passos anteriores -------------------------------------------
regra     <- read.csv(paste0(pasta, "table_c2a_02_regra.csv"))
h2        <- read.csv(paste0(pasta, "table_c2a_03_h2.csv"))
validacao <- read.csv(paste0(pasta, "table_c2a_03_validacao.csv"))
tost      <- read.csv(paste0(pasta, "table_c2a_04_h3_tost.csv"))
holling   <- read.csv(paste0(pasta, "table_c2a_04_holling.csv"))
anos      <- read.csv(paste0(pasta, "table_c2a_10_s50_anos.csv"))
floracao  <- read.csv(paste0(pasta, "table_c2a_11_floracao.csv"))

h5 <- anos[anos$year == "1987 (ARK IV/1)", ]
h6 <- floracao[grepl("^C1", floracao$test), ]

ined   <- regra[regra$data_origin == "unpublished" & regra$threshold_arkv_scale == 20, ]
conv   <- regra[regra$data_origin == "unpublished" & regra$threshold_arkv_scale != 20, ]
brier1 <- validacao$brier_cv[validacao$model == "1 alimento"]
brier3 <- validacao$brier_cv[validacao$model == "3 alimento + salinidade"]


# 2. Montar o quadro ------------------------------------------------------------------
quadro <- data.frame(
  hypothesis = c("H1", "H2", "H3", "H4", "H5", "H6"),
  statement  = c("Limiar de 20 mg m-2 (Hirche et al. 1991) prevê a desova em T1-T3",
                 "Salinidade explica a desova além do alimento",
                 "Temperatura não age além do efeito fisiológico",
                 "Fração do potencial cresce com a clorofila",
                 "Salinidade também separa a desova em 1987 (outro ano, outro cruzeiro)",
                 "Salinidade explica a desova além da fase da floração"),
  main_effect = c(paste0("acerto da regra ", ined$rule_accuracy, " contra ", ined$baseline_accuracy,
                         " de 'todas desovam'; ", ined$polar_low_chl_spawned, " de ", ined$polar_low_chl_n,
                         " estações polares com chl < 20 desovaram; com o limiar convertido (", conv$threshold_arkv_scale,
                         "), acerto ", conv$rule_accuracy),
                  paste0("b(salinidade) ", h2$b_salinity, " (IC ", h2$b_salinity_ci_low, " a ", h2$b_salinity_ci_high,
                         "); Brier na validação ", brier3, " contra ", brier1, " só com alimento"),
                  paste0("efeito residual ", tost$residual_temp_effect, " por °C (IC 90% ", tost$ci90_low, " a ",
                         tost$ci90_high, "); margem ±", tost$margin),
                  paste0("fração máxima ", holling$estimate[1], " (IC ", holling$ci_low[1], " a ", holling$ci_high[1],
                         "); C50 ", holling$estimate[2], " mg m-2"),
                  paste0("b(salinidade) em 1987 ", h5$b_salinity, " (IC ", h5$b_salinity_ci_low, " a ", h5$b_salinity_ci_high,
                         "); S50 ", h5$s50, " contra ", anos$s50[anos$year == "1988 (ARK V/2)"], " em 1988; ",
                         h5$n_not_spawning, " de ", h5$n, " estações sem desova"),
                  paste0("b(salinidade) com a floração no modelo ", h6$b, " (IC ", h6$b_ci_low, " a ", h6$b_ci_high,
                         "); Spearman salinidade x floração ", h6$rho_s80_drawdown)),
  test   = c("binomial unilateral: regra > previsão simples",
             "razão de verossimilhança penalizada (Firth)",
             "equivalência TOST, margem = efeito fisiológico",
             "t unilateral do log(clorofila), GLM Gama",
             "razão de verossimilhança penalizada (Firth), só 1987",
             "razão de verossimilhança penalizada (Firth), salinidade | alimento + floração"),
  p_raw  = c(ined$p_rule_better, h2$p, tost$p_tost, holling$p_h4_one_sided_log_chl[1], h5$p, h6$p),
  stringsAsFactors = FALSE)

quadro$p_holm <- signif(p.adjust(quadro$p_raw, method = "holm"), 3)
quadro$p_raw  <- signif(quadro$p_raw, 3)

# Decisão: p de Holm < 0,05 sustenta a hipótese; caso contrário, não sustenta.
quadro$decision <- "não sustentada"
quadro$decision[quadro$p_holm < 0.05] <- "sustentada"

write.csv(quadro, paste0(pasta, "table_c2a_07_hipoteses.csv"), row.names = FALSE)
print(quadro[, c("hypothesis", "statement", "p_raw", "p_holm", "decision")], row.names = FALSE)
cat("Passo 07 concluído.\n")
