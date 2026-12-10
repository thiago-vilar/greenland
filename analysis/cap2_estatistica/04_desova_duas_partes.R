# =============================================================================
# 04_desova_duas_partes.R  –  se as fêmeas desovam, e quanto
# -----------------------------------------------------------------------------
# ENTRA : data/processed/cap2/tabela_analise.csv
# SAI   : output/cap2/tables/table_c2_04_contagem.csv     (desova x massa d'água x clorofila)
#         output/cap2/tables/table_c2_04_ocorrencia.csv   (parte 1: logística de Firth)
#         output/cap2/tables/table_c2_04_quantidade.csv   (parte 2: GLM Gamma)
#         output/cap2/figures/fig_c2_04_spawning_probability.png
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
source("R/cap2_setup.R")
d <- dados_cap2()
s <- d[!is.na(d$water_mass), ]          # n = 47

# 1. Contagem: desova por massa d'água e clorofila ---------------------------
# 20 mg m-2 é usado só como corte descritivo, por referência a Hirche et al.
# (1991, p. 489); ver ressalva de unidade em data/external/literatura/README.md.
s$chl_class <- ifelse(s$chl_integrated >= 20, "chl >= 20", "chl < 20")
cont <- as.data.frame(table(water_mass = s$water_mass, chl_class = s$chl_class, spawn = s$spawn))
cont <- reshape(cont, idvar = c("water_mass", "chl_class"), timevar = "spawn", direction = "wide")
names(cont) <- c("water_mass", "chl_class", "no_spawning", "spawning")
save_tab2(cont, "table_c2_04_contagem"); print(cont, row.names = FALSE)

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
save_tab2(oc, "table_c2_04_ocorrencia"); print(oc, row.names = FALSE)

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
save_tab2(qt, "table_c2_04_quantidade"); print(qt, row.names = FALSE)

# 4. Figura: probabilidade de desova prevista --------------------------------
mf <- logistf::logistf(spawn ~ lchl + water_mass, data = s, control = CTRL_FIRTH, plcontrol = CTRL_FIRTH_PL)
grade <- expand.grid(chl = exp(seq(log(min(s$chl_integrated)), log(max(s$chl_integrated)), length.out = 150)),
                     water_mass = levels(s$water_mass))
grade$lchl <- log(grade$chl)
X <- model.matrix(~ lchl + water_mass, grade)
grade$prob <- plogis(as.numeric(X %*% coef(mf)))
grade$water_mass <- factor(grade$water_mass, labels = c("Non-Polar water", "Polar Water"))
s$wm_lab <- factor(s$water_mass, labels = c("Non-Polar water", "Polar Water"))
fig <- ggplot() +
  geom_line(data = grade, aes(chl, prob, colour = water_mass), linewidth = 0.8) +
  geom_point(data = s, aes(chl_integrated, spawn, colour = wm_lab),
             position = position_jitter(height = 0.03, width = 0, seed = SEMENTE), size = 1.6, alpha = 0.8) +
  scale_x_log10() +
  scale_colour_manual(values = c("Non-Polar water" = "#E69F00", "Polar Water" = "#0072B2")) +
  labs(x = expression("Integrated chlorophyll a (mg m"^-2*", log scale)"),
       y = "Probability of spawning", colour = NULL,
       title = "Spawning depends on food and water mass",
       caption = paste("Lines: Firth logistic regression, spawning (EPR >= 0.1 eggs female-1 d-1) ~ log(Chl a) + water mass (n = 47).",
                       "Points: stations (0 = no spawning, 1 = spawning), slightly jittered.\n",
                       "Polar Water: 0-80 m mean T < 0 degC and S < 34.4 (Hirche et al. 1991). ", SOURCE_NOTE))
save_fig2(fig, "fig_c2_04_spawning_probability", height = 4.2)
cat("Passo 04 concluído.\n")
