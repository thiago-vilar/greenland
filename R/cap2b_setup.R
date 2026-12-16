# =============================================================================
# R/cap2b_setup.R  –  configurações comuns aos scripts do Capítulo 2b
# -----------------------------------------------------------------------------
# O Capítulo 2b usa SOMENTE o arquivo data/raw/ARKV.csv: produção de ovos,
# clorofila integrada, cobertura de gelo e temperatura média em 48 estações.
# Nenhum outro dado (posição, salinidade, nutrientes, literatura) entra aqui.
#
# Todo script em analysis/cap2b_arkv/ começa com  source("R/cap2b_setup.R").
# Este arquivo:
#   1. reaproveita o estilo das figuras do Capítulo 1 (R/setup.R);
#   2. define as pastas de saída output/cap2b/tables e output/cap2b/figures;
#   3. define as constantes da análise (constante do log, bootstrap, semente);
#   4. lê o ARKV.csv e cria as variáveis transformadas (função arkv()).
# =============================================================================
source("R/setup.R")          # pacotes de gráfico, cores dos transectos, tema

# 1. Pastas de saída ------------------------------------------------------------
DIR_2B_TAB <- "output/cap2b/tables"
DIR_2B_FIG <- "output/cap2b/figures"
for (pasta in c(DIR_2B_TAB, DIR_2B_FIG)) dir.create(pasta, recursive = TRUE, showWarnings = FALSE)

# 2. Constantes -------------------------------------------------------------------
ALFA    <- 0.05        # nível de significância
SEMENTE <- 20261216    # semente do sorteio: o bootstrap dá sempre o mesmo resultado
# Réplicas do bootstrap. Para só testar o código: Sys.setenv(GREENLAND_NBOOT = 199)
N_BOOT  <- as.integer(Sys.getenv("GREENLAND_NBOOT", "9999"))

# Rodapé das figuras: a fonte dos dados deste capítulo
NOTA_ARKV <- paste(
  "Dados: ARKV.csv, 48 estações em 4 transectos, cruzeiro ARK V/2 do RV Polarstern, junho de 1988",
  "(H.-J. Hirche, dados não publicados). Nenhuma outra fonte de dados é usada neste capítulo.")

# 3. Leitura dos dados -------------------------------------------------------------
# A produção de ovos tem 6 zeros e muitos valores baixos: a distribuição é
# muito assimétrica (poucas estações com muitos ovos). Por isso a análise usa
# log(ovos + c). A constante c é necessária porque log(0) não existe; usamos
# metade do menor valor positivo, o mesmo critério do Capítulo 2a. O passo 03
# mostra que as conclusões não mudam com outros valores de c.
# A clorofila também é muito assimétrica (7 a 211 mg m-2) e entra em log.
arkv <- function() {
  d <- read.csv("data/raw/ARKV.csv", check.names = FALSE)
  names(d) <- c("transect", "station", "egg_production", "ice_cover", "chl_integrated", "temp_mean")
  d$transect <- factor(paste0("T", d$transect))
  c_log <- min(d$egg_production[d$egg_production > 0]) / 2
  d$y    <- log(d$egg_production + c_log)   # resposta transformada
  d$lchl <- log(d$chl_integrated)            # clorofila em log natural
  attr(d, "c_log") <- c_log
  d
}

# Nomes legíveis das variáveis: em português nas figuras (NOMES) e em inglês
# nas tabelas CSV (NAMES_EN), como em todas as tabelas do projeto
NOMES    <- c(lchl = "Clorofila (log)", temp_mean = "Temperatura", ice_cover = "Cobertura de gelo")
NAMES_EN <- c(lchl = "Chlorophyll (log)", temp_mean = "Temperature", ice_cover = "Ice cover")
ROTULO_X <- c(lchl      = "Clorofila a integrada (mg m⁻², escala log)",
              temp_mean = "Temperatura média da água (°C)",
              ice_cover = "Cobertura de gelo (fração, 0 a 1)")
COR_VAR <- c(lchl = "#009E73", temp_mean = "#D55E00", ice_cover = "#0072B2")

# 4. Funções de apoio ----------------------------------------------------------------
salva_tab <- function(x, nome) {
  arquivo <- file.path(DIR_2B_TAB, paste0(nome, ".csv"))
  write.csv(x, arquivo, row.names = FALSE)
  cat("Tabela salva em", arquivo, "\n")
  invisible(arquivo)
}
salva_fig <- function(fig, nome, height) {
  arquivo <- file.path(DIR_2B_FIG, paste0(nome, ".", FIG_FORMAT))
  ggsave(arquivo, fig, width = FIG_WIDTH, height = height, dpi = FIG_DPI,
         device = ragg::agg_png, bg = "white")
  cat("Figura salva em", arquivo, "\n")
  invisible(arquivo)
}

# Eixo y em "ovos", mas espaçado como log(ovos + c): os pontos ficam onde o
# modelo os vê, e o leitor lê o número de ovos diretamente.
escala_ovos <- function(c_log) {
  scale_y_continuous(
    trans  = scales::trans_new("log_c", function(x) log(x + c_log), function(x) exp(x) - c_log),
    breaks = c(0, 0.1, 0.5, 1, 2, 5, 10), labels = c("0", "0,1", "0,5", "1", "2", "5", "10"))
}
# Formata valores-p para leitura
fmt_p <- function(p) ifelse(p < 0.001, "p < 0,001", paste0("p = ", formatC(p, format = "f", digits = 3, decimal.mark = ",")))
virgula <- function(x, d = 2) formatC(x, format = "f", digits = d, decimal.mark = ",")
