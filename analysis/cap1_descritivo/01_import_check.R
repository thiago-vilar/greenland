# =============================================================================
# 01_import_check.R  –  ler e conferir os dados de produção de ovos
# -----------------------------------------------------------------------------
# PERGUNTA : os dados estão completos e fazem sentido?
# ENTRA    : data/raw/ARKV.csv
# SAI      : data/processed/arkv_clean.csv
#            output/cap1/tables/table1_data_dictionary.csv
#            output/cap1/tables/table2_summary_by_transect.csv
# COMO RODAR: abra greenland.Rproj no RStudio, abra este arquivo e clique em
#            "Source" (ou rode bloco a bloco com Ctrl + Enter).
# PACOTES  : nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
# Cria as pastas de saída, se ainda não existirem (não apaga nada).
dir.create("data/processed",      recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap1/tables",  recursive = TRUE, showWarnings = FALSE)


# 1. Ler o arquivo -------------------------------------------------------------
# check.names = FALSE mantém os nomes originais das colunas ("eggs fem day"),
# com espaços, para vermos o arquivo exatamente como ele é.
arkv <- read.csv("data/raw/ARKV.csv", check.names = FALSE)

cat("Linhas e colunas:", dim(arkv), "\n")   # esperado: 48 6
str(arkv)                                    # tipo de cada coluna


# 2. Dar nomes simples às colunas ----------------------------------------------
# Nomes com espaço obrigam a usar `crases` no código. Trocamos por nomes curtos.
#   Transect     -> transect        (transecto, 1 a 4)
#   Station      -> station         (número da estação do navio)
#   eggs fem day -> egg_production  (ovos por fêmea por dia)
#   ice cover    -> ice_cover       (fração da superfície com gelo, 0 a 1)
#   chl int      -> chl_integrated  (clorofila a integrada, mg m-2)
#   Tmean        -> temp_mean       (temperatura média da água, °C)
names(arkv) <- c("transect", "station", "egg_production",
                 "ice_cover", "chl_integrated", "temp_mean")

# O transecto é uma CATEGORIA, não um número para fazer conta.
# paste0("T", 1) dá "T1"; factor() transforma o texto em categoria.
arkv$transect <- paste0("T", arkv$transect)
arkv$transect <- factor(arkv$transect, levels = c("T1", "T2", "T3", "T4"))


# 3. Conferências de qualidade -------------------------------------------------
# stopifnot() para o script com erro se alguma condição for FALSA.
stopifnot(nrow(arkv) == 48)                                  # 48 estações
stopifnot(!anyNA(arkv))                                      # nenhuma célula vazia
stopifnot(!anyDuplicated(arkv$station))                      # nenhuma estação repetida
stopifnot(all(arkv$ice_cover >= 0 & arkv$ice_cover <= 1))    # gelo é fração (0 a 1)
stopifnot(all(arkv$chl_integrated > 0))                      # clorofila sempre positiva
stopifnot(all(arkv$egg_production >= 0))                     # não há produção negativa

cat("Estações por transecto:\n")
print(table(arkv$transect))                                  # 10, 11, 8, 19
cat("Estações com produção de ovos = 0:", sum(arkv$egg_production == 0), "\n")


# 4. Salvar a tabela limpa -----------------------------------------------------
write.csv(arkv, "data/processed/arkv_clean.csv", row.names = FALSE)


# 5. Dicionário de dados (o que é cada coluna) ---------------------------------
dicionario <- data.frame(
  column      = c("transect", "station", "egg_production",
                  "ice_cover", "chl_integrated", "temp_mean"),
  original    = c("Transect", "Station", "eggs fem day", "ice cover", "chl int", "Tmean"),
  description = c("Hydrobiological transect (T1 southernmost, T4 northernmost)",
                  "Polarstern station number (PS13/xxx)",
                  "Egg production rate of Calanus finmarchicus females",
                  "Fraction of the sea surface covered by ice",
                  "Chlorophyll a integrated over the water column",
                  "Mean water-column temperature"),
  unit        = c("–", "–", "eggs female-1 day-1", "0–1", "mg m-2", "°C"),
  role        = c("grouping", "identifier", "response",
                  "explanatory", "explanatory", "explanatory")
)
write.csv(dicionario, "output/cap1/tables/table1_data_dictionary.csv", row.names = FALSE)


# 6. Resumo por transecto (estatística DESCRITIVA, sem testes) -----------------
# Para cada transecto e cada variável calculamos mediana, mínimo e máximo.
# Montamos a tabela linha a linha: uma linha por transecto.
variaveis  <- c("chl_integrated", "egg_production", "ice_cover", "temp_mean")
transectos <- c("T1", "T2", "T3", "T4")

resumo <- data.frame()                     # começa vazia
for (tr in transectos) {
  dados_tr <- arkv[arkv$transect == tr, ]  # só as estações deste transecto
  linha <- data.frame(transect = tr, n = nrow(dados_tr))
  for (v in variaveis) {
    x <- dados_tr[[v]]                     # a coluna v deste transecto
    linha[[paste0(v, "_max")]]    <- round(max(x), 2)
    linha[[paste0(v, "_median")]] <- round(median(x), 2)
    linha[[paste0(v, "_min")]]    <- round(min(x), 2)
  }
  resumo <- rbind(resumo, linha)           # acrescenta a linha à tabela
}

write.csv(resumo, "output/cap1/tables/table2_summary_by_transect.csv", row.names = FALSE)
print(resumo)

cat("\nPasso 1 concluído: dados conferidos e salvos em data/processed/\n")
