# =============================================================================
# R/provenance.R  –  rastreabilidade: da fonte ao resultado
# -----------------------------------------------------------------------------
# Usado SOMENTE pelos scripts que rodam um capítulo inteiro (run_cap1.R,
# run_cap2a.R, run_cap2b.R e run_cap3b.R). Os scripts de análise numerados
# (01_..., 02_...) não dependem deste arquivo: cada um roda sozinho.
#
# Duas funções:
#   verify_inputs()    – ANTES da análise: confere se cada arquivo listado num
#                        MANIFEST.csv é exatamente o registrado (MD5). Se algum
#                        arquivo foi alterado ou falta, a execução para.
#   write_run_record() – DEPOIS da análise: grava
#                        lineage.csv      (cada produto, o script que o gerou,
#                                          as entradas usadas e o MD5 do produto)
#                        session_info.txt (versões do R e dos pacotes)
#
# O que é MD5? Uma "impressão digital" de 32 caracteres calculada a partir do
# conteúdo do arquivo. Se um único número mudar, o MD5 muda.
# =============================================================================


# Confere os arquivos de um manifesto (colunas "file" e "md5") -----------------
verify_inputs <- function(manifesto = "data/raw/MANIFEST.csv") {
  m <- read.csv(manifesto, stringsAsFactors = FALSE)

  existe     <- file.exists(m$file)
  md5_agora  <- rep(NA, nrow(m))
  md5_agora[existe] <- unname(tools::md5sum(m$file[existe]))
  confere    <- existe & md5_agora == m$md5

  cat("Arquivos de entrada conferidos com", manifesto, ":", sum(confere), "de", nrow(m), "\n")
  if (!all(confere)) {
    print(data.frame(file = m$file[!confere], esperado = m$md5[!confere],
                     encontrado = md5_agora[!confere]))
    stop("Arquivo(s) de entrada ausente(s) ou diferente(s) do registrado. ",
         "Se a mudança foi intencional, atualize ", manifesto, " e documente a nova fonte.")
  }
  invisible(TRUE)
}


# Grava a linhagem e as versões do R e dos pacotes ------------------------------
# linhagem : data.frame com as colunas product, script e inputs
# pasta    : onde gravar (ex.: "output/cap1")
# runner   : nome do script que rodou o capítulo
# pacotes  : pacotes cujas versões devem ser registradas
write_run_record <- function(linhagem, pasta, runner, pacotes) {
  dir.create(pasta, recursive = TRUE, showWarnings = FALSE)

  existe <- file.exists(linhagem$product)
  linhagem$md5   <- NA
  linhagem$bytes <- NA
  linhagem$md5[existe]   <- unname(tools::md5sum(linhagem$product[existe]))
  linhagem$bytes[existe] <- file.size(linhagem$product[existe])

  arquivo_linhagem <- file.path(pasta, "lineage.csv")
  arquivo_sessao   <- file.path(pasta, "session_info.txt")
  write.csv(linhagem, arquivo_linhagem, row.names = FALSE)

  versoes <- character(0)
  for (p in pacotes) {
    versoes <- c(versoes, paste0("  ", p, " ", as.character(utils::packageVersion(p))))
  }
  texto <- c(paste("Registro da execução de", runner),
             paste("Data e hora:", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
             paste("R:", R.version.string),
             paste("Sistema:", utils::sessionInfo()$running),
             "",
             "Pacotes principais:",
             versoes,
             "",
             "sessionInfo() completo:",
             utils::capture.output(utils::sessionInfo()))
  writeLines(texto, arquivo_sessao)

  cat("Registro gravado:", arquivo_linhagem, "e", arquivo_sessao, "\n")
  cat("Produtos gerados:", sum(existe), "de", nrow(linhagem), "\n")
  invisible(linhagem)
}
