# =============================================================================
# run_cap2a.R  –  Capítulo 2 (análises estatísticas): roda do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio, abra este arquivo e clique em "Source".
# Pré-requisito: o Capítulo 1 já rodado (analysis/cap1_descritivo/run_cap1.R),
# porque este capítulo usa os produtos dele em data/processed/.
# Este script NÃO roda o Capítulo 1. Sequência:
#   1. confere os dados brutos (data/raw/MANIFEST.csv) e os da literatura
#      (data/external/literatura/MANIFEST.csv) pelo MD5;
#   2. confere que os produtos do Capítulo 1 usados aqui existem e são idênticos
#      aos registrados em output/cap1/lineage.csv;
#   3. roda os passos 00 a 10 (métodos e resultados em capitulo2-a_estatistica.md, seção 4);
#   4. grava output/cap2a/lineage.csv e output/cap2a/session_info.txt;
#   5. monta a pasta supplement/ (passo 11): tabelas, dados e registros de
#      origem, cada arquivo conferido por MD5 e listado em supplement/INDEX.csv.
# Tempo: alguns minutos (bootstraps e permutações de 9999 réplicas).
# Para só testar o código, rode antes: Sys.setenv(GREENLAND_NBOOT = 199)
# =============================================================================
source("R/provenance.R")

verify_inputs("data/raw/MANIFEST.csv")
verify_inputs("data/external/literatura/MANIFEST.csv")

# Produtos do Capítulo 1 usados pelo Capítulo 2
CAP1_USADOS <- c("data/processed/arkv_with_coordinates.csv",
                 "data/processed/ctd_profiles_study_stations.csv",
                 "data/processed/nutrient_profiles_study_stations.csv",
                 "data/processed/nutrients_0_80m.csv")
check_cap1 <- function(lineage = "output/cap1/lineage.csv") {
  if (!file.exists(lineage) || !all(file.exists(CAP1_USADOS)))
    stop("Rode primeiro o Capítulo 1: analysis/cap1_descritivo/run_cap1.R")
  lin <- read.csv(lineage, stringsAsFactors = FALSE)
  reg <- lin$md5[match(CAP1_USADOS, lin$product)]
  agora <- unname(tools::md5sum(CAP1_USADOS))
  ok <- !is.na(reg) & reg == agora
  cat("Produtos do Capítulo 1 conferidos com", lineage, ":", sum(ok), "de", length(ok), "\n")
  if (!all(ok)) {
    print(data.frame(arquivo = CAP1_USADOS, registrado = reg, encontrado = agora)[!ok, ])
    stop("Produto(s) do Capítulo 1 diferente(s) do registrado. Rode de novo o Capítulo 1.")
  }
  invisible(TRUE)
}
check_cap1()

inicio <- Sys.time()
passos <- c("analysis/cap2a_estatistica/00_tabela_analise.R",
            "analysis/cap2a_estatistica/01_auditoria_dados.R",
            "analysis/cap2a_estatistica/02_modelos_univariados.R",
            "analysis/cap2a_estatistica/03_modelos_multivariados.R",
            "analysis/cap2a_estatistica/04_desova_duas_partes.R",
            "analysis/cap2a_estatistica/05_resposta_alimento.R",
            "analysis/cap2a_estatistica/06_temperatura_fisiologia.R",
            "analysis/cap2a_estatistica/07_estrutura_gelo_nutrientes.R",
            "analysis/cap2a_estatistica/08_sensibilidade.R",
            "analysis/cap2a_estatistica/09_fase_floracao.R",
            "analysis/cap2a_estatistica/10_quadro_resumo.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(p, echo = FALSE)
}

source("R/provenance.R")
source("analysis/cap2a_estatistica/lineage_cap2a.R")
write_run_record(LINEAGE_CAP2A, "output/cap2a", "analysis/cap2a_estatistica/run_cap2a.R",
                 c("robustbase", "MASS", "mgcv", "statmod", "tweedie", "logistf",
                   "vegan", "boot", "ape", "ggplot2", "patchwork"))
cat("\n================  analysis/cap2a_estatistica/11_supplement.R  ================\n")
source("analysis/cap2a_estatistica/11_supplement.R", echo = FALSE)
cat("\nCapítulo 2a pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap2a/tables/, figuras em output/cap2a/figures/,\n",
    "material suplementar em supplement/.\n")
