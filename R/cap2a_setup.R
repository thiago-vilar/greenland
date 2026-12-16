# =============================================================================
# R/cap2a_setup.R  –  configurações comuns aos scripts do Capítulo 2
# -----------------------------------------------------------------------------
# Todo script em analysis/cap2a_estatistica/ começa com  source("R/cap2a_setup.R").
# Reaproveita cores e estilo de figura do Capítulo 1 (R/setup.R) e define:
# pacotes estatísticos, pastas de saída do Capítulo 2, constantes do plano
# registrado em capitulo2-a_estatistica.md e funções de apoio.
# =============================================================================
source("R/setup.R")          # cores dos transectos, tema das figuras, SOURCE_NOTE

# 1. Pacotes ------------------------------------------------------------------
pacotes_cap2a <- c("robustbase",   # regressão MM (lmrob)
                  "MASS",         # regressão M de Huber (rlm)
                  "mgcv",         # GAM
                  "statmod",      # família Tweedie para glm
                  "tweedie",      # AIC e simulação Tweedie
                  "logistf",      # regressão logística com correção de Firth
                  "vegan",        # PERMANOVA e dispersão multivariada
                  "boot",         # bootstrap
                  "ape")          # I de Moran dos resíduos
faltando <- pacotes_cap2a[!vapply(pacotes_cap2a, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltando) > 0) install.packages(faltando)
suppressPackageStartupMessages({
  library(robustbase); library(mgcv); library(statmod); library(vegan)
})

# 2. Pastas de saída ----------------------------------------------------------
DIR_CAP2A_DATA <- "data/processed/cap2a"
DIR_CAP2A_TAB  <- "output/cap2a/tables"
DIR_CAP2A_FIG  <- "output/cap2a/figures"
for (pasta in c(DIR_CAP2A_DATA, DIR_CAP2A_TAB, DIR_CAP2A_FIG))
  dir.create(pasta, recursive = TRUE, showWarnings = FALSE)

# 3. Constantes (definidas no capitulo2-a_estatistica.md, seção 3) ----------------------------
ALFA          <- 0.05
# Réplicas de bootstrap e permutações. Para um teste rápido do código, defina
# antes de rodar:  Sys.setenv(GREENLAND_NBOOT = 199)  (o padrão é 9999).
N_BOOT        <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))
N_PERM        <- N_BOOT
SEMENTE       <- 20261210
LIMIAR_DESOVA <- 0.1           # ovos fêmea-1 d-1: abaixo disso, "sem desova"
CTRL_MM       <- lmrob.control(setting = "KS2014", maxit.scale = 1000)
# Iterações maiores para a logística de Firth (há separação quase completa:
# nenhuma estação fora da Água Polar deixou de desovar)
CTRL_FIRTH    <- logistf::logistf.control(maxit = 500, maxstep = 2)
CTRL_FIRTH_PL <- logistf::logistpl.control(maxit = 1000)

# Constantes tiradas da literatura (com fonte e página no arquivo)
LIT <- read.csv("data/external/literatura/constantes_literatura.csv",
                stringsAsFactors = FALSE)
lit <- function(id) LIT$value[LIT$id == id]

# 4. Funções de apoio ---------------------------------------------------------
TABELA_ANALISE <- file.path(DIR_CAP2A_DATA, "tabela_analise.csv")
dados_cap2a <- function() {
  d <- read.csv(TABELA_ANALISE, stringsAsFactors = FALSE)
  d$transect   <- factor(d$transect)
  d$water_mass <- factor(d$water_mass, levels = c("nao_polar", "polar"))
  d
}

save_tab2 <- function(x, nome) {
  arquivo <- file.path(DIR_CAP2A_TAB, paste0(nome, ".csv"))
  write.csv(x, arquivo, row.names = FALSE)
  cat("Tabela salva em", arquivo, "\n")
  invisible(arquivo)
}

# Quebra a legenda (caption) em linhas de até 'largura' caracteres, para não
# ser cortada na margem da figura. Respeita as quebras de linha já existentes.
quebra_legenda <- function(txt, largura = 125) {
  if (is.null(txt)) return(txt)
  paste(unlist(lapply(strsplit(txt, "\n")[[1]], function(l) strwrap(trimws(l), largura))), collapse = "\n")
}

save_fig2 <- function(fig, nome, height) {
  if (inherits(fig, "patchwork")) {
    fig$patches$annotation$caption <- quebra_legenda(fig$patches$annotation$caption)
  } else {
    fig$labels$caption <- quebra_legenda(fig$labels$caption)
  }
  arquivo <- file.path(DIR_CAP2A_FIG, paste0(nome, ".", FIG_FORMAT))
  if (FIG_FORMAT == "png") {
    ggsave(arquivo, fig, width = FIG_WIDTH, height = height, dpi = FIG_DPI,
           device = ragg::agg_png, bg = "white")
  } else {
    ggsave(arquivo, fig, width = FIG_WIDTH, height = height, bg = "white")
  }
  cat("Figura salva em", arquivo, "\n")
  invisible(arquivo)
}

# Bootstrap robusto rápido (Salibián-Barrera & Zamar 2002) para um ajuste lmrob.
# Em vez de reajustar o estimador MM em cada réplica (instável: uma réplica pode
# sortear mais valores extremos do que o estimador tolera), reaproveita os pesos
# robustos do ajuste original e corrige a variabilidade por uma matriz linear.
# Simplificação adotada: a escala residual fica fixa (como no estimador M com
# escala conhecida). Reamostra as estações dentro de cada estrato.
frb_lmrob <- function(m, estrato, B = N_BOOT, seed = SEMENTE) {
  X  <- model.matrix(m); y <- model.response(model.frame(m))
  b  <- coef(m); s <- m$scale
  u  <- as.numeric(y - X %*% b) / s
  cc <- m$control$tuning.psi; psi <- m$control$psi
  w  <- robustbase::Mpsi(u, cc, psi) / u; w[!is.finite(w)] <- 1   # pesos psi(u)/u
  dp <- robustbase::Mpsi(u, cc, psi, deriv = 1)                    # psi'(u)
  M  <- solve(crossprod(X, dp * X), crossprod(X, w * X))           # correção linear
  grupos <- split(seq_along(y), estrato)
  set.seed(seed)
  rep <- t(vapply(seq_len(B), function(i) {
    id <- unlist(lapply(grupos, function(g) g[sample.int(length(g), length(g), TRUE)]))
    b1 <- try(solve(crossprod(X[id, ], w[id] * X[id, ]), crossprod(X[id, ], w[id] * y[id])), silent = TRUE)
    if (inherits(b1, "try-error")) return(rep(NA_real_, length(b)))
    as.numeric(b + M %*% (b1 - b))
  }, numeric(length(b))))
  colnames(rep) <- names(b)
  data.frame(term = names(b), estimate = unname(b),
             frb_low  = apply(rep, 2, quantile, 0.025, na.rm = TRUE),
             frb_high = apply(rep, 2, quantile, 0.975, na.rm = TRUE),
             n_valid  = colSums(!is.na(rep)), row.names = NULL)
}

# Comparação de modelos pelo AIC (critério de informação de Akaike), com TODAS as
# estações: não há separação em treino e teste. Menor AIC = melhor equilíbrio
# entre ajuste e número de parâmetros. Só se comparam modelos com a mesma
# variável resposta na mesma escala (ovos com ovos; log com log).
#   delta_AIC = AIC - menor AIC do grupo (0 = melhor; até ~2 = praticamente empatados)
#   peso de Akaike = probabilidade relativa de cada modelo ser o melhor do grupo
pesos_aic <- function(aic) {
  d <- aic - min(aic, na.rm = TRUE)
  w <- exp(-d / 2); w / sum(w, na.rm = TRUE)
}
# R2 na escala de ovos: 1 - soma dos quadrados dos resíduos / soma dos quadrados
# totais, com os valores ajustados (não previstos) de cada modelo.
r2_ovos <- function(obs, ajustado) 1 - sum((obs - ajustado)^2) / sum((obs - mean(obs))^2)
