# =============================================================================
# 10_check_temperature_layer.R  –  a que camada de água se refere temp_mean?
# -----------------------------------------------------------------------------
# PROBLEMA : o ARKV.csv traz a "temperatura média da coluna d'água" (temp_mean),
#            mas não diz sobre qual camada (0–50 m? 0–100 m? 0–500 m?) ela foi
#            calculada.
# SOLUÇÃO  : calcular, com os perfis de CTD das mesmas estações, a temperatura
#            média de várias camadas (0–20 m, 0–30 m, … 0–500 m) e ver qual delas
#            mais se aproxima de temp_mean. É uma comparação DESCRITIVA (diferença
#            absoluta média), sem teste estatístico.
# ENTRA : data/processed/arkv_clean.csv
#         data/processed/ctd_profiles_study_stations.csv  (passo 09)
# SAI   : output/cap1/tables/table3_temperature_layer_check.csv
# =============================================================================

source("R/setup.R")

arkv <- read.csv("data/processed/arkv_clean.csv")
ctd  <- read.csv("data/processed/ctd_profiles_study_stations.csv")

camadas <- c(20, 30, 50, 80, 100, 150, 200, 300, 500)   # limite inferior (m)

resultado <- do.call(rbind, lapply(camadas, function(z) {
  # média da temperatura do CTD entre a superfície e z metros, por estação
  media_ctd <- aggregate(temp ~ station, data = ctd[ctd$depth <= z, ], FUN = mean)
  d <- merge(arkv[ , c("station", "temp_mean")], media_ctd, by = "station")
  dif <- abs(d$temp - d$temp_mean)
  data.frame(layer             = paste0("0-", z, " m"),
             n_stations        = nrow(d),
             mean_abs_diff_C   = round(mean(dif), 3),
             median_abs_diff_C = round(median(dif), 3),
             share_within_0.1C = round(mean(dif <= 0.1), 2))
}))

write.csv(resultado, "output/cap1/tables/table3_temperature_layer_check.csv", row.names = FALSE)
print(resultado)

melhor <- resultado$layer[which.min(resultado$mean_abs_diff_C)]
cat("\nCamada com menor diferença média em relação a temp_mean:", melhor, "\n")
cat("Passo 10 concluído: tabela em output/cap1/tables/table3_temperature_layer_check.csv\n")
