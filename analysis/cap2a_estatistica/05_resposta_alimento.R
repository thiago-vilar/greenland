# =============================================================================
# 05_resposta_alimento.R  –  a partir de quanta clorofila a produção satura?
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_05_saturacao.csv
#         output/cap2a/figures/fig_c2a_05_food_saturation.png
#
# Ajusta três curvas saturantes da produção de ovos (EPR) contra a clorofila
# integrada (Chl) e calcula, com IC por bootstrap de estações:
#   - Emax: produção máxima (ovos fêmea-1 d-1);
#   - C50 : clorofila em que a produção chega a 50% de Emax (meia-saturação);
#   - C90 : clorofila em que chega a 90% de Emax (a curva praticamente satura).
# Fórmulas:  Holling III  EPR = Emax Chl^2/(K^2+Chl^2)  -> C50 = K,  C90 = 3K
#            Michaelis-M. EPR = Emax Chl/(K+Chl)        -> C50 = K,  C90 = 9K
#            Ivlev        EPR = a (1 - exp(-b Chl))     -> C50 = ln2/b, C90 = ln10/b
# Duas amostras: todas as estações (n = 48) e só as que desovaram.
# =============================================================================
source("R/cap2a_setup.R")
d <- dados_cap2a()
d$E <- d$egg_production; d$chl <- d$chl_integrated

curvas <- list(
  "Holling type III" = list(f = function(D) nls(E ~ Em * chl^2 / (K^2 + chl^2), D, start = list(Em = 6, K = 20)),
                            pts = function(p) c(Emax = p[["Em"]], C50 = p[["K"]], C90 = 3 * p[["K"]])),
  "Michaelis-Menten" = list(f = function(D) nls(E ~ Em * chl / (K + chl), D, start = list(Em = 7, K = 30)),
                            pts = function(p) c(Emax = p[["Em"]], C50 = p[["K"]], C90 = 9 * p[["K"]])),
  "Ivlev"            = list(f = function(D) nls(E ~ a * (1 - exp(-b * chl)), D, start = list(a = 6, b = 0.03)),
                            pts = function(p) c(Emax = p[["a"]], C50 = log(2) / p[["b"]], C90 = log(10) / p[["b"]])))

saturacao <- function(D, amostra) do.call(rbind, lapply(names(curvas), function(nm) {
  cv  <- curvas[[nm]]
  est <- cv$pts(coef(cv$f(D)))
  set.seed(SEMENTE)
  rep <- t(vapply(seq_len(N_BOOT), function(i) {
    m <- try(cv$f(D[sample.int(nrow(D), nrow(D), TRUE), ]), silent = TRUE)
    if (inherits(m, "try-error")) rep(NA_real_, 3) else cv$pts(coef(m))
  }, numeric(3)))
  data.frame(sample = amostra, model = nm, n = nrow(D), quantity = names(est),
             estimate = round(est, 2),
             ci_low  = round(apply(rep, 2, quantile, 0.025, na.rm = TRUE), 2),
             ci_high = round(apply(rep, 2, quantile, 0.975, na.rm = TRUE), 2),
             n_valid = colSums(!is.na(rep)), row.names = NULL)
}))
tab <- rbind(saturacao(d, "all stations"), saturacao(d[d$spawn == 1, ], "spawning stations"))
tab$reference_hirche1991 <- ifelse(tab$quantity == "C90" | tab$quantity == "C50",
  paste0("spawning only above ", lit("spawning_chl_threshold"), " (unit as printed: ug l-1; see literature README)"), NA)
save_tab2(tab, "table_c2a_05_saturacao"); print(tab[, 1:8], row.names = FALSE)

# Figura: Holling III com faixa de 95% por bootstrap --------------------------
f  <- curvas[["Holling type III"]]$f
m  <- f(d)
grade <- data.frame(chl = exp(seq(log(min(d$chl)), log(max(d$chl)), length.out = 150)))
set.seed(SEMENTE)
bandas <- vapply(seq_len(min(N_BOOT, 1999)), function(i) {
  mb <- try(f(d[sample.int(nrow(d), nrow(d), TRUE), ]), silent = TRUE)
  if (inherits(mb, "try-error")) rep(NA_real_, nrow(grade)) else predict(mb, grade)
}, numeric(nrow(grade)))
grade$fit  <- predict(m, grade)
grade$low  <- apply(bandas, 1, quantile, 0.025, na.rm = TRUE)
grade$high <- apply(bandas, 1, quantile, 0.975, na.rm = TRUE)
k  <- coef(m)[["K"]]
d$wm_lab <- factor(ifelse(is.na(d$water_mass), "Sem CTD (estação 105)",
                          ifelse(d$water_mass == "polar", "Água Polar", "Água não Polar")),
                   levels = c("Água não Polar", "Água Polar", "Sem CTD (estação 105)"))
fig <- ggplot(d, aes(chl, E)) +
  geom_ribbon(data = grade, aes(chl, ymin = low, ymax = high), inherit.aes = FALSE, fill = "grey85") +
  geom_line(data = grade, aes(chl, fit), linewidth = 0.8) +
  geom_vline(xintercept = c(k, 3 * k), linetype = c(2, 3), colour = "grey40") +
  annotate("text", x = k, y = max(d$E) * 1.08, label = sprintf("C50 = %.0f", k), hjust = -0.15, size = 3) +
  annotate("text", x = 3 * k, y = max(d$E) * 1.08, label = sprintf("C90 = %.0f", 3 * k), hjust = -0.15, size = 3) +
  geom_point(aes(colour = wm_lab, shape = wm_lab), size = 1.9) +
  scale_x_log10() +
  scale_colour_manual(values = c("Água não Polar" = "#E69F00", "Água Polar" = "#0072B2", "Sem CTD (estação 105)" = "grey45")) +
  scale_shape_manual(values = c(16, 16, 1)) +
  labs(x = expression("Clorofila a integrada (mg m"^-2*", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1~dia^-1*")"), colour = NULL, shape = NULL,
       title = "A produção de ovos satura com a clorofila (Holling tipo III)",
       caption = paste("Holling tipo III ajustado às 48 estações; faixa cinza: intervalo de 95% da curva por bootstrap.",
                       "C50 = meia saturação; C90 = 90% do máximo (valores e IC em table_c2a_05).\n", SOURCE_NOTE))
save_fig2(fig, "fig_c2a_05_food_saturation", height = 4.4)
cat("Passo 05 concluído.\n")
