# =============================================================================
# run_all.R  –  roda o projeto inteiro, do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio, abra este arquivo e clique em "Source".
# Leva menos de 1 minuto. Ao final, as 7 figuras estão em output/figures/ e as 3 tabelas em output/tables/.
# =============================================================================
passos <- c("analysis/01_import_check.R",
            "analysis/02_station_coordinates.R",
            "analysis/03_fig1_study_area_map.R",
            "analysis/04_fig2_transect_schematic.R",
            "analysis/05_fig3_variable_maps.R",
            "analysis/06_fig4_along_transects.R",
            "analysis/07_fig5_distributions.R",
            "analysis/08_fig6_relationships.R",
            "analysis/09_fig7_ts_sections.R",
            "analysis/10_check_temperature_layer.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(p, echo = FALSE)
}
cat("\nTudo pronto! Veja as figuras em output/figures/\n")
