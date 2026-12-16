# =============================================================================
# 05_resposta_alimento.R  –  a partir de quanta clorofila a produção satura?
# -----------------------------------------------------------------------------
# O QUE FAZ : ajusta três curvas que saturam (produção de ovos contra clorofila)
#             e calcula, com intervalo de confiança por bootstrap:
#               Emax : produção máxima (ovos fêmea-1 dia-1);
#               C50  : clorofila em que a produção chega a 50% de Emax;
#               C90  : clorofila em que chega a 90% de Emax (quase saturada).
# FÓRMULAS  : Holling III  EPR = Emax Chl²/(K²+Chl²)  ->  C50 = K,      C90 = 3K
#             Michaelis-M. EPR = Emax Chl/(K+Chl)     ->  C50 = K,      C90 = 9K
#             Ivlev        EPR = a (1 - exp(-b Chl))  ->  C50 = ln2/b,  C90 = ln10/b
# AMOSTRAS  : todas as estações (n = 48) e só as que desovaram.
# BOOTSTRAP : sorteia as estações com reposição N_BOOT vezes, reajusta a curva
#             em cada sorteio e pega os percentis 2,5% e 97,5% (IC de 95%).
#             Alguns sorteios não convergem; n_valid diz quantos deram certo.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_05_saturacao.csv
#         output/cap2a/figures/fig_c2a_05_food_saturation.png
# PACOTES: ggplot2, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)

dir.create("output/cap2a/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2a/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

SEMENTE <- 20261210
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)

literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
LIMIAR_HIRCHE <- literatura$value[literatura$id == "spawning_chl_threshold"]   # 20


# 1. Ler os dados --------------------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$E   <- d$egg_production
d$chl <- d$chl_integrated


# 2. Funções: ajustar cada curva e calcular Emax, C50 e C90 ----------------------
ajusta_curva <- function(modelo, dados) {
  if (modelo == "Holling type III") {
    nls(E ~ Em * chl^2 / (K^2 + chl^2), data = dados, start = list(Em = 6, K = 20))
  } else if (modelo == "Michaelis-Menten") {
    nls(E ~ Em * chl / (K + chl), data = dados, start = list(Em = 7, K = 30))
  } else {   # "Ivlev"
    nls(E ~ a * (1 - exp(-b * chl)), data = dados, start = list(a = 6, b = 0.03))
  }
}

pontos_saturacao <- function(modelo, p) {
  if (modelo == "Holling type III") {
    c(Emax = p[["Em"]], C50 = p[["K"]], C90 = 3 * p[["K"]])
  } else if (modelo == "Michaelis-Menten") {
    c(Emax = p[["Em"]], C50 = p[["K"]], C90 = 9 * p[["K"]])
  } else {
    c(Emax = p[["a"]], C50 = log(2) / p[["b"]], C90 = log(10) / p[["b"]])
  }
}


# 3. Estimativa e bootstrap para cada amostra e cada curva ------------------------
amostras <- list("all stations"      = d,
                 "spawning stations" = d[d$spawn == 1, ])
curvas   <- c("Holling type III", "Michaelis-Menten", "Ivlev")

tabela <- data.frame()
for (amostra in names(amostras)) {
  dados <- amostras[[amostra]]
  for (modelo in curvas) {
    estimativa <- pontos_saturacao(modelo, coef(ajusta_curva(modelo, dados)))

    # Bootstrap: uma linha por sorteio, colunas Emax, C50, C90
    replicas <- matrix(NA, nrow = N_BOOT, ncol = 3)
    set.seed(SEMENTE)
    for (i in 1:N_BOOT) {
      sorteio <- dados[sample.int(nrow(dados), nrow(dados), TRUE), ]
      ajuste  <- try(ajusta_curva(modelo, sorteio), silent = TRUE)
      if (!inherits(ajuste, "try-error")) {
        replicas[i, ] <- pontos_saturacao(modelo, coef(ajuste))
      }
    }

    for (j in 1:3) {
      linha <- data.frame(sample   = amostra,
                          model    = modelo,
                          n        = nrow(dados),
                          quantity = names(estimativa)[j],
                          estimate = round(estimativa[[j]], 2),
                          ci_low   = round(quantile(replicas[, j], 0.025, na.rm = TRUE)[[1]], 2),
                          ci_high  = round(quantile(replicas[, j], 0.975, na.rm = TRUE)[[1]], 2),
                          n_valid  = sum(!is.na(replicas[, j])))
      tabela <- rbind(tabela, linha)
    }
  }
}

# Referência da literatura, só nas linhas de C50 e C90
tabela$reference_hirche1991 <- NA
linhas_c <- tabela$quantity %in% c("C50", "C90")
tabela$reference_hirche1991[linhas_c] <-
  paste0("spawning only above ", LIMIAR_HIRCHE, " (unit as printed: ug l-1; see literature README)")

write.csv(tabela, "output/cap2a/tables/table_c2a_05_saturacao.csv", row.names = FALSE)
print(tabela[, 1:8], row.names = FALSE)


# 4. Figura: curva de Holling III com faixa de 95% por bootstrap -------------------
m_holling <- ajusta_curva("Holling type III", d)
K <- coef(m_holling)[["K"]]

# Grade de clorofila e curva prevista em cada ponto
grade <- data.frame(chl = exp(seq(log(min(d$chl)), log(max(d$chl)), length.out = 150)))
grade$previsto <- predict(m_holling, grade)

# Faixa: para cada sorteio, a curva inteira; depois os percentis 2,5% e 97,5%
# em cada ponto da grade. (No máximo 1999 sorteios: suficiente para o desenho.)
n_curvas <- min(N_BOOT, 1999)
bandas <- matrix(NA, nrow = nrow(grade), ncol = n_curvas)
set.seed(SEMENTE)
for (i in 1:n_curvas) {
  sorteio <- d[sample.int(nrow(d), nrow(d), TRUE), ]
  ajuste  <- try(ajusta_curva("Holling type III", sorteio), silent = TRUE)
  if (!inherits(ajuste, "try-error")) {
    bandas[, i] <- predict(ajuste, grade)
  }
}
grade$baixo <- apply(bandas, 1, quantile, 0.025, na.rm = TRUE)    # apply(..., 1, ...) = por linha
grade$alto  <- apply(bandas, 1, quantile, 0.975, na.rm = TRUE)

# Massa d'água de cada estação (para a cor dos pontos)
d$massa <- "Sem CTD (estação 105)"
d$massa[!is.na(d$water_mass) & d$water_mass == "polar"]     <- "Água Polar"
d$massa[!is.na(d$water_mass) & d$water_mass == "nao_polar"] <- "Água não Polar"
d$massa <- factor(d$massa, levels = c("Água não Polar", "Água Polar", "Sem CTD (estação 105)"))

legenda <- paste(
  "Holling tipo III ajustado às 48 estações; faixa cinza: intervalo de 95% da curva por bootstrap.",
  "Linha tracejada: C50 (meia saturação); pontilhada: C90 (90% do máximo); valores e IC em table_c2a_05.",
  "Dados: ARKV.csv (48 estações, 4 transectos), cruzeiro ARK V/2 do RV Polarstern, junho de 1988.")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

fig <- ggplot(d, aes(x = chl, y = E)) +
  geom_ribbon(data = grade, aes(x = chl, ymin = baixo, ymax = alto), inherit.aes = FALSE, fill = "grey85") +
  geom_line(data = grade, aes(x = chl, y = previsto), linewidth = 0.8) +
  geom_vline(xintercept = K,     linetype = 2, colour = "grey40") +
  geom_vline(xintercept = 3 * K, linetype = 3, colour = "grey40") +
  annotate("text", x = K,     y = max(d$E) * 1.08, label = sprintf("C50 = %.0f", K),     hjust = -0.15, size = 3) +
  annotate("text", x = 3 * K, y = max(d$E) * 1.08, label = sprintf("C90 = %.0f", 3 * K), hjust = -0.15, size = 3) +
  geom_point(aes(colour = massa, shape = massa), size = 1.9) +
  scale_x_log10() +
  scale_colour_manual(values = c("Água não Polar" = "#E69F00", "Água Polar" = "#0072B2",
                                 "Sem CTD (estação 105)" = "grey45")) +
  scale_shape_manual(values = c(16, 16, 1)) +
  labs(x = expression("Clorofila a integrada (mg m"^-2*", escala log)"),
       y = expression("Produção de ovos (ovos fêmea"^-1~dia^-1*")"),
       colour = NULL, shape = NULL,
       title = "A produção de ovos satura com a clorofila (Holling tipo III)",
       caption = legenda)

ggsave("output/cap2a/figures/fig_c2a_05_food_saturation.png", fig,
       width = 7.2, height = 4.4, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 05 concluído.\n")
