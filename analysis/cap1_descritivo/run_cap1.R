# =============================================================================
# run_cap1.R  –  Capítulo 1 (descritivo): roda tudo do zero, na ordem certa
# -----------------------------------------------------------------------------
# Abra greenland.Rproj no RStudio, abra este arquivo e clique em "Source".
# Leva menos de 1 minuto. O que acontece:
#   1. confere se os dados de entrada são exatamente os registrados em
#      data/raw/MANIFEST.csv (se não forem, a execução para);
#   2. roda os passos 01 a 13, na ordem dos números. Cada passo é um script
#      independente: lê arquivos, calcula e grava arquivos;
#   3. grava output/cap1/lineage.csv (produto, script, entradas, MD5) e
#      output/cap1/session_info.txt (versões do R e dos pacotes).
# O passo 00 (preparo do mapa-base) não está aqui: precisa de internet e só é
# necessário para refazer as camadas de data/raw/basemap/.
# =============================================================================

source("R/provenance.R")   # verify_inputs() e write_run_record()


# 1. Conferir os dados de entrada ----------------------------------------------
verify_inputs("data/raw/MANIFEST.csv")


# 2. Rodar os passos -----------------------------------------------------------
# local = new.env() roda cada script num "ambiente" próprio e vazio: um passo
# não enxerga as variáveis do anterior. Isso garante que cada script funciona
# sozinho, lendo apenas os arquivos de que precisa.
pasta <- "analysis/cap1_descritivo/"
passos <- c("01_import_check.R",
            "02_station_coordinates.R",
            "03_nutrients_by_station.R",
            "04_salinity_by_station.R",
            "05_fig1_study_area_map.R",
            "06_fig2_transect_schematic.R",
            "07_fig3_variable_maps.R",
            "08_fig4_along_transects.R",
            "09_fig5_distributions.R",
            "10_fig6_relationships.R",
            "11_fig7_ts_sections.R",
            "12_check_temperature_layer.R",
            "13_fig8_nutrient_sections.R")
for (p in passos) {
  cat("\n================  ", p, "  ================\n")
  source(paste0(pasta, p), local = new.env())
}


# 3. Registro da execução (linhagem) -------------------------------------------
# Cada linha: o produto, o script que o gera e as entradas que o script lê.
ctd_raw  <- "data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab"
nut_raw  <- "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab"
rota_raw <- "data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab"
rel_raw  <- "data/raw/cruise_report/stations_Spindler1989_annexA2.csv"
geo      <- "data/processed/arkv_with_coordinates.csv"
nut80    <- "data/processed/nutrients_0_80m.csv"
sal80    <- "data/processed/salinity_0_80m.csv"
basemap  <- paste("data/raw/basemap/bathymetry_ETOPO2022_GreenlandSea.gpkg",
                  "data/raw/basemap/glaciers_NaturalEarth_GreenlandSea.gpkg",
                  "Natural Earth countries (R package rnaturalearthdata)", sep = "; ")

linhagem <- data.frame(
  product = c("data/processed/arkv_clean.csv",
              "output/cap1/tables/table1_data_dictionary.csv",
              "output/cap1/tables/table2_summary_by_transect.csv",
              geo,
              "output/cap1/tables/table4_position_check.csv",
              "data/processed/cruise_track.csv",
              nut80,
              "data/processed/nutrient_profiles_study_stations.csv",
              sal80,
              "output/cap1/figures/fig1_study_area_map.png",
              "output/cap1/figures/fig2_transect_schematic.png",
              "output/cap1/figures/fig3_variable_maps.png",
              "output/cap1/figures/fig4_along_transects.png",
              "output/cap1/figures/fig5_distributions.png",
              "output/cap1/figures/fig6_relationships.png",
              "data/processed/ctd_profiles_study_stations.csv",
              "output/cap1/figures/fig7_ts_sections.png",
              "output/cap1/tables/table3_temperature_layer_check.csv",
              "output/cap1/figures/fig8_nutrient_sections.png"),
  script = paste0(pasta, c("01_import_check.R", "01_import_check.R", "01_import_check.R",
                           "02_station_coordinates.R", "02_station_coordinates.R", "02_station_coordinates.R",
                           "03_nutrients_by_station.R", "03_nutrients_by_station.R",
                           "04_salinity_by_station.R",
                           "05_fig1_study_area_map.R", "06_fig2_transect_schematic.R",
                           "07_fig3_variable_maps.R", "08_fig4_along_transects.R",
                           "09_fig5_distributions.R", "10_fig6_relationships.R",
                           "11_fig7_ts_sections.R", "11_fig7_ts_sections.R",
                           "12_check_temperature_layer.R", "13_fig8_nutrient_sections.R")),
  inputs = c("data/raw/ARKV.csv",
             "data/raw/ARKV.csv",
             "data/raw/ARKV.csv",
             paste("data/processed/arkv_clean.csv", rel_raw, paste(ctd_raw, "(header only, check)"),
                   paste(nut_raw, "(header only, check)"), sep = "; "),
             paste(rel_raw, paste(ctd_raw, "(header only)"), paste(nut_raw, "(header only)"), sep = "; "),
             rota_raw,
             paste(nut_raw, geo, sep = "; "),
             paste(nut_raw, geo, sep = "; "),
             paste(ctd_raw, geo, sep = "; "),
             paste(geo, "data/processed/cruise_track.csv", basemap, sep = "; "),
             geo,
             paste(geo, nut80, sal80, basemap, sep = "; "),
             paste(geo, nut80, sal80, sep = "; "),
             geo,
             paste(geo, nut80, sal80, sep = "; "),
             paste(ctd_raw, geo, sep = "; "),
             paste("data/processed/ctd_profiles_study_stations.csv", geo, sep = "; "),
             paste("data/processed/arkv_clean.csv", "data/processed/ctd_profiles_study_stations.csv", sep = "; "),
             paste("data/processed/nutrient_profiles_study_stations.csv", nut80, geo, sep = "; ")),
  stringsAsFactors = FALSE)

write_run_record(linhagem, "output/cap1", "analysis/cap1_descritivo/run_cap1.R",
                 c("ggplot2", "patchwork", "sf", "rnaturalearth", "rnaturalearthdata",
                   "ggspatial", "ragg", "scales"))
cat("GEOS / GDAL / PROJ:", paste(sf::sf_extSoftVersion()[c("GEOS", "GDAL", "proj.4")], collapse = " / "), "\n")

cat("\nCapítulo 1 pronto! Figuras em output/cap1/figures/, tabelas em output/cap1/tables/,",
    "registro da execução em output/cap1/lineage.csv e output/cap1/session_info.txt\n")
