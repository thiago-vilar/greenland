# =============================================================================
# lineage_cap2a.R  –  linhagem do Capítulo 2: produto -> script -> entradas
# -----------------------------------------------------------------------------
# Lido por run_cap2a.R no final, para gravar output/cap2a/lineage.csv com o MD5
# de cada produto. Entradas de data/raw/ e data/external/literatura/ estão
# descritas (fonte, DOI, página) nos respectivos MANIFEST.csv.
# =============================================================================
SC <- function(n) paste0("analysis/cap2a_estatistica/", n)
TB <- function(n) paste0("output/cap2a/tables/", n, ".csv")
FG <- function(n) paste0("output/cap2a/figures/", n, ".png")
TAB  <- "data/processed/cap2a/tabela_analise.csv"
LITC <- "data/external/literatura/constantes_literatura.csv"
LINEAGE_CAP2A <- rbind(
  L(TAB, SC("00_tabela_analise.R"), "data/processed/arkv_with_coordinates.csv",
    "data/processed/ctd_profiles_study_stations.csv", "data/processed/nutrient_profiles_study_stations.csv",
    "data/processed/nutrients_0_80m.csv", "data/external/literatura/hirche1991_tabela2_ARKV2.csv", LITC),
  L(TB("table_c2a_00_dicionario"), SC("00_tabela_analise.R"), TAB),
  L(TB("table_c2a_01_resumo"),       SC("01_auditoria_dados.R"), TAB),
  L(TB("table_c2a_01_correlacoes"),  SC("01_auditoria_dados.R"), TAB),
  L(TB("table_c2a_01_influencia"),   SC("01_auditoria_dados.R"), TAB),
  L(TB("table_c2a_01_conferencia_hirche1991"), SC("01_auditoria_dados.R"), TAB,
    "data/external/literatura/hirche1991_fig7c_leitura.csv", LITC),
  L(TB("table_c2a_01_correlacao_transecto"), SC("01_auditoria_dados.R"), TAB),
  L(FG("fig_c2a_01_correlacoes_transecto"),   SC("01_auditoria_dados.R"), TAB),
  L(TB("table_c2a_02_univariados"),  SC("02_modelos_univariados.R"), TAB),
  L(FG("fig_c2a_02_food_response_models"), SC("02_modelos_univariados.R"), TAB),
  L(TB("table_c2a_03_comparacao"),   SC("03_modelos_multivariados.R"), TAB),
  L(TB("table_c2a_03_uma_variavel"), SC("03_modelos_multivariados.R"), TAB),
  L(TB("table_c2a_03_shapley"),      SC("03_modelos_multivariados.R"), TAB),
  L(TB("table_c2a_03_coeficientes"), SC("03_modelos_multivariados.R"), TAB),
  L(TB("table_c2a_03_moran"),        SC("03_modelos_multivariados.R"), TAB),
  L(FG("fig_c2a_03_variable_importance"), SC("03_modelos_multivariados.R"), TAB),
  L(TB("table_c2a_04_contagem"),     SC("04_desova_duas_partes.R"), TAB),
  L(TB("table_c2a_04_ocorrencia"),   SC("04_desova_duas_partes.R"), TAB),
  L(TB("table_c2a_04_quantidade"),   SC("04_desova_duas_partes.R"), TAB),
  L(FG("fig_c2a_04_spawning_probability"), SC("04_desova_duas_partes.R"), TAB),
  L(TB("table_c2a_05_saturacao"),    SC("05_resposta_alimento.R"), TAB, LITC),
  L(FG("fig_c2a_05_food_saturation"), SC("05_resposta_alimento.R"), TAB),
  L(TB("table_c2a_06_temperatura"),  SC("06_temperatura_fisiologia.R"), TAB, LITC),
  L(TB("table_c2a_07_permanova"),    SC("07_estrutura_gelo_nutrientes.R"), TAB),
  L(TB("table_c2a_07_gelo"),         SC("07_estrutura_gelo_nutrientes.R"), TAB),
  L(TB("table_c2a_08_sensibilidade"), SC("08_sensibilidade.R"), TAB, TB("table_c2a_01_influencia")),
  L(TB("table_c2a_09_correlacoes_tempo"),    SC("09_fase_floracao.R"), TAB),
  L(TB("table_c2a_09_fase_floracao"),        SC("09_fase_floracao.R"), TAB),
  L(TB("table_c2a_09_producao_primaria_T4"), SC("09_fase_floracao.R"), TAB),
  L(TB("table_c2a_10_hipoteses"),    SC("10_quadro_resumo.R"), "tabelas dos passos 02 a 07"),
  L(TB("table_c2a_10_sintese"),      SC("10_quadro_resumo.R"), "tabelas dos passos 04, 05 e 09")
)
