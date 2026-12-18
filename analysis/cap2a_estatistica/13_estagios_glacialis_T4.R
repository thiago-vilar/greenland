# =============================================================================
# 13_estagios_glacialis_T4.R  –  estágios de C. finmarchicus e desova de
#                                C. glacialis na seção T4 (Estreito de Fram)
# -----------------------------------------------------------------------------
# PERGUNTA: nas estações de Água Polar onde C. finmarchicus não desovou, a
#   espécie estava ausente, ou estava lá e não se reproduzia? E outra espécie,
#   na mesma água e com o mesmo alimento, desovou?
#
# POR QUE ISSO IMPORTA: o resultado principal do capítulo (passos 03, 09 e 11)
#   é que a desova acompanha a salinidade. A explicação proposta é que as
#   fêmeas trazidas na água mais doce ainda não estavam prontas para desovar.
#   Três observações independentes ajudam a avaliar essa explicação:
#   A) copepoditos jovens (CI-CIII) são filhos de desovas das semanas
#      anteriores. Se eles faltam, a falha de desova não é só do dia da coleta
#      (não é um defeito da incubação de 24 h);
#   B) se havia fêmeas onde não houve desova, a falha não é falta de fêmeas;
#      a fração de adultos mostra se a população estava atrasada;
#   C) se C. glacialis desovou onde C. finmarchicus não desovou, o alimento
#      sozinho não explica a falha.
#
# DE ONDE VÊM OS DADOS: só a seção T4 tem estágios publicados. Os números
#   foram lidos das Figuras 6c, 6d e 7c de Hirche et al. (1991), em
#   data/external/literatura/ (como foram lidos: README.md dessa pasta).
#   A estação 98 não está na Figura 6; a estação 105 não tem CTD.
#
# COMO : comparação entre estações com e sem desova por permutação (as
#   etiquetas "desova"/"sem desova" são sorteadas de novo N_BOOT vezes);
#   correlação de Spearman com a salinidade de 0-80 m. São testes AUXILIARES:
#   não entram no quadro de hipóteses do passo 07 nem na correção de Holm.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/hirche1991_fig6_estagios.csv
#         data/external/literatura/hirche1991_fig7c_leitura.csv
#         data/external/literatura/hirche1991_fig7c_glacialis.csv
# SAI   : output/cap2a/tables/table_c2a_13_estagios_T4.csv   (uma linha por estação)
#         output/cap2a/tables/table_c2a_13_testes.csv        (A e B)
#         output/cap2a/tables/table_c2a_13_glacialis.csv     (C)
#         output/cap2a/figures/fig_c2a_13_estagios_glacialis.png
# PACOTES: ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 9) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(size = 9),
                  plot.caption     = element_text(hjust = 0, size = 7, colour = "grey25")))

N_BOOT <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))  # número de permutações
SEMENTE <- 20261210
CARBONO_OVO <- 0.23   # µg C por ovo de C. finmarchicus (Hirche 1990, p. 53)

cores_desova  <- c("desova" = "#E69F00", "sem desova" = "#0072B2")
formas_desova <- c("desova" = 21, "sem desova" = 24)


# 1. Ler e juntar os dados -----------------------------------------------------
d      <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
fig6   <- read.csv("data/external/literatura/hirche1991_fig6_estagios.csv", stringsAsFactors = FALSE)
fig7c  <- read.csv("data/external/literatura/hirche1991_fig7c_leitura.csv")
glac   <- read.csv("data/external/literatura/hirche1991_fig7c_glacialis.csv", stringsAsFactors = FALSE)

t4 <- d[d$transect == "T4", c("station", "spawn", "egg_production", "s80", "t80", "chl_integrated")]
x  <- merge(t4, fig6[, c("station", "cf_female", "cf_cv", "cf_civ", "calanus_ci_ciii")], by = "station")
cat("Estações de T4 com estágios publicados:", nrow(x),
    "| com desova:", sum(x$spawn == 1), "| sem desova:", sum(x$spawn == 0), "\n")

# variáveis derivadas, uma de cada vez
x$cf_total       <- x$cf_female + x$cf_cv + x$cf_civ               # CIV + CV + fêmeas
x$frac_femea     <- x$cf_female / x$cf_total                       # parte adulta da população
x$log_jovens     <- log10(x$calanus_ci_ciii + 1)                   # CI-CIII em escala log
x$grupo          <- ifelse(x$spawn == 1, "desova", "sem desova")
x$grupo          <- factor(x$grupo, levels = names(cores_desova))
x <- x[order(x$station), ]

estagios <- x[, c("station", "grupo", "egg_production", "s80", "t80", "cf_female", "cf_cv",
                  "cf_civ", "cf_total", "frac_femea", "calanus_ci_ciii")]
estagios$frac_femea <- round(estagios$frac_femea, 3)
write.csv(estagios, "output/cap2a/tables/table_c2a_13_estagios_T4.csv", row.names = FALSE)
print(estagios, row.names = FALSE)


# 2. Teste de permutação: diferença de médias entre "desova" e "sem desova" -------
# Para cada variável:
#   observado = média do grupo com desova - média do grupo sem desova;
#   nulo      = a mesma diferença depois de sortear de novo quem é "desova";
#   p         = (1 + número de diferenças sorteadas tão grandes quanto a observada)
#               / (N_BOOT + 1), nos dois sentidos (bicaudal).
variaveis <- c("log_jovens", "cf_female", "cf_total", "frac_femea")
descricao <- c("log10(CI-CIII + 1)", "fêmeas de C. finmarchicus (ind. m-3)",
               "CIV + CV + fêmeas de C. finmarchicus (ind. m-3)",
               "fração de fêmeas em CIV + CV + fêmeas")

testes <- data.frame()
set.seed(SEMENTE)
for (k in seq_along(variaveis)) {
  v        <- x[[variaveis[k]]]
  desova   <- x$spawn
  obs      <- mean(v[desova == 1]) - mean(v[desova == 0])
  extremos <- 0
  for (i in 1:N_BOOT) {
    sorteio <- sample(desova)
    dif     <- mean(v[sorteio == 1]) - mean(v[sorteio == 0])
    if (abs(dif) >= abs(obs)) {
      extremos <- extremos + 1
    }
  }
  p_perm <- (1 + extremos) / (N_BOOT + 1)

  # correlação de Spearman com a salinidade de 0-80 m (só estações com CTD)
  com_ctd  <- !is.na(x$s80)
  spearman <- cor.test(x$s80[com_ctd], v[com_ctd], method = "spearman", exact = FALSE)

  linha <- data.frame(variavel            = descricao[k],
                      mediana_desova      = round(median(v[desova == 1]), 3),
                      intervalo_desova    = paste(round(min(v[desova == 1]), 2), "a", round(max(v[desova == 1]), 2)),
                      mediana_sem_desova  = round(median(v[desova == 0]), 3),
                      intervalo_sem_desova = paste(round(min(v[desova == 0]), 2), "a", round(max(v[desova == 0]), 2)),
                      dif_medias          = round(obs, 3),
                      p_permutacao        = signif(p_perm, 3),
                      rho_spearman_s80    = round(unname(spearman$estimate), 3),
                      p_spearman          = signif(spearman$p.value, 3),
                      n_desova            = sum(desova == 1),
                      n_sem_desova        = sum(desova == 0),
                      n_com_ctd           = sum(com_ctd),
                      n_permutacoes       = N_BOOT,
                      row.names = NULL)
  testes <- rbind(testes, linha)
}
write.csv(testes, "output/cap2a/tables/table_c2a_13_testes.csv", row.names = FALSE)
print(testes, row.names = FALSE)


# 3. C. glacialis nas estações em que C. finmarchicus não desovou -----------------
# Só quatro experimentos foram feitos com C. glacialis (Hirche et al. 1991, p. 488)
# e a Figura 7c mostra duas barras. Estação sem barra não quer dizer produção
# zero, por isso só as duas estações com barra entram aqui, sem teste.
g <- merge(glac[, c("station", "epr_cg_fig7c")], fig7c[, c("station", "epr_fig7c")], by = "station")
g <- merge(g, t4[, c("station", "egg_production", "s80", "t80", "chl_integrated")], by = "station")
names(g)[names(g) == "epr_fig7c"]      <- "epr_cf_fig7c"
names(g)[names(g) == "egg_production"] <- "cf_ovos_arkv"
g$cf_ovos_fig7c <- round(g$epr_cf_fig7c / CARBONO_OVO, 2)   # conferência com o ARKV.csv
write.csv(g, "output/cap2a/tables/table_c2a_13_glacialis.csv", row.names = FALSE)
print(g, row.names = FALSE)


# 4. Figura ----------------------------------------------------------------------
# a) copepoditos jovens contra a salinidade
com_ctd <- x[!is.na(x$s80), ]
pa <- ggplot(com_ctd, aes(x = s80, y = calanus_ci_ciii + 1)) +
  geom_point(aes(fill = grupo, shape = grupo), size = 2, colour = "grey15", stroke = 0.3) +
  scale_y_log10() +
  scale_fill_manual(values = cores_desova, name = NULL) +
  scale_shape_manual(values = formas_desova, name = NULL) +
  labs(x = "Salinidade média de 0-80 m", y = "Copepoditos CI-CIII + 1 (ind. m-3)",
       title = "a) Jovens de Calanus spp.") +
  theme(legend.position = "bottom")

# b) fração de fêmeas contra a salinidade
pb <- ggplot(com_ctd, aes(x = s80, y = frac_femea)) +
  geom_point(aes(fill = grupo, shape = grupo), size = 2, colour = "grey15", stroke = 0.3) +
  scale_fill_manual(values = cores_desova, name = NULL) +
  scale_shape_manual(values = formas_desova, name = NULL) +
  scale_y_continuous(limits = c(0, NA)) +
  labs(x = "Salinidade média de 0-80 m", y = "Fêmeas / (CIV + CV + fêmeas)",
       title = "b) Parte adulta de C. finmarchicus") +
  theme(legend.position = "none")   # a legenda já aparece no painel a

# c) produção das duas espécies ao longo da seção (oeste à esquerda)
barras <- data.frame()
for (i in seq_len(nrow(fig7c))) {
  barras <- rbind(barras, data.frame(station = fig7c$station[i], especie = "C. finmarchicus",
                                     valor = fig7c$epr_fig7c[i]))
}
for (i in seq_len(nrow(glac))) {
  barras <- rbind(barras, data.frame(station = glac$station[i], especie = "C. glacialis",
                                     valor = glac$epr_cg_fig7c[i]))
}
barras$estacao <- factor(barras$station, levels = sort(unique(fig7c$station), decreasing = TRUE))
pc <- ggplot(barras, aes(x = estacao, y = valor, fill = especie)) +
  geom_col(position = position_dodge(preserve = "single"), width = 0.8, colour = "grey20", linewidth = 0.2) +
  scale_fill_manual(values = c("C. finmarchicus" = "grey45", "C. glacialis" = "#CC79A7"), name = NULL) +
  labs(x = "Estação (oeste -> leste)", y = "Carbono de ovos (µg C fêmea-1 d-1)",
       title = "c) Desova das duas espécies em T4") +
  theme(legend.position = "bottom", legend.text = element_text(face = "italic"),
        axis.text.x = element_text(angle = 90, vjust = 0.5, size = 6))

legenda <- paste(
  "Dados lidos das Figuras 6c, 6d e 7c de Hirche et al. (1991), seção T4 (Estreito de Fram), ARK V/2, junho de 1988;",
  "desova e salinidade do ARKV.csv. a, b) n =", nrow(com_ctd), "estações com CTD (a estação 105 não tem CTD;",
  "a 98 não está na Figura 6). c) Unidade da Figura 7c (carbono de ovos; dividir por 0,23 dá ovos de C. finmarchicus).",
  "Só quatro experimentos foram feitos com C. glacialis e a figura mostra duas barras: estação sem barra rosa",
  "não significa produção zero. Tabelas table_c2a_13_*.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")

fig <- ((pa | pb) / pc) + plot_layout(heights = c(1, 0.9)) +
  plot_annotation(title = "Onde C. finmarchicus não desovou, havia fêmeas, mas não havia jovens",
                  caption = legenda)
ggsave("output/cap2a/figures/fig_c2a_13_estagios_glacialis.png", fig,
       width = 7.2, height = 6.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 13 concluído.\n")
