# =============================================================================
# 11_massa_dagua_floracao.R  –  água atlântica por baixo, definições de Água
#                               Polar e fase da floração
# -----------------------------------------------------------------------------
# QUATRO PERGUNTAS que a literatura levanta sobre o resultado da salinidade:
#
# A) A desova depende de haver água atlântica POR BAIXO da camada polar?
#    As frentes que limitam a Água Polar só chegam a ~100 m (van Aken et al.
#    1991); abaixo corre a Corrente Atlântica de Retorno, com S de 34,9 a 35,0
#    (Paquette et al. 1985). Hirche & Kosobokova (2007) só acharam estágios
#    jovens de C. finmarchicus onde a água atlântica afunda sob a polar.
#    Teste: uma variável 0/1 definida pela LITERATURA, não pelos nossos dados:
#    "a salinidade máxima entre 100 e 200 m chega a 34,9".
#
# B) O resultado depende de como se define Água Polar? A literatura usa
#    limites diferentes. Comparamos quatro definições:
#      1. Hirche et al. (1991): T < 0 °C e S < 34,4 (0-80 m) – a do passo 00;
#      2. Bourke et al. (1987): T < 0 °C e S < 34,5 (0-80 m);
#      3. Aagaard & Coachman (1968), citado por Paquette et al. (1985):
#         S < 34,5 a 50 m de profundidade;
#      4. van Aken et al. (1991): T < 0 °C e S < 34,7 (0-80 m).
#
# C) A salinidade é só um marcador da FASE DA FLORAÇÃO? Melle & Skjoldal
#    (1998) acharam um eixo que juntava salinidade, nitrato e temperatura e o
#    leram como fase da floração. Na ARK V/2, a Água Polar ainda tinha nitrato
#    na superfície (Kattner & Becker 1991). Teste: a salinidade ainda explica a
#    desova quando o consumo de nitrato (fase da floração) já está no modelo?
#    E o consumo de nitrato explica algo quando a salinidade já está?
#
# D) Salinidade ou temperatura? As duas andam juntas na camada de 0-80 m.
#    Teste: a salinidade explica a desova quando a temperatura já está no
#    modelo? E a temperatura, quando a salinidade já está?
#
# COMO : regressão logística de Firth (logistf); teste da razão de
#   verossimilhança penalizada para cada variável acrescentada; validação
#   cruzada deixando uma seção de fora (erro de Brier), como nos passos 03 e 09.
#   Os perfis de CTD são interpolados de 5 em 5 m, como no passo 10.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/processed/ctd_profiles_study_stations.csv
# SAI   : output/cap2a/tables/table_c2a_11_tracadores.csv        (camadas por estação)
#         output/cap2a/tables/table_c2a_11_agua_atlantica.csv    (A: desova com e sem água atlântica por baixo)
#         output/cap2a/tables/table_c2a_11_definicoes_polar.csv  (B: quatro definições de Água Polar)
#         output/cap2a/tables/table_c2a_11_floracao.csv          (C: salinidade e fase da floração)
#         output/cap2a/tables/table_c2a_11_salinidade_temperatura.csv (D: salinidade e temperatura)
#         output/cap2a/tables/table_c2a_11_validacao.csv         (todos os modelos, validação cruzada)
#         output/cap2a/figures/fig_c2a_11_massa_dagua.png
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

S_ATLANTICA <- 34.9   # núcleo da água atlântica (Paquette et al. 1985; Bourke et al. 1987)
PASSO_GRADE <- 5      # m

controle_firth    <- logistf.control(maxit = 1000, maxstep = 1)
controle_firth_pl <- logistpl.control(maxit = 5000)

cores_desova  <- c("desova" = "#E69F00", "sem desova" = "#0072B2")
formas_desova <- c("desova" = 21, "sem desova" = 24)


# 1. Ler os dados ---------------------------------------------------------------
d   <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
ctd <- read.csv("data/processed/ctd_profiles_study_stations.csv")
s   <- d[!is.na(d$s80), ]                  # 47 estações com CTD
cat("Estações com CTD:", nrow(s), "| sem desova:", sum(s$spawn == 0), "\n")


# 2. Camadas de cada perfil -------------------------------------------------------
# s_50m       : salinidade a 50 m (definição de Aagaard & Coachman)
# s_100_200   : salinidade média de 100 a 200 m
# s_max_100_200 : salinidade máxima de 100 a 200 m
s$s_50m <- NA
s$s_100_200 <- NA
s$s_max_100_200 <- NA
for (i in 1:nrow(s)) {
  perfil <- ctd[ctd$station == s$station[i], ]
  perfil <- perfil[order(perfil$depth), ]
  if (min(perfil$depth) <= 50 && max(perfil$depth) >= 50) {
    s$s_50m[i] <- approx(perfil$depth, perfil$sal, xout = 50)$y
  }
  if (min(perfil$depth) <= 100 && max(perfil$depth) >= 200) {
    grade <- seq(100, 200, by = PASSO_GRADE)
    s_grade <- approx(perfil$depth, perfil$sal, xout = grade)$y
    s$s_100_200[i]     <- mean(s_grade)
    s$s_max_100_200[i] <- max(s_grade)
  }
}
cat("Estações com a camada de 100-200 m:", sum(!is.na(s$s_100_200)), "\n")

# Variáveis 0/1 definidas pela literatura
s$aw_below      <- as.integer(s$s_max_100_200 >= S_ATLANTICA)                 # A
s$polar_hirche  <- as.integer(s$t80 < 0 & s$s80 < 34.4)                       # B1
s$polar_bourke  <- as.integer(s$t80 < 0 & s$s80 < 34.5)                       # B2
s$polar_aagaard <- as.integer(s$s_50m < 34.5)                                 # B3
s$polar_vanaken <- as.integer(s$t80 < 0 & s$s80 < 34.7)                       # B4

write.csv(s[, c("station", "transect", "spawn", "lchl", "s80", "t80", "s_50m", "s_100_200", "s_max_100_200",
                "aw_below", "polar_hirche", "polar_bourke", "polar_aagaard", "polar_vanaken", "no3_drawdown")],
          "output/cap2a/tables/table_c2a_11_tracadores.csv", row.names = FALSE)

# Só as estações com todas as variáveis, para comparar os modelos nas mesmas estações
x <- s[!is.na(s$s_100_200) & !is.na(s$s_50m) & !is.na(s$no3_drawdown), ]
cat("Estações com todas as variáveis:", nrow(x), "| sem desova:", sum(x$spawn == 0), "\n")


# 3. A) Água atlântica por baixo ---------------------------------------------------
tabela_aw <- data.frame()
for (valor in c(1, 0)) {
  grupo <- x[x$aw_below == valor, ]
  linha <- data.frame(aw_below_100_200m = ifelse(valor == 1, "sim (S máx. >= 34,9)", "não"),
                      n            = nrow(grupo),
                      spawning     = sum(grupo$spawn == 1),
                      not_spawning = sum(grupo$spawn == 0),
                      stations_not_spawning = paste(grupo$station[grupo$spawn == 0], collapse = " "),
                      row.names = NULL)
  tabela_aw <- rbind(tabela_aw, linha)
}
write.csv(tabela_aw, "output/cap2a/tables/table_c2a_11_agua_atlantica.csv", row.names = FALSE)
print(tabela_aw, row.names = FALSE)


# 4. Testes de razão de verossimilhança: cada variável acrescentada ao alimento -------------
# Para cada pergunta: modelo menor (sem a variável) e modelo maior (com ela).
comparacoes <- list(
  "A: água atlântica 0/1 | alimento"                   = c("spawn ~ lchl",                "spawn ~ lchl + aw_below"),
  "B1: Água Polar (Hirche 1991) | alimento"            = c("spawn ~ lchl",                "spawn ~ lchl + polar_hirche"),
  "B2: Água Polar (Bourke 1987) | alimento"            = c("spawn ~ lchl",                "spawn ~ lchl + polar_bourke"),
  "B3: Água Polar (Aagaard & Coachman) | alimento"     = c("spawn ~ lchl",                "spawn ~ lchl + polar_aagaard"),
  "B4: Água Polar (van Aken 1991) | alimento"          = c("spawn ~ lchl",                "spawn ~ lchl + polar_vanaken"),
  "C1: salinidade 0-80 m | alimento + floração"        = c("spawn ~ lchl + no3_drawdown", "spawn ~ lchl + no3_drawdown + s80"),
  "C2: floração | alimento + salinidade 0-80 m"        = c("spawn ~ lchl + s80",          "spawn ~ lchl + s80 + no3_drawdown"),
  "D1: salinidade 0-80 m | alimento + temperatura"     = c("spawn ~ lchl + t80",          "spawn ~ lchl + t80 + s80"),
  "D2: temperatura 0-80 m | alimento + salinidade"     = c("spawn ~ lchl + s80",          "spawn ~ lchl + s80 + t80"))

testes <- data.frame()
for (nome in names(comparacoes)) {
  f_menor <- as.formula(comparacoes[[nome]][1])
  f_maior <- as.formula(comparacoes[[nome]][2])
  m_menor <- logistf(f_menor, data = x, control = controle_firth, plcontrol = controle_firth_pl)
  m_maior <- logistf(f_maior, data = x, control = controle_firth, plcontrol = controle_firth_pl)
  teste   <- anova(m_maior, m_menor)
  k <- length(coef(m_maior))                     # a variável testada é o último termo
  linha <- data.frame(test       = nome,
                      b          = round(coef(m_maior)[k], 2),
                      b_ci_low   = round(m_maior$ci.lower[k], 2),
                      b_ci_high  = round(m_maior$ci.upper[k], 2),
                      chisq      = round(teste$chisq, 2),
                      p          = signif(teste$pval, 3),
                      n          = nrow(x),
                      row.names = NULL)
  testes <- rbind(testes, linha)
}

# Quantas estações cada definição de Água Polar põe dentro dela
definicoes <- c("B1: Água Polar (Hirche 1991) | alimento"        = "polar_hirche",
                "B2: Água Polar (Bourke 1987) | alimento"        = "polar_bourke",
                "B3: Água Polar (Aagaard & Coachman) | alimento" = "polar_aagaard",
                "B4: Água Polar (van Aken 1991) | alimento"      = "polar_vanaken")
tabela_def <- data.frame()
for (nome in names(definicoes)) {
  v <- definicoes[[nome]]
  linha <- data.frame(definition          = nome,
                      n_polar             = sum(x[[v]] == 1),
                      polar_spawning      = sum(x[[v]] == 1 & x$spawn == 1),
                      polar_not_spawning  = sum(x[[v]] == 1 & x$spawn == 0),
                      other_not_spawning  = sum(x[[v]] == 0 & x$spawn == 0),
                      row.names = NULL)
  tabela_def <- rbind(tabela_def, linha)
}
tabela_def <- merge(tabela_def, testes, by.x = "definition", by.y = "test")
write.csv(tabela_def, "output/cap2a/tables/table_c2a_11_definicoes_polar.csv", row.names = FALSE)
print(tabela_def, row.names = FALSE)

floracao <- testes[grepl("^C", testes$test), ]
floracao$rho_s80_drawdown <- round(cor(x$s80, x$no3_drawdown, method = "spearman"), 2)
write.csv(floracao, "output/cap2a/tables/table_c2a_11_floracao.csv", row.names = FALSE)
print(floracao, row.names = FALSE)

sal_temp <- testes[grepl("^D", testes$test), ]
sal_temp$rho_s80_t80 <- round(cor(x$s80, x$t80, method = "spearman"), 2)
write.csv(sal_temp, "output/cap2a/tables/table_c2a_11_salinidade_temperatura.csv", row.names = FALSE)
print(sal_temp, row.names = FALSE)

testes_a <- testes[grepl("^A", testes$test), ]
print(testes_a, row.names = FALSE)


# 5. Validação cruzada deixando uma seção de fora ------------------------------------
modelos <- list("alimento"                                = spawn ~ lchl,
                "alimento + salinidade 0-80 m"            = spawn ~ lchl + s80,
                "alimento + salinidade 100-200 m"         = spawn ~ lchl + s_100_200,
                "alimento + água atlântica por baixo (0/1)" = spawn ~ lchl + aw_below,
                "alimento + Água Polar, Hirche 1991"      = spawn ~ lchl + polar_hirche,
                "alimento + Água Polar, Bourke 1987"      = spawn ~ lchl + polar_bourke,
                "alimento + Água Polar, Aagaard & Coachman" = spawn ~ lchl + polar_aagaard,
                "alimento + Água Polar, van Aken 1991"    = spawn ~ lchl + polar_vanaken,
                "alimento + floração"                     = spawn ~ lchl + no3_drawdown,
                "alimento + floração + salinidade 0-80 m" = spawn ~ lchl + no3_drawdown + s80,
                "alimento + temperatura 0-80 m"           = spawn ~ lchl + t80,
                "alimento + temperatura + salinidade 0-80 m" = spawn ~ lchl + t80 + s80)

validacao <- data.frame()
for (nome in names(modelos)) {
  formula_m <- modelos[[nome]]
  prob <- rep(NA, nrow(x))
  for (tr in unique(x$transect)) {
    treino <- x[x$transect != tr, ]
    teste  <- x[x$transect == tr, ]
    m <- logistf(formula_m, data = treino, control = controle_firth, pl = FALSE)
    X <- model.matrix(formula_m, data = teste)
    prob[x$transect == tr] <- plogis(as.numeric(X %*% coef(m)))
  }
  prob <- pmin(pmax(prob, 0.001), 0.999)
  linha <- data.frame(model       = nome,
                      brier_cv    = round(mean((prob - x$spawn)^2), 3),
                      accuracy_cv = round(mean(as.integer(prob >= 0.5) == x$spawn), 3),
                      n           = nrow(x),
                      row.names = NULL)
  validacao <- rbind(validacao, linha)
}
validacao <- validacao[order(validacao$brier_cv), ]
write.csv(validacao, "output/cap2a/tables/table_c2a_11_validacao.csv", row.names = FALSE)
print(validacao, row.names = FALSE)


# 6. Figura -------------------------------------------------------------------------
# a) salinidade de 0-80 m contra a salinidade máxima de 100-200 m
x$grupo <- ifelse(x$spawn == 1, "desova", "sem desova")
x$grupo <- factor(x$grupo, levels = names(cores_desova))
pa <- ggplot(x, aes(x = s80, y = s_max_100_200)) +
  geom_hline(yintercept = S_ATLANTICA, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  geom_vline(xintercept = c(34.4, 34.5, 34.7), linetype = "dotted", colour = "grey55", linewidth = 0.4) +
  geom_point(aes(fill = grupo, shape = grupo), size = 2, colour = "grey15", stroke = 0.3, alpha = 0.9) +
  scale_fill_manual(values = cores_desova, name = NULL) +
  scale_shape_manual(values = formas_desova, name = NULL) +
  labs(x = "Salinidade média de 0-80 m", y = "Salinidade máxima de 100-200 m",
       title = "a) Camada de cima e camada de baixo") +
  theme(legend.position = "bottom")

# b) erro de Brier na seção deixada de fora
validacao$model <- factor(validacao$model, levels = rev(validacao$model))
pb <- ggplot(validacao, aes(x = brier_cv, y = model)) +
  geom_segment(aes(x = 0, xend = brier_cv, yend = model), colour = "grey70", linewidth = 0.5) +
  geom_point(size = 2.2, colour = "grey15") +
  scale_x_continuous(limits = c(0, max(validacao$brier_cv) * 1.1), expand = expansion(mult = c(0, 0.02))) +
  labs(x = "Erro de Brier (validação cruzada)", y = NULL, title = "b) Modelos de desova")

legenda <- paste(
  "a) Tracejado: salinidade do núcleo atlântico (Paquette et al. 1985); pontilhado: limites de Água Polar",
  "de Hirche et al. (1991), Bourke et al. (1987) e van Aken et al. (1991). b) Regressão de Firth com",
  "validação cruzada deixando uma seção de fora; menor = melhor. Floração: consumo de nitrato",
  paste0("(1 - nitrato de superfície / nitrato de 100-300 m). n = ", nrow(x), " estações, ARK V/2, junho de 1988."),
  "Tabelas table_c2a_11_*.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")

fig <- (pa | pb) + plot_layout(widths = c(1, 1.15)) +
  plot_annotation(title = "Qual descrição da água separa melhor as estações com e sem desova?", caption = legenda)
ggsave("output/cap2a/figures/fig_c2a_11_massa_dagua.png", fig,
       width = 7.2, height = 4.2, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 11 concluído.\n")
