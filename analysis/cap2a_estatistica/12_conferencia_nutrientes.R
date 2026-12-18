# =============================================================================
# 12_conferencia_nutrientes.R  –  os nutrientes do PANGAEA são os do relatório?
# -----------------------------------------------------------------------------
# POR QUÊ : o consumo de nitrato (fase da floração, passos 00 e 11) e o
#   excesso de silicato (passo 09) vêm do arquivo do PANGAEA (Kattner et al.
#   2016), carregado 28 anos depois do cruzeiro. O relatório original, impresso
#   em 1988 (Kattner, Becker & Rüte 1988), tem os mesmos dados garrafa por
#   garrafa. Se os dois concordam, a cadeia "medida -> relatório -> PANGAEA ->
#   análise" está íntegra.
# COMO : junta os dois por estação, profundidade e réplica e compara NO3, NO2, NH4, Si e
#   PO4. Um valor "confere" se a diferença for no máximo 0,005 µmol L-1 (o
#   relatório imprime duas casas decimais). Lista cada divergência.
# ENTRA : data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab
#         data/external/literatura/kattner1988_relatorio_nutrientes.csv
#         data/processed/cap2a/tabela_analise.csv  (para marcar as estações do estudo)
# SAI   : output/cap2a/tables/table_c2a_12_nutrientes_resumo.csv
#         output/cap2a/tables/table_c2a_12_nutrientes_divergencias.csv
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
dir.create("output/cap2a/tables", recursive = TRUE, showWarnings = FALSE)
TOLERANCIA <- 0.005    # µmol L-1


# 1. Ler o arquivo do PANGAEA (o cabeçalho de texto termina na linha "*/") -----------
arquivo <- "data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab"
linhas  <- readLines(arquivo, warn = FALSE, encoding = "UTF-8")
pula    <- which(linhas == "*/")[1]
bruto   <- read.delim(arquivo, skip = pula, check.names = FALSE, encoding = "UTF-8")

# Estação: "PS13/039-1" -> caracteres 6 a 8 -> 39
pangaea <- data.frame(station = as.integer(substr(bruto$Event, 6, 8)),
                      depth_m = bruto[["Depth water [m]"]],
                      no3     = bruto[["[NO3]- [µmol/l]"]],
                      no2     = bruto[["[NO2]- [µmol/l]"]],
                      nh4     = bruto[["[NH4]+ [µmol/l]"]],
                      si      = bruto[["Si(OH)4 [µmol/l]"]],
                      po4     = bruto[["[PO4]3- [µmol/l]"]])


# 2. Ler a transcrição do relatório de 1988 ---------------------------------------------
relatorio <- read.csv("data/external/literatura/kattner1988_relatorio_nutrientes.csv")
estudo    <- read.csv("data/processed/cap2a/tabela_analise.csv")$station

cat("PANGAEA:", nrow(pangaea), "garrafas em", length(unique(pangaea$station)), "estações\n")
cat("Relatório:", nrow(relatorio), "garrafas em", length(unique(relatorio$station)), "estações\n")


# 3. Juntar por estação, profundidade e réplica ------------------------------------------
# Algumas profundidades têm mais de uma garrafa (réplicas). A réplica é numerada
# na ordem em que aparece (1, 2, 3...) dentro de cada estação e profundidade,
# nos dois arquivos, para que a 1ª garrafa de um encontre a 1ª do outro.
pangaea$replicate <- NA
for (i in 1:nrow(pangaea)) {
  anteriores <- pangaea$station[1:i] == pangaea$station[i] & pangaea$depth_m[1:i] == pangaea$depth_m[i]
  pangaea$replicate[i] <- sum(anteriores)
}
relatorio$replicate <- NA
for (i in 1:nrow(relatorio)) {
  anteriores <- relatorio$station[1:i] == relatorio$station[i] & relatorio$depth_m[1:i] == relatorio$depth_m[i]
  relatorio$replicate[i] <- sum(anteriores)
}
juntos <- merge(pangaea, relatorio, by = c("station", "depth_m", "replicate"), suffixes = c("_pangaea", "_report"))
juntos$study_station <- juntos$station %in% estudo
cat("Garrafas presentes nos dois:", nrow(juntos), "\n")

so_pangaea   <- nrow(pangaea) - nrow(juntos)
so_relatorio <- nrow(relatorio) - nrow(juntos)


# 4. Comparar variável por variável ------------------------------------------------------
variaveis   <- c("no3", "no2", "nh4", "si", "po4")
resumo      <- data.frame()
divergencias <- data.frame()
for (v in variaveis) {
  a <- juntos[[paste0(v, "_pangaea")]]
  b <- juntos[[paste0(v, "_report")]]
  par_completo <- !is.na(a) & !is.na(b)
  diferenca    <- abs(a - b)
  confere      <- par_completo & diferenca <= TOLERANCIA
  no_estudo    <- par_completo & juntos$study_station

  linha <- data.frame(variable             = v,
                      pairs                = sum(par_completo),
                      agree                = sum(confere),
                      disagree             = sum(par_completo & !confere),
                      pairs_study_stations = sum(no_estudo),
                      disagree_study_stations = sum(no_estudo & !confere),
                      max_abs_difference   = round(max(diferenca[par_completo]), 3),
                      row.names = NULL)
  resumo <- rbind(resumo, linha)

  errados <- which(par_completo & !confere)
  if (length(errados) > 0) {
    divergencias <- rbind(divergencias,
                          data.frame(variable      = v,
                                     station       = juntos$station[errados],
                                     depth_m       = juntos$depth_m[errados],
                                     pangaea       = a[errados],
                                     report_1988   = b[errados],
                                     report_page   = juntos$report_page[errados],
                                     study_station = juntos$study_station[errados]))
  }
}
resumo$bottles_only_in_pangaea <- so_pangaea
resumo$bottles_only_in_report  <- so_relatorio

write.csv(resumo, "output/cap2a/tables/table_c2a_12_nutrientes_resumo.csv", row.names = FALSE)
if (nrow(divergencias) == 0) {
  divergencias <- data.frame(variable = character(0), station = integer(0), depth_m = numeric(0),
                             pangaea = numeric(0), report_1988 = numeric(0), report_page = integer(0),
                             study_station = logical(0))
}
write.csv(divergencias, "output/cap2a/tables/table_c2a_12_nutrientes_divergencias.csv", row.names = FALSE)

print(resumo, row.names = FALSE)
cat("Divergências (lista completa em table_c2a_12_nutrientes_divergencias.csv):", nrow(divergencias), "\n")
if (nrow(divergencias) > 0) print(head(divergencias, 15), row.names = FALSE)
cat("Passo 12 concluído.\n")
