# =============================================================================
# 05_replica_hk2007.R  –  o modelo de Hirche & Kosobokova (2007) vale em 1988?
# -----------------------------------------------------------------------------
# CONTEXTO : em estações da zona marginal do gelo do Mar da Groenlândia (outro
#   cruzeiro), Hirche & Kosobokova (2007, p. 2736-2737) acharam que a produção
#   de ovos é bem prevista por
#        log(EPR + 1) ~ log(clorofila a) + temperatura
#   com R2 ajustado de 0,48 (n = 46).
# PERGUNTA : o mesmo modelo, ajustado aos dados da ARK V/2, dá um R2 parecido?
#   E ele vale do mesmo jeito no transecto publicado (T4) e nos inéditos (T1-T3)?
#   Se a relação for geral, os coeficientes devem ter o mesmo sinal nos dois grupos.
# COMO : regressão linear comum (lm) em log10, com IC 95% dos coeficientes.
# ENTRA : data/processed/cap2a/tabela_analise.csv
#         data/external/literatura/constantes_literatura.csv
# SAI   : output/cap2a/tables/table_c2a_05_replica_hk2007.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)

literatura <- read.csv("data/external/literatura/constantes_literatura.csv", stringsAsFactors = FALSE)
R2_HK2007  <- literatura$value[literatura$id == "hk2007_adj_r2"]   # 0,48
N_HK2007   <- literatura$value[literatura$id == "hk2007_n"]        # 46


# 1. Ler os dados e criar as variáveis do modelo de 2007 ------------------------------
d <- read.csv("data/processed/cap2a/tabela_analise.csv", stringsAsFactors = FALSE)
d$log_epr <- log10(d$egg_production + 1)
d$log_chl <- log10(d$chl_integrated)


# 2. Ajustar o mesmo modelo em três conjuntos de estações -------------------------------
conjuntos <- list("todas (ARK V/2)"       = d,
                  "T4 (publicado)"        = d[d$data_origin == "published_1991", ],
                  "T1-T3 (inéditos)"      = d[d$data_origin == "unpublished", ])

tabela <- data.frame()
for (nome in names(conjuntos)) {
  x  <- conjuntos[[nome]]
  m  <- lm(log_epr ~ log_chl + temp_mean, data = x)
  sm <- summary(m)
  ic <- confint(m)
  linha <- data.frame(dataset        = nome,
                      n              = nrow(x),
                      r2             = round(sm$r.squared, 3),
                      adj_r2         = round(sm$adj.r.squared, 3),
                      b_log_chl      = round(coef(m)[["log_chl"]], 3),
                      b_log_chl_low  = round(ic["log_chl", 1], 3),
                      b_log_chl_high = round(ic["log_chl", 2], 3),
                      b_temp         = round(coef(m)[["temp_mean"]], 3),
                      b_temp_low     = round(ic["temp_mean", 1], 3),
                      b_temp_high    = round(ic["temp_mean", 2], 3))
  tabela <- rbind(tabela, linha)
}

# Linha de referência: o valor publicado em 2007
referencia <- data.frame(dataset = "Hirche & Kosobokova (2007), outro cruzeiro",
                         n = N_HK2007, r2 = NA, adj_r2 = R2_HK2007,
                         b_log_chl = NA, b_log_chl_low = NA, b_log_chl_high = NA,
                         b_temp = NA, b_temp_low = NA, b_temp_high = NA)
tabela <- rbind(referencia, tabela)
write.csv(tabela, "output/cap2a/tables/table_c2a_05_replica_hk2007.csv", row.names = FALSE)
print(tabela, row.names = FALSE)
cat("Passo 05 concluído.\n")
