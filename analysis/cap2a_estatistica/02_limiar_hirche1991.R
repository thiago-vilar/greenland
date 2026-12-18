# =============================================================================
# 02_limiar_hirche1991.R  –  H1: o limiar de 20 mg m-2 de clorofila vale fora de T4?
# -----------------------------------------------------------------------------
# HIPÓTESE (H1, da literatura): Hirche et al. (1991, p. 489) viram, no transecto
#   do Estreito de Fram (T4), que C. finmarchicus só desovou com clorofila acima
#   de 20 (unidade impressa "µg l-1"; pela ordem de grandeza, é clorofila
#   integrada em mg m-2). Se o limiar é uma propriedade do alimento, ele deve
#   valer também nos transectos inéditos T1, T2 e T3, que Hirche et al. não viram.
# COMO : a regra "desova se clorofila >= 20; não desova se < 20" é aplicada a
#   cada estação. Conta-se quantas vezes a regra acerta, separadamente em T4
#   (onde a regra nasceu) e em T1-T3 (teste independente). A regra é comparada
#   com a previsão mais simples possível, "todas desovam" (a classe mais comum).
#   Teste binomial unilateral: a regra acerta mais que essa previsão simples?
#   ATENÇÃO À ESCALA: a clorofila da Figura 7c de Hirche et al. (1991) é, em T4,
#   cerca de 1,5 vez a do ARKV.csv (outra profundidade de integração ou outro
#   método). Por isso a regra é testada com dois limiares: 20 na escala do
#   ARKV.csv e 20 convertido para essa escala (20 / razão mediana).
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
#         data/external/literatura/hirche1991_fig7c_leitura.csv
# SAI   : output/cap2a/tables/table_c2a_02_contagem.csv   (desova por origem, massa d'água e clorofila)
#         output/cap2a/tables/table_c2a_02_regra.csv      (acertos da regra e teste)
#         output/cap2a/figures/fig_c2a_02_limiar_hirche1991.png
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

literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
LIMIAR_CHL <- literatura$value[literatura$id == "spawning_chl_threshold"]   # 20 (Hirche et al. 1991)

# Cores e formas: azul = Água Polar, laranja = água não polar (seguras para daltônicos);
# a forma repete a informação da cor (triângulo = Polar), para leitura em cinza.
cores_massa  <- c("Água não Polar" = "#E69F00", "Água Polar" = "#0072B2", "Sem CTD" = "grey45")
formas_massa <- c("Água não Polar" = 21, "Água Polar" = 24, "Sem CTD" = 22)


# 1. Ler os dados ------------------------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)

d$massa <- "Sem CTD"
d$massa[d$water_mass %in% "nao_polar"] <- "Água não Polar"
d$massa[d$water_mass %in% "polar"]     <- "Água Polar"

d$origem <- ifelse(d$data_origin == "published_1991",
                   "T4: publicado (Hirche et al. 1991)",
                   "T1–T3: inéditos")

# Razão entre a clorofila da Figura 7c e a do ARKV.csv, nas 19 estações de T4
fig7c <- read.csv("data/external/literatura/hirche1991_fig7c_leitura.csv")
t4    <- merge(fig7c, d[, c("station", "chl_integrated")], by = "station")
RAZAO <- median(t4$chl_fig7c_mg_m2 / t4$chl_integrated)
LIMIAR_CONVERTIDO <- LIMIAR_CHL / RAZAO
cat("Clorofila Fig. 7c / ARKV.csv: razão mediana", round(RAZAO, 2),
    "| limiar de 20 na escala do ARKV.csv =", round(LIMIAR_CONVERTIDO, 1), "mg m-2\n")


# 2. Contagem: desova por origem, massa d'água e classe de clorofila ------------------
contagem <- data.frame()
for (orig in c("published_1991", "unpublished")) {
  for (massa in c("Água não Polar", "Água Polar", "Sem CTD")) {
    for (classe in c("chl < 20", "chl >= 20")) {
      grupo <- d[d$data_origin == orig & d$massa == massa, ]
      if (classe == "chl < 20")  grupo <- grupo[grupo$chl_integrated <  LIMIAR_CHL, ]
      if (classe == "chl >= 20") grupo <- grupo[grupo$chl_integrated >= LIMIAR_CHL, ]
      if (nrow(grupo) == 0) next                          # combinação sem estações
      linha <- data.frame(data_origin  = orig,
                          water_mass   = massa,
                          chl_class    = classe,
                          n            = nrow(grupo),
                          spawning     = sum(grupo$spawn == 1),
                          not_spawning = sum(grupo$spawn == 0),
                          stations_not_spawning = paste(grupo$station[grupo$spawn == 0], collapse = " "))
      contagem <- rbind(contagem, linha)
    }
  }
}
write.csv(contagem, "output/cap2a/tables/table_c2a_02_contagem.csv", row.names = FALSE)
print(contagem, row.names = FALSE)


# 3. Quantas vezes a regra acerta, em T4 e em T1-T3, com os dois limiares ---------------
limiares <- c(LIMIAR_CHL, LIMIAR_CONVERTIDO)
nomes_limiar <- c("20 (escala do ARKV.csv)", "20 convertido para a escala do ARKV.csv")
regra <- data.frame()
for (k in 1:2) {
  for (orig in c("published_1991", "unpublished")) {
    x <- d[d$data_origin == orig, ]
    previsto        <- as.integer(x$chl_integrated >= limiares[k])   # regra: 1 = desova
    acertos         <- sum(previsto == x$spawn)
    n               <- nrow(x)
    # Previsão simples: sempre a classe mais comum ("todas desovam")
    acerto_simples  <- max(mean(x$spawn), 1 - mean(x$spawn))
    # Teste binomial unilateral: a regra acerta mais que a previsão simples?
    teste <- binom.test(acertos, n, p = acerto_simples, alternative = "greater")
    ic    <- binom.test(acertos, n)$conf.int
    linha <- data.frame(
      threshold_label         = nomes_limiar[k],
      threshold_arkv_scale    = round(limiares[k], 1),
      data_origin             = orig,
      n                       = n,
      rule_correct            = acertos,
      rule_accuracy           = round(acertos / n, 3),
      rule_accuracy_ci_low    = round(ic[1], 3),
      rule_accuracy_ci_high   = round(ic[2], 3),
      baseline_accuracy       = round(acerto_simples, 3),
      p_rule_better           = signif(teste$p.value, 3),
      spawned_below_threshold = sum(x$spawn == 1 & previsto == 0),
      failed_above_threshold  = sum(x$spawn == 0 & previsto == 1))
    regra <- rbind(regra, linha)
  }
}

# Linha extra: só as estações de Água Polar com clorofila < 20 nos inéditos.
# Se o limiar fosse do alimento, nenhuma delas desovaria.
pol <- d[d$data_origin == "unpublished" & d$massa == "Água Polar" & d$chl_integrated < LIMIAR_CHL, ]
ic_pol <- binom.test(sum(pol$spawn), nrow(pol))$conf.int
cat("\nT1-T3, Água Polar com chl < 20:", sum(pol$spawn), "de", nrow(pol), "desovaram",
    "(proporção", round(mean(pol$spawn), 2), "; IC 95%", round(ic_pol[1], 2), "a", round(ic_pol[2], 2), ")\n")
regra$polar_low_chl_spawned <- NA
regra$polar_low_chl_n       <- NA
regra$polar_low_chl_ci_low  <- NA
regra$polar_low_chl_ci_high <- NA
linha_ined <- regra$data_origin == "unpublished" & regra$threshold_arkv_scale == LIMIAR_CHL
regra$polar_low_chl_spawned[linha_ined] <- sum(pol$spawn)
regra$polar_low_chl_n[linha_ined]       <- nrow(pol)
regra$polar_low_chl_ci_low[linha_ined]  <- round(ic_pol[1], 3)
regra$polar_low_chl_ci_high[linha_ined] <- round(ic_pol[2], 3)

write.csv(regra, "output/cap2a/tables/table_c2a_02_regra.csv", row.names = FALSE)
print(regra, row.names = FALSE)


# 4. Figura: produção de ovos contra clorofila, publicado x inédito ---------------------
# Eixo x em escala log (a clorofila vai de 7 a 211 mg m-2). Linha tracejada: o
# limiar de 20 mg m-2. Estações sem desova (produção < 0,1) ficam perto do zero.
d$origem <- factor(d$origem, levels = c("T4: publicado (Hirche et al. 1991)", "T1–T3: inéditos"))
d$massa  <- factor(d$massa, levels = names(cores_massa))

n_t4 <- sum(d$data_origin == "published_1991")
n_in <- sum(d$data_origin == "unpublished")
rotulos <- c(paste0("a) T4, publicado (Hirche et al. 1991), n = ", n_t4),
             paste0("b) T1–T3, inéditos, n = ", n_in))
names(rotulos) <- levels(d$origem)

fig <- ggplot(d, aes(x = chl_integrated, y = egg_production)) +
  geom_vline(xintercept = LIMIAR_CHL, linetype = "dashed", colour = "grey40", linewidth = 0.4) +
  geom_point(aes(fill = massa, shape = massa), colour = "grey15", size = 2, stroke = 0.3, alpha = 0.9) +
  facet_wrap(~ origem, labeller = as_labeller(rotulos)) +
  scale_x_log10(breaks = c(10, 20, 50, 100, 200)) +
  scale_fill_manual(values = cores_massa, name = NULL, drop = FALSE) +
  scale_shape_manual(values = formas_massa, name = NULL, drop = FALSE) +
  labs(x = expression("Clorofila " * italic(a) * " integrada (mg m"^-2 * ", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1 ~ dia^-1 * ")"),
       title = "Fora de T4, fêmeas em Água Polar desovaram abaixo de 20 mg m-2 de clorofila") +
  theme(legend.position = "bottom", strip.background = element_blank(),
        strip.text = element_text(hjust = 0, size = 9))

legenda <- paste(
  "Cada ponto é uma estação da ARK V/2 (RV Polarstern, junho de 1988); produção de ovos de C. finmarchicus",
  "em incubações de 24 h (ARKV.csv, H.-J. Hirche). Linha tracejada: limiar de 20 mg m-2 de Hirche et al. (1991).",
  "Água Polar: média de 0–80 m com T < 0 °C e S < 34,4. Estação 105 sem CTD. Tabelas table_c2a_02_*.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")
fig <- fig + labs(caption = legenda)

ggsave("output/cap2a/figures/fig_c2a_02_limiar_hirche1991.png", fig,
       width = 7.2, height = 3.9, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 02 concluído.\n")
