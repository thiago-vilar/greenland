# =============================================================================
# 07_estrutura_gelo_nutrientes.R  –  ambiente por massa d'água; gelo, luz e nutrientes
# -----------------------------------------------------------------------------
# PARTE 1 (estrutura): o ambiente difere entre massas d'água? E entre transectos?
#   PERMANOVA (vegan::adonis2): compara grupos usando as distâncias entre as
#   estações num "espaço" de 6 variáveis padronizadas (log Chl, gelo,
#   temperatura e salinidade 0-80 m, nitrato e silicato 0-80 m). O valor-p vem
#   de permutações (embaralhar os rótulos dos grupos muitas vezes).
#   PERMDISP (betadisper + permutest): os grupos têm a mesma dispersão
#   (espalhamento)? Se não, a PERMANOVA pode refletir dispersão e não posição
#   (leitura conforme Anderson & Walsh 2013).
# PARTE 2 (gelo): onde há mais gelo há menos clorofila e menos consumo de
#   nitrato? Se sim, o nutriente sobra porque falta luz. Regressões robustas MM
#   (lmrob), com IC por bootstrap robusto rápido.
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_07_permanova.csv
#         output/cap2a/tables/table_c2a_07_gelo.csv
# PACOTES: vegan, robustbase
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(vegan)
library(robustbase)

dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)

SEMENTE <- 20261210
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)
N_PERM  <- N_BOOT                                               # número de permutações
controle_mm <- lmrob.control(setting = "KS2014", maxit.scale = 1000)


# 1. Ler os dados --------------------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$transect   <- factor(d$transect)
d$water_mass <- factor(d$water_mass, levels = c("nao_polar", "polar"))
s <- d[!is.na(d$s80), ]                                  # 47 estações com CTD


# 2. PERMANOVA e PERMDISP ---------------------------------------------------------
# scale() padroniza cada variável (média 0, desvio-padrão 1): assim nenhuma
# domina a distância só por ter números maiores. dist() = distância euclidiana.
ambiente     <- scale(s[, c("lchl", "ice_cover", "t80", "s80", "no3_0_80", "si_0_80")])
dist_ambiente <- dist(ambiente)

fatores <- list("water mass" = droplevels(s$water_mass),
                "transect"   = droplevels(s$transect))

permanova <- data.frame()
for (nome in names(fatores)) {
  grupo <- fatores[[nome]]

  # PERMANOVA: o centro dos grupos difere?
  set.seed(SEMENTE)
  a <- adonis2(dist_ambiente ~ g, data = data.frame(g = grupo), permutations = N_PERM)

  # PERMDISP: o espalhamento dos grupos difere?
  set.seed(SEMENTE)
  bd <- betadisper(dist_ambiente, grupo)
  pd <- permutest(bd, permutations = N_PERM)
  dispersao <- tapply(bd$distances, grupo, mean)        # distância média ao centro, por grupo

  contagem <- table(grupo)
  linha <- data.frame(factor      = nome,
                      levels      = paste(names(contagem), contagem, sep = ": n=", collapse = "; "),
                      pseudo_F    = round(a$F[1], 2),
                      R2          = round(a$R2[1], 3),
                      p_permanova = a$`Pr(>F)`[1],
                      mean_distance_to_centroid = paste(names(dispersao), round(dispersao, 2),
                                                        sep = "=", collapse = "; "),
                      F_permdisp  = round(pd$tab$F[1], 2),
                      p_permdisp  = pd$tab$`Pr(>F)`[1])
  permanova <- rbind(permanova, linha)
}
write.csv(permanova, "output/cap2a/tables/table_c2a_07_permanova.csv", row.names = FALSE)
print(permanova, row.names = FALSE)


# 3. Bootstrap robusto rápido (mesmo método do passo 03) --------------------------
# Reaproveita os pesos robustos do ajuste original em cada sorteio e corrige a
# variação por uma matriz linear (Salibián-Barrera & Zamar 2002). As estações são
# sorteadas dentro de cada estrato (aqui, cada transecto).
bootstrap_robusto <- function(modelo, estrato, B = N_BOOT, semente = SEMENTE) {
  X  <- model.matrix(modelo)
  y  <- model.response(model.frame(modelo))
  b  <- coef(modelo)
  u  <- as.numeric(y - X %*% b) / modelo$scale
  cc_psi <- modelo$control$tuning.psi
  psi    <- modelo$control$psi
  w  <- robustbase::Mpsi(u, cc_psi, psi) / u
  w[!is.finite(w)] <- 1
  dp <- robustbase::Mpsi(u, cc_psi, psi, deriv = 1)
  M  <- solve(crossprod(X, dp * X), crossprod(X, w * X))

  grupos <- split(seq_along(y), estrato)
  replicas <- matrix(NA, nrow = B, ncol = length(b))
  set.seed(semente)
  for (i in 1:B) {
    id <- c()
    for (g in grupos) {
      id <- c(id, g[sample.int(length(g), length(g), TRUE)])
    }
    b1 <- try(solve(crossprod(X[id, ], w[id] * X[id, ]), crossprod(X[id, ], w[id] * y[id])),
              silent = TRUE)
    if (!inherits(b1, "try-error")) {
      replicas[i, ] <- as.numeric(b + M %*% (b1 - b))
    }
  }

  baixo <- c()
  alto  <- c()
  for (j in 1:length(b)) {
    baixo <- c(baixo, quantile(replicas[, j], 0.025, na.rm = TRUE))
    alto  <- c(alto,  quantile(replicas[, j], 0.975, na.rm = TRUE))
  }
  data.frame(term = names(b), estimate = unname(b), frb_low = unname(baixo),
             frb_high = unname(alto), n_valid = colSums(!is.na(replicas)), row.names = NULL)
}


# 4. Gelo contra clorofila e contra consumo de nitrato ------------------------------
# Inclinação negativa = mais gelo, menos clorofila (ou menos nitrato consumido).
respostas <- list("log(chlorophyll a)"         = lchl ~ ice_cover,
                  "NO3 drawdown (bloom phase)" = no3_drawdown ~ ice_cover)

gelo <- data.frame()
for (nome in names(respostas)) {
  # as 48 estações têm clorofila, gelo e consumo de nitrato
  m   <- lmrob(respostas[[nome]], data = d, control = controle_mm)
  cf  <- summary(m)$coefficients["ice_cover", ]
  frb <- bootstrap_robusto(m, estrato = d$transect)
  frb <- frb[frb$term == "ice_cover", ]

  linha <- data.frame(response  = nome,
                      n         = nrow(d),
                      slope_ice = round(cf[[1]], 3),
                      se        = round(cf[[2]], 3),
                      p_wald    = signif(cf[[4]], 3),
                      frb_low   = round(frb$frb_low, 3),
                      frb_high  = round(frb$frb_high, 3))
  gelo <- rbind(gelo, linha)
}
write.csv(gelo, "output/cap2a/tables/table_c2a_07_gelo.csv", row.names = FALSE)
print(gelo, row.names = FALSE)
cat("Passo 07 concluído.\n")
