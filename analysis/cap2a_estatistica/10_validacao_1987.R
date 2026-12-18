# =============================================================================
# 10_validacao_1987.R  –  a regra da salinidade de 1988 vale em outro ano?
# -----------------------------------------------------------------------------
# PERGUNTA : os passos 03 e 09 mostraram que, em junho de 1988, a salinidade
#   separou as estações com e sem desova. Mas o modelo foi ajustado e testado
#   com os mesmos dados. O teste mais duro é usar o modelo de 1988, SEM
#   reajustar, para prever a desova de outro cruzeiro.
# DADOS DE FORA : cruzeiro ARK IV/1 do Polarstern, 18 de maio a 4 de junho de
#   1987 (Hirche 1988, Berichte zur Polarforschung 44): produção de ovos de
#   C. finmarchicus em 75 estações (p. 222) e CTD em 81 estações (p. 25-108),
#   com a mesma medida da ARK V/2 (incubação de 24 h, fêmeas de 0-100 m,
#   temperatura do local). Não há clorofila em tabela, por isso só entram
#   modelos sem clorofila.
# COMO :
#   1. médias de camada calculadas do MESMO jeito nos dois anos: cada perfil
#      é interpolado numa grade de 5 em 5 m (função approx do R básico) e a
#      média é tirada na grade;
#   2. para cada traçador (salinidade 0-80 m, salinidade 100-200 m,
#      temperatura 0-80 m, temperatura máxima 100-300 m), ajusta a regressão
#      de Firth desova ~ traçador nas 47 estações de 1988;
#   3. aplica os coeficientes de 1988 às estações de 1987 e mede o erro de
#      Brier, a AUC e o acerto; compara com a previsão sem traçador (todas
#      com a chance média de desova de 1988);
#   4. ajusta o modelo da salinidade 0-80 m também só com 1987 e compara a
#      salinidade de 50% de chance de desova (S50) dos dois anos.
# ENTRA : data/processed/ctd_profiles_study_stations.csv          (CTD de 1988)
#         data/processed/cap2a/tabela_analise.csv                 (desova de 1988)
#         data/external/literatura/ark4_1987/hirche1988_egg_production.csv
#         data/external/literatura/ark4_1987/hirche1988_stations.csv
#         data/external/literatura/ark4_1987/hirche1988_ctd_ocr.csv
# SAI   : output/cap2a/tables/table_c2a_10_estacoes_1987.csv     (traçadores e desova em 1987)
#         output/cap2a/tables/table_c2a_10_transferencia.csv     (modelos de 1988 testados em 1987)
#         output/cap2a/tables/table_c2a_10_s50_anos.csv           (S50 em 1988 e em 1987)
#         output/cap2a/figures/fig_c2a_10_validacao_1987.png
# PACOTES: logistf, ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(logistf)
library(ggplot2)
library(patchwork)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 9) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(size = 9),
                  plot.caption     = element_text(hjust = 0, size = 7, colour = "grey25")))

LIMIAR_DESOVA <- 0.1    # ovos fêmea-1 dia-1, o mesmo do passo 00
PASSO_GRADE   <- 5      # m: grade da interpolação dos perfis
PRIMEIRA_MAX  <- 10     # m: o perfil precisa começar até aqui para ter a média de 0-80 m
SEMENTE       <- 20261210

controle_firth    <- logistf.control(maxit = 1000, maxstep = 1)
controle_firth_pl <- logistpl.control(maxit = 5000)

cores_ano  <- c("1988 (ARK V/2)" = "#0072B2", "1987 (ARK IV/1)" = "#D55E00")
formas_ano <- c("1988 (ARK V/2)" = 21, "1987 (ARK IV/1)" = 24)
pasta_1987 <- "data/external/literatura/ark4_1987/"


# 1. Ler os dados dos dois anos ---------------------------------------------------
d88   <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
ctd88 <- read.csv("data/processed/ctd_profiles_study_stations.csv")

epr87 <- read.csv(paste0(pasta_1987, "hirche1988_egg_production.csv"))
est87 <- read.csv(paste0(pasta_1987, "hirche1988_stations.csv"), stringsAsFactors = FALSE)
ctd87 <- read.csv(paste0(pasta_1987, "hirche1988_ctd_ocr.csv"), stringsAsFactors = FALSE)

# Os dois CTDs num só formato: ano, estação, profundidade (m), temperatura, salinidade.
# Em 1987 a pressão (dbar) é usada como profundidade (diferença < 1% até 500 m).
# Estações com sufixo (ex.: "105a") são uma segunda descida e ficam de fora.
ctd87 <- ctd87[!grepl("[a-z]", ctd87$station), ]
perfis <- rbind(data.frame(year = 1988, station = ctd88$station, depth = ctd88$depth,
                           temp = ctd88$temp, sal = ctd88$sal),
                data.frame(year = 1987, station = as.integer(ctd87$station), depth = ctd87$pressure_dbar,
                           temp = ctd87$temp, sal = ctd87$sal))


# 2. Traçadores de cada perfil, com a mesma regra nos dois anos ------------------------
# Para cada estação: interpola temperatura e salinidade de 5 em 5 m e tira as
# médias das camadas. Uma camada só recebe valor se o perfil cobre a camada toda.
chaves <- unique(perfis[, c("year", "station")])
tracadores <- data.frame()
for (i in 1:nrow(chaves)) {
  perfil <- perfis[perfis$year == chaves$year[i] & perfis$station == chaves$station[i], ]
  perfil <- perfil[order(perfil$depth), ]

  linha <- data.frame(year = chaves$year[i], station = chaves$station[i],
                      s80 = NA, t80 = NA, s_100_200 = NA, t_max_100_300 = NA)

  # camada 0-80 m: o perfil precisa começar até 10 m e passar de 80 m
  if (min(perfil$depth) <= PRIMEIRA_MAX && max(perfil$depth) >= 80) {
    grade <- seq(PASSO_GRADE, 80, by = PASSO_GRADE)          # 5, 10, ..., 80 m
    s_grade <- approx(perfil$depth, perfil$sal,  xout = grade, rule = 2)$y   # rule = 2: acima do 1º valor, repete o 1º
    t_grade <- approx(perfil$depth, perfil$temp, xout = grade, rule = 2)$y
    linha$s80 <- mean(s_grade)
    linha$t80 <- mean(t_grade)
  }
  # camada 100-200 m (salinidade média) e 100-300 m (temperatura máxima)
  if (min(perfil$depth) <= 100 && max(perfil$depth) >= 200) {
    grade <- seq(100, 200, by = PASSO_GRADE)
    linha$s_100_200 <- mean(approx(perfil$depth, perfil$sal, xout = grade)$y)
  }
  if (min(perfil$depth) <= 100 && max(perfil$depth) >= 300) {
    grade <- seq(100, 300, by = PASSO_GRADE)
    linha$t_max_100_300 <- max(approx(perfil$depth, perfil$temp, xout = grade)$y)
  }
  tracadores <- rbind(tracadores, linha)
}


# 3. Juntar com a desova --------------------------------------------------------------
# 1988: as 47 estações com CTD
a88 <- merge(d88[, c("station", "spawn", "egg_production")], tracadores[tracadores$year == 1988, ], by = "station")

# 1987: posição em graus decimais (W negativo) e dia do ano
est87$lat <- est87$lat_deg + est87$lat_min / 60
est87$lon <- est87$lon_deg + est87$lon_min / 60
est87$lon[est87$lon_hemisphere == "W"] <- -est87$lon[est87$lon_hemisphere == "W"]
est87$day_of_year <- as.integer(format(as.Date(est87$date), "%j"))
a87 <- merge(epr87, est87[, c("station", "date", "day_of_year", "lat", "lon", "box")], by = "station")
a87$spawn <- as.integer(a87$egg_production >= LIMIAR_DESOVA)
a87 <- merge(a87, tracadores[tracadores$year == 1987, ], by = "station", all.x = TRUE)

cat("1988: estações com CTD e desova:", nrow(a88), "| sem desova:", sum(a88$spawn == 0), "\n")
cat("1987: estações com produção de ovos:", nrow(a87),
    "| com salinidade de 0-80 m:", sum(!is.na(a87$s80)),
    "| sem desova (< 0,1):", sum(a87$spawn == 0), "\n")
cat("1987, estações sem desova:", paste(a87$station[a87$spawn == 0], collapse = ", "), "\n")

write.csv(a87[order(a87$station), c("station", "date", "day_of_year", "lat", "lon", "box", "egg_production", "spawn",
                                    "s80", "t80", "s_100_200", "t_max_100_300")],
          "output/cap2a/tables/table_c2a_10_estacoes_1987.csv", row.names = FALSE)


# 4. Modelos de 1988 aplicados a 1987, sem reajuste -------------------------------------
modelos <- c("salinidade 0-80 m"            = "s80",
             "salinidade 100-200 m"         = "s_100_200",
             "temperatura 0-80 m"           = "t80",
             "temperatura máxima 100-300 m" = "t_max_100_300")

# Chance de desova "sem traçador": a fração de estações com desova em 1988
p_base <- mean(a88$spawn)

transferencia <- data.frame()
for (nome in names(modelos)) {
  v <- modelos[[nome]]
  treino <- a88[!is.na(a88[[v]]), ]
  teste  <- a87[!is.na(a87[[v]]), ]
  formula_m <- as.formula(paste("spawn ~", v))

  m88  <- logistf(formula_m, data = treino, control = controle_firth, pl = FALSE)
  prob <- plogis(coef(m88)[[1]] + coef(m88)[[2]] * teste[[v]])
  prob <- pmin(pmax(prob, 0.001), 0.999)

  # AUC: chance de uma estação com desova receber probabilidade maior que uma sem desova
  com <- prob[teste$spawn == 1]
  sem <- prob[teste$spawn == 0]
  acertos <- 0
  for (a in com) {
    for (b in sem) {
      if (a > b)  acertos <- acertos + 1
      if (a == b) acertos <- acertos + 0.5
    }
  }
  auc <- acertos / (length(com) * length(sem))

  linha <- data.frame(model                  = nome,
                      b_1988                 = round(coef(m88)[[2]], 2),
                      n_test_1987            = nrow(teste),
                      observed_not_spawning  = sum(teste$spawn == 0),
                      predicted_not_spawning = sum(prob < 0.5),
                      brier                  = round(mean((prob - teste$spawn)^2), 3),
                      brier_no_tracer        = round(mean((p_base - teste$spawn)^2), 3),
                      auc                    = round(auc, 3),
                      accuracy               = round(mean(as.integer(prob >= 0.5) == teste$spawn), 3),
                      accuracy_all_spawn     = round(mean(teste$spawn == 1), 3),
                      row.names = NULL)
  transferencia <- rbind(transferencia, linha)
}
write.csv(transferencia, "output/cap2a/tables/table_c2a_10_transferencia.csv", row.names = FALSE)
print(transferencia, row.names = FALSE)


# 5. O mesmo modelo ajustado em cada ano: salinidade de 50% de chance de desova -----------
# S50 = -b0 / b1. Teste do efeito da salinidade em 1987 sozinho: razão de
# verossimilhança penalizada (modelo com salinidade contra modelo só com intercepto).
s87 <- a87[!is.na(a87$s80), ]
tabela_s50 <- data.frame()
dados_ano <- list("1988 (ARK V/2)" = a88, "1987 (ARK IV/1)" = s87)
for (ano in names(dados_ano)) {
  x  <- dados_ano[[ano]]
  m1 <- logistf(spawn ~ s80, data = x, control = controle_firth, plcontrol = controle_firth_pl)
  m0 <- logistf(spawn ~ 1,   data = x, control = controle_firth, plcontrol = controle_firth_pl)
  teste <- anova(m1, m0)
  linha <- data.frame(year               = ano,
                      n                  = nrow(x),
                      n_not_spawning     = sum(x$spawn == 0),
                      b_salinity         = round(coef(m1)[["s80"]], 2),
                      b_salinity_ci_low  = round(m1$ci.lower[["s80"]], 2),
                      b_salinity_ci_high = round(m1$ci.upper[["s80"]], 2),
                      chisq              = round(teste$chisq, 2),
                      p                  = signif(teste$pval, 3),
                      s50                = round(-coef(m1)[[1]] / coef(m1)[[2]], 2),
                      row.names = NULL)
  tabela_s50 <- rbind(tabela_s50, linha)
}
write.csv(tabela_s50, "output/cap2a/tables/table_c2a_10_s50_anos.csv", row.names = FALSE)
print(tabela_s50, row.names = FALSE)


# 6. Figura -----------------------------------------------------------------------------
# a) desova (0/1) contra a salinidade de 0-80 m nos dois anos, com a curva de 1988
m88_s <- logistf(spawn ~ s80, data = a88, control = controle_firth, pl = FALSE)
grade <- data.frame(s80 = seq(min(c(a88$s80, s87$s80)), max(c(a88$s80, s87$s80)), length.out = 200))
grade$prob <- plogis(coef(m88_s)[[1]] + coef(m88_s)[[2]] * grade$s80)

pontos <- rbind(data.frame(ano = "1988 (ARK V/2)",  s80 = a88$s80, spawn = a88$spawn),
                data.frame(ano = "1987 (ARK IV/1)", s80 = s87$s80, spawn = s87$spawn))
pontos$ano <- factor(pontos$ano, levels = names(cores_ano))
set.seed(SEMENTE)
pontos$y <- pontos$spawn + runif(nrow(pontos), -0.06, 0.06)     # pequeno espalhamento vertical
pontos$y[pontos$ano == "1987 (ARK IV/1)"] <- pontos$y[pontos$ano == "1987 (ARK IV/1)"] + 0.04
pontos$y[pontos$ano == "1988 (ARK V/2)"]  <- pontos$y[pontos$ano == "1988 (ARK V/2)"] - 0.04

s50_88 <- tabela_s50$s50[1]
pa <- ggplot() +
  geom_line(data = grade, aes(x = s80, y = prob), linewidth = 0.8, colour = "grey15") +
  geom_vline(xintercept = s50_88, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  geom_point(data = pontos, aes(x = s80, y = y, fill = ano, shape = ano),
             size = 1.9, colour = "grey15", stroke = 0.3, alpha = 0.85) +
  scale_fill_manual(values = cores_ano, name = NULL) +
  scale_shape_manual(values = formas_ano, name = NULL) +
  scale_y_continuous(breaks = c(0, 0.5, 1), labels = c("0 (sem desova)", "0,5", "1 (desova)")) +
  labs(x = "Salinidade média de 0-80 m", y = "Desova (0/1) e chance prevista",
       title = "a) A curva de 1988 contra as estações de 1987") +
  theme(legend.position = "bottom")

# b) erro de Brier em 1987: cada traçador (modelo de 1988) contra a previsão sem traçador
transferencia$model <- factor(transferencia$model, levels = rev(transferencia$model[order(transferencia$brier)]))
pb <- ggplot(transferencia, aes(y = model)) +
  geom_segment(aes(x = 0, xend = brier, yend = model), colour = "grey70", linewidth = 0.5) +
  geom_point(aes(x = brier), size = 2.2, colour = "grey15") +
  geom_vline(xintercept = transferencia$brier_no_tracer[1], linetype = "dashed", colour = "#D55E00", linewidth = 0.5) +
  annotate("text", x = transferencia$brier_no_tracer[1], y = 0.55, hjust = 1.08, vjust = 0, size = 2.4,
           colour = "#D55E00", label = "sem traçador") +
  scale_x_continuous(limits = c(0, max(c(transferencia$brier, transferencia$brier_no_tracer)) * 1.1),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(x = "Erro de Brier em 1987", y = NULL,
       title = "b) Modelos de 1988 em 1987")

legenda <- paste(
  "a) Pontos: estações com (1) e sem (0) desova, >= 0,1 ovo fêmea-1 dia-1; espalhados na vertical só para",
  "não se sobreporem. Curva: regressão de Firth ajustada só com 1988; tracejado: S50 de 1988.",
  "b) Coeficientes de 1988 aplicados sem reajuste às estações de 1987 (erro de Brier: menor = melhor); tracejado: erro de quem dá a todas",
  "a chance média de desova de 1988. 1987: ARK IV/1, 18 de maio a 4 de junho (Hirche 1988, BzP 44);",
  "1988: ARK V/2, junho. Tabelas table_c2a_10_*.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")

fig <- (pa | pb) + plot_layout(widths = c(1.2, 1)) +
  plot_annotation(title = "A salinidade de 1988 serve para prever a desova de 1987?", caption = legenda)
ggsave("output/cap2a/figures/fig_c2a_10_validacao_1987.png", fig,
       width = 7.2, height = 4.1, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 10 concluído.\n")
