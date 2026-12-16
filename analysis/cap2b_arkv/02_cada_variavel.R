# =============================================================================
# 02_cada_variavel.R  –  Capítulo 2b, passo 2: cada variável contra os ovos
# -----------------------------------------------------------------------------
# O QUE FAZ : relaciona cada variável explicativa (clorofila, temperatura, gelo),
#             UMA DE CADA VEZ, com a produção de ovos, nas 48 estações.
# POR QUÊ   : mostra a direção (sobe ou desce), a força e a significância de
#             cada relação isolada. É a primeira análise pedida no desafio.
# COMO      : duas medidas complementares, sempre com todas as estações:
#   1) Correlação de Spearman (rho, -1 a +1): usa só a ORDEM dos valores. Mede
#      se as duas variáveis sobem ou descem juntas, qualquer que seja a forma da
#      relação. O IC de 95% vem de bootstrap: as 48 estações são sorteadas com
#      reposição N_BOOT vezes e rho é recalculado a cada sorteio.
#   2) Regressão linear simples de log(ovos + c) contra a variável:
#      inclinação = quanto o log dos ovos muda por unidade da variável;
#      exp(inclinação) = fator pelo qual a produção de ovos é multiplicada;
#      R² = fração da variação de log(ovos) explicada pela variável sozinha;
#      teste t = a inclinação é diferente de zero?
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap2b/tables/table_c2b_02_cada_variavel.csv
#             output/cap2b/figures/fig_c2b_02_cada_variavel.png
# PACOTES   : ggplot2, patchwork, scales, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)
library(patchwork)

dir.create("output/cap2b/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap2b/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25")))

SEMENTE <- 20261216
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))   # teste rápido: Sys.setenv(GREENLAND_NBOOT = 199)

# Nome de cada variável: inglês (tabela) e português (figura), rótulo do eixo e cor
nome_en <- c(lchl = "Chlorophyll (log)", temp_mean = "Temperature",  ice_cover = "Ice cover")
nome_pt <- c(lchl = "Clorofila (log)",   temp_mean = "Temperatura",  ice_cover = "Cobertura de gelo")
eixo_x  <- c(lchl      = "Clorofila a integrada (mg m⁻², escala log)",
             temp_mean = "Temperatura média da água (°C)",
             ice_cover = "Cobertura de gelo (fração, 0 a 1)")
cor_var <- c(lchl = "#009E73", temp_mean = "#D55E00", ice_cover = "#0072B2")

# Número com vírgula decimal, e valor-p por extenso
virgula <- function(x, casas = 2) formatC(x, format = "f", digits = casas, decimal.mark = ",")
texto_p <- function(p) ifelse(p < 0.001, "p < 0,001", paste0("p = ", virgula(p, 3)))


# 1. Ler o ARKV.csv e criar as variáveis em log --------------------------------
d <- read.csv("data/raw/ARKV.csv", check.names = FALSE)
names(d) <- c("transect", "station", "egg_production", "ice_cover", "chl_integrated", "temp_mean")
d$transect <- factor(paste0("T", d$transect))
cc     <- min(d$egg_production[d$egg_production > 0]) / 2   # constante do log
d$y    <- log(d$egg_production + cc)
d$lchl <- log(d$chl_integrated)


# 2. Tabela: Spearman (com IC por bootstrap) e regressão simples -------------------
tabela <- data.frame()
for (v in names(nome_en)) {
  x <- d[[v]]

  # (a) Spearman e o seu IC por bootstrap
  rho <- cor(x, d$egg_production, method = "spearman")
  set.seed(SEMENTE)
  replicas <- numeric(N_BOOT)
  for (i in 1:N_BOOT) {
    sorteio <- sample.int(length(x), replace = TRUE)
    replicas[i] <- suppressWarnings(cor(x[sorteio], d$egg_production[sorteio], method = "spearman"))
  }
  p_rho <- suppressWarnings(cor.test(x, d$egg_production, method = "spearman", exact = FALSE))$p.value

  # (b) regressão linear simples de log(ovos + c) contra a variável
  m  <- lm(as.formula(paste("y ~", v)), data = d)
  ic <- confint(m)[v, ]

  linha <- data.frame(variable        = nome_en[[v]],
                      n               = nrow(d),
                      rho             = round(rho, 2),
                      rho_low         = round(quantile(replicas, 0.025, na.rm = TRUE)[[1]], 2),
                      rho_high        = round(quantile(replicas, 0.975, na.rm = TRUE)[[1]], 2),
                      p_spearman      = signif(p_rho, 3),
                      slope_log       = round(coef(m)[[v]], 3),
                      slope_low       = round(ic[[1]], 3),
                      slope_high      = round(ic[[2]], 3),
                      factor_per_unit = round(exp(coef(m)[[v]]), 2),
                      R2              = round(summary(m)$r.squared, 3),
                      p_regression    = signif(summary(m)$coefficients[v, 4], 3))
  tabela <- rbind(tabela, linha)
}
write.csv(tabela, "output/cap2b/tables/table_c2b_02_cada_variavel.csv", row.names = FALSE)
print(tabela, row.names = FALSE)


# 3. Figura: um gráfico de dispersão por variável ------------------------------------
# Eixo y em ovos, mas espaçado como log(ovos + c) (a escala da regressão):
# trans_new() cria essa escala a partir da transformação e da sua inversa.
escala_log_c <- scales::trans_new("log_c",
                                  transform = function(x) log(x + cc),
                                  inverse   = function(x) exp(x) - cc)

grafico_variavel <- function(v, letra) {
  linha_tab <- tabela[tabela$variable == nome_en[[v]], ]

  # Reta da regressão e faixa de 95% numa grade de 200 valores de x
  m <- lm(as.formula(paste("y ~", v)), data = d)
  grade <- data.frame(seq(min(d[[v]]), max(d[[v]]), length.out = 200))
  names(grade) <- v
  previsto <- predict(m, grade, interval = "confidence")       # colunas fit, lwr, upr
  grade$reta  <- exp(previsto[, "fit"]) - cc                   # de volta à escala de ovos
  grade$baixo <- exp(previsto[, "lwr"]) - cc
  grade$alto  <- exp(previsto[, "upr"]) - cc

  # Para a clorofila, o eixo x mostra mg m-2 (não o log)
  if (v == "lchl") {
    grade$x_grafico <- exp(grade$lchl)
    x_pontos <- d$chl_integrated
  } else {
    grade$x_grafico <- grade[[v]]
    x_pontos <- d[[v]]
  }
  pontos <- data.frame(x = x_pontos, ovos = d$egg_production)

  texto <- sprintf("rho = %s [%s; %s]\nR² = %s; %s",
                   virgula(linha_tab$rho), virgula(linha_tab$rho_low), virgula(linha_tab$rho_high),
                   virgula(linha_tab$R2), texto_p(linha_tab$p_regression))

  g <- ggplot() +
    geom_ribbon(data = grade, aes(x = x_grafico, ymin = baixo, ymax = alto), fill = cor_var[[v]], alpha = 0.18) +
    geom_point(data = pontos, aes(x = x, y = ovos), shape = 21, size = 2.2, fill = cor_var[[v]],
               colour = "grey15", stroke = 0.3, alpha = 0.9) +
    geom_line(data = grade, aes(x = x_grafico, y = reta), colour = cor_var[[v]], linewidth = 1) +
    annotate("text", x = min(grade$x_grafico), y = Inf, hjust = 0, vjust = 1.3, size = 2.7,
             lineheight = 0.95, label = texto) +
    scale_y_continuous(trans = escala_log_c,
                       breaks = c(0, 0.1, 0.5, 1, 2, 5, 10), labels = c("0", "0,1", "0,5", "1", "2", "5", "10"),
                       expand = expansion(mult = c(0.03, 0.28))) +
    labs(x = eixo_x[[v]], y = NULL, title = paste0(letra, ") ", nome_pt[[v]]))

  if (letra == "a") g <- g + labs(y = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹, escala log)")
  if (v == "lchl")  g <- g + scale_x_log10()
  return(g)
}

ga <- grafico_variavel("lchl",      "a")
gb <- grafico_variavel("temp_mean", "b")
gc <- grafico_variavel("ice_cover", "c")


# 4. Montar, legendar e salvar ------------------------------------------------------
legenda <- paste(
  "Cada ponto é uma estação. Linha: regressão linear simples de log(ovos + c) contra a variável; faixa: intervalo de",
  "confiança de 95% da reta. rho: correlação de Spearman entre as ordens dos valores (-1 a +1); entre colchetes, o intervalo de",
  "95% por bootstrap. R²: fração da variação de log(ovos + c) explicada pela variável sozinha. A clorofila tem a relação mais forte;",
  "a temperatura, uma relação positiva mais fraca; o gelo, uma relação negativa fraca e não significativa (p > 0,05).",
  "Tabela: table_c2b_02_cada_variavel.",
  "Dados: ARKV.csv, 48 estações em 4 transectos, cruzeiro ARK V/2 do RV Polarstern, junho de 1988",
  "(H.-J. Hirche, dados não publicados).")
legenda <- paste(strwrap(legenda, width = 125), collapse = "\n")

fig <- (ga | gb | gc) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
fig <- fig + plot_annotation(title   = "Cada variável explicativa contra a produção de ovos (48 estações)",
                             caption = legenda)

ggsave("output/cap2b/figures/fig_c2b_02_cada_variavel.png", fig,
       width = 7.2, height = 4.4, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 02 concluído.\n")
