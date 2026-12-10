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
L <- function(product, script, ...) data.frame(product = product, script = script,
                                             inputs = paste(c(...), collapse = "; "),
                                             stringsAsFactors = FALSE)
RAW_CTD  <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"
RAW_NUT  <- "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab"
RAW_ROTA <- "data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab"
RAW_REL  <- "data/raw/cruise_report/stations_Spindler1989_annexA2.csv"
GEO      <- "data/processed/arkv_with_coordinates.csv"
NUT      <- "data/processed/nutrients_0_80m.csv"
BASE     <- c("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg",
              "data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg",
              "Natural Earth countries (R package rnaturalearthdata)")
LINEAGE <- rbind(
  L("data/processed/arkv_clean.csv",                  "analysis/01_import_check.R", "data/raw/ARKV.csv"),
  L("output/tables/table1_data_dictionary.csv",       "analysis/01_import_check.R", "data/raw/ARKV.csv"),
  L("output/tables/table2_summary_by_transect.csv",   "analysis/01_import_check.R", "data/raw/ARKV.csv"),
  L(GEO, "analysis/02_station_coordinates.R", "data/processed/arkv_clean.csv", RAW_REL,
    paste(RAW_CTD, "(header only, check)"), paste(RAW_NUT, "(header only, check)")),
  L("output/tables/table4_position_check.csv",        "analysis/02_station_coordinates.R",
    RAW_REL, paste(RAW_CTD, "(header only)"), paste(RAW_NUT, "(header only)")),
  L("data/processed/cruise_track.csv",                "analysis/02_station_coordinates.R", RAW_ROTA),
  L(NUT,                                              "analysis/11_nutrients_by_station.R", RAW_NUT, GEO),
  L("data/processed/nutrient_profiles_study_stations.csv", "analysis/11_nutrients_by_station.R", RAW_NUT, GEO),
  L("output/figures/fig1_study_area_map.png",         "analysis/03_fig1_study_area_map.R",
    GEO, "data/processed/cruise_track.csv", BASE),
  L("output/figures/fig2_transect_schematic.png",     "analysis/04_fig2_transect_schematic.R", GEO),
  L("output/figures/fig3_variable_maps.png",          "analysis/05_fig3_variable_maps.R", GEO, NUT, BASE),
  L("output/figures/fig4_along_transects.png",        "analysis/06_fig4_along_transects.R", GEO, NUT),
  L("output/figures/fig5_distributions.png",          "analysis/07_fig5_distributions.R", GEO),
  L("output/figures/fig6_relationships.png",          "analysis/08_fig6_relationships.R", GEO, NUT),
  L("data/processed/ctd_profiles_study_stations.csv", "analysis/09_fig7_ts_sections.R", RAW_CTD, GEO),
  L("output/figures/fig7_ts_sections.png",            "analysis/09_fig7_ts_sections.R",
    "data/processed/ctd_profiles_study_stations.csv", GEO),
  L("output/tables/table3_temperature_layer_check.csv", "analysis/10_check_temperature_layer.R",
    "data/processed/arkv_clean.csv", "data/processed/ctd_profiles_study_stations.csv"),
  L("output/figures/fig8_nutrient_sections.png",      "analysis/12_fig8_nutrient_sections.R",
    "data/processed/nutrient_profiles_study_stations.csv", NUT, GEO)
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
