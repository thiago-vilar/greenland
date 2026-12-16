# =============================================================================
# run_cap1.R  –  Capítulo 1 (descritivo): roda do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio, abra este arquivo e clique em "Source".
# Leva menos de 1 minuto. Sequência:
#   1. confere se os dados de entrada são exatamente os registrados
#      em data/raw/MANIFEST.csv (se não forem, a execução para);
#   2. roda os passos na ordem abaixo (os passos 11, nutrientes, e 13, salinidade,
#      rodam logo depois do 02, porque as figuras 3, 4, 6 e 8 usam o resultado deles);
#   3. grava output/cap1/lineage.csv (produto, script, entradas, MD5) e
#      output/cap1/session_info.txt (versões do R e dos pacotes).
# O passo 00 (preparo do mapa-base) não está aqui: precisa de internet e
# só é necessário para refazer as camadas de data/raw/basemap/.
# =============================================================================
source("R/setup.R")
source("R/provenance.R")

verify_inputs()

passos <- c("analysis/cap1_descritivo/01_import_check.R",
            "analysis/cap1_descritivo/02_station_coordinates.R",
            "analysis/cap1_descritivo/11_nutrients_by_station.R",
            "analysis/cap1_descritivo/13_salinity_by_station.R",
            "analysis/cap1_descritivo/03_fig1_study_area_map.R",
            "analysis/cap1_descritivo/04_fig2_transect_schematic.R",
            "analysis/cap1_descritivo/05_fig3_variable_maps.R",
            "analysis/cap1_descritivo/06_fig4_along_transects.R",
            "analysis/cap1_descritivo/07_fig5_distributions.R",
            "analysis/cap1_descritivo/08_fig6_relationships.R",
            "analysis/cap1_descritivo/09_fig7_ts_sections.R",
            "analysis/cap1_descritivo/10_check_temperature_layer.R",
            "analysis/cap1_descritivo/12_fig8_nutrient_sections.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(p, echo = FALSE)
}

source("R/provenance.R")   # recarrega as funções (os passos podem ter limpado o ambiente)
record_run()
cat("\nCapítulo 1 pronto! Figuras em output/cap1/figures/, tabelas em output/cap1/tables/,",
    "registro da execução em output/cap1/lineage.csv e output/cap1/session_info.txt\n")
