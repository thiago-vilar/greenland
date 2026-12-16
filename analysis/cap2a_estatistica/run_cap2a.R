# =============================================================================
# run_cap2a.R  –  Capítulo 2a (análises estatísticas): roda tudo, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio, abra este arquivo e clique em "Source".
# PRÉ-REQUISITO: o Capítulo 1 já rodado (analysis/cap1_descritivo/run_cap1.R),
# porque este capítulo usa os produtos dele em data/processed/.
# O que acontece:
#   1. confere os dados brutos (data/raw/MANIFEST.csv) e os da literatura
#      (data/external/literatura/MANIFEST.csv) pelo MD5;
#   2. confere que os produtos do Capítulo 1 usados aqui existem e são idênticos
#      aos registrados em output/cap1/lineage.csv;
#   3. roda os passos 00 a 10 (métodos em capitulo2-a_estatistica.md, seção 4);
#   4. grava output/cap2a/lineage.csv e output/cap2a/session_info.txt;
#   5. monta a pasta supplement/ (passo 11).
# Tempo: alguns minutos (bootstraps e permutações de 9999 réplicas).
# Para só testar o código, rode antes no Console:  Sys.setenv(GREENLAND_NBOOT = 199)
# =============================================================================

source("R/provenance.R")   # verify_inputs() e write_run_record()


# 1. Conferir os dados brutos e os da literatura --------------------------------
verify_inputs("data/raw/MANIFEST.csv")
verify_inputs("data/external/literatura/MANIFEST.csv")


# 2. Conferir os produtos do Capítulo 1 -------------------------------------------
produtos_cap1 <- c("data/processed/arkv_with_coordinates.csv",
                   "data/processed/ctd_profiles_study_stations.csv",
                   "data/processed/nutrient_profiles_study_stations.csv",
                   "data/processed/nutrients_0_80m.csv")
if (!file.exists("output/cap1/lineage.csv") || !all(file.exists(produtos_cap1))) {
  stop("Rode primeiro o Capítulo 1: analysis/cap1_descritivo/run_cap1.R")
}
linhagem_cap1 <- read.csv("output/cap1/lineage.csv", stringsAsFactors = FALSE)
md5_registrado <- linhagem_cap1$md5[match(produtos_cap1, linhagem_cap1$product)]
md5_agora      <- unname(tools::md5sum(produtos_cap1))
confere        <- !is.na(md5_registrado) & md5_registrado == md5_agora
cat("Produtos do Capítulo 1 conferidos com output/cap1/lineage.csv:", sum(confere), "de", length(confere), "\n")
if (!all(confere)) {
  print(data.frame(arquivo = produtos_cap1, registrado = md5_registrado, encontrado = md5_agora)[!confere, ])
  stop("Produto(s) do Capítulo 1 diferente(s) do registrado. Rode de novo o Capítulo 1.")
}


# 3. Rodar os passos (cada um num ambiente próprio e vazio) -------------------------
inicio <- Sys.time()
pasta  <- "analysis/cap2a_estatistica/"
passos <- c("00_tabela_analise.R",
            "01_auditoria_dados.R",
            "02_modelos_univariados.R",
            "03_modelos_multivariados.R",
            "04_desova_duas_partes.R",
            "05_resposta_alimento.R",
            "06_temperatura_fisiologia.R",
            "07_estrutura_gelo_nutrientes.R",
            "08_sensibilidade.R",
            "09_fase_floracao.R",
            "10_quadro_resumo.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(paste0(pasta, p), local = new.env())
}


# 4. Registro da execução (linhagem: produto -> script -> entradas) -----------------
tab   <- "data/processed/cap2a/tabela_analise.csv"
lit   <- "data/external/literatura/constantes_literatura.csv"
t_dir <- "output/cap2a/tables/"
f_dir <- "output/cap2a/figures/"

linhagem <- data.frame(
  product = c(tab,
              paste0(t_dir, "table_c2a_00_dicionario.csv"),
              paste0(t_dir, "table_c2a_01_resumo.csv"),
              paste0(t_dir, "table_c2a_01_correlacoes.csv"),
              paste0(t_dir, "table_c2a_01_influencia.csv"),
              paste0(t_dir, "table_c2a_01_conferencia_hirche1991.csv"),
              paste0(t_dir, "table_c2a_01_correlacao_transecto.csv"),
              paste0(f_dir, "fig_c2a_01_correlacoes_transecto.png"),
              paste0(t_dir, "table_c2a_02_univariados.csv"),
              paste0(f_dir, "fig_c2a_02_food_response_models.png"),
              paste0(t_dir, "table_c2a_03_comparacao.csv"),
              paste0(t_dir, "table_c2a_03_uma_variavel.csv"),
              paste0(t_dir, "table_c2a_03_shapley.csv"),
              paste0(t_dir, "table_c2a_03_coeficientes.csv"),
              paste0(t_dir, "table_c2a_03_moran.csv"),
              paste0(f_dir, "fig_c2a_03_variable_importance.png"),
              paste0(t_dir, "table_c2a_04_contagem.csv"),
              paste0(t_dir, "table_c2a_04_ocorrencia.csv"),
              paste0(t_dir, "table_c2a_04_quantidade.csv"),
              paste0(f_dir, "fig_c2a_04_spawning_probability.png"),
              paste0(t_dir, "table_c2a_05_saturacao.csv"),
              paste0(f_dir, "fig_c2a_05_food_saturation.png"),
              paste0(t_dir, "table_c2a_06_temperatura.csv"),
              paste0(t_dir, "table_c2a_07_permanova.csv"),
              paste0(t_dir, "table_c2a_07_gelo.csv"),
              paste0(t_dir, "table_c2a_08_sensibilidade.csv"),
              paste0(t_dir, "table_c2a_09_correlacoes_tempo.csv"),
              paste0(t_dir, "table_c2a_09_fase_floracao.csv"),
              paste0(t_dir, "table_c2a_09_producao_primaria_T4.csv"),
              paste0(t_dir, "table_c2a_10_hipoteses.csv"),
              paste0(t_dir, "table_c2a_10_sintese.csv")),
  script = paste0(pasta, c("00_tabela_analise.R", "00_tabela_analise.R",
                           rep("01_auditoria_dados.R", 6),
                           rep("02_modelos_univariados.R", 2),
                           rep("03_modelos_multivariados.R", 6),
                           rep("04_desova_duas_partes.R", 4),
                           rep("05_resposta_alimento.R", 2),
                           "06_temperatura_fisiologia.R",
                           rep("07_estrutura_gelo_nutrientes.R", 2),
                           "08_sensibilidade.R",
                           rep("09_fase_floracao.R", 3),
                           rep("10_quadro_resumo.R", 2))),
  inputs = c(paste("data/processed/arkv_with_coordinates.csv", "data/processed/ctd_profiles_study_stations.csv",
                   "data/processed/nutrient_profiles_study_stations.csv", "data/processed/nutrients_0_80m.csv",
                   "data/external/literatura/hirche1991_tabela2_ARKV2.csv", lit, sep = "; "),
             tab, tab, tab, tab,
             paste(tab, "data/external/literatura/hirche1991_fig7c_leitura.csv", lit, sep = "; "),
             tab, tab,
             tab, tab,
             tab, tab, tab, tab, tab, tab,
             tab, tab, tab, tab,
             paste(tab, lit, sep = "; "), tab,
             paste(tab, lit, sep = "; "),
             tab, tab,
             paste(tab, paste0(t_dir, "table_c2a_01_influencia.csv"), sep = "; "),
             tab, tab, tab,
             "tabelas dos passos 02 a 07", "tabelas dos passos 04, 05 e 09"),
  stringsAsFactors = FALSE)

write_run_record(linhagem, "output/cap2a", "analysis/cap2a_estatistica/run_cap2a.R",
                 c("robustbase", "mgcv", "logistf", "vegan", "ape", "ggplot2", "patchwork"))


# 5. Material suplementar ---------------------------------------------------------
cat("\n================  11_supplement.R  ================\n")
source(paste0(pasta, "11_supplement.R"), local = new.env())

cat("\nCapítulo 2a pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap2a/tables/, figuras em output/cap2a/figures/,\n",
    "material suplementar em supplement/.\n")
