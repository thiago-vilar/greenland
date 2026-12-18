# =============================================================================
# 08_supplement.R  –  monta a pasta supplement/ (material suplementar auditável)
# -----------------------------------------------------------------------------
# O QUE FAZ : copia para supplement/ todas as tabelas, os dados e os registros
#             de origem, conferindo cada arquivo pelo MD5, e escreve um índice.
# ENTRA : output/cap1/lineage.csv, output/cap2a/lineage.csv (e, se existirem,
#         output/cap2b/lineage.csv e output/cap3b/lineage.csv);
#         data/raw/MANIFEST.csv e data/external/literatura/MANIFEST.csv
# SAI   : supplement/README.md   – o que é cada pasta e como auditar
#         supplement/INDEX.csv   – um registro por arquivo: id (S01, D01, P01...),
#                                  descrição, origem, entradas, MD5, bytes
#         supplement/tables/     – tabelas CSV dos Capítulos 1, 2a, 2b e 3b
#         supplement/data/       – dados brutos, processados e da literatura
#         supplement/provenance/ – manifestos, linhagens e versões dos pacotes
# Se o MD5 de algum arquivo não conferir com o registrado, o script para.
# Não copia figuras nem PDFs. Rodado por run_cap2a.R (e por run_cap2b.R e
# run_cap3b.R, se o Capítulo 2a já tiver sido rodado).
# PACOTES: nenhum (só R básico).
# =============================================================================


# 0. Preparação: refaz a pasta do zero -----------------------------------------
PASTA <- "supplement"
if (dir.exists(PASTA)) unlink(PASTA, recursive = TRUE)
subpastas <- c("tables/cap1", "tables/cap2a", "tables/cap2b", "tables/cap3b",
               "data/raw", "data/processed", "data/literature", "provenance")
for (p in subpastas) {
  dir.create(file.path(PASTA, p), recursive = TRUE, showWarnings = FALSE)
}


# 1. Ler os registros de origem -------------------------------------------------
colunas <- c("product", "script", "inputs", "md5")
linhagem <- rbind(read.csv("output/cap1/lineage.csv",  stringsAsFactors = FALSE)[, colunas],
                  read.csv("output/cap2a/lineage.csv", stringsAsFactors = FALSE)[, colunas])

# Capítulos 2b e 3b entram só se já tiverem sido rodados
TEM_2B <- file.exists("output/cap2b/lineage.csv")
TEM_3B <- file.exists("output/cap3b/lineage.csv")
if (TEM_2B) linhagem <- rbind(linhagem, read.csv("output/cap2b/lineage.csv", stringsAsFactors = FALSE)[, colunas])
if (TEM_3B) linhagem <- rbind(linhagem, read.csv("output/cap3b/lineage.csv", stringsAsFactors = FALSE)[, colunas])

manifesto_raw <- read.csv("data/raw/MANIFEST.csv", stringsAsFactors = FALSE)
manifesto_lit <- read.csv("data/external/literatura/MANIFEST.csv", stringsAsFactors = FALSE)


# 2. Descrição curta de cada tabela (em inglês, como as tabelas) ------------------
descricao <- c(
  table1_data_dictionary              = "Data dictionary of ARKV.csv",
  table2_summary_by_transect          = "Summary of each variable by transect",
  table3_temperature_layer_check      = "Check of the temperature layer against CTD profiles",
  table4_position_check               = "Check of station positions against the cruise report",
  table_c2a_00_dicionario             = "Dictionary of the Chapter 2a analysis table",
  table_c2a_01_transectos             = "Summary of each transect, published (T4) and unpublished (T1-T3)",
  table_c2a_01_conferencia_hirche1991 = "Cross-check of ARKV.csv (T4) against Hirche et al. 1991, Fig. 7c",
  table_c2a_01_correlacoes            = "Spearman correlations among environmental variables",
  table_c2a_02_contagem               = "Spawning by data origin, water mass and chlorophyll class",
  table_c2a_02_regra                  = "Accuracy of the 20 mg m-2 chlorophyll threshold of Hirche et al. 1991",
  table_c2a_03_validacao              = "Spawning models compared by leave-one-transect-out cross-validation",
  table_c2a_03_transferencia          = "Spawning models fitted on T4 (published) and tested on T1-T3",
  table_c2a_03_coeficientes           = "Coefficients of the spawning models, Firth logistic regression",
  table_c2a_03_h2                     = "Test of salinity added to chlorophyll, and salinity of 50% spawning",
  table_c2a_04_fracao_resumo          = "Egg production as a fraction of the temperature-specific maximum",
  table_c2a_04_glm_fracao             = "Gamma GLM of the fraction of potential egg production",
  table_c2a_04_h3_tost                = "Equivalence test of the residual temperature effect",
  table_c2a_04_holling                = "Holling type III fit of the fraction of potential, bootstrap CI",
  table_c2a_05_replica_hk2007         = "Replication of the Hirche & Kosobokova 2007 regression on ARK V/2",
  table_c2a_06_sensibilidade          = "Sensitivity of the central results to data and model choices",
  table_c2a_06_moran                  = "Moran's I of model residuals along transects",
  table_c2a_07_hipoteses              = "Hypotheses H1 to H4: effect, p-value (Holm) and decision",
  table_c2a_09_tracadores             = "Water-origin tracers per station (subsurface temperature and salinity, silicate excess)",
  table_c2a_09_controles              = "Salinity effect on spawning controlled for day of year, latitude and section",
  table_c2a_09_permutacao             = "Within-section permutation test of the salinity effect",
  table_c2a_09_s50                    = "Salinity of 50% spawning probability with section-stratified bootstrap CI",
  table_c2a_09_validacao_tracadores   = "Water-origin tracers compared by leave-one-section-out cross-validation",
  table_c2a_04_holling_tipos          = "Holling type II against type III for the fraction of potential (AIC)",
  table_c2a_10_estacoes_1987          = "ARK IV/1 (1987) stations: egg production, spawning and water-origin tracers (Hirche 1988, BzP 44)",
  table_c2a_10_transferencia          = "Spawning models fitted on 1988 and tested without refitting on 1987",
  table_c2a_10_s50_anos               = "Salinity effect and salinity of 50% spawning in 1988 and in 1987",
  table_c2a_11_tracadores             = "Layer salinities and literature-defined water-mass flags per station",
  table_c2a_11_agua_atlantica         = "Spawning with and without Atlantic water (S >= 34.9) at 100-200 m",
  table_c2a_11_definicoes_polar       = "Four literature definitions of Polar Water and their test against spawning",
  table_c2a_11_floracao               = "Salinity and bloom phase (nitrate drawdown) tested against each other",
  table_c2a_11_salinidade_temperatura = "Salinity and temperature of the 0-80 m layer tested against each other",
  table_c2a_11_validacao              = "Water-mass and bloom-phase spawning models, leave-one-section-out cross-validation",
  table_c2a_12_nutrientes_resumo      = "Agreement of the PANGAEA nutrient file with the printed 1988 nutrient report",
  table_c2a_12_nutrientes_divergencias = "Every nutrient value that differs between PANGAEA and the 1988 report",
  table_c2a_13_estagios_T4            = "Section T4: C. finmarchicus stages and Calanus CI-CIII per station (read from Hirche et al. 1991, Fig. 6)",
  table_c2a_13_testes                 = "Section T4: stages at spawning and non-spawning stations (permutation and Spearman tests)",
  table_c2a_13_glacialis              = "Section T4: C. glacialis egg production where C. finmarchicus did not spawn (Hirche et al. 1991, Fig. 7c)",
  table_c2b_01_resumo                 = "Chapter 2b (ARKV.csv only): summary of the four variables",
  table_c2b_02_cada_variavel          = "Chapter 2b: each explanatory variable against egg production (Spearman and simple regression)",
  table_c2b_03_coeficientes           = "Chapter 2b: multiple regression of log egg production on chlorophyll, temperature and ice",
  table_c2b_03_testes                 = "Chapter 2b: tests of each variable in the joint model, interactions and collinearity",
  table_c2b_03_shapley                = "Chapter 2b: Shapley partition of R2 among the three variables",
  table_c2b_03_sensibilidade_c        = "Chapter 2b: sensitivity of the coefficients to the log constant c",
  table_c2b_03_hipoteses              = "Chapter 2b: hypotheses, tests (Holm) and decisions",
  table_c2b_03_interacao              = "Chapter 2b: exploratory chlorophyll x temperature interaction and its robustness",
  table_c3b_01_dados                  = "Chapter 3b (ARKV report): all 48 stations of ARKV.csv, with spawning class",
  table_c3b_02_transectos             = "Chapter 3b: each variable by transect, Kruskal-Wallis and Fisher tests",
  table_c3b_03_correlacoes            = "Chapter 3b: Spearman correlations among the four variables",
  table_c3b_04_sintese                = "Chapter 3b: synthesis of the statistics behind the report's conclusions")


# 3. Função que copia UM arquivo e devolve a linha do índice ------------------------
# Confere o MD5 antes de copiar (se houver um MD5 registrado).
copia <- function(origem, destino, id, texto_descricao, gerado_por, entradas, md5_registrado) {
  md5_agora <- unname(tools::md5sum(origem))
  if (!is.na(md5_registrado) && md5_agora != md5_registrado) {
    stop("MD5 de ", origem, " difere do registrado. Rode de novo o capítulo que o gera.")
  }
  file.copy(origem, destino, overwrite = TRUE, copy.date = TRUE)
  data.frame(id = id,
             file = sub(paste0("^", PASTA, "/"), "", destino),
             description = texto_descricao,
             original_path = origem,
             produced_by = gerado_por,
             inputs = entradas,
             md5 = md5_agora,
             bytes = file.size(destino),
             stringsAsFactors = FALSE)
}

indice <- data.frame()


# 4. Tabelas (S01, S02, ...) -----------------------------------------------------
tabelas <- linhagem[grepl("^output/cap(1|2a|2b|3b)/tables/.*\\.csv$", linhagem$product), ]
tabelas <- tabelas[!duplicated(tabelas$product), ]
tabelas <- tabelas[order(tabelas$product), ]
for (i in seq_len(nrow(tabelas))) {
  arquivo  <- tabelas$product[i]
  nome     <- tools::file_path_sans_ext(basename(arquivo))
  capitulo <- sub("^output/(cap[^/]+)/.*", "\\1", arquivo)          # "cap1", "cap2a", ...
  texto    <- if (nome %in% names(descricao)) descricao[[nome]] else nome
  linha <- copia(arquivo, file.path(PASTA, "tables", capitulo, basename(arquivo)),
                 sprintf("S%02d", i), texto, tabelas$script[i], tabelas$inputs[i], tabelas$md5[i])
  indice <- rbind(indice, linha)
}


# 5. Dados (D01, D02, ...) --------------------------------------------------------
k <- 0
processados <- linhagem[grepl("^data/processed/.*\\.csv$", linhagem$product), ]
processados <- processados[!duplicated(processados$product), ]
processados <- processados[order(processados$product), ]
for (i in seq_len(nrow(processados))) {
  k <- k + 1
  linha <- copia(processados$product[i], file.path(PASTA, "data/processed", basename(processados$product[i])),
                 sprintf("D%02d", k), "Processed data (derived by script)",
                 processados$script[i], processados$inputs[i], processados$md5[i])
  indice <- rbind(indice, linha)
}

brutos <- manifesto_raw[grepl("\\.(csv|tab)$", manifesto_raw$file), ]
for (i in seq_len(nrow(brutos))) {
  k <- k + 1
  linha <- copia(brutos$file[i], file.path(PASTA, "data/raw", basename(brutos$file[i])),
                 sprintf("D%02d", k), "Raw data (unchanged copy)",
                 paste0("published source: ", brutos$source[i]), brutos$doi_or_url[i], brutos$md5[i])
  indice <- rbind(indice, linha)
}

for (i in seq_len(nrow(manifesto_lit))) {
  k <- k + 1
  linha <- copia(manifesto_lit$file[i], file.path(PASTA, "data/literature", basename(manifesto_lit$file[i])),
                 sprintf("D%02d", k), "Values transcribed or read from the literature",
                 paste0("published source: ", manifesto_lit$source[i]), manifesto_lit$doi_or_url[i],
                 manifesto_lit$md5[i])
  indice <- rbind(indice, linha)
}


# 6. Registros de rastreabilidade (P01, P02, ...) ----------------------------------
registros <- c("data/raw/MANIFEST.csv"                 = "Manifest of the raw data: source, DOI, license, MD5",
               "data/external/literatura/MANIFEST.csv" = "Manifest of the literature data: source, DOI, page, MD5",
               "output/cap1/lineage.csv"               = "Lineage of Chapter 1: product, script, inputs, MD5",
               "output/cap2a/lineage.csv"              = "Lineage of Chapter 2: product, script, inputs, MD5",
               "output/cap1/session_info.txt"          = "R and package versions of the Chapter 1 run",
               "output/cap2a/session_info.txt"         = "R and package versions of the Chapter 2 run")
if (TEM_2B) {
  registros <- c(registros,
                 "output/cap2b/lineage.csv"      = "Lineage of Chapter 2b: product, script, inputs, MD5",
                 "output/cap2b/session_info.txt" = "R and package versions of the Chapter 2b run")
}
if (TEM_3B) {
  registros <- c(registros,
                 "output/cap3b/lineage.csv"      = "Lineage of Chapter 3b: product, script, inputs, MD5",
                 "output/cap3b/session_info.txt" = "R and package versions of the Chapter 3b run")
}
for (i in seq_along(registros)) {
  arquivo <- names(registros)[i]
  # nome do destino: "output/cap1/lineage.csv" -> "cap1_lineage.csv";
  # "data/external/literatura/MANIFEST.csv" -> "literature_MANIFEST.csv"
  destino <- sub("external/literatura", "literature", arquivo)
  destino <- sub("^(data/|output/)", "", destino)
  destino <- sub("/", "_", destino)
  linha <- copia(arquivo, file.path(PASTA, "provenance", destino), sprintf("P%02d", i), registros[[i]],
                 "run_cap1.R / run_cap2a.R / run_cap2b.R / run_cap3b.R or manual record", "", NA)
  indice <- rbind(indice, linha)
}


# 7. Índice e leia-me ----------------------------------------------------------
write.csv(indice, file.path(PASTA, "INDEX.csv"), row.names = FALSE)

# Faixa de ids (ex.: "S01 to S04") de cada pasta de tabelas
faixa <- function(padrao) paste(range(indice$id[grepl(padrao, indice$file)]), collapse = " to ")

leia_me <- c(
  "# Supplementary material",
  "",
  "Egg production of *Calanus finmarchicus* in East Greenland, RV Polarstern ARK V/2, June 1988.",
  "",
  "This folder is generated by `analysis/cap2a_estatistica/08_supplement.R`, the last step of",
  "`analysis/cap2a_estatistica/run_cap2a.R`. Do not edit it by hand: it is rebuilt at every run.",
  "",
  "| Folder | Content | Ids |",
  "|---|---|---|",
  sprintf("| `tables/cap1/` | Tables of Chapter 1 (descriptive) | %s |", faixa("^tables/cap1")),
  sprintf("| `tables/cap2a/` | Tables of Chapter 2a (statistical analyses, all data sources) | %s |", faixa("^tables/cap2a/")))
if (TEM_2B) leia_me <- c(leia_me, sprintf("| `tables/cap2b/` | Tables of Chapter 2b (statistical analyses, ARKV.csv only) | %s |", faixa("^tables/cap2b/")))
if (TEM_3B) leia_me <- c(leia_me, sprintf("| `tables/cap3b/` | Tables of Chapter 3b (ARKV.csv report) | %s |", faixa("^tables/cap3b/")))
leia_me <- c(leia_me,
  "| `data/raw/` | Raw data, unchanged copies of the published sources | D |",
  "| `data/processed/` | Data derived by the scripts, including the analysis table | D |",
  "| `data/literature/` | Values transcribed or read from published papers | D |",
  "| `provenance/` | Manifests, lineages and session information | P |",
  "",
  "`INDEX.csv` lists every file with its id, description, original path in the repository,",
  "the script or published source that produced it, its inputs, MD5 checksum and size.",
  "",
  "## How to audit",
  "",
  "1. Check each file against `INDEX.csv` (in R: `tools::md5sum(file)`).",
  "2. Follow a table back to its script and inputs in `provenance/cap1_lineage.csv`, `provenance/cap2a_lineage.csv`, `provenance/cap2b_lineage.csv` or `provenance/cap3b_lineage.csv`.",
  "3. Follow raw and literature data to their DOI, page and license in the two manifests.",
  "4. Rerun everything from the repository root: `analysis/cap1_descritivo/run_cap1.R`, `analysis/cap2a_estatistica/run_cap2a.R`, `analysis/cap2b_arkv/run_cap2b.R`, then `analysis/cap3b_relatorio_arkv/run_cap3b.R`.",
  "",
  "Figures are in `output/cap1/figures/`, `output/cap2a/figures/`, `output/cap2b/figures/` and `output/cap3b/figures/`.",
  "Methods, results and references: `capitulo2-a_estatistica.md` (all data sources), `capitulo2-b_ARKV_estatistica.md`",
  "(ARKV.csv only) and `Relatório_ARKV.md` (Chapter 3b, full report on ARKV.csv).",
  "",
  "The origin and license of `ARKV.csv` (egg production at 48 stations) are described in",
  "`data/raw/README.md`; only the T4 values have been found published (Hirche et al. 1991).")
writeLines(leia_me, file.path(PASTA, "README.md"))

cat("Suplemento montado em", PASTA, "com", nrow(indice), "arquivos conferidos por MD5.\n")
cat("Passo 08 concluído.\n")
