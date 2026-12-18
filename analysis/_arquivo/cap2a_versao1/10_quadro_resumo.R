# =============================================================================
# 10_quadro_resumo.R  –  quadro das hipóteses e síntese do capítulo
# -----------------------------------------------------------------------------
# O QUE FAZ : só LÊ resultados já calculados (passos 02 a 07 e 09) e decide cada
#             hipótese pelas regras do capitulo2-a_estatistica.md, seção 3.
#             Não ajusta nenhum modelo novo.
# CORREÇÃO  : os 4 valores-p das hipóteses confirmatórias H1 a H4 são corrigidos
#             pelo método de Holm (comparações múltiplas). H5 é exploratória.
# ENTRA : output/cap2a/tables/table_c2a_02_univariados.csv
#         output/cap2a/tables/table_c2a_03_coeficientes.csv
#         output/cap2a/tables/table_c2a_04_ocorrencia.csv, _04_quantidade.csv, _04_contagem.csv
#         output/cap2a/tables/table_c2a_05_saturacao.csv
#         output/cap2a/tables/table_c2a_06_temperatura.csv
#         output/cap2a/tables/table_c2a_07_permanova.csv, _07_gelo.csv
#         output/cap2a/tables/table_c2a_09_fase_floracao.csv
# SAI   : output/cap2a/tables/table_c2a_10_hipoteses.csv
#         output/cap2a/tables/table_c2a_10_sintese.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
ALFA  <- 0.05                             # nível de significância
pasta <- "output/cap2a/tables/"


# 1. Ler as tabelas dos passos anteriores ---------------------------------------
uni   <- read.csv(paste0(pasta, "table_c2a_02_univariados.csv"),  stringsAsFactors = FALSE)
coefs <- read.csv(paste0(pasta, "table_c2a_03_coeficientes.csv"), stringsAsFactors = FALSE)
oc    <- read.csv(paste0(pasta, "table_c2a_04_ocorrencia.csv"),   stringsAsFactors = FALSE)
qt    <- read.csv(paste0(pasta, "table_c2a_04_quantidade.csv"),   stringsAsFactors = FALSE)
cont  <- read.csv(paste0(pasta, "table_c2a_04_contagem.csv"),     stringsAsFactors = FALSE)
sat   <- read.csv(paste0(pasta, "table_c2a_05_saturacao.csv"),    stringsAsFactors = FALSE)
tem   <- read.csv(paste0(pasta, "table_c2a_06_temperatura.csv"),  stringsAsFactors = FALSE)
per   <- read.csv(paste0(pasta, "table_c2a_07_permanova.csv"),    stringsAsFactors = FALSE)
gel   <- read.csv(paste0(pasta, "table_c2a_07_gelo.csv"),         stringsAsFactors = FALSE)
fase  <- read.csv(paste0(pasta, "table_c2a_09_fase_floracao.csv"), stringsAsFactors = FALSE)


# 2. Pegar a linha de cada tabela que responde a cada hipótese ----------------------
# H1 (alimento): efeito de log(Chl) no modelo robusto + curva que satura vs reta
h1 <- coefs[coefs$term == "lchl", ]
aic_satura <- min(uni$AIC[grepl("Holling|Michaelis|Ivlev", uni$model)])   # melhor curva que satura
aic_reta   <- uni$AIC[uni$model == "Linear: EPR ~ Chl"]

# H2 (desova): efeito da Água Polar na logística de Firth
h2 <- oc[oc$model == "chlorophyll + water mass" & oc$term == "water_masspolar", ]

# H3 (temperatura): modelo b) do passo 06 (estações com desova, Gama)
h3 <- tem[grepl("^b\\)", tem$model), ]

# H4 (ambiente por massa d'água): PERMANOVA
h4 <- per[per$factor == "water mass", ]

# H5 (gelo, exploratória): o maior dos dois valores-p do passo 07
p_h5 <- max(gel$p_wald)


# 3. Quadro das hipóteses ------------------------------------------------------
efeito_h1 <- sprintf("log(Chl) slope %.2f (FRB CI %.2f to %.2f); AIC saturating %.1f vs linear %.1f",
                     h1$estimate, h1$frb_low, h1$frb_high, aic_satura, aic_reta)
efeito_h2 <- sprintf("Polar Water %.2f (CI %.2f to %.2f) on log-odds", h2$estimate, h2$ci_low, h2$ci_high)
efeito_h3 <- sprintf("temperature %.3f per degC (CI %.3f to %.3f); physiological %.3f; TOST equivalence p %.3g",
                     h3$beta_temp, h3$ci_low, h3$ci_high, h3$physiological_beta, h3$p_tost_equivalence)
efeito_h4 <- sprintf("pseudo-F %.2f, R2 %.3f; PERMDISP p %.4f", h4$pseudo_F, h4$R2, h4$p_permdisp)
efeito_h5 <- sprintf("ice on log(Chl) %.2f (CI %.2f to %.2f); ice on NO3 drawdown %.2f (CI %.2f to %.2f)",
                     gel$slope_ice[1], gel$frb_low[1], gel$frb_high[1],
                     gel$slope_ice[2], gel$frb_low[2], gel$frb_high[2])

hip <- data.frame(
  hypothesis = c("H1 food: egg production rises with chlorophyll and saturates",
                 "H2 spawning is less likely in Polar Water at equal chlorophyll",
                 "H3 temperature effect does not exceed the physiological one",
                 "H4 environment differs between water masses",
                 "H5 (exploratory) ice delays the bloom: less chlorophyll and less nitrate used under ice"),
  effect = c(efeito_h1, efeito_h2, efeito_h3, efeito_h4, efeito_h5),
  p_raw  = c(h1$p_wald, h2$p_profile, h3$p_one_sided_below_physiology, h4$p_permanova, p_h5))

# Correção de Holm só nas confirmatórias (H1 a H4); H5 fica sem correção (NA)
hip$p_holm <- c(signif(p.adjust(hip$p_raw[1:4], method = "holm"), 3), NA)


# 4. Decisão de cada hipótese ---------------------------------------------------
# H1: p corrigido < 0,05, IC acima de zero e curva que satura com AIC menor que a reta
if (hip$p_holm[1] < ALFA && h1$frb_low > 0 && aic_satura < aic_reta) {
  decisao_h1 <- "supported"
} else {
  decisao_h1 <- "not supported"
}

# H2: p corrigido < 0,05 e IC todo abaixo de zero (Água Polar reduz a chance)
if (hip$p_holm[2] < ALFA && h2$ci_high < 0) {
  decisao_h2 <- "supported"
} else {
  decisao_h2 <- "not supported"
}

# H3: rejeitada se o IC fica todo acima do valor fisiológico
if (h3$ci_low > h3$physiological_beta) {
  decisao_h3 <- "rejected: effect above physiology"
} else if (hip$p_holm[3] < ALFA) {
  decisao_h3 <- "supported"
} else {
  decisao_h3 <- "inconclusive: data cannot exclude the physiological effect"
}

# H4: PERMANOVA significativa; avisa se as dispersões também diferem
if (hip$p_holm[4] < ALFA) {
  if (h4$p_permdisp < ALFA) {
    decisao_h4 <- "supported (dispersions also differ)"
  } else {
    decisao_h4 <- "supported"
  }
} else {
  decisao_h4 <- "not supported"
}

# H5: as duas inclinações do gelo com IC todo abaixo de zero?
if (all(gel$frb_high < 0)) {
  decisao_h5 <- "consistent (exploratory)"
} else if (any(gel$frb_high < 0)) {
  decisao_h5 <- "partly consistent (exploratory)"
} else {
  decisao_h5 <- "not consistent (exploratory)"
}

hip$decision <- c(decisao_h1, decisao_h2, decisao_h3, decisao_h4, decisao_h5)
write.csv(hip, "output/cap2a/tables/table_c2a_10_hipoteses.csv", row.names = FALSE)
print(hip[, c("hypothesis", "p_holm", "decision")], row.names = FALSE)


# 5. Síntese: a afirmação central do capítulo, parte por parte ----------------------
holling <- sat[sat$sample == "all stations" & sat$model == "Holling type III", ]
c50 <- holling[holling$quantity == "C50", ]
c90 <- holling[holling$quantity == "C90", ]

gama_massa <- qt[qt$model == "chlorophyll + water mass", ]
gama_chl   <- gama_massa[gama_massa$term == "lchl", ]
gama_polar <- gama_massa[gama_massa$term == "water_masspolar", ]

falhas_nao_polar <- sum(cont$no_spawning[cont$water_mass == "nao_polar"])
falhas_polar     <- sum(cont$no_spawning[cont$water_mass == "polar"])

sintese <- data.frame(
  statement = c("Water mass decides whether females spawn",
                "Where females spawn, food decides how much",
                "Water mass also changes how much is spawned",
                "Half-saturation of egg production (C50, Holling III)",
                "Near-saturation of egg production (C90, Holling III)",
                "Bloom phase (NO3 drawdown) as predictor, compared with chlorophyll"),
  evidence = c(
    sprintf("no-spawning stations: %d in Polar Water, %d in non-Polar water; Polar effect %.2f (CI %.2f to %.2f)",
            falhas_polar, falhas_nao_polar, h2$estimate, h2$ci_low, h2$ci_high),
    sprintf("log(Chl) among spawners %.2f (CI %.2f to %.2f), Gamma GLM with water mass",
            gama_chl$estimate, gama_chl$ci_low, gama_chl$ci_high),
    sprintf("Polar Water among spawners %.2f (CI %.2f to %.2f)",
            gama_polar$estimate, gama_polar$ci_low, gama_polar$ci_high),
    sprintf("%.1f mg m-2 (CI %.1f to %.1f)", c50$estimate, c50$ci_low, c50$ci_high),
    sprintf("%.1f mg m-2 (CI %.1f to %.1f)", c90$estimate, c90$ci_low, c90$ci_high),
    sprintf("spawning AIC: chlorophyll %.1f, drawdown %.1f, both %.1f, none %.1f; amount p (LRT): %.2g, %.2g, %.2g",
            fase$spawning_AIC[1], fase$spawning_AIC[2], fase$spawning_AIC[3], fase$spawning_AIC[5],
            fase$amount_p_LRT[1], fase$amount_p_LRT[2], fase$amount_p_LRT[3])))
write.csv(sintese, "output/cap2a/tables/table_c2a_10_sintese.csv", row.names = FALSE)
print(sintese, row.names = FALSE)
cat("Passo 10 concluído.\n")
