# =============================================================================
# 08_sensibilidade.R  –  as conclusões dependem de escolhas ou de estações?
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         output/cap2a/tables/table_c2a_01_influencia.csv (passo 01)
# SAI   : output/cap2a/tables/table_c2a_08_sensibilidade.csv
#
# Recalcula quatro resultados centrais mudando uma coisa de cada vez:
#   R1 efeito da Água Polar na chance de desova (logística de Firth, passo 04)
#   R2 efeito de log(Chl) na quantidade, entre as que desovam (Gamma, passo 04)
#   R3 efeito de log(Chl) no modelo robusto log(EPR+c) ~ lchl + salinidade + gelo (passo 03)
#   R4 meia-saturação K da curva de Holling III (passo 05)
# Variantes: com transecto como efeito fixo; sem cada transecto; constante do
# log c = 0,1 e 1; limiar de desova 0,05 e 0,5; sem as estações de alta
# influência; salinidade contínua no lugar da massa d'água (R1, R2).
# =============================================================================
source("R/cap2a_setup.R")
d0 <- dados_cap2a()
d0 <- d0[!is.na(d0$water_mass), ]                 # n = 47 em todas as variantes
infl <- read.csv(file.path(DIR_CAP2A_TAB, "table_c2a_01_influencia.csv"))

resultados <- function(D, variante, transecto = FALSE, salinidade = FALSE, limiar = LIMIAR_DESOVA, c_log = NULL) {
  if (!is.null(c_log)) D$y <- log(D$egg_production + c_log)
  D$spawn <- as.integer(D$egg_production >= limiar)
  extra <- if (transecto && length(unique(D$transect)) > 1) " + transect" else ""
  grupo <- if (salinidade) "s80" else "water_mass"
  termo <- if (salinidade) "s80" else "water_masspolar"
  out <- function(r, est, p) data.frame(variant = variante, result = r, estimate = round(est, 3), p_value = signif(p, 3))
  r <- list()
  m1 <- try(logistf::logistf(as.formula(paste("spawn ~ lchl +", grupo, extra)), data = D, control = CTRL_FIRTH, plcontrol = CTRL_FIRTH_PL), silent = TRUE)
  r[[1]] <- if (inherits(m1, "try-error")) out("R1 spawning: water mass (or salinity)", NA, NA) else
    out(paste0("R1 spawning: ", ifelse(salinidade, "salinity", "Polar Water")), coef(m1)[[termo]], m1$prob[[termo]])
  P2 <- D[D$spawn == 1, ]
  m2 <- glm(as.formula(paste("egg_production ~ lchl +", grupo, extra)), data = P2, family = Gamma("log"), control = glm.control(maxit = 100))
  r[[2]] <- out("R2 amount among spawners: log(Chl)", coef(m2)[["lchl"]], summary(m2)$coefficients["lchl", 4])
  m3 <- try(lmrob(as.formula(paste("y ~ lchl + s80 + ice_cover", extra)), data = D, control = CTRL_MM), silent = TRUE)
  r[[3]] <- if (inherits(m3, "try-error")) out("R3 robust log model: log(Chl)", NA, NA) else
    out("R3 robust log model: log(Chl)", coef(m3)[["lchl"]], summary(m3)$coefficients["lchl", 4])
  m4 <- try(nls(egg_production ~ Em * chl_integrated^2 / (K^2 + chl_integrated^2), D, start = list(Em = 6, K = 20)), silent = TRUE)
  r[[4]] <- if (inherits(m4, "try-error")) out("R4 Holling III half-saturation K", NA, NA) else
    out("R4 Holling III half-saturation K", coef(m4)[["K"]], summary(m4)$coefficients["K", 4])
  do.call(rbind, r)
}

tab <- rbind(
  resultados(d0, "baseline"),
  resultados(d0, "with transect as fixed effect", transecto = TRUE),
  do.call(rbind, lapply(levels(d0$transect), function(t)
    resultados(d0[d0$transect != t, ], paste("without", t)))),
  resultados(d0, "log constant c = 0.1", c_log = 0.1),
  resultados(d0, "log constant c = 1", c_log = 1),
  resultados(d0, "spawning threshold 0.05", limiar = 0.05),
  resultados(d0, "spawning threshold 0.5", limiar = 0.5),
  resultados(d0[!d0$station %in% infl$station[infl$high_influence], ], "without high-influence stations"),
  resultados(d0, "salinity instead of water mass", salinidade = TRUE))
save_tab2(tab, "table_c2a_08_sensibilidade")
print(reshape(tab[, c("variant", "result", "estimate")], idvar = "variant", timevar = "result", direction = "wide"), row.names = FALSE)
cat("Passo 08 concluído.\n")
