# =============================================================================
# run_cap2b.R  –  Capítulo 2b (só ARKV.csv): roda do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio e digite no Console:
#     source("analysis/cap2b_arkv/run_cap2b.R")
# Não depende de nenhum outro capítulo: lê apenas data/raw/ARKV.csv.
# Sequência:
#   1. confere se data/raw/ARKV.csv é exatamente o registrado (MD5) em
#      data/raw/MANIFEST.csv; se não for, para;
#   2. roda os passos 01 a 03 (métodos e resultados em capitulo2-b_ARKV_estatistica.md);
#   3. grava output/cap2b/lineage.csv (produto, script, entrada, MD5) e
#      output/cap2b/session_info.txt (versões do R e dos pacotes);
#   4. se o Capítulo 2a já tiver sido rodado, refaz a pasta supplement/ para
#      incluir as tabelas deste capítulo.
# Tempo: menos de 1 minuto. Para só testar: Sys.setenv(GREENLAND_NBOOT = 199)
# =============================================================================
source("R/provenance.R")

# 1. Conferir a única entrada: ARKV.csv
man <- read.csv("data/raw/MANIFEST.csv", stringsAsFactors = FALSE)
reg <- man$md5[man$file == "data/raw/ARKV.csv"]
if (length(reg) != 1 || unname(tools::md5sum("data/raw/ARKV.csv")) != reg)
  stop("data/raw/ARKV.csv ausente ou diferente do registrado em data/raw/MANIFEST.csv")
cat("data/raw/ARKV.csv conferido com data/raw/MANIFEST.csv (MD5)\n")

# 2. Passos
inicio <- Sys.time()
passos <- c("analysis/cap2b_arkv/01_descricao.R",
            "analysis/cap2b_arkv/02_cada_variavel.R",
            "analysis/cap2b_arkv/03_modelo_conjunto.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(p, echo = FALSE)
}

# 3. Registro da execução
source("R/provenance.R")
SC <- function(n) paste0("analysis/cap2b_arkv/", n)
TB <- function(n) paste0("output/cap2b/tables/", n, ".csv")
FG <- function(n) paste0("output/cap2b/figures/", n, ".png")
RAW <- "data/raw/ARKV.csv"
LINEAGE_CAP2B <- rbind(
  L(TB("table_c2b_01_resumo"),           SC("01_descricao.R"), RAW),
  L(FG("fig_c2b_01_distribuicoes"),      SC("01_descricao.R"), RAW),
  L(TB("table_c2b_02_cada_variavel"),    SC("02_cada_variavel.R"), RAW),
  L(FG("fig_c2b_02_cada_variavel"),      SC("02_cada_variavel.R"), RAW),
  L(TB("table_c2b_03_coeficientes"),     SC("03_modelo_conjunto.R"), RAW),
  L(TB("table_c2b_03_testes"),           SC("03_modelo_conjunto.R"), RAW),
  L(TB("table_c2b_03_shapley"),          SC("03_modelo_conjunto.R"), RAW),
  L(TB("table_c2b_03_sensibilidade_c"),  SC("03_modelo_conjunto.R"), RAW),
  L(TB("table_c2b_03_hipoteses"),        SC("03_modelo_conjunto.R"), RAW),
  L(FG("fig_c2b_03_modelo_conjunto"),    SC("03_modelo_conjunto.R"), RAW),
  L(TB("table_c2b_03_interacao"),        SC("03_modelo_conjunto.R"), RAW),
  L(FG("fig_c2b_04_diagnostico"),        SC("03_modelo_conjunto.R"), RAW),
  L(FG("fig_c2b_05_interacao"),          SC("03_modelo_conjunto.R"), RAW))
write_run_record(LINEAGE_CAP2B, "output/cap2b", "analysis/cap2b_arkv/run_cap2b.R",
                 c("ggplot2", "patchwork", "scales"))

# 4. Suplemento (só se o Capítulo 2a já existir)
if (file.exists("output/cap2a/lineage.csv")) {
  cat("\n================  analysis/cap2a_estatistica/11_supplement.R  ================\n")
  source("analysis/cap2a_estatistica/11_supplement.R", echo = FALSE)
}
cat("\nCapítulo 2b pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap2b/tables/, figuras em output/cap2b/figures/.\n")
