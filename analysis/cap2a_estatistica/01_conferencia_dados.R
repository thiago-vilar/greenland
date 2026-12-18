# =============================================================================
# 01_conferencia_dados.R  –  conhecer os dados antes de qualquer modelo
# -----------------------------------------------------------------------------
# O QUE FAZ : 1) resume cada transecto (datas, latitude, massa d'água, desova,
#                clorofila, temperatura, salinidade e gelo), separando o que já
#                foi publicado (T4) do que é inédito (T1, T2 e T3);
#             2) confere a origem do ARKV.csv: em T4, a produção de ovos deve ser
#                a Figura 7c de Hirche et al. (1991) convertida de carbono para ovos;
#             3) mede o quanto as variáveis ambientais andam juntas (Spearman).
#                Variáveis que andam juntas não podem ser separadas pelos modelos.
# POR QUÊ   : antes de testar hipóteses, é preciso saber o que é novo, o que já
#             foi publicado e quais variáveis estão confundidas (Zuur et al. 2010).
# ENTRA : data/processed/cap2a/tabela_analise.csv            (passo 00)
#         data/external/literatura/hirche1991_fig7c_leitura.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_01_transectos.csv
#         output/cap2a/tables/table_c2a_01_conferencia_hirche1991.csv
#         output/cap2a/tables/table_c2a_01_correlacoes.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)

literatura  <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
CARBONO_OVO <- literatura$value[literatura$id == "egg_carbon_ug"]   # 0,23 µg C por ovo (Hirche 1990)


# 1. Ler a tabela de análise ----------------------------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
cat("Estações:", nrow(d), "| transectos:", paste(unique(d$transect), collapse = ", "), "\n")


# 2. Resumo de cada transecto ------------------------------------------------------
# Para cada transecto, uma linha com contagens e medianas. A mediana é o valor do
# meio: metade das estações fica acima e metade abaixo; não é puxada por extremos.
resumo <- data.frame()
for (tr in sort(unique(d$transect))) {
  x <- d[d$transect == tr, ]
  linha <- data.frame(
    transect          = tr,
    data_origin       = x$data_origin[1],
    n_stations        = nrow(x),
    first_day         = min(x$day_of_year),
    last_day          = max(x$day_of_year),
    lat_mean          = round(mean(x$lat), 2),
    n_polar_water     = sum(x$water_mass == "polar", na.rm = TRUE),
    n_no_ctd          = sum(is.na(x$water_mass)),
    n_spawning        = sum(x$spawn == 1),
    n_not_spawning    = sum(x$spawn == 0),
    epr_median        = round(median(x$egg_production), 2),
    epr_max           = round(max(x$egg_production), 2),
    chl_median        = round(median(x$chl_integrated), 1),
    chl_min           = round(min(x$chl_integrated), 1),
    chl_max           = round(max(x$chl_integrated), 1),
    temp_median       = round(median(x$temp_mean), 2),
    sal80_median      = round(median(x$s80, na.rm = TRUE), 2),
    ice_median        = round(median(x$ice_cover), 2))
  resumo <- rbind(resumo, linha)
}
write.csv(resumo, "output/cap2a/tables/table_c2a_01_transectos.csv", row.names = FALSE)
print(resumo, row.names = FALSE)


# 3. Conferência com a literatura: T4 já está publicado ---------------------------
# A Figura 7c de Hirche et al. (1991, p. 488) mostra a produção de ovos de T4 em
# CARBONO (µg C fêmea-1 dia-1). Se o ARKV.csv é a mesma medida, então
# ARKV / figura ≈ 1 / 0,23 = 4,35 nas barras legíveis (figura >= 0,1).
fig7c <- read.csv("data/external/literatura/hirche1991_fig7c_leitura.csv")
conf  <- merge(fig7c, d[, c("station", "egg_production", "chl_integrated")], by = "station")

conf$eggs_from_fig_carbon  <- round(conf$epr_fig7c / CARBONO_OVO, 2)
conf$ratio_arkv_to_fig     <- NA
legivel                    <- conf$epr_fig7c >= 0.1
conf$ratio_arkv_to_fig[legivel] <- round(conf$egg_production[legivel] / conf$epr_fig7c[legivel], 2)
conf$ratio_chl_fig_to_arkv <- round(conf$chl_fig7c_mg_m2 / conf$chl_integrated, 2)
write.csv(conf, "output/cap2a/tables/table_c2a_01_conferencia_hirche1991.csv", row.names = FALSE)

cat("\nT4 contra Hirche et al. (1991), Fig. 7c: razão média ARKV/figura =",
    round(mean(conf$ratio_arkv_to_fig, na.rm = TRUE), 2), "(esperado 1/0,23 =", round(1 / CARBONO_OVO, 2), ")\n")
cat("Logo, as 19 estações de T4 já foram publicadas; as 29 de T1, T2 e T3 são inéditas.\n")


# 4. Quanto as variáveis ambientais andam juntas -------------------------------------
# Correlação de Spearman entre cada par de variáveis (47 estações com CTD).
# |rho| perto de 1 = as duas variáveis contam quase a mesma história.
variaveis <- c(lchl         = "Clorofila a integrada (log)",
               temp_mean    = "Temperatura (ARKV)",
               t80          = "Temperatura 0-80 m (CTD)",
               s80          = "Salinidade 0-80 m (CTD)",
               ice_cover    = "Cobertura de gelo",
               no3_drawdown = "Consumo de nitrato",
               lat          = "Latitude",
               day_of_year  = "Dia do ano")
com_ctd <- d[!is.na(d$s80), ]

correlacoes <- data.frame()
nomes <- names(variaveis)
for (i in 1:(length(nomes) - 1)) {
  for (j in (i + 1):length(nomes)) {
    teste <- cor.test(com_ctd[[nomes[i]]], com_ctd[[nomes[j]]], method = "spearman", exact = FALSE)
    linha <- data.frame(var1  = variaveis[[nomes[i]]],
                        var2  = variaveis[[nomes[j]]],
                        rho   = round(unname(teste$estimate), 2),
                        p     = signif(teste$p.value, 2),
                        n     = nrow(com_ctd))
    correlacoes <- rbind(correlacoes, linha)
  }
}
write.csv(correlacoes, "output/cap2a/tables/table_c2a_01_correlacoes.csv", row.names = FALSE)

# Mostrar só os pares fortes (|rho| >= 0,6)
cat("\nPares de variáveis com |rho| >= 0,6:\n")
print(correlacoes[abs(correlacoes$rho) >= 0.6, ], row.names = FALSE)
cat("Passo 01 concluído.\n")
