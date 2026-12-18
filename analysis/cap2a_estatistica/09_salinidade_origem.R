# =============================================================================
# 09_salinidade_origem.R  –  a salinidade resiste a testes mais duros?
# -----------------------------------------------------------------------------
# PERGUNTA : o passo 03 mostrou que a salinidade de 0-80 m prevê a desova. Aqui
#   testamos as duas críticas mais fortes a esse resultado:
#   A) É a data ou a latitude, e não a água? O cruzeiro foi para o norte ao
#      longo do mês, e a salinidade baixa coincide com as seções finais.
#   B) É a água doce (do gelo derretido) ou a ORIGEM da água (ártica ou
#      atlântica)? Se for a origem, outros traçadores de origem, que não são a
#      salinidade de superfície, também devem prever a desova.
# COMO :
#   1. modelos de Firth com a salinidade E a data, a latitude ou a seção;
#   2. teste de permutação DENTRO das seções: embaralha a salinidade só entre
#      estações da mesma seção (mesmo período, mesma latitude) e vê quantas
#      vezes o efeito embaralhado é tão forte quanto o observado;
#   3. salinidade de 50% de chance de desova, com IC por bootstrap estratificado
#      por seção, comparada com o limite clássico da Água Polar (34,4);
#   4. traçadores de origem calculados dos perfis da própria expedição:
#        - temperatura máxima entre 100 e 300 m (água atlântica de retorno
#          por baixo da Água Polar; Hirche & Kosobokova 2007);
#        - salinidade média entre 100 e 200 m;
#        - excesso de silicato em 0-80 m (silicato - nitrato): a água de origem
#          ártica tem mais silicato que a atlântica; o relatório do cruzeiro diz
#          que a razão nitrato/silicato separou as águas polar e atlântica
#          (Spindler 1989, seção de nutrientes, G. Kattner).
#      Cada traçador entra no lugar da salinidade de 0-80 m, e os modelos são
#      comparados por validação cruzada deixando uma seção de fora (como no 03).
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/processed/ctd_profiles_study_stations.csv
#         data/processed/nutrient_profiles_study_stations.csv
# SAI   : output/cap2a/tables/table_c2a_09_tracadores.csv          (traçadores por estação)
#         output/cap2a/tables/table_c2a_09_controles.csv           (salinidade com data, latitude, seção)
#         output/cap2a/tables/table_c2a_09_permutacao.csv          (teste dentro das seções)
#         output/cap2a/tables/table_c2a_09_s50.csv                 (salinidade de 50%)
#         output/cap2a/tables/table_c2a_09_validacao_tracadores.csv
#         output/cap2a/figures/fig_c2a_09_salinidade_origem.png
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

SEMENTE <- 20261210
N_PERM  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)
LIMITE_POLAR_S <- 34.4                                         # Água Polar: S < 34,4 (Hirche et al. 1991)

controle_firth    <- logistf.control(maxit = 1000, maxstep = 1)
controle_firth_pl <- logistpl.control(maxit = 5000)
controle_boot     <- logistf.control(maxit = 5000, maxstep = 0.5)   # réplicas com separação precisam de mais passos


# 1. Ler os dados ----------------------------------------------------------------
d    <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
ctd  <- read.csv("data/processed/ctd_profiles_study_stations.csv")
nutr <- read.csv("data/processed/nutrient_profiles_study_stations.csv")

s <- d[!is.na(d$s80), ]                     # 47 estações com CTD
cat("Estações com CTD:", nrow(s), "\n")


# 2. Traçadores de origem, estação por estação -----------------------------------
s$t_max_100_300  <- NA      # temperatura máxima entre 100 e 300 m (°C)
s$s_100_200      <- NA      # salinidade média entre 100 e 200 m
s$si_excess_0_80 <- NA      # silicato - nitrato, média de 0 a 80 m (µmol L-1)

for (i in 1:nrow(s)) {
  est <- s$station[i]

  perfil <- ctd[ctd$station == est, ]
  faixa1 <- perfil[perfil$depth >= 100 & perfil$depth <= 300, ]
  if (nrow(faixa1) > 0) s$t_max_100_300[i] <- max(faixa1$temp)
  faixa2 <- perfil[perfil$depth >= 100 & perfil$depth <= 200, ]
  if (nrow(faixa2) > 0) s$s_100_200[i] <- mean(faixa2$sal)

  garrafas <- nutr[nutr$station == est & nutr$depth <= 80 & !is.na(nutr$si) & !is.na(nutr$no3), ]
  if (nrow(garrafas) > 0) s$si_excess_0_80[i] <- mean(garrafas$si - garrafas$no3)
}

tracadores <- s[, c("station", "transect", "spawn", "s80", "t80", "t_max_100_300", "s_100_200", "si_excess_0_80")]
write.csv(tracadores, "output/cap2a/tables/table_c2a_09_tracadores.csv", row.names = FALSE)

# Quanto cada traçador anda junto com a salinidade de 0-80 m (Spearman)
for (v in c("t_max_100_300", "s_100_200", "si_excess_0_80")) {
  rho <- cor(s$s80, s[[v]], method = "spearman", use = "complete.obs")
  cat("Spearman entre s80 e", v, "=", round(rho, 2), "\n")
}


# 3. A) Salinidade junto com a data, a latitude e a seção ---------------------------
# Para cada controle: modelo com o controle sozinho e modelo com controle +
# salinidade. Se a salinidade continua com efeito depois do controle, a data
# (ou a latitude, ou a seção) não explica sozinha a desova.
s$transect_f <- factor(s$transect)
controles <- list("dia do ano" = "day_of_year",
                  "latitude"   = "lat",
                  "seção (efeito fixo)" = "transect_f")

tabela_controles <- data.frame()
for (nome in names(controles)) {
  variavel <- controles[[nome]]
  f_sem <- as.formula(paste("spawn ~", variavel))
  f_com <- as.formula(paste("spawn ~", variavel, "+ s80"))
  m_sem <- logistf(f_sem, data = s, control = controle_firth, plcontrol = controle_firth_pl)
  m_com <- logistf(f_com, data = s, control = controle_firth, plcontrol = controle_firth_pl)
  teste <- anova(m_com, m_sem)                       # razão de verossimilhança penalizada
  posicao <- which(names(coef(m_com)) == "s80")
  linha <- data.frame(control            = nome,
                      b_salinity         = round(coef(m_com)[posicao], 2),
                      b_salinity_ci_low  = round(m_com$ci.lower[posicao], 2),
                      b_salinity_ci_high = round(m_com$ci.upper[posicao], 2),
                      chisq_salinity     = round(teste$chisq, 2),
                      p_salinity         = signif(teste$pval, 3),
                      n                  = nrow(s),
                      row.names = NULL)
  tabela_controles <- rbind(tabela_controles, linha)
}
write.csv(tabela_controles, "output/cap2a/tables/table_c2a_09_controles.csv", row.names = FALSE)
print(tabela_controles, row.names = FALSE)


# 4. Teste de permutação dentro das seções ---------------------------------------
# Estatística: coeficiente da salinidade no modelo desova ~ log(clorofila) + salinidade.
# Em cada réplica, a salinidade é sorteada de novo SÓ entre estações da mesma seção.
m_obs <- logistf(spawn ~ lchl + s80, data = s, control = controle_firth, pl = FALSE)
b_obs <- coef(m_obs)[["s80"]]

set.seed(SEMENTE)
b_perm <- rep(NA, N_PERM)
for (r in 1:N_PERM) {
  embaralhada <- s
  for (tr in unique(s$transect)) {
    linhas <- which(s$transect == tr)
    if (length(linhas) > 1) {
      embaralhada$s80[linhas] <- sample(s$s80[linhas])   # sorteia dentro da seção
    }
  }
  m_r <- logistf(spawn ~ lchl + s80, data = embaralhada, control = controle_firth, pl = FALSE)
  b_perm[r] <- coef(m_r)[["s80"]]
}
# Valor-p unilateral: fração das réplicas com efeito >= observado (contando o próprio observado)
p_perm <- (sum(b_perm >= b_obs) + 1) / (N_PERM + 1)

permutacao <- data.frame(statistic     = "coeficiente da salinidade em desova ~ log(Chl) + salinidade",
                         observed      = round(b_obs, 2),
                         null_median   = round(median(b_perm), 2),
                         null_q95      = round(quantile(b_perm, 0.95), 2),
                         p_one_sided   = signif(p_perm, 3),
                         n_permutations = N_PERM,
                         row.names = NULL)
write.csv(permutacao, "output/cap2a/tables/table_c2a_09_permutacao.csv", row.names = FALSE)
print(permutacao, row.names = FALSE)


# 5. Salinidade de 50% de chance de desova, com bootstrap estratificado ---------------
# Modelo só com salinidade: 0 = b0 + b1 * S50  ->  S50 = -b0 / b1.
# Bootstrap: em cada réplica, sorteia estações com reposição DENTRO de cada seção.
m_s  <- logistf(spawn ~ s80, data = s, control = controle_firth, pl = FALSE)
s50  <- -coef(m_s)[[1]] / coef(m_s)[[2]]

set.seed(SEMENTE)
s50_boot <- c()
for (r in 1:N_PERM) {
  amostra <- data.frame()
  for (tr in unique(s$transect)) {
    linhas  <- which(s$transect == tr)
    amostra <- rbind(amostra, s[sample(linhas, length(linhas), replace = TRUE), ])
  }
  if (length(unique(amostra$spawn)) < 2) next             # sem as duas classes, não dá para ajustar
  m_b <- suppressWarnings(logistf(spawn ~ s80, data = amostra, control = controle_boot, pl = FALSE))
  convergiu <- max(m_b$iter) < 5000                       # guarda só os ajustes que convergiram
  if (convergiu && coef(m_b)[[2]] > 0) s50_boot <- c(s50_boot, -coef(m_b)[[1]] / coef(m_b)[[2]])
}
tabela_s50 <- data.frame(s50              = round(s50, 2),
                         ci_low           = round(quantile(s50_boot, 0.025), 2),
                         ci_high          = round(quantile(s50_boot, 0.975), 2),
                         polar_water_limit = LIMITE_POLAR_S,
                         n_boot_valid     = length(s50_boot),
                         row.names = NULL)
write.csv(tabela_s50, "output/cap2a/tables/table_c2a_09_s50.csv", row.names = FALSE)
print(tabela_s50, row.names = FALSE)


# 6. B) Traçadores de origem: validação cruzada deixando uma seção de fora ---------------
modelos <- list("alimento"                                  = spawn ~ lchl,
                "alimento + salinidade 0-80 m"              = spawn ~ lchl + s80,
                "alimento + temperatura máxima 100-300 m"   = spawn ~ lchl + t_max_100_300,
                "alimento + salinidade 100-200 m"           = spawn ~ lchl + s_100_200,
                "alimento + excesso de silicato 0-80 m"     = spawn ~ lchl + si_excess_0_80)

# Só estações com todos os traçadores, para comparar todos com as mesmas estações
completas <- s[!is.na(s$t_max_100_300) & !is.na(s$s_100_200) & !is.na(s$si_excess_0_80), ]
cat("Estações com todos os traçadores:", nrow(completas), "\n")

validacao <- data.frame()
for (nome in names(modelos)) {
  formula_m <- modelos[[nome]]
  prob <- rep(NA, nrow(completas))
  for (tr in unique(completas$transect)) {
    treino <- completas[completas$transect != tr, ]
    teste  <- completas[completas$transect == tr, ]
    m <- logistf(formula_m, data = treino, control = controle_firth, pl = FALSE)
    X <- model.matrix(formula_m, data = teste)
    prob[completas$transect == tr] <- plogis(as.numeric(X %*% coef(m)))
  }
  prob <- pmin(pmax(prob, 0.001), 0.999)

  # Efeito do traçador no modelo com todas as estações (IC por verossimilhança perfilada)
  m_todos <- logistf(formula_m, data = completas, control = controle_firth, plcontrol = controle_firth_pl)
  k <- length(coef(m_todos))                           # o traçador é o último termo

  linha <- data.frame(model        = nome,
                      brier_cv     = round(mean((prob - completas$spawn)^2), 3),
                      accuracy_cv  = round(mean(as.integer(prob >= 0.5) == completas$spawn), 3),
                      tracer_b     = ifelse(k == 3, round(coef(m_todos)[k], 2), NA),
                      tracer_ci_low  = ifelse(k == 3, round(m_todos$ci.lower[k], 2), NA),
                      tracer_ci_high = ifelse(k == 3, round(m_todos$ci.upper[k], 2), NA),
                      tracer_p     = ifelse(k == 3, signif(m_todos$prob[k], 3), NA),
                      n            = nrow(completas),
                      row.names = NULL)
  validacao <- rbind(validacao, linha)
}
write.csv(validacao, "output/cap2a/tables/table_c2a_09_validacao_tracadores.csv", row.names = FALSE)
print(validacao, row.names = FALSE)


# 7. Figura -----------------------------------------------------------------------
# a) distribuição do efeito da salinidade com a salinidade embaralhada dentro das seções
nulo <- data.frame(b = b_perm)
pa <- ggplot(nulo, aes(x = b)) +
  geom_histogram(bins = 40, fill = "grey75", colour = "white") +
  geom_vline(xintercept = b_obs, colour = "#D55E00", linewidth = 0.8) +
  annotate("text", x = b_obs, y = Inf, vjust = 1.5, hjust = -0.08, size = 2.6, colour = "#D55E00",
           label = paste0("observado\n", format(round(b_obs, 1), decimal.mark = ","))) +
  coord_cartesian(xlim = c(min(b_perm) - 0.5, b_obs + 4.5)) +
  labs(x = "Efeito da salinidade (log-chance por unidade)", y = "Réplicas",
       title = "a) Salinidade embaralhada dentro de cada seção")

# b) erro de previsão de cada traçador na seção deixada de fora
validacao$model <- factor(validacao$model, levels = rev(validacao$model[order(validacao$brier_cv)]))
pb <- ggplot(validacao, aes(x = brier_cv, y = model)) +
  geom_segment(aes(x = 0, xend = brier_cv, yend = model), colour = "grey70", linewidth = 0.5) +
  geom_point(size = 2.2, colour = "grey15") +
  scale_x_continuous(limits = c(0, max(validacao$brier_cv) * 1.15), expand = expansion(mult = c(0, 0.02))) +
  labs(x = "Erro de Brier (menor = melhor)", y = NULL,
       title = "b) Traçadores de origem da água")

legenda <- paste(
  "a) Coeficiente da salinidade em desova ~ log(clorofila) + salinidade (regressão de Firth) em", N_PERM,
  "réplicas com a salinidade sorteada só entre estações da mesma seção; linha: valor observado.",
  "b) Validação cruzada deixando uma seção de fora; cada traçador entra no lugar da salinidade de 0-80 m",
  paste0("(n = ", nrow(completas), " estações). ARK V/2, junho de 1988. Tabelas table_c2a_09_*."))
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")

fig <- (pa | pb) + plot_layout(widths = c(1, 1)) +
  plot_annotation(title = "O efeito da salinidade resiste dentro das seções, e a salinidade de 100–200 m prevê ainda melhor",
                  caption = legenda)
ggsave("output/cap2a/figures/fig_c2a_09_salinidade_origem.png", fig,
       width = 7.2, height = 3.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 09 concluído.\n")
