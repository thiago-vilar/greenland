# =============================================================================
# 01_auditoria_dados.R  –  conferência dos dados antes dos modelos
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2/tabela_analise.csv  (passo 00)
# SAI   : output/cap2/tables/table_c2_01_resumo.csv       (n, zeros, extremos)
#         output/cap2/tables/table_c2_01_correlacoes.csv  (Spearman entre preditores)
#         output/cap2/tables/table_c2_01_influencia.csv   (alavancagem e Cook)
#         output/cap2/tables/table_c2_01_conferencia_hirche1991.csv
#
# Segue o protocolo de Zuur et al. (2010): valores extremos, zeros,
# colinearidade e influência, antes de escolher qualquer modelo.
# =============================================================================
source("R/cap2_setup.R")
d <- dados_cap2()

# 1. Resumo das variáveis usadas nos modelos ---------------------------------
vars <- c("egg_production", "chl_integrated", "temp_mean", "s80", "ice_cover", "no3_drawdown")
resumo <- do.call(rbind, lapply(vars, function(v) {
  x <- d[[v]]
  q <- quantile(x, c(.25, .75), na.rm = TRUE)
  data.frame(variable = v, n = sum(!is.na(x)), n_missing = sum(is.na(x)),
             n_zero = sum(x == 0, na.rm = TRUE),
             min = min(x, na.rm = TRUE), median = median(x, na.rm = TRUE), max = max(x, na.rm = TRUE),
             # extremo = além de 3 intervalos interquartis dos quartis
             n_extreme = sum(x < q[1] - 3 * diff(q) | x > q[2] + 3 * diff(q), na.rm = TRUE))
}))
save_tab2(resumo, "table_c2_01_resumo")

# 2. Colinearidade entre preditores (Spearman) --------------------------------
pred <- c("lchl", "temp_mean", "s80", "ice_cover", "no3_drawdown")
cr <- cor(d[, pred], method = "spearman", use = "pairwise.complete.obs")
save_tab2(data.frame(variable = rownames(cr), round(cr, 2), row.names = NULL), "table_c2_01_correlacoes")

# 3. Influência no modelo linear de referência --------------------------------
# log(EPR + c) ~ log(clorofila) + salinidade + gelo  (n = 47; sem a estação 105)
s  <- d[!is.na(d$s80), ]
m  <- lm(y ~ lchl + s80 + ice_cover, data = s)
infl <- data.frame(station = s$station, transect = s$transect,
                   leverage = round(hatvalues(m), 3), cooks_d = round(cooks.distance(m), 3))
infl$high_leverage <- infl$leverage > 2 * mean(infl$leverage)
infl$high_influence <- infl$cooks_d > 4 / nrow(s)
save_tab2(infl, "table_c2_01_influencia")
vif <- diag(solve(cor(s[, c("lchl", "s80", "ice_cover")])))
cat("VIF (lchl, s80, ice):", round(vif, 2), "\n")
cat("Estações de alta influência (Cook > 4/n):",
    paste(infl$station[infl$high_influence], collapse = ", "), "\n")

# 4. Conferência da origem do ARKV.csv com a literatura -----------------------
# A Figura 7c de Hirche et al. (1991, p. 488) mostra a produção de ovos de T4.
# Lida em pixels (data/external/literatura/hirche1991_fig7c_leitura.csv), ela
# corresponde ao ARKV.csv multiplicado pelo carbono de um ovo (0,23 µg C;
# Hirche 1990, p. 53). A tabela mostra, estação a estação, a razão ARKV/figura,
# que deve ficar perto de 1/0,23 = 4,35 onde a barra é legível (>= 0,1).
f7 <- read.csv("data/external/literatura/hirche1991_fig7c_leitura.csv")
conf <- merge(f7, d[, c("station", "egg_production", "chl_integrated")], by = "station")
conf$eggs_from_fig_carbon <- round(conf$epr_fig7c / lit("egg_carbon_ug"), 2)
conf$ratio_arkv_to_fig    <- ifelse(conf$epr_fig7c >= 0.1, round(conf$egg_production / conf$epr_fig7c, 2), NA)
conf$ratio_chl_fig_to_arkv <- round(conf$chl_fig7c_mg_m2 / conf$chl_integrated, 2)
save_tab2(conf, "table_c2_01_conferencia_hirche1991")
cat("Razão ARKV/Fig. 7c (barras >= 0,1): média", round(mean(conf$ratio_arkv_to_fig, na.rm = TRUE), 2),
    "; 1/0,23 =", round(1 / lit("egg_carbon_ug"), 2), "\n")

# A figura de auditoria foi retirada: as tabelas acima (resumo, correlações,
# influência e conferência) já registram o que ela mostrava.
cat("Passo 01 concluído.\n")
