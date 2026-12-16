# =============================================================================
# 02_transectos_correlacoes.R  –  Capítulo 3b, passo 2: transectos e relações
# -----------------------------------------------------------------------------
# O QUE FAZ : (1) compara os quatro transectos em cada variável;
#             (2) mede a correlação entre todos os pares de variáveis;
#             (3) reúne, numa tabela-síntese, os resultados que sustentam as
#                 conclusões do relatório (incluindo os do Capítulo 2b).
# POR QUÊ   : o relatório precisa responder, de forma geral e simples: as
#             regiões (transectos) diferem? quais variáveis andam juntas? o que
#             explica a produção de ovos?
# COMO      :
#   - teste de Kruskal-Wallis: compara as medianas de vários grupos sem supor
#     distribuição normal (usa os postos). p < 0,05 = pelo menos um transecto
#     difere. Tamanho do efeito: épsilon² = H / (n - 1), de 0 (nenhuma diferença)
#     a 1 (os grupos não se sobrepõem);
#   - teste exato de Fisher: a proporção de estações sem desova difere entre
#     transectos?
#   - correlação de Spearman entre todos os pares de variáveis, com valor-p.
#   Todas as análises usam as 48 estações; não há separação em treino e teste.
# ENTRA     : data/raw/ARKV.csv; tabelas do Capítulo 2b (output/cap2b/tables/)
# SAI       : output/cap3b/tables/table_c3b_02_transectos.csv
#             output/cap3b/tables/table_c3b_03_correlacoes.csv
#             output/cap3b/tables/table_c3b_04_sintese.csv
#             output/cap3b/figures/fig_c3b_03_transectos.png
#             output/cap3b/figures/fig_c3b_04_correlacoes.png
# =============================================================================
source("R/cap3b_setup.R")
d <- arkv()
d$spawning <- d$egg_production >= LIMIAR_DESOVA
n <- nrow(d)

# 1. Transectos: resumo e Kruskal-Wallis ---------------------------------------------
med_faixa <- function(x) sprintf("%.2f [%.2f-%.2f]", median(x), min(x), max(x))
kw <- do.call(rbind, lapply(names(VAR4), function(v) {
  k <- kruskal.test(d[[v]] ~ d$transect)
  por <- tapply(d[[v]], d$transect, med_faixa)
  data.frame(variable = VAR4_EN[[v]], T1 = por[["T1"]], T2 = por[["T2"]], T3 = por[["T3"]], T4 = por[["T4"]],
             kruskal_H = round(unname(k$statistic), 2), df = unname(k$parameter),
             p = signif(k$p.value, 3), epsilon2 = round(unname(k$statistic) / (n - 1), 2))
}))
tb_desova <- table(d$transect, d$spawning)
fis <- fisher.test(tb_desova)
kw <- rbind(kw, data.frame(variable = "Stations without spawning (< 0.1 eggs), n of N",
                           T1 = sprintf("%d of %d", tb_desova["T1", "FALSE"], sum(tb_desova["T1", ])),
                           T2 = sprintf("%d of %d", tb_desova["T2", "FALSE"], sum(tb_desova["T2", ])),
                           T3 = sprintf("%d of %d", tb_desova["T3", "FALSE"], sum(tb_desova["T3", ])),
                           T4 = sprintf("%d of %d", tb_desova["T4", "FALSE"], sum(tb_desova["T4", ])),
                           kruskal_H = NA, df = NA, p = signif(fis$p.value, 3), epsilon2 = NA))
names(kw)[2:5] <- paste0(names(kw)[2:5], "_median_[min-max]")
salva_tab3(kw, "table_c3b_02_transectos")
print(kw, row.names = FALSE)

# Figura 3: distribuição de cada variável por transecto, com o resultado do teste
longo <- do.call(rbind, lapply(names(VAR4), function(v)
  data.frame(transect = d$transect, variavel = VAR4[[v]], valor = d[[v]])))
longo$variavel <- factor(longo$variavel, levels = VAR4)
rot <- data.frame(variavel = factor(VAR4, levels = VAR4),
                  texto = sprintf("Kruskal-Wallis %s\népsilon² = %s", fmt_p(kw$p[1:4]), virgula(kw$epsilon2[1:4])))
# Título escrito a partir do resultado do teste (p < 0,05 = difere)
CURTO4 <- c("ovos", "clorofila", "temperatura", "gelo")
dif <- CURTO4[kw$p[1:4] < ALFA]; nao <- CURTO4[kw$p[1:4] >= ALFA]
titulo3 <- paste0("Os transectos diferem em ", paste(dif, collapse = " e "),
                  if (length(nao)) paste0("; não em ", paste(nao, collapse = " e ")) else "")
set.seed(SEMENTE)
fig3 <- ggplot(longo, aes(transect, valor, fill = transect)) +
  geom_boxplot(width = 0.55, outlier.shape = NA, alpha = 0.45, colour = "grey30") +
  geom_jitter(aes(colour = transect), width = 0.12, height = 0, size = 1.6, alpha = 0.9) +
  geom_text(data = rot, aes(x = 0.55, y = Inf, label = texto), hjust = 0, vjust = 1.2, size = 2.6,
            lineheight = 0.95, inherit.aes = FALSE) +
  facet_wrap(~ variavel, scales = "free_y", nrow = 1) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.3))) +
  scale_fill_manual(values = COL_TRANSECT, guide = "none") +
  scale_colour_manual(values = COL_TRANSECT, guide = "none") +
  labs(x = "Transecto (de sul para norte)", y = NULL,
       title = titulo3) +
  theme(strip.text = element_text(size = 8), plot.title = element_text(size = 10))
fig3 <- fig3 + labs(caption = wrap(paste(
  "Caixa: mediana e quartis; pontos: estações. Kruskal-Wallis testa se as medianas dos transectos diferem (p < 0,05 = diferem);",
  "épsilon² mede o tamanho da diferença (0 = nenhuma, 1 = máxima). Tabela: table_c3b_02_transectos.", NOTA_ARKV), 125))
salva_fig3(fig3, "fig_c3b_03_transectos", height = 4.4)

# 2. Correlações entre todas as variáveis ----------------------------------------------
pares <- t(combn(names(VAR4), 2))
cr <- do.call(rbind, lapply(seq_len(nrow(pares)), function(i) {
  a <- pares[i, 1]; b <- pares[i, 2]
  t <- suppressWarnings(cor.test(d[[a]], d[[b]], method = "spearman", exact = FALSE))
  data.frame(variable_1 = VAR4_EN[[a]], variable_2 = VAR4_EN[[b]], n = n,
             rho = round(unname(t$estimate), 2), p = signif(t$p.value, 3))
}))
salva_tab3(cr, "table_c3b_03_correlacoes")
print(cr, row.names = FALSE)

curto <- c(egg_production = "Produção de ovos", chl_integrated = "Clorofila", temp_mean = "Temperatura",
           ice_cover = "Gelo")
mat <- expand.grid(a = names(VAR4), b = names(VAR4), stringsAsFactors = FALSE)
mat$rho <- mapply(function(a, b) cor(d[[a]], d[[b]], method = "spearman"), mat$a, mat$b)
mat$p   <- mapply(function(a, b) if (a == b) NA else
  suppressWarnings(cor.test(d[[a]], d[[b]], method = "spearman", exact = FALSE))$p.value, mat$a, mat$b)
mat$ia <- match(mat$a, names(VAR4)); mat$ib <- match(mat$b, names(VAR4))
mat <- mat[mat$ia > mat$ib, ]                       # só o triângulo inferior, sem a diagonal
mat$A <- factor(curto[mat$a], levels = curto); mat$B <- factor(curto[mat$b], levels = rev(curto))
mat$rotulo <- paste0(ifelse(mat$rho > 0, "+", ""), virgula(mat$rho), ifelse(mat$p < 0.05, "*", ""),
                     "\n", fmt_p(mat$p))
fig4 <- ggplot(mat, aes(B, A, fill = rho)) +
  geom_tile(colour = "white", linewidth = 1.2) +
  geom_text(aes(label = rotulo, fontface = ifelse(p < 0.05, "bold", "plain")), size = 3, lineheight = 0.9) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B", limits = c(-1, 1), name = "rho de\nSpearman") +
  scale_x_discrete(position = "top") +
  labs(x = NULL, y = NULL, title = "Quais variáveis andam juntas?") +
  theme(panel.grid = element_blank(), axis.ticks = element_blank(), axis.text = element_text(size = 9),
        panel.border = element_blank(), plot.title = element_text(size = 10))
fig4 <- fig4 + labs(caption = wrap(paste(
  "Correlação de Spearman entre cada par de variáveis (48 estações). Vermelho: sobem juntas; azul: uma sobe e a outra desce.",
  "* e negrito: p < 0,05. A produção de ovos acompanha a clorofila e a temperatura; gelo e temperatura andam em sentidos opostos.",
  "Tabela: table_c3b_03_correlacoes.", NOTA_ARKV), 100))
salva_fig3(fig4, "fig_c3b_04_correlacoes", height = 4.6)

# 3. Tabela-síntese: os números que sustentam as conclusões ----------------------------------
# Lê as tabelas do Capítulo 2b (modelo conjunto, já calculado) e junta com as deste passo.
rd <- function(x) read.csv(file.path("output/cap2b/tables", paste0(x, ".csv")), stringsAsFactors = FALSE)
if (!file.exists("output/cap2b/tables/table_c2b_03_coeficientes.csv"))
  stop("Rode antes o Capítulo 2b: analysis/cap2b_arkv/run_cap2b.R")
uni  <- rd("table_c2b_02_cada_variavel"); coe <- rd("table_c2b_03_coeficientes")
shp  <- rd("table_c2b_03_shapley");       tst <- rd("table_c2b_03_testes")
itr  <- rd("table_c2b_03_interacao")
r2   <- summary(lm(y ~ lchl + temp_mean + ice_cover, data = d))$r.squared
g <- function(tab, col, key, keycol = "variable") tab[[col]][tab[[keycol]] == key]
sint <- data.frame(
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
  statistic = c(sprintf("Spearman rho = %.2f (95%% CI %.2f to %.2f)", g(uni, "rho", "Chlorophyll (log)"), g(uni, "rho_low", "Chlorophyll (log)"), g(uni, "rho_high", "Chlorophyll (log)")),
                sprintf("Spearman rho = %.2f (95%% CI %.2f to %.2f)", g(uni, "rho", "Temperature"), g(uni, "rho_low", "Temperature"), g(uni, "rho_high", "Temperature")),
                sprintf("Spearman rho = %.2f (95%% CI %.2f to %.2f)", g(uni, "rho", "Ice cover"), g(uni, "rho_low", "Ice cover"), g(uni, "rho_high", "Ice cover")),
                sprintf("x%.1f eggs per unit of log(Chl); standardized %.2f", g(coe, "factor_per_unit", "Chlorophyll (log)"), g(coe, "standardized", "Chlorophyll (log)")),
                sprintf("x%.1f eggs per degC; standardized %.2f", g(coe, "factor_per_unit", "Temperature"), g(coe, "standardized", "Temperature")),
                sprintf("coefficient %.2f (95%% CI %.2f to %.2f)", g(coe, "estimate", "Ice cover"), g(coe, "ci_low", "Ice cover"), g(coe, "ci_high", "Ice cover")),
                sprintf("chlorophyll %.0f%%, temperature %.0f%%, ice %.0f%%", g(shp, "share_pct", "Chlorophyll (log)"), g(shp, "share_pct", "Temperature"), g(shp, "share_pct", "Ice cover")),
                sprintf("R2 = %.2f of log(eggs + c)", r2),
                sprintf("Spearman rho = %.2f", g(cr, "rho", "Ice cover (fraction 0-1)", "variable_2")[g(cr, "variable_1", "Ice cover (fraction 0-1)", "variable_2") == "Mean temperature (degC)"]),
                sprintf("Kruskal-Wallis epsilon2 = %.2f (eggs) and %.2f (chlorophyll)", kw$epsilon2[1], kw$epsilon2[2]),
                sprintf("Kruskal-Wallis epsilon2 = %.2f (temperature) and %.2f (ice)", kw$epsilon2[3], kw$epsilon2[4]),
                sprintf("T1 %s, T2 %s, T3 %s, T4 %s (Fisher exact test)", kw[[2]][5], kw[[3]][5], kw[[4]][5], kw[[5]][5]),
                sprintf("RESET test; quadratic term of log(Chl) t = %.2f", g(tst, "statistic", "Quadratic term of log(Chl)", "test")),
                sprintf("Spearman rho egg x chlorophyll: cold %.2f, intermediate %.2f, warm %.2f",
                        itr$rho[grepl("cold", itr$check)], itr$rho[grepl("intermediate", itr$check)], itr$rho[grepl("warm", itr$check)])),
  p = c(g(uni, "p_spearman", "Chlorophyll (log)"), g(uni, "p_spearman", "Temperature"), g(uni, "p_spearman", "Ice cover"),
        g(coe, "p", "Chlorophyll (log)"), g(coe, "p", "Temperature"), g(coe, "p", "Ice cover"),
        NA, NA,
        g(cr, "p", "Ice cover (fraction 0-1)", "variable_2")[g(cr, "variable_1", "Ice cover (fraction 0-1)", "variable_2") == "Mean temperature (degC)"],
        max(kw$p[1:2]), min(kw$p[3:4]), kw$p[5],
        g(tst, "p", "RESET (unmodelled curvature)", "test"),
        g(tst, "p", "Interaction log(Chl) x temperature", "test")),
  source = c(rep("table_c2b_02_cada_variavel", 3), rep("table_c2b_03_coeficientes", 3), "table_c2b_03_shapley",
             "table_c2b_03_coeficientes", "table_c3b_03_correlacoes", rep("table_c3b_02_transectos", 3),
             "table_c2b_03_testes", "table_c2b_03_interacao"))
sint$p <- signif(sint$p, 3)
salva_tab3(sint, "table_c3b_04_sintese")
print(sint, row.names = FALSE)
cat("Passo 02 concluído.\n")
