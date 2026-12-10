# =============================================================================
# 01_import_check.R  –  ler e conferir os dados de produção de ovos
# -----------------------------------------------------------------------------
# PERGUNTA DESTE PASSO: os dados estão completos e fazem sentido?
# ENTRA : data/raw/ARKV.csv
# SAI   : data/processed/arkv_clean.csv
#         output/cap1/tables/table1_data_dictionary.csv
#         output/cap1/tables/table2_summary_by_transect.csv
# COMO RODAR: abra o projeto greenland.Rproj e clique em "Source".
# =============================================================================

source("R/setup.R")

# 1. Ler o arquivo -------------------------------------------------------------
# check.names = FALSE mantém os nomes originais ("eggs fem day"), com espaço.
arkv <- read.csv("data/raw/ARKV.csv", check.names = FALSE)

cat("Linhas x colunas:", dim(arkv), "\n")   # esperado: 48 x 6
str(arkv)                                    # tipo de cada coluna

# 2. Nomes simples, sem espaços ------------------------------------------------
# Nomes com espaço obrigam a usar `crases` no código; nomes curtos evitam erro.
names(arkv) <- c("transect", "station", "egg_production",
                 "ice_cover", "chl_integrated", "temp_mean")

# O transecto é uma CATEGORIA (1, 2, 3, 4), não um número para fazer conta.
arkv$transect <- factor(paste0("T", arkv$transect), levels = c("T1", "T2", "T3", "T4"))

# 3. Conferências de qualidade ---------------------------------------------------
# stopifnot() pára o script com erro se alguma condição for FALSA.
stopifnot(
  nrow(arkv) == 48,                          # 48 estações
  !anyNA(arkv),                              # nenhuma célula vazia
  !anyDuplicated(arkv$station),              # nenhuma estação repetida
  all(arkv$ice_cover >= 0 & arkv$ice_cover <= 1),  # gelo é uma fração (0–1)
  all(arkv$chl_integrated > 0),              # clorofila sempre positiva
  all(arkv$egg_production >= 0)              # não existe produção negativa
)
cat("Estações por transecto:\n"); print(table(arkv$transect))      # 10, 11, 8, 19
cat("Estações com produção de ovos = 0:", sum(arkv$egg_production == 0), "\n")

# 4. Salvar a tabela limpa ------------------------------------------------------
write.csv(arkv, "data/processed/arkv_clean.csv", row.names = FALSE)

# 5. Dicionário de dados (o que é cada coluna) ---------------------------------
dicionario <- data.frame(
  column      = names(arkv),
  original    = c("Transect", "Station", "eggs fem day", "ice cover", "chl int", "Tmean"),
  description = c("Hydrobiological transect (T1 southernmost, T4 northernmost)",
                  "Polarstern station number (PS13/xxx)",
                  "Egg production rate of Calanus finmarchicus females",
                  "Fraction of the sea surface covered by ice",
                  "Chlorophyll a integrated over the water column",
                  "Mean water-column temperature"),
  unit        = c("–", "–", "eggs female-1 day-1", "0–1", "mg m-2", "°C"),
  role        = c("grouping", "identifier", "response", "explanatory",
                  "explanatory", "explanatory")
)
write.csv(dicionario, "output/cap1/tables/table1_data_dictionary.csv", row.names = FALSE)

# 6. Resumo por transecto (estatística DESCRITIVA, sem testes) ---------------------
# aggregate() aplica uma função (aqui, mediana, mínimo e máximo) a cada transecto.
formula_vars <- cbind(egg_production, ice_cover, chl_integrated, temp_mean) ~ transect
mediana <- aggregate(formula_vars, data = arkv, FUN = median)
minimo  <- aggregate(formula_vars, data = arkv, FUN = min)
maximo  <- aggregate(formula_vars, data = arkv, FUN = max)

# Junta as três tabelas lado a lado; os sufixos dizem de qual estatística é cada coluna.
names(mediana)[-1] <- paste0(names(mediana)[-1], "_median")
names(minimo)[-1]  <- paste0(names(minimo)[-1],  "_min")
names(maximo)[-1]  <- paste0(names(maximo)[-1],  "_max")
resumo <- cbind(n = as.vector(table(arkv$transect)), mediana, minimo[-1], maximo[-1])
resumo <- resumo[ , c("transect", "n", sort(names(resumo)[-(1:2)]))]
resumo[ , -(1:2)] <- round(resumo[ , -(1:2)], 2)

write.csv(resumo, "output/cap1/tables/table2_summary_by_transect.csv", row.names = FALSE)
print(mediana)

cat("\nPasso 1 concluído: dados conferidos e salvos em data/processed/\n")
