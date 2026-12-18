# =============================================================================
# 08_sensibilidade.R  –  as conclusões dependem de escolhas ou de estações?
# -----------------------------------------------------------------------------
# O QUE FAZ : recalcula quatro resultados centrais mudando UMA coisa de cada vez:
#   R1 efeito da Água Polar na chance de desova (logística de Firth, passo 04)
#   R2 efeito de log(Chl) na quantidade, entre as que desovam (Gama, passo 04)
#   R3 efeito de log(Chl) no modelo robusto log(EPR+c) ~ lchl + salinidade + gelo (passo 03)
#   R4 meia-saturação K da curva de Holling III (passo 05)
# VARIANTES : com transecto como efeito fixo; sem cada transecto; constante do
#   log c = 0,1 e 1; limiar de desova 0,05 e 0,5; sem as estações de alta
#   influência (passo 01); salinidade contínua no lugar da massa d'água.
# Se os sinais e a ordem de grandeza se mantêm, a conclusão é robusta.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         output/cap2a/tables/table_c2a_01_influencia.csv (passo 01)
# SAI   : output/cap2a/tables/table_c2a_08_sensibilidade.csv
# PACOTES: logistf, robustbase
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(logistf)
library(robustbase)

dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)

LIMIAR_DESOVA <- 0.1
controle_mm       <- lmrob.control(setting = "KS2014", maxit.scale = 1000)
controle_firth    <- logistf.control(maxit = 500, maxstep = 2)
controle_firth_pl <- logistpl.control(maxit = 1000)


# 1. Ler os dados --------------------------------------------------------------
d0 <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d0$transect   <- factor(d0$transect)
d0$water_mass <- factor(d0$water_mass, levels = c("nao_polar", "polar"))
d0 <- d0[!is.na(d0$water_mass), ]                 # 47 estações em todas as variantes

influencia <- read.csv("output/cap2a/tables/table_c2a_01_influencia.csv")
estacoes_influentes <- influencia$station[influencia$high_influence]


# 2. Função que calcula os quatro resultados para um conjunto de dados ---------------
# Argumentos:
#   D          : os dados (já filtrados, se for o caso)
#   variante   : nome da variante (vai para a tabela)
#   transecto  : TRUE para acrescentar "+ transect" aos modelos
#   salinidade : TRUE para usar a salinidade (s80) no lugar da massa d'água
#   limiar     : limiar de desova (ovos fêmea-1 dia-1)
#   c_log      : outra constante do log (NULL = manter a original)
calcula_resultados <- function(D, variante, transecto = FALSE, salinidade = FALSE,
                               limiar = LIMIAR_DESOVA, c_log = NULL) {
  if (!is.null(c_log)) {
    D$y <- log(D$egg_production + c_log)
  }
  D$spawn <- as.integer(D$egg_production >= limiar)

  # Termo extra e variável de massa d'água conforme a variante
  if (transecto && length(unique(D$transect)) > 1) {
    extra <- " + transect"
  } else {
    extra <- ""
  }
  if (salinidade) {
    grupo <- "s80";        termo <- "s80"
  } else {
    grupo <- "water_mass"; termo <- "water_masspolar"
  }

  tabela <- data.frame()

  # R1: desova ~ log(Chl) + massa d'água (ou salinidade), Firth
  f1 <- as.formula(paste("spawn ~ lchl +", grupo, extra))
  m1 <- try(logistf(f1, data = D, control = controle_firth, plcontrol = controle_firth_pl), silent = TRUE)
  if (inherits(m1, "try-error")) {
    tabela <- rbind(tabela, data.frame(variant = variante, result = "R1 spawning: water mass (or salinity)",
                                       estimate = NA, p_value = NA))
  } else {
    nome_r1 <- ifelse(salinidade, "R1 spawning: salinity", "R1 spawning: Polar Water")
    tabela <- rbind(tabela, data.frame(variant = variante, result = nome_r1,
                                       estimate = round(coef(m1)[[termo]], 3),
                                       p_value  = signif(m1$prob[[termo]], 3)))
  }

  # R2: quantidade entre as que desovam, Gama com ligação log
  P2 <- D[D$spawn == 1, ]
  f2 <- as.formula(paste("egg_production ~ lchl +", grupo, extra))
  m2 <- glm(f2, data = P2, family = Gamma("log"), control = glm.control(maxit = 100))
  tabela <- rbind(tabela, data.frame(variant = variante, result = "R2 amount among spawners: log(Chl)",
                                     estimate = round(coef(m2)[["lchl"]], 3),
                                     p_value  = signif(summary(m2)$coefficients["lchl", 4], 3)))

  # R3: modelo robusto em log
  f3 <- as.formula(paste("y ~ lchl + s80 + ice_cover", extra))
  m3 <- try(lmrob(f3, data = D, control = controle_mm), silent = TRUE)
  if (inherits(m3, "try-error")) {
    tabela <- rbind(tabela, data.frame(variant = variante, result = "R3 robust log model: log(Chl)",
                                       estimate = NA, p_value = NA))
  } else {
    tabela <- rbind(tabela, data.frame(variant = variante, result = "R3 robust log model: log(Chl)",
                                       estimate = round(coef(m3)[["lchl"]], 3),
                                       p_value  = signif(summary(m3)$coefficients["lchl", 4], 3)))
  }

  # R4: meia-saturação K da curva de Holling III
  m4 <- try(nls(egg_production ~ Em * chl_integrated^2 / (K^2 + chl_integrated^2), data = D,
                start = list(Em = 6, K = 20)), silent = TRUE)
  if (inherits(m4, "try-error")) {
    tabela <- rbind(tabela, data.frame(variant = variante, result = "R4 Holling III half-saturation K",
                                       estimate = NA, p_value = NA))
  } else {
    tabela <- rbind(tabela, data.frame(variant = variante, result = "R4 Holling III half-saturation K",
                                       estimate = round(coef(m4)[["K"]], 3),
                                       p_value  = signif(summary(m4)$coefficients["K", 4], 3)))
  }

  return(tabela)
}


# 3. Rodar todas as variantes -------------------------------------------------------
sens <- calcula_resultados(d0, "baseline")
sens <- rbind(sens, calcula_resultados(d0, "with transect as fixed effect", transecto = TRUE))
for (tr in levels(d0$transect)) {
  sens <- rbind(sens, calcula_resultados(d0[d0$transect != tr, ], paste("without", tr)))
}
sens <- rbind(sens, calcula_resultados(d0, "log constant c = 0.1", c_log = 0.1))
sens <- rbind(sens, calcula_resultados(d0, "log constant c = 1",   c_log = 1))
sens <- rbind(sens, calcula_resultados(d0, "spawning threshold 0.05", limiar = 0.05))
sens <- rbind(sens, calcula_resultados(d0, "spawning threshold 0.5",  limiar = 0.5))
sens <- rbind(sens, calcula_resultados(d0[!d0$station %in% estacoes_influentes, ],
                                       "without high-influence stations"))
sens <- rbind(sens, calcula_resultados(d0, "salinity instead of water mass", salinidade = TRUE))

write.csv(sens, "output/cap2a/tables/table_c2a_08_sensibilidade.csv", row.names = FALSE)


# 4. Conferir na tela: uma linha por variante, uma coluna por resultado ------------------
largo <- reshape(sens[, c("variant", "result", "estimate")],
                 idvar = "variant", timevar = "result", direction = "wide")
print(largo, row.names = FALSE)
cat("Passo 08 concluído.\n")
