# =============================================================================
# R/provenance.R  –  rastreabilidade: da fonte ao resultado
# -----------------------------------------------------------------------------
# Funções chamadas por analysis/cap1_descritivo/run_cap1.R e
# analysis/cap2a_estatistica/run_cap2a.R:
#   verify_inputs() – ANTES da análise: confere se cada arquivo de data/raw/
#                     é exatamente o registrado em data/raw/MANIFEST.csv (MD5).
#                     Se algum arquivo foi alterado ou falta, a execução para.
#   record_run()    – DEPOIS da análise: grava
#                     output/cap1/lineage.csv      (cada produto, o script que o gerou,
#                                              as entradas usadas e o MD5 do produto)
#                     output/cap1/session_info.txt (versões do R e dos pacotes)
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
SAL      <- "data/processed/salinity_0_80m.csv"
BASE     <- c("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg",
              "data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg",
              "Natural Earth countries (R package rnaturalearthdata)")
LINEAGE <- rbind(
  L("data/processed/arkv_clean.csv",                  "analysis/cap1_descritivo/01_import_check.R", "data/raw/ARKV.csv"),
  L("output/cap1/tables/table1_data_dictionary.csv",       "analysis/cap1_descritivo/01_import_check.R", "data/raw/ARKV.csv"),
  L("output/cap1/tables/table2_summary_by_transect.csv",   "analysis/cap1_descritivo/01_import_check.R", "data/raw/ARKV.csv"),
  L(GEO, "analysis/cap1_descritivo/02_station_coordinates.R", "data/processed/arkv_clean.csv", RAW_REL,
    paste(RAW_CTD, "(header only, check)"), paste(RAW_NUT, "(header only, check)")),
  L("output/cap1/tables/table4_position_check.csv",        "analysis/cap1_descritivo/02_station_coordinates.R",
    RAW_REL, paste(RAW_CTD, "(header only)"), paste(RAW_NUT, "(header only)")),
  L("data/processed/cruise_track.csv",                "analysis/cap1_descritivo/02_station_coordinates.R", RAW_ROTA),
  L(NUT,                                              "analysis/cap1_descritivo/03_nutrients_by_station.R", RAW_NUT, GEO),
  L("data/processed/nutrient_profiles_study_stations.csv", "analysis/cap1_descritivo/03_nutrients_by_station.R", RAW_NUT, GEO),
  L(SAL,                                              "analysis/cap1_descritivo/04_salinity_by_station.R", RAW_CTD, GEO),
  L("output/cap1/figures/fig1_study_area_map.png",         "analysis/cap1_descritivo/05_fig1_study_area_map.R",
    GEO, "data/processed/cruise_track.csv", BASE),
  L("output/cap1/figures/fig2_transect_schematic.png",     "analysis/cap1_descritivo/06_fig2_transect_schematic.R", GEO),
  L("output/cap1/figures/fig3_variable_maps.png",          "analysis/cap1_descritivo/07_fig3_variable_maps.R", GEO, NUT, SAL, BASE),
  L("output/cap1/figures/fig4_along_transects.png",        "analysis/cap1_descritivo/08_fig4_along_transects.R", GEO, NUT, SAL),
  L("output/cap1/figures/fig5_distributions.png",          "analysis/cap1_descritivo/09_fig5_distributions.R", GEO),
  L("output/cap1/figures/fig6_relationships.png",          "analysis/cap1_descritivo/10_fig6_relationships.R", GEO, NUT, SAL),
  L("data/processed/ctd_profiles_study_stations.csv", "analysis/cap1_descritivo/11_fig7_ts_sections.R", RAW_CTD, GEO),
  L("output/cap1/figures/fig7_ts_sections.png",            "analysis/cap1_descritivo/11_fig7_ts_sections.R",
    "data/processed/ctd_profiles_study_stations.csv", GEO),
  L("output/cap1/tables/table3_temperature_layer_check.csv", "analysis/cap1_descritivo/12_check_temperature_layer.R",
    "data/processed/arkv_clean.csv", "data/processed/ctd_profiles_study_stations.csv"),
  L("output/cap1/figures/fig8_nutrient_sections.png",      "analysis/cap1_descritivo/13_fig8_nutrient_sections.R",
    "data/processed/nutrient_profiles_study_stations.csv", NUT, GEO)
)

verify_inputs <- function(manifest = "data/raw/MANIFEST.csv") {
  # Também serve para data/external/literatura/MANIFEST.csv (Capítulo 2).
  m <- read.csv(manifest, stringsAsFactors = FALSE)
  existe <- file.exists(m$file)
  md5    <- ifelse(existe, unname(tools::md5sum(m$file)), NA)
  ok     <- existe & md5 == m$md5
  cat("Arquivos de entrada conferidos com", manifest, ":", sum(ok), "de", nrow(m), "\n")
  if (!all(ok)) {
    print(data.frame(file = m$file[!ok], esperado = m$md5[!ok], encontrado = md5[!ok]))
    stop("Arquivo(s) de entrada ausente(s) ou diferente(s) do registrado. ",
         "Se a mudança foi intencional, atualize ", manifest, " e documente a nova fonte.")
  }
  invisible(TRUE)
}

# Grava a linhagem (produto, script, entradas, MD5) e as versões do R e dos
# pacotes de um capítulo. Usada pelo Capítulo 1 (record_run) e pelo Capítulo 2.
write_run_record <- function(lin, out_dir, runner, pacotes) {
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
  existe <- file.exists(lin$product)
  lin$md5   <- ifelse(existe, unname(tools::md5sum(lin$product)), NA)
  lin$bytes <- ifelse(existe, file.size(lin$product), NA)
  f_lin <- file.path(out_dir, "lineage.csv"); f_ses <- file.path(out_dir, "session_info.txt")
  write.csv(lin, f_lin, row.names = FALSE)
  versoes <- vapply(pacotes, function(p) as.character(utils::packageVersion(p)), "")
  linhas <- c(
    paste("Registro da execução de", runner),
    paste("Data e hora:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
    paste("R:", R.version.string),
    paste("Sistema:", utils::sessionInfo()$running),
    "",
    "Pacotes principais:",
    paste0("  ", pacotes, " ", versoes),
    "",
    "sessionInfo() completo:",
    utils::capture.output(utils::sessionInfo())
  )
  writeLines(linhas, f_ses)
  cat("Registro gravado:", f_lin, "e", f_ses, "\n")
  cat("Produtos gerados:", sum(existe), "de", nrow(lin), "\n")
  invisible(lin)
}

# Capítulo 1
record_run <- function() {
  lin <- write_run_record(LINEAGE, "output/cap1", "analysis/cap1_descritivo/run_cap1.R",
                          c("ggplot2", "patchwork", "sf", "rnaturalearth", "rnaturalearthdata",
                            "ggspatial", "ragg", "scales"))
  cat("GEOS / GDAL / PROJ:", paste(sf::sf_extSoftVersion()[c("GEOS", "GDAL", "proj.4")],
                                   collapse = " / "), "\n")
  invisible(lin)
}
