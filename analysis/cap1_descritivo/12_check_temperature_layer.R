# =============================================================================
# 12_check_temperature_layer.R  –  a que camada de água se refere temp_mean?
# -----------------------------------------------------------------------------
# PROBLEMA : o ARKV.csv traz a "temperatura média da coluna d'água" (temp_mean),
#            mas não diz sobre qual camada (0–50 m? 0–100 m? 0–500 m?) ela foi
#            calculada.
# SOLUÇÃO  : com os perfis de CTD das mesmas estações, calcular a temperatura
#            média de várias camadas (0–20 m, 0–30 m, ... 0–500 m) e ver qual
#            delas mais se aproxima de temp_mean. Comparação DESCRITIVA
#            (diferença absoluta média), sem teste estatístico.
# ENTRA : data/processed/arkv_clean.csv                    (passo 01)
#         data/processed/ctd_profiles_study_stations.csv   (passo 11)
# SAI   : output/cap1/tables/table3_temperature_layer_check.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap1/tables", recursive = TRUE, showWarnings = FALSE)

camadas <- c(20, 30, 50, 80, 100, 150, 200, 300, 500)   # limite inferior de cada camada (m)


# 1. Ler os dados --------------------------------------------------------------
arkv <- read.csv("data/processed/arkv_clean.csv")
ctd  <- read.csv("data/processed/ctd_profiles_study_stations.csv")


# 2. Para cada camada, comparar a média do CTD com temp_mean --------------------
resultado <- data.frame()
for (z in camadas) {
  # média da temperatura do CTD entre a superfície e z metros, em cada estação
  ctd_camada <- ctd[ctd$depth <= z, ]
  media_ctd  <- aggregate(temp ~ station, data = ctd_camada, FUN = mean)

  # juntar com o valor do ARKV.csv da mesma estação
  d <- merge(arkv[, c("station", "temp_mean")], media_ctd, by = "station")

  # diferença absoluta (sem sinal) entre as duas temperaturas, estação a estação
  diferenca <- abs(d$temp - d$temp_mean)

  linha <- data.frame(layer             = paste0("0-", z, " m"),
                      n_stations        = nrow(d),
                      mean_abs_diff_C   = round(mean(diferenca), 3),
                      median_abs_diff_C = round(median(diferenca), 3),
                      share_within_0.1C = round(mean(diferenca <= 0.1), 2))  # fração com dif. <= 0,1 °C
  resultado <- rbind(resultado, linha)
}

write.csv(resultado, "output/cap1/tables/table3_temperature_layer_check.csv", row.names = FALSE)
print(resultado)


# 3. Qual camada ficou mais perto? ---------------------------------------------
melhor <- resultado$layer[which.min(resultado$mean_abs_diff_C)]
cat("\nCamada com menor diferença média em relação a temp_mean:", melhor, "\n")
cat("Passo 12 concluído: tabela em output/cap1/tables/table3_temperature_layer_check.csv\n")
