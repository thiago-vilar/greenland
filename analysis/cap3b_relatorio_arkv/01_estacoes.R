# =============================================================================
# 01_estacoes.R  –  Capítulo 3b, passo 1: todos os dados, estação por estação
# -----------------------------------------------------------------------------
# O QUE FAZ : mostra as quatro variáveis da planilha em cada uma das 48 estações:
#             (1) tabela completa, com a classificação "desova / sem desova";
#             (2) gráfico de barras estação por estação, separado por transecto;
#             (3) mapa de calor com o valor de cada variável em cada estação.
# POR QUÊ   : o relatório precisa mostrar TODOS os dados da planilha antes de
#             qualquer análise, para que o leitor veja os padrões com os próprios
#             olhos e confira cada valor.
# COMO      : a planilha não tem coordenadas; por isso as estações aparecem pela
#             numeração do navio (ordem de amostragem), agrupadas por transecto.
#             No mapa de calor, a cor é o valor padronizado (escore z: quantos
#             desvios-padrão acima ou abaixo da média de todas as estações), o que
#             põe variáveis de unidades diferentes na mesma escala de cor; o número
#             escrito em cada célula é o valor original.
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap3b/tables/table_c3b_01_dados.csv
#             output/cap3b/figures/fig_c3b_01_estacoes.png
#             output/cap3b/figures/fig_c3b_02_mapa_calor.png
# =============================================================================
source("R/cap3b_setup.R")
d <- arkv()
d$spawning <- ifelse(d$egg_production >= LIMIAR_DESOVA, "yes", "no")

# 1. Tabela completa (colunas em inglês, como todas as tabelas do projeto) ----------------
tab <- d[, c("transect", "station", "egg_production", "chl_integrated", "temp_mean", "ice_cover", "spawning")]
salva_tab3(tab, "table_c3b_01_dados")
cat("Estações sem desova (< 0,1 ovo):", paste(d$station[d$spawning == "no"], collapse = ", "), "\n")

# 2. Figura 1: as quatro variáveis em cada estação -------------------------------------
# Formato "longo": uma linha por estação e variável. Cada linha do painel é uma
# variável (escala própria); cada coluna é um transecto (largura proporcional ao
# número de estações).
longo <- do.call(rbind, lapply(names(VAR4), function(v)
  data.frame(transect = d$transect, station = factor(d$station, levels = d$station),
             variavel = VAR4[[v]], valor = d[[v]])))
longo$variavel <- factor(longo$variavel, levels = VAR4)
sem <- d[d$spawning == "no", ]
sem$variavel <- factor(VAR4[["egg_production"]], levels = VAR4)
sem$station <- factor(sem$station, levels = d$station)
fig1 <- ggplot(longo, aes(station, valor, fill = transect)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(width = 0.75) +
  geom_point(data = sem, aes(station, 0), shape = 4, size = 1.6, colour = "black", inherit.aes = FALSE) +
  facet_grid(variavel ~ transect, scales = "free", space = "free_x", switch = "y") +
  scale_fill_manual(values = COL_TRANSECT, guide = "none") +
  labs(x = "Estação (numeração do navio, em ordem de amostragem)", y = NULL,
       title = "As quatro variáveis da planilha em cada uma das 48 estações") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 6),
        strip.placement = "outside", strip.text.y.left = element_text(angle = 90, size = 8),
        strip.background.y = element_blank(), panel.spacing.x = unit(0.25, "lines"),
        plot.title = element_text(size = 10))
fig1 <- fig1 + labs(caption = wrap(paste(
  "Cada barra é uma estação; as colunas separam os transectos (T1 ~72 °N, 9–10 jun; T2 ~75 °N, 17–20 jun; T3 ~76,5 °N, 21–22 jun;",
  "T4 ~79 °N, 25–29 jun). x: estações sem desova (menos de 0,1 ovo fêmea⁻¹ dia⁻¹). A planilha não tem coordenadas: a posição das",
  "estações no mapa está na Figura 1 do README. Tabela: table_c3b_01_dados.", NOTA_ARKV), 125))
salva_fig3(fig1, "fig_c3b_01_estacoes", height = 8.4)

# 3. Figura 2: mapa de calor estação x variável ---------------------------------------------
z <- do.call(rbind, lapply(names(VAR4), function(v) {
  x <- d[[v]]
  data.frame(transect = d$transect, station = factor(d$station, levels = rev(d$station)),
             variavel = sub("\n.*", "", VAR4[[v]]), z = (x - mean(x)) / sd(x),
             rotulo = if (v == "chl_integrated") formatC(x, format = "f", digits = 1, decimal.mark = ",")
                      else formatC(x, format = "f", digits = 2, decimal.mark = ","))
}))
z$variavel <- factor(z$variavel, levels = sub("\n.*", "", VAR4))
z$zc <- pmax(pmin(z$z, 2.5), -2.5)          # limita a cor a ±2,5 DP para não saturar
fig2 <- ggplot(z, aes(variavel, station, fill = zc)) +
  geom_tile(colour = "white", linewidth = 0.5) +
  geom_text(aes(label = rotulo), size = 2.3) +
  facet_grid(transect ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", limits = c(-2.5, 2.5),
                       name = "Escore z\n(desvios-padrão\nem relação à\nmédia)") +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = "Estação",
       title = "Valores de cada estação: vermelho = acima da média, azul = abaixo") +
  theme(panel.grid = element_blank(), axis.ticks = element_blank(),
        axis.text.y = element_text(size = 6.5), axis.text.x = element_text(size = 8.5),
        strip.placement = "outside", strip.text.y.left = element_text(angle = 0, face = "bold"),
        plot.title = element_text(size = 10))
fig2 <- fig2 + labs(caption = wrap(paste(
  "Número em cada célula: valor medido (ovos fêmea⁻¹ dia⁻¹; mg m⁻²; °C; fração 0–1). Cor: escore z, isto é, a distância do valor",
  "à média das 48 estações em desvios-padrão (limitado a ±2,5). T1 tem a clorofila mais alta; o fim de T3 e de T4 reúne água",
  "fria, pouca clorofila e produção de ovos nula ou quase nula.", NOTA_ARKV), 110))
salva_fig3(fig2, "fig_c3b_02_mapa_calor", height = 10.5)
cat("Passo 01 concluído.\n")
