# =============================================================================
# R/provenance.R  –  rastreabilidade: da fonte ao resultado
# -----------------------------------------------------------------------------
# Duas funções, chamadas pelo analysis/run_all.R:
#   verify_inputs() – ANTES da análise: confere se cada arquivo de data/raw/
#                     é exatamente o registrado em data/raw/MANIFEST.csv (MD5).
#                     Se algum arquivo foi alterado ou falta, a execução para.
#   record_run()    – DEPOIS da análise: grava
#                     output/lineage.csv      (cada produto, o script que o gerou,
#                                              as entradas usadas e o MD5 do produto)
#                     output/session_info.txt (versões do R e dos pacotes)
# =============================================================================

# Linhagem: qual script gera cada produto, e a partir de quais entradas.
# Entradas de data/raw/ estão descritas (fonte, DOI, licença) em data/raw/MANIFEST.csv.
LINEAGE <- data.frame(
  product = c(
    "data/processed/arkv_clean.csv",
    "output/tables/table1_data_dictionary.csv",
    "output/tables/table2_summary_by_transect.csv",
    "data/processed/arkv_with_coordinates.csv",
    "data/processed/cruise_track.csv",
    "output/figures/fig1_study_area_map.png",
    "output/figures/fig2_transect_schematic.png",
    "output/figures/fig3_variable_maps.png",
    "output/figures/fig4_along_transects.png",
    "output/figures/fig5_distributions.png",
    "output/figures/fig6_relationships.png",
    "data/processed/ctd_profiles_study_stations.csv",
    "output/figures/fig7_ts_sections.png",
    "output/tables/table3_temperature_layer_check.csv"),
  script = c(
    "analysis/01_import_check.R", "analysis/01_import_check.R", "analysis/01_import_check.R",
    "analysis/02_station_coordinates.R", "analysis/02_station_coordinates.R",
    "analysis/03_fig1_study_area_map.R", "analysis/04_fig2_transect_schematic.R",
    "analysis/05_fig3_variable_maps.R", "analysis/06_fig4_along_transects.R",
    "analysis/07_fig5_distributions.R", "analysis/08_fig6_relationships.R",
    "analysis/09_fig7_ts_sections.R", "analysis/09_fig7_ts_sections.R",
    "analysis/10_check_temperature_layer.R"),
  inputs = c(
    "data/raw/ARKV.csv",
    "data/raw/ARKV.csv",
    "data/raw/ARKV.csv",
    paste("data/processed/arkv_clean.csv",
          "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab",
          "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab (header only)",
          "data/raw/cruise_report/station105_Spindler1989_annexA2.csv (check only)", sep = "; "),
    "data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab",
    paste("data/processed/arkv_with_coordinates.csv", "data/processed/cruise_track.csv",
          "data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg",
          "data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg",
          "Natural Earth countries (R package rnaturalearthdata)", sep = "; "),
    "data/processed/arkv_with_coordinates.csv",
    paste("data/processed/arkv_with_coordinates.csv",
          "data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg",
          "data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg",
          "Natural Earth countries (R package rnaturalearthdata)", sep = "; "),
    "data/processed/arkv_with_coordinates.csv",
    "data/processed/arkv_with_coordinates.csv",
    "data/processed/arkv_with_coordinates.csv",
    paste("data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab",
          "data/processed/arkv_with_coordinates.csv", sep = "; "),
    paste("data/processed/ctd_profiles_study_stations.csv",
          "data/processed/arkv_with_coordinates.csv", sep = "; "),
    paste("data/processed/arkv_clean.csv",
          "data/processed/ctd_profiles_study_stations.csv", sep = "; ")),
  stringsAsFactors = FALSE
)

verify_inputs <- function(manifest = "data/raw/MANIFEST.csv") {
  m <- read.csv(manifest, stringsAsFactors = FALSE)
  existe <- file.exists(m$file)
  md5    <- ifelse(existe, unname(tools::md5sum(m$file)), NA)
  ok     <- existe & md5 == m$md5
  cat("Arquivos de entrada conferidos com data/raw/MANIFEST.csv:", sum(ok), "de", nrow(m), "\n")
  if (!all(ok)) {
    print(data.frame(file = m$file[!ok], esperado = m$md5[!ok], encontrado = md5[!ok]))
    stop("Arquivo(s) de entrada ausente(s) ou diferente(s) do registrado. ",
         "Se a mudança foi intencional, atualize data/raw/MANIFEST.csv e documente a nova fonte.")
  }
  invisible(TRUE)
}

record_run <- function() {
  lin <- LINEAGE
  existe <- file.exists(lin$product)
  lin$md5   <- ifelse(existe, unname(tools::md5sum(lin$product)), NA)
  lin$bytes <- ifelse(existe, file.size(lin$product), NA)
  write.csv(lin, "output/lineage.csv", row.names = FALSE)

  pacotes <- c("ggplot2", "patchwork", "sf", "rnaturalearth", "rnaturalearthdata",
               "ggspatial", "ragg", "scales")
  versoes <- vapply(pacotes, function(p) as.character(utils::packageVersion(p)), "")
  linhas <- c(
    "Registro da execução de analysis/run_all.R",
    paste("Data e hora:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    paste("R:", R.version.string),
    paste("Sistema:", utils::sessionInfo()$running),
    paste("GEOS / GDAL / PROJ:", paste(sf::sf_extSoftVersion()[c("GEOS", "GDAL", "proj.4")],
                                       collapse = " / ")),
    "",
    "Pacotes principais:",
    paste0("  ", pacotes, " ", versoes),
    "",
    "sessionInfo() completo:",
    utils::capture.output(utils::sessionInfo())
  )
  writeLines(linhas, "output/session_info.txt")
  cat("Registro gravado: output/lineage.csv e output/session_info.txt\n")
  cat("Produtos gerados:", sum(existe), "de", nrow(lin), "\n")
  invisible(lin)
}
