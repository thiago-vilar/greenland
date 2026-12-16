# =============================================================================
# 04_desova_duas_partes.R  –  se as fêmeas desovam, e quanto
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_04_contagem.csv     (desova x massa d'água x clorofila)
#         output/cap2a/tables/table_c2a_04_ocorrencia.csv   (parte 1: logística de Firth)
#         output/cap2a/tables/table_c2a_04_quantidade.csv   (parte 2: GLM Gamma)
#         output/cap2a/figures/fig_c2a_04_spawning_probability.png
#
# A produção de ovos tem dois processos: a fêmea desova ou não (muitas estações
# com produção quase nula) e, se desova, quantos ovos. O modelo em duas partes
# trata cada um separadamente:
#   parte 1: desova (EPR >= 0,1) ~ log(clorofila) + massa d'água,
#            regressão logística com correção de Firth (logistf), que funciona
#            mesmo quando um grupo não tem nenhuma falha de desova (separação);
#   parte 2: EPR ~ log(clorofila) + massa d'água, só nas estações com desova,
#            GLM Gamma com ligação log.
# Variantes: salinidade no lugar da massa d'água; consumo de nitrato (fase da
# floração); temperatura (parte 2).
# =============================================================================
source("R/cap2a_setup.R")
d <- dados_cap2a()
s <- d[!is.na(d$water_mass), ]          # n = 47

# 1. Contagem: desova por massa d'água e clorofila ---------------------------
# 20 mg m-2 é usado só como corte descritivo, por referência a Hirche et al.
# (1991, p. 489); ver ressalva de unidade em data/external/literatura/README.md.
s$chl_class <- ifelse(s$chl_integrated >= 20, "chl >= 20", "chl < 20")
cont <- as.data.frame(table(water_mass = s$water_mass, chl_class = s$chl_class, spawn = s$spawn))
cont <- reshape(cont, idvar = c("water_mass", "chl_class"), timevar = "spawn", direction = "wide")
names(cont) <- c("water_mass", "chl_class", "no_spawning", "spawning")
save_tab2(cont, "table_c2a_04_contagem"); print(cont, row.names = FALSE)

# 2. Parte 1: ocorrência da desova (Firth) ------------------------------------
firth <- function(f, D, nome) {
  m  <- logistf::logistf(f, data = D, control = CTRL_FIRTH, plcontrol = CTRL_FIRTH_PL)
  data.frame(model = nome, term = names(coef(m)), estimate = round(coef(m), 3),
             ci_low = round(m$ci.lower, 3), ci_high = round(m$ci.upper, 3),
             p_profile = signif(m$prob, 3), n = nrow(D), row.names = NULL)
}
oc <- rbind(firth(spawn ~ lchl,                s, "chlorophyll only"),
            firth(spawn ~ lchl + water_mass,   s, "chlorophyll + water mass"),
            firth(spawn ~ lchl + s80,          s, "chlorophyll + salinity"),
            firth(spawn ~ lchl + no3_drawdown, s, "chlorophyll + NO3 drawdown"))
save_tab2(oc, "table_c2a_04_ocorrencia"); print(oc, row.names = FALSE)

# 3. Parte 2: quantidade, entre as estações com desova -----------------------
p2 <- s[s$spawn == 1, ]
gam_g <- function(f, nome) {
  m  <- glm(f, data = p2, family = Gamma(link = "log"), control = glm.control(maxit = 100))
  ci <- suppressMessages(confint(m))           # IC por verossimilhança perfilada
  data.frame(model = nome, term = names(coef(m)), estimate = round(coef(m), 3),
             ci_low = round(ci[, 1], 3), ci_high = round(ci[, 2], 3),
             p_wald = signif(summary(m)$coefficients[, 4], 3),
             dev_expl = round(1 - m$deviance / m$null.deviance, 3), n = nrow(p2), row.names = NULL)
}
qt <- rbind(gam_g(egg_production ~ lchl,                 "chlorophyll only"),
            gam_g(egg_production ~ lchl + water_mass,    "chlorophyll + water mass"),
            gam_g(egg_production ~ lchl + s80,           "chlorophyll + salinity"),
            gam_g(egg_production ~ lchl + temp_mean,     "chlorophyll + temperature"))
save_tab2(qt, "table_c2a_04_quantidade"); print(qt, row.names = FALSE)

# 4. Figura: probabilidade de desova prevista --------------------------------
mf <- logistf::logistf(spawn ~ lchl + water_mass, data = s, control = CTRL_FIRTH, plcontrol = CTRL_FIRTH_PL)
grade <- expand.grid(chl = exp(seq(log(min(s$chl_integrated)), log(max(s$chl_integrated)), length.out = 150)),
                     water_mass = levels(s$water_mass))
grade$lchl <- log(grade$chl)
X <- model.matrix(~ lchl + water_mass, grade)
grade$prob <- plogis(as.numeric(X %*% coef(mf)))
grade$water_mass <- factor(grade$water_mass, labels = c("Água não Polar", "Água Polar"))
s$wm_lab <- factor(s$water_mass, labels = c("Água não Polar", "Água Polar"))
COL_WM <- c("Água não Polar" = "#E69F00", "Água Polar" = "#0072B2")
pa <- ggplot() +
  annotate("rect", xmin = min(s$chl_integrated) * 0.92, xmax = 20, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_line(data = grade, aes(chl, prob, colour = water_mass), linewidth = 0.9) +
  geom_point(data = s, aes(chl_integrated, ifelse(spawn == 1, 1.04, -0.04), colour = wm_lab),
             position = position_jitter(height = 0.015, width = 0, seed = SEMENTE), size = 1.6, alpha = 0.85) +
  annotate("text", x = 24, y = 0.3, hjust = 0, size = 2.6,
           label = "12 estações sem desova:\ntodas em Água Polar\ne com chl < 20") +
  scale_x_log10() + scale_y_continuous(breaks = c(0, 0.5, 1), labels = c("0\n(não)", "0,5", "1\n(sim)")) +
  scale_colour_manual(values = COL_WM) +
  labs(x = expression("Clorofila a integrada (mg m"^-2*", escala log)"),
       y = "Probabilidade de desova", colour = NULL,
       title = "a) Desova: sim ou não")
mg <- glm(egg_production ~ lchl + water_mass, data = p2, family = Gamma(link = "log"))
g2 <- expand.grid(chl = exp(seq(log(min(p2$chl_integrated)), log(max(p2$chl_integrated)), length.out = 120)),
                  water_mass = levels(s$water_mass))
g2$lchl <- log(g2$chl); g2$fit <- predict(mg, g2, type = "response")
g2$water_mass <- factor(g2$water_mass, labels = names(COL_WM))
p2$wm_lab <- factor(p2$water_mass, labels = names(COL_WM))
pb <- ggplot() +
  geom_point(data = p2, aes(chl_integrated, egg_production, colour = wm_lab), size = 1.8, alpha = 0.85) +
  geom_line(data = g2, aes(chl, fit, colour = water_mass), linewidth = 0.9) +
  scale_x_log10() + scale_colour_manual(values = COL_WM, guide = "none") +
  labs(x = expression("Clorofila a integrada (mg m"^-2*", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1~dia^-1*")"), colour = NULL,
       title = "b) Ovos, só estações com desova") +
  theme(legend.position = "none")
fig <- (pa | pb) + plot_layout(guides = "collect") &
  theme(legend.position = "bottom", plot.title = element_text(size = 9.5))
fig <- fig + plot_annotation(
  title = "A massa d'água decide se as fêmeas desovam; o alimento decide (pouco) quanto",
  caption = paste("a) Regressão logística de Firth, desova (ovos >= 0,1) ~ log(Chl a) + massa d'água (n = 47); pontos no alto = com desova,",
                  "embaixo = sem desova; área cinza: chl < 20 mg m-2. b) GLM Gama (ligação log), ovos ~ log(Chl a) + massa d'água,",
                  "só estações com desova (n = 35); explica 16% da desviância. Água Polar: média de 0-80 m com T < 0 °C e",
                  "S < 34,4 (Hirche et al. 1991). Tabelas: table_c2a_04_*.\n", SOURCE_NOTE))
save_fig2(fig, "fig_c2a_04_spawning_probability", height = 4.6)
cat("Passo 04 concluído.\n")
