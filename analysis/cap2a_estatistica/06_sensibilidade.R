# =============================================================================
# 06_sensibilidade.R  –  os resultados centrais resistem a outras escolhas?
# -----------------------------------------------------------------------------
# O QUE FAZ : refaz os três números centrais mudando UMA escolha de cada vez:
#   R1 efeito da salinidade na desova (logística de Firth: alimento + salinidade);
#   R2 efeito do alimento na fração do potencial (GLM Gama, log da clorofila);
#   R3 fração máxima "a" da curva de Holling.
#   Escolhas testadas: outro corte de desova (0,05 e 0,5 ovo fêmea-1 dia-1);
#   sem cada transecto; potencial calculado com a temperatura do CTD (0-80 m)
#   no lugar da do ARKV.csv.
#   Depois, confere se estações vizinhas têm resíduos parecidos (I de Moran):
#   se tivessem, os valores-p seriam otimistas.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_06_sensibilidade.csv
#         output/cap2a/tables/table_c2a_06_moran.csv
# PACOTES: logistf, ape
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(logistf)
library(ape)

dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)
controle_firth    <- logistf.control(maxit = 1000, maxstep = 1)
controle_firth_pl <- logistpl.control(maxit = 5000)

literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
EPR_0C <- literatura$value[literatura$id == "temp_intercept_eggs"]   # 20,414
B_TEMP <- literatura$value[literatura$id == "temp_slope_log10"]      # 0,0735


# 1. Ler os dados --------------------------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)


# 2. Cenários: cada um muda uma escolha -------------------------------------------------
# Cada cenário tem: um rótulo, o corte de desova, o transecto retirado (ou "nenhum")
# e a temperatura usada no potencial ("temp_mean" do ARKV ou "t80" do CTD).
cenarios <- data.frame(
  label        = c("referência (corte 0,1; todos; temp. ARKV)",
                   "corte de desova 0,05", "corte de desova 0,5",
                   "sem T1", "sem T2", "sem T3", "sem T4",
                   "potencial com temperatura do CTD (0-80 m)"),
  cutoff       = c(0.1, 0.05, 0.5, 0.1, 0.1, 0.1, 0.1, 0.1),
  drop         = c("nenhum", "nenhum", "nenhum", "T1", "T2", "T3", "T4", "nenhum"),
  temperature  = c("temp_mean", "temp_mean", "temp_mean", "temp_mean", "temp_mean", "temp_mean", "temp_mean", "t80"),
  stringsAsFactors = FALSE)

resultado <- data.frame()
for (k in 1:nrow(cenarios)) {
  x <- d
  if (cenarios$drop[k] != "nenhum") x <- x[x$transect != cenarios$drop[k], ]
  x$spawn_k <- as.integer(x$egg_production >= cenarios$cutoff[k])

  # Potencial com a temperatura escolhida (estações sem CTD saem se for t80)
  temperatura <- x[[cenarios$temperature[k]]]
  x$frac_k    <- x$egg_production / (EPR_0C * 10^(B_TEMP * temperatura))

  # R1: salinidade na desova (só estações com salinidade)
  com_ctd <- x[!is.na(x$s80), ]
  if (length(unique(com_ctd$spawn_k)) == 2) {
    m1 <- logistf(spawn_k ~ lchl + s80, data = com_ctd, control = controle_firth, plcontrol = controle_firth_pl)
    b_sal      <- coef(m1)[["s80"]]
    b_sal_low  <- m1$ci.lower[["s80"]]
    b_sal_high <- m1$ci.upper[["s80"]]
  } else {
    b_sal      <- NA                      # sem estações sem desova: não dá para estimar
    b_sal_low  <- NA
    b_sal_high <- NA
  }

  # R2 e R3: só estações com desova e com potencial calculado
  p <- x[x$spawn_k == 1 & !is.na(x$frac_k), ]
  m2 <- glm(frac_k ~ lchl, data = p, family = Gamma(link = "log"))
  ic2 <- suppressMessages(confint(m2))
  h  <- try(nls(frac_k ~ a * chl_integrated^2 / (K^2 + chl_integrated^2),
                data = p, start = list(a = 0.3, K = 20)), silent = TRUE)
  a_h <- NA                                            # se a curva não convergir, fica NA
  K_h <- NA
  if (!inherits(h, "try-error")) {
    a_h <- coef(h)[["a"]]
    K_h <- coef(h)[["K"]]
  }

  linha <- data.frame(scenario            = cenarios$label[k],
                      n_occurrence        = nrow(com_ctd),
                      n_not_spawning      = sum(com_ctd$spawn_k == 0),
                      b_salinity          = round(b_sal, 2),
                      b_salinity_low      = round(b_sal_low, 2),
                      b_salinity_high     = round(b_sal_high, 2),
                      n_spawning          = nrow(p),
                      b_log_chl_fraction  = round(coef(m2)[["lchl"]], 3),
                      b_log_chl_low       = round(ic2["lchl", 1], 3),
                      b_log_chl_high      = round(ic2["lchl", 2], 3),
                      holling_a           = round(a_h, 3),
                      holling_K           = round(K_h, 1))
  resultado <- rbind(resultado, linha)
}
write.csv(resultado, "output/cap2a/tables/table_c2a_06_sensibilidade.csv", row.names = FALSE)
print(resultado, row.names = FALSE)


# 3. Autocorrelação espacial dos resíduos (I de Moran) -------------------------------
# Peso entre duas estações do MESMO transecto = 1 / distância ao longo do
# transecto (mínimo 1 km); peso 0 entre transectos diferentes.
s <- d[!is.na(d$s80), ]
m_occ <- logistf(spawn ~ lchl + s80, data = s, control = controle_firth, pl = FALSE)
X     <- model.matrix(~ lchl + s80, data = s)
prob  <- plogis(as.numeric(X %*% coef(m_occ)))
res_occ <- (s$spawn - prob) / sqrt(prob * (1 - prob))         # resíduo de Pearson

n <- nrow(s)
pesos <- matrix(0, nrow = n, ncol = n)
for (i in 1:n) {
  for (j in 1:n) {
    if (i != j && s$transect[i] == s$transect[j]) {
      pesos[i, j] <- 1 / max(abs(s$dist_km[i] - s$dist_km[j]), 1)
    }
  }
}
moran_occ <- Moran.I(res_occ, pesos)

p  <- d[d$spawn == 1, ]
m_q <- glm(frac_potential ~ lchl, data = p, family = Gamma(link = "log"))
res_q <- residuals(m_q, type = "pearson")
np <- nrow(p)
pesos_q <- matrix(0, nrow = np, ncol = np)
for (i in 1:np) {
  for (j in 1:np) {
    if (i != j && p$transect[i] == p$transect[j]) {
      pesos_q[i, j] <- 1 / max(abs(p$dist_km[i] - p$dist_km[j]), 1)
    }
  }
}
moran_q <- Moran.I(res_q, pesos_q)

moran <- data.frame(model       = c("desova ~ log(Chl) + salinidade (Firth)",
                                    "fração do potencial ~ log(Chl) (GLM Gama)"),
                    n           = c(n, np),
                    observed_I  = round(c(moran_occ$observed, moran_q$observed), 3),
                    expected_I  = round(c(moran_occ$expected, moran_q$expected), 3),
                    p_two_sided = signif(c(moran_occ$p.value, moran_q$p.value), 3))
write.csv(moran, "output/cap2a/tables/table_c2a_06_moran.csv", row.names = FALSE)
print(moran, row.names = FALSE)
cat("Passo 06 concluído.\n")
