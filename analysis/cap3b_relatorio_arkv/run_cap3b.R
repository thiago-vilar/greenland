# =============================================================================
# run_cap3b.R  –  Capítulo 3b (Relatório_ARKV): roda tudo do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio e digite no Console:
#     source("analysis/cap3b_relatorio_arkv/run_cap3b.R")
# Usa apenas data/raw/ARKV.csv e as tabelas do Capítulo 2b (que também só usa a
# planilha). Por isso, rode antes analysis/cap2b_arkv/run_cap2b.R.
# O que acontece:
#   1. confere o MD5 de data/raw/ARKV.csv e que o Capítulo 2b já foi rodado;
#   2. roda os passos 01 e 02 (texto em Relatório_ARKV.md);
#   3. grava output/cap3b/lineage.csv e output/cap3b/session_info.txt;
#   4. se o Capítulo 2a já tiver sido rodado, refaz a pasta supplement/.
# Tempo: menos de 1 minuto.
# =============================================================================

source("R/provenance.R")   # write_run_record()


# 1. Conferências -------------------------------------------------------------
manifesto <- read.csv("data/raw/MANIFEST.csv", stringsAsFactors = FALSE)
md5_registrado <- manifesto$md5[manifesto$file == "data/raw/ARKV.csv"]
md5_agora      <- unname(tools::md5sum("data/raw/ARKV.csv"))
if (length(md5_registrado) != 1 || md5_agora != md5_registrado) {
  stop("data/raw/ARKV.csv ausente ou diferente do registrado em data/raw/MANIFEST.csv")
}
if (!file.exists("output/cap2b/lineage.csv")) {
  stop("Rode antes o Capítulo 2b: source(\"analysis/cap2b_arkv/run_cap2b.R\")")
}
cat("data/raw/ARKV.csv conferido (MD5) e Capítulo 2b encontrado\n")


# 2. Rodar os passos ---------------------------------------------------------------
inicio <- Sys.time()
pasta  <- "analysis/cap3b_relatorio_arkv/"
for (p in c("01_estacoes.R", "02_transectos_correlacoes.R")) {
  cat("\n================  ", p, "  ================\n")
  source(paste0(pasta, p), local = new.env())
}


# 3. Registro da execução ----------------------------------------------------------
t_dir <- "output/cap3b/tables/"
f_dir <- "output/cap3b/figures/"
raw   <- "data/raw/ARKV.csv"
linhagem <- data.frame(
  product = c(paste0(t_dir, "table_c3b_01_dados.csv"),
              paste0(f_dir, "fig_c3b_01_estacoes.png"),
              paste0(f_dir, "fig_c3b_02_mapa_calor.png"),
              paste0(t_dir, "table_c3b_02_transectos.csv"),
              paste0(t_dir, "table_c3b_03_correlacoes.csv"),
              paste0(t_dir, "table_c3b_04_sintese.csv"),
              paste0(f_dir, "fig_c3b_03_transectos.png"),
              paste0(f_dir, "fig_c3b_04_correlacoes.png")),
  script = paste0(pasta, c(rep("01_estacoes.R", 3), rep("02_transectos_correlacoes.R", 5))),
  inputs = c(raw, raw, raw, raw, raw,
             paste(raw, "output/cap2b/tables (table_c2b_02, table_c2b_03_*)", sep = "; "),
             raw, raw),
  stringsAsFactors = FALSE)
write_run_record(linhagem, "output/cap3b", "analysis/cap3b_relatorio_arkv/run_cap3b.R",
                 c("ggplot2", "patchwork", "scales"))


# 4. Suplemento (só se o Capítulo 2a já existir) -----------------------------------
if (file.exists("output/cap2a/lineage.csv")) {
  cat("\n================  08_supplement.R  ================\n")
  source("analysis/cap2a_estatistica/08_supplement.R", local = new.env())
}
cat("\nCapítulo 3b pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap3b/tables/, figuras em output/cap3b/figures/.\n")
