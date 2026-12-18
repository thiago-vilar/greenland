# =============================================================================
# 04_desova_duas_partes.R  –  se as fêmeas desovam, e quanto
# -----------------------------------------------------------------------------
# IDEIA : a produção de ovos junta dois processos diferentes:
#           1) a fêmea desova ou não (muitas estações com produção quase nula);
#           2) se desova, quantos ovos.
#         O "modelo em duas partes" trata cada um separadamente:
#   parte 1: desova (EPR >= 0,1) ~ log(clorofila) + massa d'água
#            regressão logística com correção de Firth (pacote logistf). A
#            correção funciona mesmo quando um grupo não tem nenhuma falha de
#            desova ("separação"), caso em que a logística comum falha.
#   parte 2: EPR ~ log(clorofila) + massa d'água, só nas estações com desova,
#            GLM Gama com ligação log (para valores positivos e assimétricos).
#   Variantes: salinidade no lugar da massa d'água; consumo de nitrato (fase da
#   floração); temperatura (parte 2).
# ENTRA : data/processed/cap2a/tabela_analise.csv
# SAI   : output/cap2a/tables/table_c2a_04_contagem.csv     (desova x massa d'água x clorofila)
#         output/cap2a/tables/table_c2a_04_ocorrencia.csv   (parte 1: logística de Firth)
#         output/cap2a/tables/table_c2a_04_quantidade.csv   (parte 2: GLM Gama)
#         output/cap2a/figures/fig_c2a_04_spawning_probability.png
# PACOTES: logistf, ggplot2, patchwork, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)
library(logistf)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

SEMENTE <- 20261210
# Mais iterações para a logística de Firth: há separação quase completa
# (nenhuma estação fora da Água Polar deixou de desovar)
controle_firth    <- logistf.control(maxit = 500, maxstep = 2)
controle_firth_pl <- logistpl.control(maxit = 1000)

cores_massa <- c("Água não Polar" = "#E69F00", "Água Polar" = "#0072B2")


# 1. Ler os dados (47 estações com massa d'água definida) ------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$transect   <- factor(d$transect)
d$water_mass <- factor(d$water_mass, levels = c("nao_polar", "polar"))
s <- d[!is.na(d$water_mass), ]


# 2. Contagem: desova por massa d'água e clorofila --------------------------------
# 20 mg m-2 é só um corte descritivo, por referência a Hirche et al. (1991, p. 489);
# ver a ressalva de unidade em data/external/literatura/README.md.
s$chl_class <- ifelse(s$chl_integrated >= 20, "chl >= 20", "chl < 20")

contagem <- data.frame()
for (classe in c("chl < 20", "chl >= 20")) {
  for (massa in c("nao_polar", "polar")) {
    grupo <- s[s$chl_class == classe & s$water_mass == massa, ]
    linha <- data.frame(water_mass  = massa,
                        chl_class   = classe,
                        no_spawning = sum(grupo$spawn == 0),
                        spawning    = sum(grupo$spawn == 1))
    contagem <- rbind(contagem, linha)
  }
}
write.csv(contagem, "output/cap2a/tables/table_c2a_04_contagem.csv", row.names = FALSE)
print(contagem, row.names = FALSE)


# 3. Parte 1: ocorrência da desova (logística de Firth) ----------------------------
# Para cada fórmula: coeficientes (em log-chances), IC por verossimilhança
# perfilada e valor-p. Coeficiente negativo = menor chance de desovar.
formulas_p1 <- list("chlorophyll only"           = spawn ~ lchl,
                    "chlorophyll + water mass"   = spawn ~ lchl + water_mass,
                    "chlorophyll + salinity"     = spawn ~ lchl + s80,
                    "chlorophyll + NO3 drawdown" = spawn ~ lchl + no3_drawdown)

ocorrencia <- data.frame()
for (nome in names(formulas_p1)) {
  m <- logistf(formulas_p1[[nome]], data = s, control = controle_firth, plcontrol = controle_firth_pl)
  linha <- data.frame(model     = nome,
                      term      = names(coef(m)),
                      estimate  = round(coef(m), 3),
                      ci_low    = round(m$ci.lower, 3),
                      ci_high   = round(m$ci.upper, 3),
                      p_profile = signif(m$prob, 3),
                      n         = nrow(s),
                      row.names = NULL)
  ocorrencia <- rbind(ocorrencia, linha)
}
write.csv(ocorrencia, "output/cap2a/tables/table_c2a_04_ocorrencia.csv", row.names = FALSE)
print(ocorrencia, row.names = FALSE)


# 4. Parte 2: quantidade de ovos, só entre as estações com desova -------------------
# GLM Gama com ligação log: coeficiente b -> a produção é multiplicada por exp(b)
# a cada unidade da variável. IC por verossimilhança perfilada (confint).
p2 <- s[s$spawn == 1, ]
formulas_p2 <- list("chlorophyll only"          = egg_production ~ lchl,
                    "chlorophyll + water mass"  = egg_production ~ lchl + water_mass,
                    "chlorophyll + salinity"    = egg_production ~ lchl + s80,
                    "chlorophyll + temperature" = egg_production ~ lchl + temp_mean)

quantidade <- data.frame()
for (nome in names(formulas_p2)) {
  m  <- glm(formulas_p2[[nome]], data = p2, family = Gamma(link = "log"),
            control = glm.control(maxit = 100))
  ic <- suppressMessages(confint(m))
  linha <- data.frame(model    = nome,
                      term     = names(coef(m)),
                      estimate = round(coef(m), 3),
                      ci_low   = round(ic[, 1], 3),
                      ci_high  = round(ic[, 2], 3),
                      p_wald   = signif(summary(m)$coefficients[, 4], 3),
                      dev_expl = round(1 - m$deviance / m$null.deviance, 3),   # deviance explicada
                      n        = nrow(p2),
                      row.names = NULL)
  quantidade <- rbind(quantidade, linha)
}
write.csv(quantidade, "output/cap2a/tables/table_c2a_04_quantidade.csv", row.names = FALSE)
print(quantidade, row.names = FALSE)


# 5. Figura, painel a: probabilidade de desova prevista ------------------------------
# Curvas: probabilidade de desovar para cada valor de clorofila, nas duas massas
# d'água. plogis() converte log-chances em probabilidade (0 a 1).
m_firth <- logistf(spawn ~ lchl + water_mass, data = s, control = controle_firth, plcontrol = controle_firth_pl)

valores_chl <- exp(seq(log(min(s$chl_integrated)), log(max(s$chl_integrated)), length.out = 150))
grade <- expand.grid(chl = valores_chl, water_mass = levels(s$water_mass))   # todas as combinações
grade$lchl <- log(grade$chl)
X <- model.matrix(~ lchl + water_mass, grade)
grade$prob <- plogis(as.numeric(X %*% coef(m_firth)))
grade$massa_rotulo <- factor(grade$water_mass, labels = names(cores_massa))

# Cada estação aparece em cima (desovou) ou embaixo (não desovou)
s$massa_rotulo <- factor(s$water_mass, labels = names(cores_massa))
s$y_ponto <- ifelse(s$spawn == 1, 1.04, -0.04)

pa <- ggplot() +
  annotate("rect", xmin = min(s$chl_integrated) * 0.92, xmax = 20, ymin = -Inf, ymax = Inf, fill = "grey93") +
  geom_line(data = grade, aes(x = chl, y = prob, colour = massa_rotulo), linewidth = 0.9) +
  geom_point(data = s, aes(x = chl_integrated, y = y_ponto, colour = massa_rotulo),
             position = position_jitter(height = 0.015, width = 0, seed = SEMENTE), size = 1.6, alpha = 0.85) +
  annotate("text", x = 24, y = 0.3, hjust = 0, size = 2.6,
           label = "12 estações sem desova:\ntodas em Água Polar\ne com chl < 20") +
  scale_x_log10() +
  scale_y_continuous(breaks = c(0, 0.5, 1), labels = c("0\n(não)", "0,5", "1\n(sim)")) +
  scale_colour_manual(values = cores_massa) +
  labs(x = expression("Clorofila a integrada (mg m"^-2*", escala log)"),
       y = "Probabilidade de desova", colour = NULL,
       title = "a) Desova: sim ou não")


# 6. Figura, painel b: quantidade de ovos prevista (estações com desova) --------------
m_gama <- glm(egg_production ~ lchl + water_mass, data = p2, family = Gamma(link = "log"))

valores_chl2 <- exp(seq(log(min(p2$chl_integrated)), log(max(p2$chl_integrated)), length.out = 120))
g2 <- expand.grid(chl = valores_chl2, water_mass = levels(s$water_mass))
g2$lchl <- log(g2$chl)
g2$previsto <- predict(m_gama, g2, type = "response")              # em ovos
g2$massa_rotulo <- factor(g2$water_mass, labels = names(cores_massa))
p2$massa_rotulo <- factor(p2$water_mass, labels = names(cores_massa))

pb <- ggplot() +
  geom_point(data = p2, aes(x = chl_integrated, y = egg_production, colour = massa_rotulo),
             size = 1.8, alpha = 0.85) +
  geom_line(data = g2, aes(x = chl, y = previsto, colour = massa_rotulo), linewidth = 0.9) +
  scale_x_log10() +
  scale_colour_manual(values = cores_massa, guide = "none") +
  labs(x = expression("Clorofila a integrada (mg m"^-2*", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1~dia^-1*")"),
       title = "b) Ovos, só estações com desova")


# 7. Montar, legendar e salvar -----------------------------------------------------
legenda <- paste(
  "a) Regressão logística de Firth, desova (ovos >= 0,1) ~ log(Chl a) + massa d'água (n = 47); pontos no alto = com desova,",
  "embaixo = sem desova; área cinza: chl < 20 mg m-2. b) GLM Gama (ligação log), ovos ~ log(Chl a) + massa d'água,",
  "só estações com desova (n = 35); explica 16% da desviância. Água Polar: média de 0-80 m com T < 0 °C e",
  "S < 34,4 (Hirche et al. 1991). Tabelas: table_c2a_04_*.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

fig <- (pa | pb) +
  plot_layout(guides = "collect") &                       # uma legenda de cores só
  theme(legend.position = "bottom", plot.title = element_text(size = 9.5))
fig <- fig + plot_annotation(title = "A massa d'água decide se as fêmeas desovam; o alimento decide (pouco) quanto",
                             caption = legenda)

ggsave("output/cap2a/figures/fig_c2a_04_spawning_probability.png", fig,
       width = 7.2, height = 4.6, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 04 concluído.\n")
