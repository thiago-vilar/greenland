# =============================================================================
# 02_cada_variavel.R  –  Capítulo 2b, passo 2: cada variável contra os ovos
# -----------------------------------------------------------------------------
# O QUE FAZ : relaciona cada variável explicativa (clorofila, temperatura,
#             gelo), uma de cada vez, com a produção de ovos, nas 48 estações.
# POR QUÊ   : é a primeira análise pedida no desafio. Mostra a direção (sobe ou
#             desce), a força e a significância de cada relação isolada.
# COMO      : duas medidas complementares, sempre com todas as estações:
#   1) Correlação de Spearman (rho): usa só a ORDEM dos valores (postos). Mede
#      se as duas variáveis sobem ou descem juntas, qualquer que seja a forma da
#      relação, e não é dominada por valores extremos. O intervalo de confiança
#      de 95% vem de bootstrap: as 48 estações são sorteadas com reposição
#      N_BOOT vezes e rho é recalculado a cada sorteio.
#   2) Regressão linear simples de log(ovos + c) contra a variável: a inclinação
#      diz quanto o log dos ovos muda por unidade da variável; o R2 diz que
#      fração da variação do log dos ovos a variável explica sozinha; o teste t
#      avalia se a inclinação é diferente de zero.
#   A inclinação em log se lê como efeito multiplicativo: exp(inclinação) é o
#   fator pelo qual a produção de ovos (mediana) é multiplicada por unidade da
#   variável. Para a clorofila (em log), +1 unidade de log = clorofila 2,7 vezes
#   maior.
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap2b/tables/table_c2b_02_cada_variavel.csv
#             output/cap2b/figures/fig_c2b_02_cada_variavel.png
# =============================================================================
source("R/cap2b_setup.R")
d  <- arkv()
cc <- attr(d, "c_log")

# 1. Spearman com IC por bootstrap ---------------------------------------------
spearman_ic <- function(x, y) {
  r <- cor(x, y, method = "spearman")
  set.seed(SEMENTE)
  b <- replicate(N_BOOT, { i <- sample.int(length(x), replace = TRUE)
                           suppressWarnings(cor(x[i], y[i], method = "spearman")) })
  p <- suppressWarnings(cor.test(x, y, method = "spearman", exact = FALSE))$p.value
  c(rho = r, rho_low = quantile(b, 0.025, na.rm = TRUE)[[1]],
    rho_high = quantile(b, 0.975, na.rm = TRUE)[[1]], p_spearman = p)
}

# 2. Tabela: as duas medidas para cada variável ---------------------------------
tab <- do.call(rbind, lapply(names(NOMES), function(v) {
  sp <- spearman_ic(d[[v]], d$egg_production)
  m  <- lm(as.formula(paste("y ~", v)), data = d)
  ci <- confint(m)[v, ]
  data.frame(variable = NAMES_EN[[v]], n = nrow(d),
             rho = round(sp[["rho"]], 2), rho_low = round(sp[["rho_low"]], 2),
             rho_high = round(sp[["rho_high"]], 2), p_spearman = signif(sp[["p_spearman"]], 3),
             slope_log = round(coef(m)[[v]], 3), slope_low = round(ci[[1]], 3), slope_high = round(ci[[2]], 3),
             factor_per_unit = round(exp(coef(m)[[v]]), 2),
             R2 = round(summary(m)$r.squared, 3),
             p_regression = signif(summary(m)$coefficients[v, 4], 3))
}))
salva_tab(tab, "table_c2b_02_cada_variavel")
print(tab, row.names = FALSE)

# 3. Figura: três gráficos de dispersão, um por variável ------------------------
# Eixo y em ovos, mas espaçado em log(ovos + c), a escala da regressão.
# Linha: regressão simples; faixa: intervalo de confiança de 95% da reta.
painel <- function(v, letra) {
  t <- tab[tab$variable == NAMES_EN[[v]], ]
  grade <- data.frame(x = seq(min(d[[v]]), max(d[[v]]), length.out = 200)); names(grade) <- v
  m  <- lm(as.formula(paste("y ~", v)), data = d)
  pr <- predict(m, grade, interval = "confidence")
  grade$fit <- exp(pr[, "fit"]) - cc; grade$lo <- exp(pr[, "lwr"]) - cc; grade$hi <- exp(pr[, "upr"]) - cc
  xv <- if (v == "lchl") d$chl_integrated else d[[v]]
  if (v == "lchl") grade$xplot <- exp(grade$lchl) else grade$xplot <- grade[[v]]
  g <- ggplot() +
    geom_ribbon(data = grade, aes(xplot, ymin = lo, ymax = hi), fill = COR_VAR[[v]], alpha = 0.18) +
    geom_point(data = d, aes(xv, egg_production), shape = 21, size = 2.2, fill = COR_VAR[[v]],
               colour = "grey15", stroke = 0.3, alpha = 0.9) +
    geom_line(data = grade, aes(xplot, fit), colour = COR_VAR[[v]], linewidth = 1) +
    annotate("text", x = min(grade$xplot), y = Inf, hjust = 0, vjust = 1.3, size = 2.7, lineheight = 0.95,
             label = sprintf("rho = %s [%s; %s]\nR² = %s; %s",
                             virgula(t$rho), virgula(t$rho_low), virgula(t$rho_high),
                             virgula(t$R2), fmt_p(t$p_regression))) +
    # eixo y: escala log(ovos + c), com folga em cima para o texto
    scale_y_continuous(trans = scales::trans_new("log_c", function(x) log(x + cc), function(x) exp(x) - cc),
                       breaks = c(0, 0.1, 0.5, 1, 2, 5, 10), labels = c("0", "0,1", "0,5", "1", "2", "5", "10"),
                       expand = expansion(mult = c(0.03, 0.28))) +
    labs(x = ROTULO_X[[v]], y = if (letra == "a") "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹, escala log)" else NULL,
         title = paste0(letra, ") ", NOMES[[v]]))
  if (v == "lchl") g <- g + scale_x_log10()
  g
}
fig <- (painel("lchl", "a") | painel("temp_mean", "b") | painel("ice_cover", "c")) +
  plot_annotation(
    title = "Cada variável explicativa contra a produção de ovos (48 estações)",
    caption = wrap(paste(
      "Cada ponto é uma estação. Linha: regressão linear simples de log(ovos + c) contra a variável; faixa: intervalo de",
      "confiança de 95% da reta. rho: correlação de Spearman entre as ordens dos valores (-1 a +1); entre colchetes, o intervalo de",
      "95% por bootstrap. R²: fração da variação de log(ovos + c) explicada pela variável sozinha. A clorofila tem a relação mais forte;",
      "a temperatura, uma relação positiva mais fraca; o gelo, uma relação negativa fraca e não significativa (p > 0,05).",
      "Tabela: table_c2b_02_cada_variavel.", NOTA_ARKV), 125)) &
  theme(plot.title = element_text(size = 9.5), axis.title = element_text(size = 8.5))
salva_fig(fig, "fig_c2b_02_cada_variavel", height = 4.4)
cat("Passo 02 concluído.\n")
