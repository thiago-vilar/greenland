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
#   3. roda os passos 00 a 06, 09 a 13 e por último o 07, que junta as
#      hipóteses dos passos anteriores (métodos em capitulo2-a_estatistica.md);
#   4. grava output/cap2a/lineage.csv e output/cap2a/session_info.txt;
#   5. monta a pasta supplement/ (passo 08).
# Tempo: cerca de 2 minutos (9999 réplicas de bootstrap e de permutação nos passos 04 e 09).
# Para só testar o código, rode antes no Console:  Sys.setenv(GREENLAND_NBOOT = 199)
# A versão anterior do capítulo (scripts e resultados) está guardada em
# analysis/_arquivo/cap2a_versao1/ e output/_arquivo/cap2a_versao1/.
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
linhagem_cap1  <- read.csv("output/cap1/lineage.csv", stringsAsFactors = FALSE)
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
            "01_conferencia_dados.R",
            "02_limiar_hirche1991.R",
            "03_desova_validacao.R",
            "04_quantidade_potencial.R",
            "05_replica_hk2007.R",
            "06_sensibilidade.R",
            "09_salinidade_origem.R",
            "10_validacao_1987.R",
            "11_massa_dagua_floracao.R",
            "12_conferencia_nutrientes.R",
            "13_estagios_glacialis_T4.R",
            "07_quadro_hipoteses.R")      # o 07 junta as hipóteses dos passos 02 a 11, por isso vem por último
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(paste0(pasta, p), local = new.env())
}


# 4. Registro da execução (linhagem: produto -> script -> entradas) -----------------
tab   <- "data/processed/cap2a/tabela_analise.csv"
lit   <- "data/external/literatura/constantes_literatura.csv"
t_dir <- "output/cap2a/tables/"
f_dir <- "output/cap2a/figures/"
tab_lit <- paste(tab, lit, sep = "; ")
tab_ctd <- paste(tab, "data/processed/ctd_profiles_study_stations.csv",
                 "data/processed/nutrient_profiles_study_stations.csv", sep = "; ")
p87     <- "data/external/literatura/ark4_1987/"
tab_87  <- paste(tab, "data/processed/ctd_profiles_study_stations.csv",
                 paste0(p87, "hirche1988_egg_production.csv"), paste0(p87, "hirche1988_stations.csv"),
                 paste0(p87, "hirche1988_ctd_ocr.csv"), sep = "; ")
tab_11  <- paste(tab, "data/processed/ctd_profiles_study_stations.csv", sep = "; ")
tab_12  <- paste(tab, "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab",
                 "data/external/literatura/kattner1988_relatorio_nutrientes.csv", sep = "; ")
tab_13  <- paste(tab, "data/external/literatura/hirche1991_fig6_estagios.csv",
                 "data/external/literatura/hirche1991_fig7c_leitura.csv",
                 "data/external/literatura/hirche1991_fig7c_glacialis.csv", sep = "; ")

linhagem <- data.frame(
  product = c(tab,
              paste0(t_dir, "table_c2a_00_dicionario.csv"),
              paste0(t_dir, "table_c2a_01_transectos.csv"),
              paste0(t_dir, "table_c2a_01_conferencia_hirche1991.csv"),
              paste0(t_dir, "table_c2a_01_correlacoes.csv"),
              paste0(t_dir, "table_c2a_02_contagem.csv"),
              paste0(t_dir, "table_c2a_02_regra.csv"),
              paste0(f_dir, "fig_c2a_02_limiar_hirche1991.png"),
              paste0(t_dir, "table_c2a_03_validacao.csv"),
              paste0(t_dir, "table_c2a_03_transferencia.csv"),
              paste0(t_dir, "table_c2a_03_coeficientes.csv"),
              paste0(t_dir, "table_c2a_03_h2.csv"),
              paste0(f_dir, "fig_c2a_03_desova_salinidade.png"),
              paste0(t_dir, "table_c2a_04_fracao_resumo.csv"),
              paste0(t_dir, "table_c2a_04_glm_fracao.csv"),
              paste0(t_dir, "table_c2a_04_h3_tost.csv"),
              paste0(t_dir, "table_c2a_04_holling.csv"),
              paste0(t_dir, "table_c2a_04_holling_tipos.csv"),
              paste0(f_dir, "fig_c2a_04_fracao_potencial.png"),
              paste0(t_dir, "table_c2a_05_replica_hk2007.csv"),
              paste0(t_dir, "table_c2a_06_sensibilidade.csv"),
              paste0(t_dir, "table_c2a_06_moran.csv"),
              paste0(t_dir, "table_c2a_07_hipoteses.csv"),
              paste0(t_dir, "table_c2a_09_tracadores.csv"),
              paste0(t_dir, "table_c2a_09_controles.csv"),
              paste0(t_dir, "table_c2a_09_permutacao.csv"),
              paste0(t_dir, "table_c2a_09_s50.csv"),
              paste0(t_dir, "table_c2a_09_validacao_tracadores.csv"),
              paste0(f_dir, "fig_c2a_09_salinidade_origem.png"),
              paste0(t_dir, "table_c2a_10_estacoes_1987.csv"),
              paste0(t_dir, "table_c2a_10_transferencia.csv"),
              paste0(t_dir, "table_c2a_10_s50_anos.csv"),
              paste0(f_dir, "fig_c2a_10_validacao_1987.png"),
              paste0(t_dir, "table_c2a_11_tracadores.csv"),
              paste0(t_dir, "table_c2a_11_agua_atlantica.csv"),
              paste0(t_dir, "table_c2a_11_definicoes_polar.csv"),
              paste0(t_dir, "table_c2a_11_floracao.csv"),
              paste0(t_dir, "table_c2a_11_salinidade_temperatura.csv"),
              paste0(t_dir, "table_c2a_11_validacao.csv"),
              paste0(f_dir, "fig_c2a_11_massa_dagua.png"),
              paste0(t_dir, "table_c2a_12_nutrientes_resumo.csv"),
              paste0(t_dir, "table_c2a_12_nutrientes_divergencias.csv"),
              paste0(t_dir, "table_c2a_13_estagios_T4.csv"),
              paste0(t_dir, "table_c2a_13_testes.csv"),
              paste0(t_dir, "table_c2a_13_glacialis.csv"),
              paste0(f_dir, "fig_c2a_13_estagios_glacialis.png")),
  script = paste0(pasta, c("00_tabela_analise.R", "00_tabela_analise.R",
                           "01_conferencia_dados.R", "01_conferencia_dados.R", "01_conferencia_dados.R",
                           "02_limiar_hirche1991.R", "02_limiar_hirche1991.R", "02_limiar_hirche1991.R",
                           "03_desova_validacao.R", "03_desova_validacao.R", "03_desova_validacao.R",
                           "03_desova_validacao.R", "03_desova_validacao.R",
                           "04_quantidade_potencial.R", "04_quantidade_potencial.R", "04_quantidade_potencial.R",
                           "04_quantidade_potencial.R", "04_quantidade_potencial.R", "04_quantidade_potencial.R",
                           "05_replica_hk2007.R",
                           "06_sensibilidade.R", "06_sensibilidade.R",
                           "07_quadro_hipoteses.R",
                           "09_salinidade_origem.R", "09_salinidade_origem.R", "09_salinidade_origem.R",
                           "09_salinidade_origem.R", "09_salinidade_origem.R", "09_salinidade_origem.R",
                           "10_validacao_1987.R", "10_validacao_1987.R", "10_validacao_1987.R", "10_validacao_1987.R",
                           "11_massa_dagua_floracao.R", "11_massa_dagua_floracao.R", "11_massa_dagua_floracao.R",
                           "11_massa_dagua_floracao.R", "11_massa_dagua_floracao.R", "11_massa_dagua_floracao.R",
                           "11_massa_dagua_floracao.R",
                           "12_conferencia_nutrientes.R", "12_conferencia_nutrientes.R",
                           "13_estagios_glacialis_T4.R", "13_estagios_glacialis_T4.R",
                           "13_estagios_glacialis_T4.R", "13_estagios_glacialis_T4.R")),
  inputs = c(paste("data/processed/arkv_with_coordinates.csv", "data/processed/ctd_profiles_study_stations.csv",
                   "data/processed/nutrient_profiles_study_stations.csv", "data/processed/nutrients_0_80m.csv",
                   "data/external/literatura/hirche1991_tabela2_ARKV2.csv", lit, sep = "; "),
             tab,                                                                  # 00 dicionário
             tab,                                                                  # 01 transectos
             paste(tab, "data/external/literatura/hirche1991_fig7c_leitura.csv", lit, sep = "; "),
             tab,                                                                  # 01 correlações
             tab_lit, tab_lit, tab_lit,                                            # 02
             tab, tab, tab, tab, tab,                                              # 03
             tab_lit, tab_lit, tab_lit, tab_lit, tab_lit, tab_lit,                 # 04
             tab_lit,                                                              # 05
             tab_lit, tab_lit,                                                     # 06
             "tabelas dos passos 02, 03, 04, 10 e 11",                             # 07
             tab_ctd, tab_ctd, tab_ctd, tab_ctd, tab_ctd, tab_ctd,                 # 09
             tab_87, tab_87, tab_87, tab_87,                                       # 10
             tab_11, tab_11, tab_11, tab_11, tab_11, tab_11, tab_11,               # 11
             tab_12, tab_12,                                                       # 12
             tab_13, tab_13, tab_13, tab_13),                                      # 13
  stringsAsFactors = FALSE)

write_run_record(linhagem, "output/cap2a", "analysis/cap2a_estatistica/run_cap2a.R",
                 c("logistf", "ape", "ggplot2", "patchwork"))


# 5. Material suplementar ---------------------------------------------------------
cat("\n================  08_supplement.R  ================\n")
source(paste0(pasta, "08_supplement.R"), local = new.env())

cat("\nCapítulo 2a pronto em", round(difftime(Sys.time(), inicio, units = "mins"), 1),
    "min. Tabelas em output/cap2a/tables/, figuras em output/cap2a/figures/,\n",
    "material suplementar em supplement/.\n")
