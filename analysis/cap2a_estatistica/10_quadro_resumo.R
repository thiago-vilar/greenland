# =============================================================================
# 10_quadro_resumo.R  –  quadro das hipóteses e da síntese do capítulo
# -----------------------------------------------------------------------------
# ENTRA : tabelas dos passos 02 a 07 e 09 em output/cap2a/tables/
# SAI   : output/cap2a/tables/table_c2a_10_hipoteses.csv
#         output/cap2a/tables/table_c2a_10_sintese.csv
#
# Só lê resultados já calculados; não ajusta nenhum modelo novo.
# Regras de decisão: capitulo2-a_estatistica.md, seção 3 (quadro das hipóteses). Correção de Holm
# nos 4 valores-p das hipóteses confirmatórias H1 a H4; H5 é exploratória.
# =============================================================================
source("R/cap2a_setup.R")
rd <- function(n) read.csv(file.path(DIR_CAP2A_TAB, paste0(n, ".csv")), stringsAsFactors = FALSE)
uni  <- rd("table_c2a_02_univariados");  coefs <- rd("table_c2a_03_coeficientes")
oc   <- rd("table_c2a_04_ocorrencia");   qt    <- rd("table_c2a_04_quantidade")
sat  <- rd("table_c2a_05_saturacao");    tem   <- rd("table_c2a_06_temperatura")
per  <- rd("table_c2a_07_permanova");    gel   <- rd("table_c2a_07_gelo")
cont <- rd("table_c2a_04_contagem");  fase  <- rd("table_c2a_09_fase_floracao")

h1  <- coefs[coefs$term == "lchl", ]
# H1: a curva que satura tem AIC menor que a reta, na escala de ovos?
sat_melhor <- min(uni$AIC[grepl("Holling|Michaelis|Ivlev", uni$model)])
lin <- uni$AIC[uni$model == "Linear: EPR ~ Chl"]
h2  <- oc[oc$model == "chlorophyll + water mass" & oc$term == "water_masspolar", ]
h3  <- tem[grepl("^b\\)", tem$model), ]
h4  <- per[per$factor == "water mass", ]
h5p <- max(gel$p_wald)

hip <- data.frame(
  hypothesis = c("H1 food: egg production rises with chlorophyll and saturates",
                 "H2 spawning is less likely in Polar Water at equal chlorophyll",
                 "H3 temperature effect does not exceed the physiological one",
                 "H4 environment differs between water masses",
                 "H5 (exploratory) ice delays the bloom: less chlorophyll and less nitrate used under ice"),
  effect = c(sprintf("log(Chl) slope %.2f (FRB CI %.2f to %.2f); AIC saturating %.1f vs linear %.1f",
                     h1$estimate, h1$frb_low, h1$frb_high, sat_melhor, lin),
             sprintf("Polar Water %.2f (CI %.2f to %.2f) on log-odds", h2$estimate, h2$ci_low, h2$ci_high),
             sprintf("temperature %.3f per degC (CI %.3f to %.3f); physiological %.3f; TOST equivalence p %.3g",
                     h3$beta_temp, h3$ci_low, h3$ci_high, h3$physiological_beta, h3$p_tost_equivalence),
             sprintf("pseudo-F %.2f, R2 %.3f; PERMDISP p %.4f", h4$pseudo_F, h4$R2, h4$p_permdisp),
             sprintf("ice on log(Chl) %.2f (CI %.2f to %.2f); ice on NO3 drawdown %.2f (CI %.2f to %.2f)",
                     gel$slope_ice[1], gel$frb_low[1], gel$frb_high[1], gel$slope_ice[2], gel$frb_low[2], gel$frb_high[2])),
  p_raw = c(h1$p_wald, h2$p_profile, h3$p_one_sided_below_physiology, h4$p_permanova, h5p))
# Holm só nas hipóteses confirmatórias H1 a H4; H5 é exploratória (valor-p bruto).
hip$p_holm <- c(signif(p.adjust(hip$p_raw[1:4], "holm"), 3), NA)
hip$decision <- c(
  ifelse(hip$p_holm[1] < ALFA && h1$frb_low > 0 && sat_melhor < lin, "supported", "not supported"),
  ifelse(hip$p_holm[2] < ALFA && h2$ci_high < 0, "supported", "not supported"),
  ifelse(h3$ci_low > h3$physiological_beta, "rejected: effect above physiology",
         ifelse(hip$p_holm[3] < ALFA, "supported", "inconclusive: data cannot exclude the physiological effect")),
  ifelse(hip$p_holm[4] < ALFA, ifelse(h4$p_permdisp < ALFA, "supported (dispersions also differ)", "supported"), "not supported"),
  ifelse(all(gel$frb_high < 0), "consistent (exploratory)",
         ifelse(any(gel$frb_high < 0), "partly consistent (exploratory)", "not consistent (exploratory)")))
save_tab2(hip, "table_c2a_10_hipoteses"); print(hip[, c("hypothesis", "p_holm", "decision")], row.names = FALSE)

# Síntese: a afirmação central do capítulo, parte por parte ------------------
hol <- sat[sat$sample == "all stations" & sat$model == "Holling type III", ]
q_l <- qt[qt$model == "chlorophyll + water mass", ]
falhas_np <- sum(cont$no_spawning[cont$water_mass == "nao_polar"])
falhas_p  <- sum(cont$no_spawning[cont$water_mass == "polar"])
sint <- data.frame(
  statement = c("Water mass decides whether females spawn",
                "Where females spawn, food decides how much",
                "Water mass also changes how much is spawned",
                "Half-saturation of egg production (C50, Holling III)",
                "Near-saturation of egg production (C90, Holling III)",
                "Bloom phase (NO3 drawdown) as predictor, compared with chlorophyll"),
  evidence = c(sprintf("no-spawning stations: %d in Polar Water, %d in non-Polar water; Polar effect %.2f (CI %.2f to %.2f)",
                       falhas_p, falhas_np, h2$estimate, h2$ci_low, h2$ci_high),
               sprintf("log(Chl) among spawners %.2f (CI %.2f to %.2f), Gamma GLM with water mass",
                       q_l$estimate[q_l$term == "lchl"], q_l$ci_low[q_l$term == "lchl"], q_l$ci_high[q_l$term == "lchl"]),
               sprintf("Polar Water among spawners %.2f (CI %.2f to %.2f)",
                       q_l$estimate[q_l$term == "water_masspolar"], q_l$ci_low[q_l$term == "water_masspolar"], q_l$ci_high[q_l$term == "water_masspolar"]),
               sprintf("%.1f mg m-2 (CI %.1f to %.1f)", hol$estimate[hol$quantity == "C50"], hol$ci_low[hol$quantity == "C50"], hol$ci_high[hol$quantity == "C50"]),
               sprintf("%.1f mg m-2 (CI %.1f to %.1f)", hol$estimate[hol$quantity == "C90"], hol$ci_low[hol$quantity == "C90"], hol$ci_high[hol$quantity == "C90"]),
               with(fase, sprintf("spawning AIC: chlorophyll %.1f, drawdown %.1f, both %.1f, none %.1f; amount p (LRT): %.2g, %.2g, %.2g",
                       spawning_AIC[1], spawning_AIC[2], spawning_AIC[3], spawning_AIC[5],
                       amount_p_LRT[1], amount_p_LRT[2], amount_p_LRT[3]))))
save_tab2(sint, "table_c2a_10_sintese"); print(sint, row.names = FALSE)
cat("Passo 10 concluído.\n")
