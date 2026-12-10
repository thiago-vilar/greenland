# =============================================================================
# run_all.R  –  roda o projeto inteiro, do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio, abra este arquivo e clique em "Source".
# Leva menos de 1 minuto. Sequência:
#   1. confere se os dados de entrada são exatamente os registrados
#      em data/raw/MANIFEST.csv (se não forem, a execução para);
#   2. roda os passos na ordem abaixo (o passo 11, nutrientes, roda logo depois
#      do 02, porque as figuras 3, 4, 6 e 8 usam o resultado dele);
#   3. grava output/lineage.csv (produto, script, entradas, MD5) e
#      output/session_info.txt (versões do R e dos pacotes).
# O passo 00 (preparo do mapa-base) não está aqui: precisa de internet e
# só é necessário para refazer as camadas de data/raw/basemap/.
# =============================================================================
source("R/setup.R")
source("R/provenance.R")

verify_inputs()

passos <- c("analysis/01_import_check.R",
            "analysis/02_station_coordinates.R",
            "analysis/11_nutrients_by_station.R",
            "analysis/03_fig1_study_area_map.R",
            "analysis/04_fig2_transect_schematic.R",
            "analysis/05_fig3_variable_maps.R",
            "analysis/06_fig4_along_transects.R",
            "analysis/07_fig5_distributions.R",
            "analysis/08_fig6_relationships.R",
            "analysis/09_fig7_ts_sections.R",
            "analysis/10_check_temperature_layer.R",
            "analysis/12_fig8_nutrient_sections.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(p, echo = FALSE)
}

source("R/provenance.R")   # recarrega as funções (os passos podem ter limpado o ambiente)
record_run()
cat("\nTudo pronto! Figuras em output/figures/, tabelas em output/tables/,",
    "registro da execução em output/lineage.csv e output/session_info.txt\n")
