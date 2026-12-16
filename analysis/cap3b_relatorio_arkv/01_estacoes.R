# =============================================================================
# 01_estacoes.R  –  Capítulo 3b, passo 1: todos os dados, estação por estação
# -----------------------------------------------------------------------------
# O Capítulo 3b é um relatório SÓ com a planilha data/raw/ARKV.csv.
# O QUE FAZ : mostra as quatro variáveis em cada uma das 48 estações:
#             (1) tabela completa, com a classe "desova / sem desova";
#             (2) gráfico de barras estação por estação, separado por transecto;
#             (3) mapa de calor com o valor de cada variável em cada estação.
# POR QUÊ   : o leitor vê TODOS os dados antes de qualquer análise e pode
#             conferir cada valor.
# COMO      : a planilha não tem coordenadas; as estações aparecem pela
#             numeração do navio (ordem de amostragem), por transecto. No mapa
#             de calor, a cor é o escore z (quantos desvios-padrão acima ou
#             abaixo da média), o que põe unidades diferentes na mesma escala;
#             o número em cada célula é o valor original.
# ENTRA     : data/raw/ARKV.csv
# SAI       : output/cap3b/tables/table_c3b_01_dados.csv
#             output/cap3b/figures/fig_c3b_01_estacoes.png
#             output/cap3b/figures/fig_c3b_02_mapa_calor.png
# PACOTES   : ggplot2, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)

dir.create("output/cap3b/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap3b/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))

LIMIAR_DESOVA   <- 0.1   # ovos fêmea-1 dia-1: abaixo disso, "sem desova"
cores_transecto <- c(T1 = "#E69F00", T2 = "#56B4E9", T3 = "#009E73", T4 = "#CC79A7")

# Rótulo de cada variável nas figuras
rotulo <- c(egg_production = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)",
            chl_integrated = "Clorofila a integrada\n(mg m⁻²)",
            temp_mean      = "Temperatura média\n(°C)",
            ice_cover      = "Cobertura de gelo\n(fração 0–1)")

fonte_dados <- paste("Dados: ARKV.csv, 48 estações em 4 transectos, cruzeiro ARK V/2 do RV Polarstern,",
                     "junho de 1988 (H.-J. Hirche, dados não publicados).")


# 1. Ler o ARKV.csv ------------------------------------------------------------
d <- read.csv("data/raw/ARKV.csv", check.names = FALSE)
names(d) <- c("transect", "station", "egg_production", "ice_cover", "chl_integrated", "temp_mean")
d$transect <- factor(paste0("T", d$transect))
d$spawning <- ifelse(d$egg_production >= LIMIAR_DESOVA, "yes", "no")


# 2. Tabela completa (colunas em inglês, como todas as tabelas do projeto) -------
tabela <- d[, c("transect", "station", "egg_production", "chl_integrated", "temp_mean", "ice_cover", "spawning")]
write.csv(tabela, "output/cap3b/tables/table_c3b_01_dados.csv", row.names = FALSE)
cat("Estações sem desova (< 0,1 ovo):", paste(d$station[d$spawning == "no"], collapse = ", "), "\n")


# 3. Formato "longo": uma linha por estação E variável ------------------------------
# O ggplot desenha melhor assim: uma coluna diz qual é a variável, outra o valor.
longo <- data.frame()
for (v in names(rotulo)) {
  pedaco <- data.frame(transect = d$transect,
                       station  = d$station,
                       variavel = rotulo[[v]],
                       valor    = d[[v]])
  longo <- rbind(longo, pedaco)
}
longo$station  <- factor(longo$station, levels = d$station)   # ordem do arquivo
longo$variavel <- factor(longo$variavel, levels = rotulo)

# Estações sem desova: marcadas com "x" no painel de ovos
sem_desova <- d[d$spawning == "no", c("transect", "station")]
sem_desova$station  <- factor(sem_desova$station, levels = d$station)
sem_desova$variavel <- factor(rotulo[["egg_production"]], levels = rotulo)


# 4. Figura 1: barras de cada variável em cada estação --------------------------------
# facet_grid(linhas ~ colunas): cada linha é uma variável (escala própria);
# cada coluna é um transecto (largura proporcional ao número de estações).
legenda1 <- paste(
  "Cada barra é uma estação; as colunas separam os transectos (T1 ~72 °N, 9–10 jun; T2 ~75 °N, 17–20 jun; T3 ~76,5 °N, 21–22 jun;",
  "T4 ~79 °N, 25–29 jun). x: estações sem desova (menos de 0,1 ovo fêmea⁻¹ dia⁻¹). A planilha não tem coordenadas: a posição das",
  "estações no mapa está na Figura 1 do README. Tabela: table_c3b_01_dados.", fonte_dados)
legenda1 <- paste(strwrap(legenda1, width = 125), collapse = "\n")

fig1 <- ggplot(longo, aes(x = station, y = valor, fill = transect)) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.3) +
  geom_col(width = 0.75) +
  geom_point(data = sem_desova, aes(x = station, y = 0), shape = 4, size = 1.6, colour = "black",
             inherit.aes = FALSE) +
  facet_grid(variavel ~ transect, scales = "free", space = "free_x", switch = "y") +
  scale_fill_manual(values = cores_transecto, guide = "none") +
  labs(x = "Estação (numeração do navio, em ordem de amostragem)", y = NULL,
       title = "As quatro variáveis da planilha em cada uma das 48 estações",
       caption = legenda1) +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1, size = 6),
        strip.placement = "outside", strip.text.y.left = element_text(angle = 90, size = 8),
        strip.background.y = element_blank(), panel.spacing.x = unit(0.25, "lines"),
        plot.title = element_text(size = 10))

ggsave("output/cap3b/figures/fig_c3b_01_estacoes.png", fig1,
       width = 7.2, height = 8.4, dpi = 300, device = ragg::agg_png, bg = "white")


# 5. Figura 2: mapa de calor estação x variável ----------------------------------------
# Escore z = (valor - média) / desvio-padrão, calculado com as 48 estações.
calor <- data.frame()
for (v in names(rotulo)) {
  x <- d[[v]]
  casas <- ifelse(v == "chl_integrated", 1, 2)              # clorofila com 1 casa decimal
  pedaco <- data.frame(transect = d$transect,
                       station  = d$station,
                       variavel = sub("\n.*", "", rotulo[[v]]),   # só a 1ª linha do rótulo
                       z        = (x - mean(x)) / sd(x),
                       texto    = formatC(x, format = "f", digits = casas, decimal.mark = ","))
  calor <- rbind(calor, pedaco)
}
calor$station  <- factor(calor$station, levels = rev(d$station))       # primeira estação no topo
calor$variavel <- factor(calor$variavel, levels = sub("\n.*", "", rotulo))
calor$z_cor    <- pmax(pmin(calor$z, 2.5), -2.5)          # limita a cor a ±2,5 DP para não saturar

legenda2 <- paste(
  "Número em cada célula: valor medido (ovos fêmea⁻¹ dia⁻¹; mg m⁻²; °C; fração 0–1). Cor: escore z, isto é, a distância do valor",
  "à média das 48 estações em desvios-padrão (limitado a ±2,5). T1 tem a clorofila mais alta; o fim de T3 e de T4 reúne água",
  "fria, pouca clorofila e produção de ovos nula ou quase nula.", fonte_dados)
legenda2 <- paste(strwrap(legenda2, width = 110), collapse = "\n")

fig2 <- ggplot(calor, aes(x = variavel, y = station, fill = z_cor)) +
  geom_tile(colour = "white", linewidth = 0.5) +
  geom_text(aes(label = texto), size = 2.3) +
  facet_grid(transect ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_fill_gradient2(low = "#2166AC", mid = "#F7F7F7", high = "#B2182B", limits = c(-2.5, 2.5),
                       name = "Escore z\n(desvios-padrão\nem relação à\nmédia)") +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = "Estação",
       title = "Valores de cada estação: vermelho = acima da média, azul = abaixo",
       caption = legenda2) +
  theme(panel.grid = element_blank(), axis.ticks = element_blank(),
        axis.text.y = element_text(size = 6.5), axis.text.x = element_text(size = 8.5),
        strip.placement = "outside", strip.text.y.left = element_text(angle = 0, face = "bold"),
        plot.title = element_text(size = 10))

ggsave("output/cap3b/figures/fig_c3b_02_mapa_calor.png", fig2,
       width = 7.2, height = 10.5, dpi = 300, device = ragg::agg_png, bg = "white")
cat("Passo 01 concluído.\n")
