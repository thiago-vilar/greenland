# =============================================================================
# 11_supplement.R  –  monta a pasta supplement/ (material suplementar auditável)
# -----------------------------------------------------------------------------
# ENTRA : tabelas e dados registrados em output/cap1/lineage.csv e
#         output/cap2/lineage.csv; dados brutos e da literatura registrados em
#         data/raw/MANIFEST.csv e data/external/literatura/MANIFEST.csv
# SAI   : supplement/  (cópias conferidas por MD5) com
#           README.md   – o que é cada pasta e como auditar
#           INDEX.csv   – um registro por arquivo: id (S1, S2...), descrição,
#                         origem (script ou fonte publicada), entradas, MD5, bytes
#           tables/     – todas as tabelas CSV dos Capítulos 1 e 2
#           data/       – dados brutos, dados processados e dados da literatura
#           provenance/ – manifestos, linhagens e versões do R e dos pacotes
#
# Só copia arquivos que já existem e cujo MD5 confere com o registrado na
# linhagem ou no manifesto; se algum não conferir, para com erro. Não copia
# figuras (estão em output/cap1/figures e output/cap2/figures) nem PDFs.
# Rodado por run_cap2.R depois de gravar output/cap2/lineage.csv.
# =============================================================================
DIR_SUP <- "supplement"
if (dir.exists(DIR_SUP)) unlink(DIR_SUP, recursive = TRUE)   # refeito do zero a cada execução
for (p in file.path(DIR_SUP, c("tables/cap1", "tables/cap2", "data/raw", "data/processed",
                               "data/literature", "provenance")))
  dir.create(p, recursive = TRUE, showWarnings = FALSE)

md5 <- function(f) unname(tools::md5sum(f))

# 1. Registros de origem ------------------------------------------------------
lin1 <- read.csv("output/cap1/lineage.csv", stringsAsFactors = FALSE)
lin2 <- read.csv("output/cap2/lineage.csv", stringsAsFactors = FALSE)
lin  <- rbind(lin1[, c("product", "script", "inputs", "md5")],
              lin2[, c("product", "script", "inputs", "md5")])
man_raw <- read.csv("data/raw/MANIFEST.csv", stringsAsFactors = FALSE)
man_lit <- read.csv("data/external/literatura/MANIFEST.csv", stringsAsFactors = FALSE)

# Descrições curtas (em inglês, como as tabelas) das tabelas do capítulo ------
DESC <- c(
  table1_data_dictionary            = "Data dictionary of ARKV.csv",
  table2_summary_by_transect        = "Summary of each variable by transect",
  table3_temperature_layer_check    = "Check of the temperature layer against CTD profiles",
  table4_position_check             = "Check of station positions against the cruise report",
  table_c2_00_dicionario            = "Dictionary of the Chapter 2 analysis table",
  table_c2_01_resumo                = "Data audit: n, zeros and extremes of each variable",
  table_c2_01_correlacoes           = "Spearman correlations among predictors",
  table_c2_01_influencia            = "Leverage and Cook's distance of each station",
  table_c2_01_conferencia_hirche1991= "Cross-check of ARKV.csv (T4) against Hirche et al. 1991, Fig. 7c",
  table_c2_02_univariados           = "Food-response models compared by leave-one-out error",
  table_c2_03_comparacao            = "Multivariable models compared by leave-one-out error",
  table_c2_03_uma_variavel          = "Variance explained by each variable alone",
  table_c2_03_shapley               = "Shapley (LMG) partition of R2",
  table_c2_03_coeficientes          = "Robust coefficients of the best model, with bootstrap CI",
  table_c2_03_moran                 = "Moran's I of the residuals along transects",
  table_c2_04_contagem              = "Spawning and non-spawning stations by water mass and chlorophyll",
  table_c2_04_ocorrencia            = "Probability of spawning, Firth logistic regression",
  table_c2_04_quantidade            = "Amount of eggs among spawning stations, Gamma GLM",
  table_c2_05_saturacao             = "Saturation of the food response: Emax, C50 and C90",
  table_c2_06_temperatura           = "Temperature effect against the physiological slope, with equivalence test",
  table_c2_07_permanova             = "PERMANOVA and PERMDISP of the environment",
  table_c2_07_gelo                  = "Ice cover against chlorophyll and nitrate drawdown",
  table_c2_08_sensibilidade         = "Sensitivity of the main results to data and model choices",
  table_c2_09_correlacoes_tempo     = "Correlations among date, bloom phase, chlorophyll, ice and salinity",
  table_c2_09_fase_floracao         = "Bloom phase against chlorophyll as predictors, leave-one-out error",
  table_c2_09_producao_primaria_T4  = "Primary production (Hirche et al. 1991) against egg production, T4",
  table_c2_10_hipoteses             = "Hypotheses H1 to H5: effect, p-value (Holm) and decision",
  table_c2_10_sintese               = "Synthesis of the chapter's central statement")

idx <- list()
copia <- function(origem, destino, id, descricao, gerado_por, entradas, md5_reg) {
  agora <- md5(origem)
  if (!is.na(md5_reg) && agora != md5_reg)
    stop("MD5 de ", origem, " difere do registrado. Rode de novo o capítulo que o gera.")
  file.copy(origem, destino, overwrite = TRUE, copy.date = TRUE)
  idx[[length(idx) + 1]] <<- data.frame(
    id = id, file = sub(paste0("^", DIR_SUP, "/"), "", destino), description = descricao,
    original_path = origem, produced_by = gerado_por, inputs = entradas,
    md5 = agora, bytes = file.size(destino), stringsAsFactors = FALSE)
}

# 2. Tabelas (S1, S2, ...) ----------------------------------------------------
tabs <- lin[grepl("^output/cap[12]/tables/.*\\.csv$", lin$product), ]
tabs <- tabs[!duplicated(tabs$product), ]
tabs <- tabs[order(tabs$product), ]
for (i in seq_len(nrow(tabs))) {
  f   <- tabs$product[i]; nm <- tools::file_path_sans_ext(basename(f))
  cap <- if (grepl("^output/cap1/", f)) "cap1" else "cap2"
  copia(f, file.path(DIR_SUP, "tables", cap, basename(f)), sprintf("S%02d", i),
        if (nm %in% names(DESC)) DESC[[nm]] else nm, tabs$script[i], tabs$inputs[i], tabs$md5[i])
}

# 3. Dados (D1, D2, ...) ------------------------------------------------------
k <- 0
proc <- lin[grepl("^data/processed/.*\\.csv$", lin$product), ]
proc <- proc[!duplicated(proc$product), ]
proc <- proc[order(proc$product), ]
for (i in seq_len(nrow(proc))) {
  k <- k + 1
  copia(proc$product[i], file.path(DIR_SUP, "data/processed", basename(proc$product[i])),
        sprintf("D%02d", k), "Processed data (derived by script)", proc$script[i], proc$inputs[i], proc$md5[i])
}
crus <- man_raw[grepl("\\.(csv|tab)$", man_raw$file), ]
for (i in seq_len(nrow(crus))) {
  k <- k + 1
  copia(crus$file[i], file.path(DIR_SUP, "data/raw", basename(crus$file[i])), sprintf("D%02d", k),
        "Raw data (unchanged copy)", paste0("published source: ", crus$source[i]),
        crus$doi_or_url[i], crus$md5[i])
}
for (i in seq_len(nrow(man_lit))) {
  k <- k + 1
  copia(man_lit$file[i], file.path(DIR_SUP, "data/literature", basename(man_lit$file[i])), sprintf("D%02d", k),
        "Values transcribed or read from the literature", paste0("published source: ", man_lit$source[i]),
        man_lit$doi_or_url[i], man_lit$md5[i])
}

# 4. Rastreabilidade (P1, P2, ...) --------------------------------------------
prov <- c("data/raw/MANIFEST.csv"                 = "Manifest of the raw data: source, DOI, license, MD5",
          "data/external/literatura/MANIFEST.csv" = "Manifest of the literature data: source, DOI, page, MD5",
          "output/cap1/lineage.csv"               = "Lineage of Chapter 1: product, script, inputs, MD5",
          "output/cap2/lineage.csv"               = "Lineage of Chapter 2: product, script, inputs, MD5",
          "output/cap1/session_info.txt"          = "R and package versions of the Chapter 1 run",
          "output/cap2/session_info.txt"          = "R and package versions of the Chapter 2 run")
for (i in seq_along(prov)) {
  f <- names(prov)[i]
  copia(f, file.path(DIR_SUP, "provenance",
                     sub("/", "_", sub("^(data/|output/)", "", sub("external/literatura", "literature", f)))),
        sprintf("P%02d", i), prov[[i]], "run_cap1.R / run_cap2.R or manual record", "", NA)
}

# 5. Índice e leia-me ---------------------------------------------------------
INDEX <- do.call(rbind, idx)
write.csv(INDEX, file.path(DIR_SUP, "INDEX.csv"), row.names = FALSE)
writeLines(c(
  "# Supplementary material",
  "",
  "Egg production of *Calanus finmarchicus* in East Greenland, RV Polarstern ARK V/2, June 1988.",
  "",
  "This folder is generated by `analysis/cap2_estatistica/11_supplement.R`, the last step of",
  "`analysis/cap2_estatistica/run_cap2.R`. Do not edit it by hand: it is rebuilt at every run.",
  "",
  "| Folder | Content | Ids |",
  "|---|---|---|",
  sprintf("| `tables/cap1/` | Tables of Chapter 1 (descriptive) | %s |", paste(range(INDEX$id[grepl("^tables/cap1", INDEX$file)]), collapse = " to ")),
  sprintf("| `tables/cap2/` | Tables of Chapter 2 (statistical analyses) | %s |", paste(range(INDEX$id[grepl("^tables/cap2", INDEX$file)]), collapse = " to ")),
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
  "2. Follow a table back to its script and inputs in `provenance/cap1_lineage.csv` or `provenance/cap2_lineage.csv`.",
  "3. Follow raw and literature data to their DOI, page and license in the two manifests.",
  "4. Rerun everything from the repository root: `analysis/cap1_descritivo/run_cap1.R`, then `analysis/cap2_estatistica/run_cap2.R`.",
  "",
  "Figures are in `output/cap1/figures/` and `output/cap2/figures/`. Methods, results and references: `capitulo2_estatistica.md`.",
  "",
  "The origin and license of `ARKV.csv` (egg production at 48 stations) are described in",
  "`data/raw/README.md`; only the T4 values have been found published (Hirche et al. 1991)."),
  file.path(DIR_SUP, "README.md"))
cat("Suplemento montado em", DIR_SUP, "com", nrow(INDEX), "arquivos conferidos por MD5.\n")
cat("Passo 11 concluído.\n")
