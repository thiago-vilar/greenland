# =============================================================================
# 02_transectos_correlacoes.R  –  Capítulo 3b, passo 2: transectos e relações
# -----------------------------------------------------------------------------
# O QUE FAZ : (1) compara os quatro transectos em cada variável;
#             (2) mede a correlação entre todos os pares de variáveis;
#             (3) reúne numa tabela-síntese os números que sustentam as
#                 conclusões do relatório (inclusive os do Capítulo 2b).
# COMO      :
#   - Kruskal-Wallis: compara as medianas de vários grupos sem supor
#     distribuição normal (usa os postos). p < 0,05 = pelo menos um transecto
#     difere. Tamanho do efeito: épsilon² = H / (n - 1), de 0 (nenhuma
#     diferença) a 1 (os grupos não se sobrepõem);
#   - teste exato de Fisher: a proporção de estações sem desova difere entre
#     os transectos?
#   - correlação de Spearman entre todos os pares de variáveis, com valor-p.
#   Todas as análises usam as 48 estações.
# ENTRA     : data/raw/ARKV.csv; tabelas do Capítulo 2b (output/cap2b/tables/)
# SAI       : output/cap3b/tables/table_c3b_02_transectos.csv
#             output/cap3b/tables/table_c3b_03_correlacoes.csv
#             output/cap3b/tables/table_c3b_04_sintese.csv
#             output/cap3b/figures/fig_c3b_03_transectos.png
#             output/cap3b/figures/fig_c3b_04_correlacoes.png
# PACOTES   : ggplot2, ragg
# =============================================================================


# 0. Preparação ----------------------------------------------------------------
library(ggplot2)

dir.create("output/cap3b/tables",  recursive = TRUE, showWarnings = FALSE)
dir.create("output/cap3b/figures", recursive = TRUE, showWarnings = FALSE)

theme_set(theme_bw(base_size = 10) +
            theme(panel.grid.minor = element_blank(),
                  plot.title       = element_text(face = "bold", size = 11),
                  plot.caption     = element_text(hjust = 0, size = 7.5, colour = "grey25"),
                  strip.background = element_rect(fill = "grey90", colour = NA),
                  strip.text       = element_text(face = "bold")))

ALFA            <- 0.05
SEMENTE         <- 20261216
LIMIAR_DESOVA   <- 0.1
cores_transecto <- c(T1 = "#E69F00", T2 = "#56B4E9", T3 = "#009E73", T4 = "#CC79A7")

variaveis <- c("egg_production", "chl_integrated", "temp_mean", "ice_cover")
rotulo_pt <- c(egg_production = "Produção de ovos\n(ovos fêmea⁻¹ dia⁻¹)",
               chl_integrated = "Clorofila a integrada\n(mg m⁻²)",
               temp_mean      = "Temperatura média\n(°C)",
               ice_cover      = "Cobertura de gelo\n(fração 0–1)")
rotulo_en <- c(egg_production = "Egg production (eggs female-1 d-1)",
               chl_integrated = "Integrated chlorophyll a (mg m-2)",
               temp_mean      = "Mean temperature (degC)",
               ice_cover      = "Ice cover (fraction 0-1)")
curto     <- c(egg_production = "Produção de ovos", chl_integrated = "Clorofila",
               temp_mean = "Temperatura", ice_cover = "Gelo")

virgula <- function(x, casas = 2) formatC(x, format = "f", digits = casas, decimal.mark = ",")
texto_p <- function(p) ifelse(p < 0.001, "p < 0,001", paste0("p = ", virgula(p, 3)))
fonte_dados <- paste("Dados: ARKV.csv, 48 estações em 4 transectos, cruzeiro ARK V/2 do RV Polarstern,",
                     "junho de 1988 (H.-J. Hirche, dados não publicados).")


# 1. Ler o ARKV.csv ------------------------------------------------------------
d <- read.csv("data/raw/ARKV.csv", check.names = FALSE)
names(d) <- c("transect", "station", "egg_production", "ice_cover", "chl_integrated", "temp_mean")
d$transect <- factor(paste0("T", d$transect))
d$spawning <- d$egg_production >= LIMIAR_DESOVA
d$y    <- log(d$egg_production + min(d$egg_production[d$egg_production > 0]) / 2)
d$lchl <- log(d$chl_integrated)
n <- nrow(d)


# 2. Transectos: mediana [mínimo-máximo] e Kruskal-Wallis ---------------------------
kw <- data.frame()
for (v in variaveis) {
  teste <- kruskal.test(d[[v]] ~ d$transect)
  linha <- data.frame(variable = rotulo_en[[v]])
  for (tr in c("T1", "T2", "T3", "T4")) {
    x <- d[[v]][d$transect == tr]
    linha[[tr]] <- sprintf("%.2f [%.2f-%.2f]", median(x), min(x), max(x))
  }
  linha$kruskal_H <- round(unname(teste$statistic), 2)
  linha$df        <- unname(teste$parameter)
  linha$p         <- signif(teste$p.value, 3)
  linha$epsilon2  <- round(unname(teste$statistic) / (n - 1), 2)
  kw <- rbind(kw, linha)
}

# Linha extra: estações sem desova por transecto, com o teste exato de Fisher
tabela_desova <- table(d$transect, d$spawning)
fisher <- fisher.test(tabela_desova)
linha <- data.frame(variable = "Stations without spawning (< 0.1 eggs), n of N")
for (tr in c("T1", "T2", "T3", "T4")) {
  linha[[tr]] <- sprintf("%d of %d", tabela_desova[tr, "FALSE"], sum(tabela_desova[tr, ]))
}
linha$kruskal_H <- NA
linha$df        <- NA
linha$p         <- signif(fisher$p.value, 3)
linha$epsilon2  <- NA
kw <- rbind(kw, linha)

names(kw)[2:5] <- paste0(names(kw)[2:5], "_median_[min-max]")
write.csv(kw, "output/cap3b/tables/table_c3b_02_transectos.csv", row.names = FALSE)
print(kw, row.names = FALSE)


# 3. Figura 3: distribuição de cada variável por transecto, com o teste --------------
longo <- data.frame()
for (v in variaveis) {
  longo <- rbind(longo, data.frame(transect = d$transect, variavel = rotulo_pt[[v]], valor = d[[v]]))
}
longo$variavel <- factor(longo$variavel, levels = rotulo_pt)

textos <- data.frame(variavel = factor(rotulo_pt, levels = rotulo_pt),
                     texto = sprintf("Kruskal-Wallis %s\népsilon² = %s", texto_p(kw$p[1:4]), virgula(kw$epsilon2[1:4])))

# Título escrito a partir do resultado do teste
nomes_titulo <- c("ovos", "clorofila", "temperatura", "gelo")
difere     <- nomes_titulo[kw$p[1:4] <  ALFA]
nao_difere <- nomes_titulo[kw$p[1:4] >= ALFA]
titulo3 <- paste0("Os transectos diferem em ", paste(difere, collapse = " e "))
if (length(nao_difere) > 0) titulo3 <- paste0(titulo3, "; não em ", paste(nao_difere, collapse = " e "))

legenda3 <- paste(
  "Caixa: mediana e quartis; pontos: estações. Kruskal-Wallis testa se as medianas dos transectos diferem (p < 0,05 = diferem);",
  "épsilon² mede o tamanho da diferença (0 = nenhuma, 1 = máxima). Tabela: table_c3b_02_transectos.", fonte_dados)
legenda3 <- paste(strwrap(legenda3, width = 125), collapse = "\n")

set.seed(SEMENTE)    # fixa o espalhamento (jitter) dos pontos
fig3 <- ggplot(longo, aes(x = transect, y = valor, fill = transect)) +
  geom_boxplot(width = 0.55, outlier.shape = NA, alpha = 0.45, colour = "grey30") +
  geom_jitter(aes(colour = transect), width = 0.12, height = 0, size = 1.6, alpha = 0.9) +
  geom_text(data = textos, aes(x = 0.55, y = Inf, label = texto), hjust = 0, vjust = 1.2, size = 2.6,
            lineheight = 0.95, inherit.aes = FALSE) +
  facet_wrap(~ variavel, scales = "free_y", nrow = 1) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.3))) +
  scale_fill_manual(values = cores_transecto, guide = "none") +
  scale_colour_manual(values = cores_transecto, guide = "none") +
  labs(x = "Transecto (de sul para norte)", y = NULL, title = titulo3, caption = legenda3) +
  theme(strip.text = element_text(size = 8), plot.title = element_text(size = 10))

ggsave("output/cap3b/figures/fig_c3b_03_transectos.png", fig3,
       width = 7.2, height = 4.4, dpi = 300, device = ragg::agg_png, bg = "white")


# 4. Correlação de Spearman entre todos os pares de variáveis --------------------------
pares <- combn(variaveis, 2)            # matriz 2 x 6: cada coluna é um par
correl <- data.frame()
for (j in 1:ncol(pares)) {
  a <- pares[1, j]
  b <- pares[2, j]
  teste <- suppressWarnings(cor.test(d[[a]], d[[b]], method = "spearman", exact = FALSE))
  linha <- data.frame(variable_1 = rotulo_en[[a]], variable_2 = rotulo_en[[b]], n = n,
                      rho = round(unname(teste$estimate), 2), p = signif(teste$p.value, 3),
                      a = a, b = b)
  correl <- rbind(correl, linha)
}
write.csv(correl[, 1:5], "output/cap3b/tables/table_c3b_03_correlacoes.csv", row.names = FALSE)
print(correl[, 1:5], row.names = FALSE)


# 5. Figura 4: matriz de correlação (triângulo inferior) --------------------------------
# Usa rho com todas as casas (não arredondado) para o texto e a cor
matriz <- correl
matriz$rho_exato <- NA
for (j in 1:nrow(matriz)) {
  matriz$rho_exato[j] <- cor(d[[matriz$a[j]]], d[[matriz$b[j]]], method = "spearman")
}
matriz$p_exato <- NA
for (j in 1:nrow(matriz)) {
  matriz$p_exato[j] <- suppressWarnings(cor.test(d[[matriz$a[j]]], d[[matriz$b[j]]],
                                                 method = "spearman", exact = FALSE))$p.value
}
matriz$linha  <- factor(curto[matriz$b], levels = curto)          # eixo y
matriz$coluna <- factor(curto[matriz$a], levels = rev(curto))     # eixo x
matriz$texto  <- paste0(ifelse(matriz$rho_exato > 0, "+", ""), virgula(matriz$rho_exato),
                        ifelse(matriz$p_exato < 0.05, "*", ""), "\n", texto_p(matriz$p_exato))
matriz$negrito <- ifelse(matriz$p_exato < 0.05, "bold", "plain")

legenda4 <- paste(
  "Correlação de Spearman entre cada par de variáveis (48 estações). Vermelho: sobem juntas; azul: uma sobe e a outra desce.",
  "* e negrito: p < 0,05. A produção de ovos acompanha a clorofila e a temperatura; gelo e temperatura andam em sentidos opostos.",
  "Tabela: table_c3b_03_correlacoes.", fonte_dados)
legenda4 <- paste(strwrap(legenda4, width = 100), collapse = "\n")

fig4 <- ggplot(matriz, aes(x = coluna, y = linha, fill = rho_exato)) +
  geom_tile(colour = "white", linewidth = 1.2) +
  geom_text(aes(label = texto, fontface = negrito), size = 3, lineheight = 0.9) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B", limits = c(-1, 1),
                       name = "rho de\nSpearman") +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = NULL, title = "Quais variáveis andam juntas?", caption = legenda4) +
  theme(panel.grid = element_blank(), axis.ticks = element_blank(), axis.text = element_text(size = 9),
        panel.border = element_blank(), plot.title = element_text(size = 10))

ggsave("output/cap3b/figures/fig_c3b_04_correlacoes.png", fig4,
       width = 7.2, height = 4.6, dpi = 300, device = ragg::agg_png, bg = "white")


# 6. Tabela-síntese: os números que sustentam as conclusões --------------------------------
# Lê as tabelas do Capítulo 2b (já calculadas) e junta com as deste passo.
if (!file.exists("output/cap2b/tables/table_c2b_03_coeficientes.csv")) {
  stop("Rode antes o Capítulo 2b: analysis/cap2b_arkv/run_cap2b.R")
}
pasta_2b <- "output/cap2b/tables/"
uni <- read.csv(paste0(pasta_2b, "table_c2b_02_cada_variavel.csv"), stringsAsFactors = FALSE)
coe <- read.csv(paste0(pasta_2b, "table_c2b_03_coeficientes.csv"),  stringsAsFactors = FALSE)
shp <- read.csv(paste0(pasta_2b, "table_c2b_03_shapley.csv"),       stringsAsFactors = FALSE)
tst <- read.csv(paste0(pasta_2b, "table_c2b_03_testes.csv"),        stringsAsFactors = FALSE)
itr <- read.csv(paste0(pasta_2b, "table_c2b_03_interacao.csv"),     stringsAsFactors = FALSE)

# Linhas de cada tabela que vamos usar
uni_chl  <- uni[uni$variable == "Chlorophyll (log)", ]
uni_temp <- uni[uni$variable == "Temperature", ]
uni_gelo <- uni[uni$variable == "Ice cover", ]
coe_chl  <- coe[coe$variable == "Chlorophyll (log)", ]
coe_temp <- coe[coe$variable == "Temperature", ]
coe_gelo <- coe[coe$variable == "Ice cover", ]
sh_chl   <- shp$share_pct[shp$variable == "Chlorophyll (log)"]
sh_temp  <- shp$share_pct[shp$variable == "Temperature"]
sh_gelo  <- shp$share_pct[shp$variable == "Ice cover"]
cor_gelo_temp <- correl[correl$a == "temp_mean" & correl$b == "ice_cover", ]
quadratico    <- tst[tst$test == "Quadratic term of log(Chl)", ]
reset         <- tst[tst$test == "RESET (unmodelled curvature)", ]
interacao     <- tst[tst$test == "Interaction log(Chl) x temperature", ]
rho_frio      <- itr$rho[grepl("cold", itr$check)]
rho_inter     <- itr$rho[grepl("intermediate", itr$check)]
rho_quente    <- itr$rho[grepl("warm", itr$check)]
r2_conjunto   <- summary(lm(y ~ lchl + temp_mean + ice_cover, data = d))$r.squared

sintese <- data.frame(
  finding = c("Food (chlorophyll) is associated with egg production",
              "Temperature is associated with egg production",
              "Ice cover alone",
              "Joint model: chlorophyll, holding temperature and ice fixed",
              "Joint model: temperature, holding chlorophyll and ice fixed",
              "Joint model: ice, holding chlorophyll and temperature fixed",
              "Share of explained variance (Shapley)",
              "Variance explained by the three variables together",
              "Ice and temperature move together",
              "Transects differ in egg production and chlorophyll",
              "Transects do not differ clearly in temperature and ice",
              "Stations without spawning occur only in T3 and T4",
              "Food response saturates (curvature)",
              "Food effect weaker in warm water (exploratory)"),
  statistic = c(
    sprintf("Spearman rho = %.2f (95%% CI %.2f to %.2f)", uni_chl$rho,  uni_chl$rho_low,  uni_chl$rho_high),
    sprintf("Spearman rho = %.2f (95%% CI %.2f to %.2f)", uni_temp$rho, uni_temp$rho_low, uni_temp$rho_high),
    sprintf("Spearman rho = %.2f (95%% CI %.2f to %.2f)", uni_gelo$rho, uni_gelo$rho_low, uni_gelo$rho_high),
    sprintf("x%.1f eggs per unit of log(Chl); standardized %.2f", coe_chl$factor_per_unit, coe_chl$standardized),
    sprintf("x%.1f eggs per degC; standardized %.2f", coe_temp$factor_per_unit, coe_temp$standardized),
    sprintf("coefficient %.2f (95%% CI %.2f to %.2f)", coe_gelo$estimate, coe_gelo$ci_low, coe_gelo$ci_high),
    sprintf("chlorophyll %.0f%%, temperature %.0f%%, ice %.0f%%", sh_chl, sh_temp, sh_gelo),
    sprintf("R2 = %.2f of log(eggs + c)", r2_conjunto),
    sprintf("Spearman rho = %.2f", cor_gelo_temp$rho),
    sprintf("Kruskal-Wallis epsilon2 = %.2f (eggs) and %.2f (chlorophyll)", kw$epsilon2[1], kw$epsilon2[2]),
    sprintf("Kruskal-Wallis epsilon2 = %.2f (temperature) and %.2f (ice)", kw$epsilon2[3], kw$epsilon2[4]),
    sprintf("T1 %s, T2 %s, T3 %s, T4 %s (Fisher exact test)", kw[5, 2], kw[5, 3], kw[5, 4], kw[5, 5]),
    sprintf("RESET test; quadratic term of log(Chl) t = %.2f", quadratico$statistic),
    sprintf("Spearman rho egg x chlorophyll: cold %.2f, intermediate %.2f, warm %.2f", rho_frio, rho_inter, rho_quente)),
  p = c(uni_chl$p_spearman, uni_temp$p_spearman, uni_gelo$p_spearman,
        coe_chl$p, coe_temp$p, coe_gelo$p,
        NA, NA,
        cor_gelo_temp$p,
        max(kw$p[1:2]), min(kw$p[3:4]), kw$p[5],
        reset$p, interacao$p),
  source = c(rep("table_c2b_02_cada_variavel", 3), rep("table_c2b_03_coeficientes", 3), "table_c2b_03_shapley",
             "table_c2b_03_coeficientes", "table_c3b_03_correlacoes", rep("table_c3b_02_transectos", 3),
             "table_c2b_03_testes", "table_c2b_03_interacao"))
sintese$p <- signif(sintese$p, 3)
write.csv(sintese, "output/cap3b/tables/table_c3b_04_sintese.csv", row.names = FALSE)
print(sintese, row.names = FALSE)
cat("Passo 02 concluído.\n")
