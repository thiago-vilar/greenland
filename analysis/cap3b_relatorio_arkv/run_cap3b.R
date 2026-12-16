# =============================================================================
# run_cap3b.R  –  Capítulo 3b (Relatorio_ARKV): roda do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio e digite no Console:
#     source("analysis/cap3b_relatorio_arkv/run_cap3b.R")
# Usa apenas data/raw/ARKV.csv e as tabelas do Capítulo 2b (que também só usa a
# planilha). Por isso, rode antes analysis/cap2b_arkv/run_cap2b.R.
# Sequência:
#   1. confere o MD5 de data/raw/ARKV.csv e que o Capítulo 2b já foi rodado;
#   2. roda os passos 01 e 02 (texto em Relatório_ARKV.md);
#   3. grava output/cap3b/lineage.csv e output/cap3b/session_info.txt;
#   4. se o Capítulo 2a já tiver sido rodado, refaz a pasta supplement/.
# Tempo: menos de 1 minuto.
# =============================================================================
source("R/provenance.R")

man <- read.csv("data/raw/MANIFEST.csv", stringsAsFactors = FALSE)
reg <- man$md5[man$file == "data/raw/ARKV.csv"]
if (length(reg) != 1 || unname(tools::md5sum("data/raw/ARKV.csv")) != reg)
  stop("data/raw/ARKV.csv ausente ou diferente do registrado em data/raw/MANIFEST.csv")
if (!file.exists("output/cap2b/lineage.csv"))
  stop("Rode antes o Capítulo 2b: source(\"analysis/cap2b_arkv/run_cap2b.R\")")
cat("data/raw/ARKV.csv conferido (MD5) e Capítulo 2b encontrado\n")

inicio <- Sys.time()
for (p in c("analysis/cap3b_relatorio_arkv/01_estacoes.R",
            "analysis/cap3b_relatorio_arkv/02_transectos_correlacoes.R")) {
  cat("\n================  ", p, "  ================\n")
  source(p, echo = FALSE)
}

source("R/provenance.R")
SC <- function(n) paste0("analysis/cap3b_relatorio_arkv/", n)
TB <- function(n) paste0("output/cap3b/tables/", n, ".csv")
FG <- function(n) paste0("output/cap3b/figures/", n, ".png")
RAW <- "data/raw/ARKV.csv"
T2B <- "output/cap2b/tables (table_c2b_02, table_c2b_03_*)"
LINEAGE_CAP3B <- rbind(
  L(TB("table_c3b_01_dados"),        SC("01_estacoes.R"), RAW),
  L(FG("fig_c3b_01_estacoes"),       SC("01_estacoes.R"), RAW),
  L(FG("fig_c3b_02_mapa_calor"),     SC("01_estacoes.R"), RAW),
  L(TB("table_c3b_02_transectos"),   SC("02_transectos_correlacoes.R"), RAW),
  L(TB("table_c3b_03_correlacoes"),  SC("02_transectos_correlacoes.R"), RAW),
  L(TB("table_c3b_04_sintese"),      SC("02_transectos_correlacoes.R"), RAW, T2B),
  L(FG("fig_c3b_03_transectos"),     SC("02_transectos_correlacoes.R"), RAW),
  L(FG("fig_c3b_04_correlacoes"),    SC("02_transectos_correlacoes.R"), RAW))
write_run_record(LINEAGE_CAP3B, "output/cap3b", "analysis/cap3b_relatorio_arkv/run_cap3b.R",
                 c("ggplot2", "patchwork", "scales"))

if (file.exists("output/cap2a/lineage.csv")) {
  cat("\n================  analysis/cap2a_estatistica/11_supplement.R  ================\n")
  source("analysis/cap2a_estatistica/11_supplement.R", echo = FALSE)
}
cat("\nCapítulo 3b pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap3b/tables/, figuras em output/cap3b/figures/.\n")
