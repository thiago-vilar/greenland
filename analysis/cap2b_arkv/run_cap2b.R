# =============================================================================
# run_cap2b.R  –  Capítulo 2b (só ARKV.csv): roda tudo do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio e digite no Console:
#     source("analysis/cap2b_arkv/run_cap2b.R")
# Não depende de nenhum outro capítulo: lê apenas data/raw/ARKV.csv.
# O que acontece:
#   1. confere se data/raw/ARKV.csv é exatamente o registrado (MD5);
#   2. roda os passos 01 a 03 (cada um num ambiente próprio e vazio);
#   3. grava output/cap2b/lineage.csv e output/cap2b/session_info.txt;
#   4. se o Capítulo 2a já tiver sido rodado, refaz a pasta supplement/.
# Tempo: menos de 1 minuto. Para só testar: Sys.setenv(GREENLAND_NBOOT = 199)
# =============================================================================

source("R/provenance.R")   # write_run_record()


# 1. Conferir a única entrada: ARKV.csv -----------------------------------------
manifesto <- read.csv("data/raw/MANIFEST.csv", stringsAsFactors = FALSE)
md5_registrado <- manifesto$md5[manifesto$file == "data/raw/ARKV.csv"]
md5_agora      <- unname(tools::md5sum("data/raw/ARKV.csv"))
if (length(md5_registrado) != 1 || md5_agora != md5_registrado) {
  stop("data/raw/ARKV.csv ausente ou diferente do registrado em data/raw/MANIFEST.csv")
}
cat("data/raw/ARKV.csv conferido com data/raw/MANIFEST.csv (MD5)\n")


# 2. Rodar os passos ---------------------------------------------------------------
inicio <- Sys.time()
pasta  <- "analysis/cap2b_arkv/"
for (p in c("01_descricao.R", "02_cada_variavel.R", "03_modelo_conjunto.R")) {
  cat("\n================  ", p, "  ================\n")
  source(paste0(pasta, p), local = new.env())
}


# 3. Registro da execução ----------------------------------------------------------
t_dir <- "output/cap2b/tables/"
f_dir <- "output/cap2b/figures/"
linhagem <- data.frame(
  product = c(paste0(t_dir, "table_c2b_01_resumo.csv"),
              paste0(f_dir, "fig_c2b_01_distribuicoes.png"),
              paste0(t_dir, "table_c2b_02_cada_variavel.csv"),
              paste0(f_dir, "fig_c2b_02_cada_variavel.png"),
              paste0(t_dir, "table_c2b_03_coeficientes.csv"),
              paste0(t_dir, "table_c2b_03_testes.csv"),
              paste0(t_dir, "table_c2b_03_shapley.csv"),
              paste0(t_dir, "table_c2b_03_sensibilidade_c.csv"),
              paste0(t_dir, "table_c2b_03_hipoteses.csv"),
              paste0(f_dir, "fig_c2b_03_modelo_conjunto.png"),
              paste0(t_dir, "table_c2b_03_interacao.csv"),
              paste0(f_dir, "fig_c2b_04_diagnostico.png"),
              paste0(f_dir, "fig_c2b_05_interacao.png")),
  script = paste0(pasta, c("01_descricao.R", "01_descricao.R",
                           "02_cada_variavel.R", "02_cada_variavel.R",
                           rep("03_modelo_conjunto.R", 9))),
  inputs = "data/raw/ARKV.csv",
  stringsAsFactors = FALSE)
write_run_record(linhagem, "output/cap2b", "analysis/cap2b_arkv/run_cap2b.R",
                 c("ggplot2", "patchwork", "scales"))


# 4. Suplemento (só se o Capítulo 2a já existir) -----------------------------------
if (file.exists("output/cap2a/lineage.csv")) {
  cat("\n================  08_supplement.R  ================\n")
  source("analysis/cap2a_estatistica/08_supplement.R", local = new.env())
}
cat("\nCapítulo 2b pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap2b/tables/, figuras em output/cap2b/figures/.\n")
