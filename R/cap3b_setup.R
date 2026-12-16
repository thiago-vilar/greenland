# =============================================================================
# R/cap3b_setup.R  –  configurações do Capítulo 3b (Relatório_ARKV.md)
# -----------------------------------------------------------------------------
# O Capítulo 3b é um relatório completo SÓ com a planilha data/raw/ARKV.csv.
# Reaproveita a leitura dos dados, as transformações, as cores e as funções de
# formatação do Capítulo 2b (R/cap2b_setup.R) e define as pastas de saída
# próprias: output/cap3b/tables e output/cap3b/figures.
# =============================================================================
source("R/cap2b_setup.R")    # arkv(), NOMES, NAMES_EN, COR_VAR, fmt_p(), virgula()...

DIR_3B_TAB <- "output/cap3b/tables"
DIR_3B_FIG <- "output/cap3b/figures"
for (pasta in c(DIR_3B_TAB, DIR_3B_FIG)) dir.create(pasta, recursive = TRUE, showWarnings = FALSE)

LIMIAR_DESOVA <- 0.1   # ovos fêmea-1 d-1: abaixo disso, a estação conta como "sem desova"

salva_tab3 <- function(x, nome) {
  arquivo <- file.path(DIR_3B_TAB, paste0(nome, ".csv"))
  write.csv(x, arquivo, row.names = FALSE)
  cat("Tabela salva em", arquivo, "\n")
  invisible(arquivo)
}
salva_fig3 <- function(fig, nome, height) {
  arquivo <- file.path(DIR_3B_FIG, paste0(nome, ".", FIG_FORMAT))
  ggsave(arquivo, fig, width = FIG_WIDTH, height = height, dpi = FIG_DPI,
         device = ragg::agg_png, bg = "white")
  cat("Figura salva em", arquivo, "\n")
  invisible(arquivo)
}

# As quatro variáveis da planilha, com rótulo de figura (português)
VAR4 <- c(egg_production = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)",
          chl_integrated = "Clorofila a integrada\n(mg m⁻²)",
          temp_mean      = "Temperatura média\n(°C)",
          ice_cover      = "Cobertura de gelo\n(fração 0–1)")
VAR4_EN <- c(egg_production = "Egg production (eggs female-1 d-1)",
             chl_integrated = "Integrated chlorophyll a (mg m-2)",
             temp_mean      = "Mean temperature (degC)",
             ice_cover      = "Ice cover (fraction 0-1)")
