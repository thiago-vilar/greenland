# =============================================================================
# 04_quantidade_potencial.R  –  H3 e H4: quando desovam, quanto do potencial usam?
# -----------------------------------------------------------------------------
# IDEIA : a temperatura acelera a produção de ovos mesmo com alimento farto.
#   Hirche et al. (1997, p. 611) mediram esse máximo no laboratório:
#        EPRmax(T) = 20,414 x 10^(0,0735 T)   ovos fêmea-1 dia-1
#   (de -1,5 a 8 °C). Dividindo a produção medida por EPRmax da temperatura da
#   estação, tiramos o efeito fisiológico da temperatura e ficamos com a
#   FRAÇÃO DO POTENCIAL: 1 = a fêmea produz o máximo possível naquela temperatura.
# HIPÓTESES:
#   H4: entre as estações que desovam, a fração do potencial cresce com o
#       alimento e satura (curva de Holling tipo III: a.Chl^2 / (K^2 + Chl^2));
#   H3: a temperatura age só pelo efeito fisiológico. Se for assim, depois de
#       dividir por EPRmax não deve sobrar efeito da temperatura. Teste de
#       equivalência (TOST, Schuirmann 1987): o efeito que sobra fica dentro de
#       ±0,169 por °C (o tamanho do próprio efeito fisiológico, em log natural)?
# COMO : 35 estações com desova; GLM Gama com ligação log para a fração (valores
#        positivos e assimétricos); curva de Holling por mínimos quadrados não
#        lineares (nls), com IC por bootstrap das estações. A curva de tipo III
#        (sigmoide) é comparada com a de tipo II (Michaelis-Menten, a.Chl/(K + Chl),
#        usada por Bunker & Hirst 2004) pelo AIC: as duas têm 2 parâmetros e os
#        mesmos dados, então o AIC é comparável.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_04_fracao_resumo.csv
#         output/cap2a/tables/table_c2a_04_glm_fracao.csv
#         output/cap2a/tables/table_c2a_04_holling.csv
#         output/cap2a/tables/table_c2a_04_holling_tipos.csv  (tipo II contra tipo III)
#         output/cap2a/tables/table_c2a_04_h3_tost.csv
#         output/cap2a/figures/fig_c2a_04_fracao_potencial.png
# PACOTES: ggplot2, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 9) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(size = 9),
                  plot.caption     = element_text(hjust = 0, size = 7, colour = "grey25")))

SEMENTE <- 20261210
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)

literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
B_FIS <- literatura$value[literatura$id == "temp_slope_log10"] * log(10)   # 0,169 por °C (ln)

cores_massa  <- c("Água não Polar" = "#E69F00", "Água Polar" = "#0072B2", "Sem CTD" = "grey45")
formas_massa <- c("Água não Polar" = 21, "Água Polar" = 24, "Sem CTD" = 22)


# 1. Ler os dados: só as estações com desova -------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
p <- d[d$spawn == 1, ]
p$massa <- "Sem CTD"
p$massa[p$water_mass %in% "nao_polar"] <- "Água não Polar"
p$massa[p$water_mass %in% "polar"]     <- "Água Polar"
cat("Estações com desova:", nrow(p), "\n")


# 2. Resumo da fração do potencial ------------------------------------------------------
resumo <- data.frame()
for (grupo in c("todas", "Água não Polar", "Água Polar")) {
  if (grupo == "todas") x <- p else x <- p[p$massa == grupo, ]
  linha <- data.frame(group            = grupo,
                      n                = nrow(x),
                      frac_median      = round(median(x$frac_potential), 3),
                      frac_mean        = round(mean(x$frac_potential), 3),
                      frac_max         = round(max(x$frac_potential), 3),
                      n_above_half     = sum(x$frac_potential >= 0.5),
                      epr_max_T_median = round(median(x$epr_max_T), 1))
  resumo <- rbind(resumo, linha)
}
write.csv(resumo, "output/cap2a/tables/table_c2a_04_fracao_resumo.csv", row.names = FALSE)
print(resumo, row.names = FALSE)


# 3. GLM Gama da fração: alimento, e o que sobra de temperatura e salinidade --------------
# Coeficiente b: a fração é multiplicada por exp(b) a cada unidade da variável.
formulas <- list("alimento"                 = frac_potential ~ lchl,
                 "alimento + temperatura"   = frac_potential ~ lchl + temp_mean,
                 "alimento + salinidade"    = frac_potential ~ lchl + s80)
glm_tab <- data.frame()
for (nome in names(formulas)) {
  dados <- p
  if (nome == "alimento + salinidade") dados <- p[!is.na(p$s80), ]   # a estação 105 não tem CTD
  m  <- glm(formulas[[nome]], data = dados, family = Gamma(link = "log"))
  ic <- suppressMessages(confint(m))           # IC por verossimilhança perfilada
  linha <- data.frame(model     = nome,
                      term      = names(coef(m)),
                      estimate  = round(coef(m), 3),
                      ci_low    = round(ic[, 1], 3),
                      ci_high   = round(ic[, 2], 3),
                      p_wald    = signif(summary(m)$coefficients[, 4], 3),
                      dev_expl  = round(1 - m$deviance / m$null.deviance, 3),
                      aic       = round(AIC(m), 1),
                      n         = nrow(dados),
                      row.names = NULL)
  glm_tab <- rbind(glm_tab, linha)
}
write.csv(glm_tab, "output/cap2a/tables/table_c2a_04_glm_fracao.csv", row.names = FALSE)
print(glm_tab, row.names = FALSE)


# 4. H3: teste de equivalência do efeito que sobra da temperatura --------------------------
# Dois testes t unilaterais (TOST): H0a: b <= -0,169 ; H0b: b >= +0,169.
# Se os dois são rejeitados (maior p < 0,05), o efeito que sobra é menor que o
# próprio efeito fisiológico: a temperatura não age além da fisiologia.
m_t  <- glm(frac_potential ~ lchl + temp_mean, data = p, family = Gamma(link = "log"))
b_t  <- coef(m_t)["temp_mean"]
ep_t <- summary(m_t)$coefficients["temp_mean", "Std. Error"]
gl   <- m_t$df.residual
p_inferior <- pt((b_t + B_FIS) / ep_t, df = gl, lower.tail = FALSE)   # b > -0,169 ?
p_superior <- pt((b_t - B_FIS) / ep_t, df = gl, lower.tail = TRUE)    # b < +0,169 ?
tost <- data.frame(residual_temp_effect = round(unname(b_t), 3),
                   se                   = round(ep_t, 3),
                   ci90_low             = round(unname(b_t) - qt(0.95, gl) * ep_t, 3),
                   ci90_high            = round(unname(b_t) + qt(0.95, gl) * ep_t, 3),
                   margin               = round(B_FIS, 3),
                   p_lower              = signif(p_inferior, 3),
                   p_upper              = signif(p_superior, 3),
                   p_tost               = signif(max(p_inferior, p_superior), 3),
                   df                   = gl)
write.csv(tost, "output/cap2a/tables/table_c2a_04_h3_tost.csv", row.names = FALSE)
print(tost, row.names = FALSE)


# 5. H4: curva de Holling tipo III para a fração do potencial ------------------------------
# a = fração máxima (com alimento à vontade); K = clorofila de meia-saturação.
holling <- nls(frac_potential ~ a * chl_integrated^2 / (K^2 + chl_integrated^2),
               data = p, start = list(a = 0.3, K = 20))
a_hat <- coef(holling)[["a"]]
K_hat <- coef(holling)[["K"]]

# Bootstrap das estações: sorteia 35 estações com reposição e reajusta a curva.
set.seed(SEMENTE)
a_boot <- c()
K_boot <- c()
for (r in 1:N_BOOT) {
  amostra <- p[sample(nrow(p), replace = TRUE), ]
  ajuste  <- try(nls(frac_potential ~ a * chl_integrated^2 / (K^2 + chl_integrated^2),
                     data = amostra, start = list(a = a_hat, K = K_hat)), silent = TRUE)
  if (!inherits(ajuste, "try-error")) {                 # guarda só os ajustes que convergiram
    a_boot <- c(a_boot, coef(ajuste)[["a"]])
    K_boot <- c(K_boot, coef(ajuste)[["K"]])
  }
}
# Teste de H4: a fração aumenta com o alimento? Coeficiente de log(clorofila) no GLM
m_a  <- glm(frac_potential ~ lchl, data = p, family = Gamma(link = "log"))
p_h4 <- pt(summary(m_a)$coefficients["lchl", "t value"], df = m_a$df.residual, lower.tail = FALSE)

hol <- data.frame(parameter = c("a (fração máxima do potencial)", "K = C50 (mg m-2)", "C90 = 3K (mg m-2)"),
                  estimate  = round(c(a_hat, K_hat, 3 * K_hat), 3),
                  ci_low    = round(c(quantile(a_boot, 0.025), quantile(K_boot, 0.025), 3 * quantile(K_boot, 0.025)), 3),
                  ci_high   = round(c(quantile(a_boot, 0.975), quantile(K_boot, 0.975), 3 * quantile(K_boot, 0.975)), 3),
                  n_boot_valid = length(a_boot),
                  n         = nrow(p),
                  p_h4_one_sided_log_chl = signif(p_h4, 3))
write.csv(hol, "output/cap2a/tables/table_c2a_04_holling.csv", row.names = FALSE)
print(hol, row.names = FALSE)

# Tipo II (Michaelis-Menten) contra tipo III (sigmoide), mesmos dados, 2 parâmetros cada.
# K do tipo II é a clorofila em que a fração chega à metade de a, como no tipo III.
holling2 <- nls(frac_potential ~ a * chl_integrated / (K + chl_integrated),
                data = p, start = list(a = 0.3, K = 20))
tipos <- data.frame(model    = c("Holling tipo II (a.Chl/(K + Chl))", "Holling tipo III (a.Chl^2/(K^2 + Chl^2))"),
                    a        = round(c(coef(holling2)[["a"]], a_hat), 3),
                    K        = round(c(coef(holling2)[["K"]], K_hat), 1),
                    rss      = round(c(deviance(holling2), deviance(holling)), 4),
                    aic      = round(c(AIC(holling2), AIC(holling)), 2),
                    n        = nrow(p),
                    row.names = NULL)
tipos$delta_aic <- round(tipos$aic - min(tipos$aic), 2)
# Peso de Akaike: chance relativa de cada curva ser a melhor das duas
tipos$akaike_weight <- round(exp(-tipos$delta_aic / 2) / sum(exp(-tipos$delta_aic / 2)), 2)
write.csv(tipos, "output/cap2a/tables/table_c2a_04_holling_tipos.csv", row.names = FALSE)
print(tipos, row.names = FALSE)


# 6. Figura: fração do potencial contra a clorofila ------------------------------------
# Faixa: 95% das curvas do bootstrap em cada valor de clorofila.
grade <- data.frame(chl = exp(seq(log(min(p$chl_integrated)), log(max(p$chl_integrated)), length.out = 150)))
grade$fit <- a_hat * grade$chl^2 / (K_hat^2 + grade$chl^2)
grade$fit2 <- coef(holling2)[["a"]] * grade$chl / (coef(holling2)[["K"]] + grade$chl)   # tipo II, só a linha
grade$low  <- NA
grade$high <- NA
for (i in 1:nrow(grade)) {
  curvas <- a_boot * grade$chl[i]^2 / (K_boot^2 + grade$chl[i]^2)
  grade$low[i]  <- quantile(curvas, 0.025)
  grade$high[i] <- quantile(curvas, 0.975)
}

p$massa <- factor(p$massa, levels = names(cores_massa))
fig <- ggplot() +
  geom_ribbon(data = grade, aes(x = chl, ymin = 100 * low, ymax = 100 * high), fill = "grey85") +
  geom_line(data = grade, aes(x = chl, y = 100 * fit2), linewidth = 0.5, colour = "grey45", linetype = "dashed") +
  geom_line(data = grade, aes(x = chl, y = 100 * fit), linewidth = 0.8, colour = "grey15") +
  geom_point(data = p, aes(x = chl_integrated, y = 100 * frac_potential, fill = massa, shape = massa),
             size = 2, colour = "grey15", stroke = 0.3, alpha = 0.9) +
  scale_x_log10(breaks = c(10, 20, 50, 100, 200)) +
  scale_fill_manual(values = cores_massa, name = NULL, drop = FALSE) +
  scale_shape_manual(values = formas_massa, name = NULL, drop = FALSE) +
  labs(x = expression("Clorofila " * italic(a) * " integrada (mg m"^-2 * ", escala log)"),
       y = "Produção de ovos (% do máximo fisiológico)",
       title = paste0("Com alimento farto, as fêmeas chegaram a ~", round(100 * a_hat),
                      "% do potencial fisiológico")) +
  theme(legend.position = "bottom")

legenda <- paste(
  "Só as", nrow(p), "estações com desova (>= 0,1 ovo fêmea-1 dia-1). Potencial: 20,414 x 10^(0,0735 T) ovos",
  "fêmea-1 dia-1, com alimento farto (Hirche et al. 1997), na temperatura da estação. Curva: Holling tipo III",
  "(a.Chl^2/(K^2 + Chl^2)); faixa: 95% de", length(a_boot), "curvas de bootstrap das estações; tracejado: Holling",
  "tipo II (a.Chl/(K + Chl)), comparado pelo AIC em table_c2a_04_holling_tipos.",
  "ARK V/2, junho de 1988. Tabelas table_c2a_04_*.")
legenda <- paste(strwrap(legenda, width = 120), collapse = "\n")
fig <- fig + labs(caption = legenda)

ggsave("output/cap2a/figures/fig_c2a_04_fracao_potencial.png", fig,
       width = 7.2, height = 4.2, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 04 concluído.\n")
