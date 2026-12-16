# =============================================================================
# 07_estrutura_gelo_nutrientes.R  –  ambiente por massa d'água; gelo, luz e nutrientes
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_07_permanova.csv
#         output/cap2a/tables/table_c2a_07_gelo.csv
#
# Parte 1 (estrutura): o ambiente difere entre massas d'água? E entre transectos?
#   PERMANOVA (vegan::adonis2, distância euclidiana, 6 variáveis padronizadas:
#   log Chl, gelo, temperatura e salinidade 0-80 m, nitrato e silicato 0-80 m) e
#   PERMDISP (betadisper + permutest) para a homogeneidade das dispersões.
#   Leitura conforme Anderson & Walsh (2013) quando as dispersões diferem.
# Parte 2 (gelo): onde há mais gelo há menos clorofila e menos consumo de
#   nitrato? Se sim, o nutriente sobra porque falta luz. Regressões MM (lmrob)
#   com IC por bootstrap robusto rápido.
# =============================================================================
source("R/cap2a_setup.R")
d <- dados_cap2a()
s <- d[!is.na(d$s80), ]                       # n = 47

# 1. PERMANOVA e PERMDISP -----------------------------------------------------
env <- scale(s[, c("lchl", "ice_cover", "t80", "s80", "no3_0_80", "si_0_80")])
dist_env <- dist(env)
perm <- function(grupo, nome) {
  set.seed(SEMENTE)
  a  <- vegan::adonis2(dist_env ~ g, data = data.frame(g = grupo), permutations = N_PERM)
  set.seed(SEMENTE)
  bd <- vegan::betadisper(dist_env, grupo)
  pd <- vegan::permutest(bd, permutations = N_PERM)
  disp <- tapply(bd$distances, grupo, mean)
  data.frame(factor = nome, levels = paste(names(table(grupo)), table(grupo), sep = ": n=", collapse = "; "),
             pseudo_F = round(a$F[1], 2), R2 = round(a$R2[1], 3), p_permanova = a$`Pr(>F)`[1],
             mean_distance_to_centroid = paste(names(disp), round(disp, 2), sep = "=", collapse = "; "),
             F_permdisp = round(pd$tab$F[1], 2), p_permdisp = pd$tab$`Pr(>F)`[1])
}
tab1 <- rbind(perm(droplevels(s$water_mass), "water mass"), perm(droplevels(s$transect), "transect"))
save_tab2(tab1, "table_c2a_07_permanova"); print(tab1, row.names = FALSE)

# 2. Gelo, clorofila e consumo de nitrato -------------------------------------
gelo <- function(f, D, nome) {
  m  <- lmrob(f, data = D, control = CTRL_MM)
  cf <- summary(m)$coefficients["ice_cover", ]
  fb <- frb_lmrob(m, estrato = D$transect)
  fb <- fb[fb$term == "ice_cover", ]
  data.frame(response = nome, n = nrow(D), slope_ice = round(cf[1], 3), se = round(cf[2], 3),
             p_wald = signif(cf[4], 3), frb_low = round(fb$frb_low, 3), frb_high = round(fb$frb_high, 3))
}
tab2 <- rbind(gelo(lchl ~ ice_cover, d, "log(chlorophyll a)"),
              gelo(no3_drawdown ~ ice_cover, d, "NO3 drawdown (bloom phase)"))
save_tab2(tab2, "table_c2a_07_gelo"); print(tab2, row.names = FALSE)
cat("Passo 07 concluído.\n")
