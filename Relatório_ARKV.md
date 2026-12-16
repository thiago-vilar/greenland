# Capítulo 3b — Relatório da planilha ARKV.csv

**Produção de ovos de *Calanus finmarchicus*, alimento, temperatura e gelo em 48 estações do Mar da Groenlândia (RV *Polarstern*, ARK V/2, junho de 1988)**

Este relatório usa **exclusivamente** a planilha `data/raw/ARKV.csv`. Mostra todos os seus dados, estação por estação, resume as análises estatísticas de forma geral e simplificada e tira conclusões apoiadas em testes estatísticos. As análises detalhadas estão no [Capítulo 2b](capitulo2-b_ARKV_estatistica.md), que usa a mesma planilha. Os capítulos com outras fontes de dados são o [Capítulo 1](README.md) (descrição, mapas, CTD, nutrientes) e o [Capítulo 2a](capitulo2-a_estatistica.md).

**Sumário**
1. [Resumo](#1-resumo)
2. [A planilha](#2-a-planilha)
3. [Todos os dados, estação por estação](#3-todos-os-dados-estação-por-estação)
4. [As regiões diferem? Comparação entre transectos](#4-as-regiões-diferem-comparação-entre-transectos)
5. [Quais variáveis andam juntas?](#5-quais-variáveis-andam-juntas)
6. [O que explica a produção de ovos?](#6-o-que-explica-a-produção-de-ovos)
7. [Conclusões com base estatística](#7-conclusões-com-base-estatística)
8. [Limitações](#8-limitações)
9. [Como reproduzir](#9-como-reproduzir)
10. [Referências](#10-referências)

---

## 1. Resumo

Em junho de 1988, a produção de ovos do copépode *Calanus finmarchicus* foi medida em 48 estações, junto com a clorofila *a* integrada (alimento), a temperatura média da água e a cobertura de gelo. Com apenas esses dados:

- **O alimento é o principal fator.** A clorofila é a variável que mais acompanha a produção de ovos (correlação de Spearman 0,67; p < 0,001) e responde por 68% da variância explicada no modelo com as três variáveis.
- **A temperatura acrescenta um efeito próprio, menor** (27% da variância explicada): com o mesmo alimento e o mesmo gelo, cada °C a mais está associado a 2,4 vezes mais ovos.
- **O gelo não tem efeito próprio.** A relação negativa fraca que ele mostra sozinho (p = 0,087) vem de o gelo estar sobre água fria (correlação gelo × temperatura −0,68).
- **As regiões diferem.** O transecto mais ao sul (T1) teve a clorofila mais alta e nenhuma estação sem desova; as 12 estações sem desova estão todas nos transectos do norte, T3 e T4 (teste exato de Fisher, p = 0,003).
- As três variáveis juntas explicam **54%** da variação do log da produção de ovos. A resposta ao alimento **satura**, e o efeito do alimento parece menor na água quente (resultado exploratório).

---

## 2. A planilha

| Coluna | Significado | Unidade |
|---|---|---|
| `Transect` | transecto (corte hidrobiológico), de 1 (sul) a 4 (norte) | – |
| `Station` | número da estação do navio | – |
| `eggs fem day` | **produção de ovos**: ovos postos por fêmea em 24 h de incubação | ovos fêmea⁻¹ dia⁻¹ |
| `ice cover` | **cobertura de gelo** na superfície | fração, 0 (sem gelo) a 1 (gelo fechado) |
| `chl int` | **clorofila *a* integrada** na coluna d'água, medida do alimento (fitoplâncton) | mg m⁻² |
| `Tmean` | **temperatura média** da coluna d'água | °C |

| Transecto | Latitude aproximada | Datas (1988) | Estações |
|---|---|---|---|
| T1 | 72 °N | 9–10 de junho | 10 (39–48) |
| T2 | 75 °N | 17–20 de junho | 11 (65–75) |
| T3 | 76,5 °N | 21–22 de junho | 8 (80–87) |
| T4 | 79 °N (Estreito de Fram) | 25–29 de junho | 19 (96–114) |

**Origem.** A planilha foi entregue pelo próprio H.-J. Hirche (Alfred-Wegener-Institut), responsável pelos experimentos, ao orientador deste trabalho (dados não publicados). O método está descrito no relatório da expedição (Spindler 1989); os valores de T4 coincidem com os publicados por Hirche et al. (1991). A planilha não traz coordenadas, datas nem a profundidade de integração da clorofila. Latitudes e datas da tabela acima vêm do relatório da expedição, apenas para situar o leitor; nenhuma análise as usa.

**Definição usada.** Uma estação é classificada como **sem desova** quando a produção é menor que 0,1 ovo fêmea⁻¹ dia⁻¹. São 12 estações: 6 com zero e 6 com valores entre 0,01 e 0,07.

---

## 3. Todos os dados, estação por estação

**Scripts:** `analysis/cap3b_relatorio_arkv/01_estacoes.R`

![Figura C3b.1](output/cap3b/figures/fig_c3b_01_estacoes.png)

**Figura C3b.1.** As quatro variáveis em cada estação, separadas por transecto. x = estação sem desova.

![Figura C3b.2](output/cap3b/figures/fig_c3b_02_mapa_calor.png)

**Figura C3b.2.** Valor de cada variável em cada estação. O número é o valor medido; a cor diz quanto ele está acima (vermelho) ou abaixo (azul) da média das 48 estações, em desvios-padrão.

**O que as figuras mostram:**
- **T1 (sul, início de junho):** clorofila muito alta em quase todas as estações (38 a 211 mg m⁻²), água fria (abaixo de 0 °C, exceto a estação 41) e produção de ovos sempre presente, com os dois maiores valores do cruzeiro (estações 44 e 47, cerca de 12 ovos).
- **T2:** produção alta nas primeiras estações (65 a 69, até 10,7 ovos), onde a clorofila é maior e há pouco gelo; baixa nas estações seguintes, com mais gelo.
- **T3:** clorofila baixa em quase todas as estações; quatro estações sem desova (82, 84, 85 e 86), em água fria.
- **T4 (norte, fim de junho):** dois setores bem distintos. Nas estações 96 a 106, água quente (0,5 a 2,8 °C), sem gelo até a 104, clorofila moderada e produção de ovos de até 8,9. Nas estações 107 a 114, água fria (−1,2 a −1,7 °C), gelo em todas (0,2 a 0,9) e clorofila baixa: nenhuma desova.

**Tabela completa** (`output/cap3b/tables/table_c3b_01_dados.csv`):

| Transecto | Estação | Ovos fêmea⁻¹ dia⁻¹ | Clorofila *a* (mg m⁻²) | Temperatura (°C) | Gelo (0–1) | Desova |
|---|---|---|---|---|---|---|
| T1 | 39 | 1,34 | 78,8 | -1,62 | 0,05 | sim |
| T1 | 40 | 2,30 | 210,6 | -1,10 | 0,10 | sim |
| T1 | 41 | 0,46 | 118,7 | 0,60 | 0,15 | sim |
| T1 | 42 | 3,12 | 172,0 | -0,80 | 0,90 | sim |
| T1 | 43 | 5,15 | 125,2 | -1,35 | 0,10 | sim |
| T1 | 44 | 11,73 | 149,1 | -0,70 | 0,10 | sim |
| T1 | 45 | 5,10 | 71,5 | -1,35 | 0,30 | sim |
| T1 | 46 | 5,83 | 134,3 | -1,20 | 0,80 | sim |
| T1 | 47 | 11,96 | 64,6 | -1,43 | 0,90 | sim |
| T1 | 48 | 1,34 | 38,2 | -1,58 | 1,00 | sim |
| T2 | 65 | 5,95 | 61,3 | -0,65 | 0,00 | sim |
| T2 | 66 | 9,94 | 37,1 | -0,80 | 0,10 | sim |
| T2 | 67 | 2,91 | 22,2 | -0,75 | 0,10 | sim |
| T2 | 68 | 10,68 | 37,0 | -0,95 | 0,20 | sim |
| T2 | 69 | 4,14 | 42,1 | -0,85 | 0,40 | sim |
| T2 | 70 | 1,76 | 15,9 | 0,25 | 0,00 | sim |
| T2 | 71 | 0,20 | 12,9 | -0,35 | 0,50 | sim |
| T2 | 72 | 0,23 | 9,5 | -0,75 | 0,40 | sim |
| T2 | 73 | 0,84 | 9,0 | -1,00 | 0,60 | sim |
| T2 | 74 | 1,06 | 15,8 | -1,25 | 0,70 | sim |
| T2 | 75 | 0,18 | 17,8 | -1,16 | 0,60 | sim |
| T3 | 80 | 1,03 | 42,7 | -0,34 | 0,00 | sim |
| T3 | 81 | 1,80 | 11,5 | -0,10 | 0,00 | sim |
| T3 | 82 | 0,07 | 13,1 | -0,50 | 0,00 | **não** |
| T3 | 83 | 1,39 | 32,6 | -1,00 | 0,00 | sim |
| T3 | 84 | 0,01 | 9,1 | -0,90 | 0,00 | **não** |
| T3 | 85 | 0,00 | 7,4 | -1,50 | 0,10 | **não** |
| T3 | 86 | 0,00 | 17,8 | -1,40 | 0,30 | **não** |
| T3 | 87 | 4,94 | 9,6 | -1,35 | 0,50 | sim |
| T4 | 96 | 2,52 | 32,3 | 1,00 | 0,00 | sim |
| T4 | 97 | 0,68 | 35,0 | 1,20 | 0,00 | sim |
| T4 | 98 | 7,64 | 32,8 | 2,55 | 0,00 | sim |
| T4 | 99 | 6,55 | 25,9 | 2,75 | 0,00 | sim |
| T4 | 100 | 8,91 | 26,7 | 2,30 | 0,00 | sim |
| T4 | 101 | 2,96 | 25,4 | 2,25 | 0,00 | sim |
| T4 | 102 | 4,68 | 26,6 | 2,12 | 0,00 | sim |
| T4 | 103 | 2,30 | 15,5 | 1,65 | 0,00 | sim |
| T4 | 104 | 0,56 | 17,2 | 1,05 | 0,00 | sim |
| T4 | 105 | 0,85 | 9,1 | 0,75 | 0,30 | sim |
| T4 | 106 | 2,07 | 7,4 | 0,50 | 0,80 | sim |
| T4 | 107 | 0,03 | 8,1 | -1,57 | 0,85 | **não** |
| T4 | 108 | 0,00 | 8,1 | -1,54 | 0,85 | **não** |
| T4 | 109 | 0,00 | 9,8 | -1,67 | 0,90 | **não** |
| T4 | 110 | 0,03 | 7,0 | -1,41 | 0,90 | **não** |
| T4 | 111 | 0,06 | 9,9 | -1,28 | 0,50 | **não** |
| T4 | 112 | 0,03 | 9,1 | -1,30 | 0,70 | **não** |
| T4 | 113 | 0,00 | 11,7 | -1,22 | 0,20 | **não** |
| T4 | 114 | 0,00 | 8,9 | -1,28 | 0,20 | **não** |

---

## 4. As regiões diferem? Comparação entre transectos

**Script:** `analysis/cap3b_relatorio_arkv/02_transectos_correlacoes.R`

- **O que foi feito:** cada variável foi comparada entre os quatro transectos.
- **Como:** teste de **Kruskal-Wallis** (Kruskal & Wallis 1952), que compara as medianas de vários grupos sem supor distribuição normal; o **épsilon²** mede o tamanho da diferença, de 0 (nenhuma) a 1 (grupos sem sobreposição). A proporção de estações sem desova foi comparada pelo **teste exato de Fisher**.

![Figura C3b.3](output/cap3b/figures/fig_c3b_03_transectos.png)

**Figura C3b.3.** Cada variável por transecto. Caixa: mediana e quartis; pontos: estações.

| Variável | T1 | T2 | T3 | T4 | Teste | p |
|---|---|---|---|---|---|---|
| Produção de ovos, mediana [mín–máx] | 4,11 [0,46–11,96] | 1,76 [0,18–10,68] | 0,55 [0–4,94] | 0,68 [0–8,91] | Kruskal-Wallis, ε² = 0,19 | **0,031** |
| Clorofila, mediana [mín–máx] | 122 [38–211] | 17,8 [9,0–61,3] | 12,3 [7,4–42,7] | 11,7 [7,0–35,0] | Kruskal-Wallis, ε² = 0,52 | **< 0,001** |
| Temperatura, mediana [mín–máx] | −1,27 [−1,62–0,60] | −0,80 [−1,25–0,25] | −0,95 [−1,50–−0,10] | 0,75 [−1,67–2,75] | Kruskal-Wallis, ε² = 0,12 | 0,14 |
| Gelo, mediana [mín–máx] | 0,22 [0,05–1,00] | 0,40 [0–0,70] | 0 [0–0,50] | 0,20 [0–0,90] | Kruskal-Wallis, ε² = 0,13 | 0,12 |
| Estações sem desova | 0 de 10 | 0 de 11 | 4 de 8 | 8 de 19 | Fisher | **0,003** |

- **Resultado:** os transectos diferem muito na clorofila (ε² = 0,52, a maior diferença): T1 tem de sete a dez vezes mais clorofila que os demais. Diferem também na produção de ovos (ε² = 0,19), que é maior no sul, e na proporção de estações sem desova, que só aparecem em T3 e T4. Temperatura e gelo variam mais **dentro** de cada transecto do que entre eles, e não diferem significativamente.
- **Interpretação:** as diferenças entre regiões na produção de ovos acompanham as diferenças no alimento. Mas os transectos também diferem em latitude e data (T1 foi amostrado três semanas antes de T4), e a planilha não permite separar essas causas.

---

## 5. Quais variáveis andam juntas?

- **O que foi feito:** correlação entre todos os pares de variáveis.
- **Como:** correlação de **Spearman** (Spearman 1904), que usa a ordem dos valores e não depende da forma da relação; vai de −1 a +1.

![Figura C3b.4](output/cap3b/figures/fig_c3b_04_correlacoes.png)

**Figura C3b.4.** Correlação de Spearman entre cada par de variáveis (48 estações). * = p < 0,05.

| Par | rho | p | Leitura |
|---|---|---|---|
| Produção de ovos × clorofila | **+0,67** | < 0,001 | mais alimento, mais ovos |
| Produção de ovos × temperatura | **+0,38** | 0,008 | água mais quente, mais ovos |
| Produção de ovos × gelo | −0,25 | 0,087 | tendência fraca, não significativa |
| Gelo × temperatura | **−0,68** | < 0,001 | o gelo está sobre água fria |
| Gelo × clorofila | −0,22 | 0,13 | não significativa |
| Clorofila × temperatura | +0,15 | 0,31 | não significativa |

- **Interpretação:** clorofila e temperatura não se correlacionam entre si (0,15). Por isso, cada uma pode trazer uma contribuição própria para explicar os ovos. Já o gelo e a temperatura andam fortemente juntos (−0,68): só um modelo com as duas ao mesmo tempo diz qual delas importa (seção 6).

---

## 6. O que explica a produção de ovos?

Resumo das análises do [Capítulo 2b](capitulo2-b_ARKV_estatistica.md), que tem os detalhes, os testes de diagnóstico e as figuras completas.

**Cada variável sozinha:**

![Figura C2b.2](output/cap2b/figures/fig_c2b_02_cada_variavel.png)

**Figura C2b.2** (Capítulo 2b). Cada variável contra a produção de ovos, com a regressão simples e o intervalo de confiança de 95%.

**As três variáveis juntas:** regressão linear múltipla de log(ovos + c) contra log(clorofila), temperatura e gelo, ajustada com as 48 estações. O log é usado porque a produção de ovos tem poucas estações com valores muito altos; c = 0,005 permite incluir as estações com zero.

![Figura C2b.3](output/cap2b/figures/fig_c2b_03_modelo_conjunto.png)

**Figura C2b.3** (Capítulo 2b). a) Efeito de cada variável com as outras fixas; b) parcela da variância explicada; c) efeito parcial de cada variável.

| Variável | Efeito, com as outras fixas | p | Parcela do R² (Grömping 2007) |
|---|---|---|---|
| Clorofila | dobrar a clorofila → cerca de 3 vezes mais ovos | < 0,001 | **68%** |
| Temperatura | +1 °C → 2,4 vezes mais ovos | < 0,001 | 27% |
| Gelo | nenhum efeito detectável | 0,43 | 5% |
| **Modelo inteiro** | **R² = 0,54** | < 0,001 | 100% |

**Confiabilidade do modelo:** os resíduos seguem a distribuição normal (Shapiro & Wilk 1965, p = 0,82) e têm variância constante (Breusch-Pagan na versão de Koenker 1981, p = 0,25), o que valida os testes. Há, porém, uma curvatura não capturada pelas retas (teste RESET de Ramsey 1969, p < 0,001), que vem da **saturação**: a produção deixa de subir quando há muito alimento. Os coeficientes descrevem tendências médias, não valores exatos.

**Resultado exploratório:** o efeito do alimento parece depender da temperatura. Na água fria (abaixo de −1 °C) e na intermediária, ovos e clorofila sobem juntos (rho = 0,73 e 0,70); na água quente (acima de 0 °C), não (rho = 0,09). Como as estações quentes são quase todas de T4, esse resultado é uma pista, não uma conclusão (Capítulo 2b, seção 8).

---

## 7. Conclusões com base estatística

Cada conclusão vem com o teste que a sustenta (tabela `output/cap3b/tables/table_c3b_04_sintese.csv`).

| # | Conclusão | Evidência estatística |
|---|---|---|
| 1 | **O alimento é o principal determinante da produção de ovos.** | Spearman 0,67 (IC 95% 0,48 a 0,79), p < 0,001; no modelo conjunto, efeito padronizado 0,62 e 68% da variância explicada, p < 0,001 |
| 2 | **A temperatura tem efeito positivo próprio, menor que o do alimento.** | Spearman 0,38, p = 0,008; com alimento e gelo fixos, 2,4 vezes mais ovos por °C, p < 0,001; 27% da variância explicada |
| 3 | **O gelo não afeta a produção de ovos diretamente.** | Sozinho: Spearman −0,25, p = 0,087; com temperatura e alimento fixos: p = 0,43. Gelo e temperatura: Spearman −0,68, p < 0,001 |
| 4 | **Juntas, as três variáveis explicam pouco mais da metade da variação.** | R² = 0,54 (log da produção de ovos); teste F do modelo p < 0,001 |
| 5 | **A resposta ao alimento satura.** | Termo quadrático do log da clorofila negativo, p = 0,045; teste RESET p < 0,001 |
| 6 | **O sul (T1) foi a região mais produtiva; a falta de desova ficou restrita ao norte.** | Clorofila: Kruskal-Wallis p < 0,001, ε² = 0,52; produção de ovos: p = 0,031, ε² = 0,19; estações sem desova só em T3 e T4: Fisher p = 0,003 |
| 7 | *Exploratória:* **na água quente, a produção deixa de acompanhar o alimento.** | Interação clorofila × temperatura p = 0,002; rho por classe: fria 0,73, intermediária 0,70, quente 0,09; enfraquece com outra constante do log (p = 0,09 com c = 1) |

**Resposta à pergunta do desafio.** Com os dados da planilha, a produtividade secundária ao largo da Groenlândia, em junho de 1988, foi determinada principalmente pela **disponibilidade de alimento** (clorofila) e, em segundo plano, pela **temperatura da água**. O **gelo** não teve efeito direto: sua aparente influência é a da água fria que ele cobre. A hipótese do estudo fica **apoiada** quanto ao alimento e à temperatura e **não apoiada** quanto ao gelo.

---

## 8. Limitações

- **Só quatro variáveis.** A planilha não traz salinidade nem massa d'água. Com essas informações, o [Capítulo 2a](capitulo2-a_estatistica.md) mostra que a massa d'água explica mais que a temperatura: parte do "efeito da temperatura" deste relatório é efeito da água atlântica, mais quente e salina.
- **Região e data confundidas.** Cada transecto foi amostrado numa região e numa semana diferentes; as diferenças entre transectos não se separam da época do ano.
- **Associação, não causa.** São observações de campo, não experimentos: as relações mostram o que varia junto, não o que causa o quê.
- **Ajuste dentro da amostra.** Todas as análises usam as 48 estações, sem separação em treino e teste; o R² descreve o ajuste a estas estações, não a previsão de estações novas.
- **Poucas estações por transecto** (8 a 19): as comparações entre transectos têm pouco poder para diferenças moderadas.
- **Dados não publicados.** Só os valores de T4 foram conferidos com uma publicação (Hirche et al. 1991).

---

## 9. Como reproduzir

No RStudio, com `greenland.Rproj` aberto, digite no Console:

```r
source("analysis/cap2b_arkv/run_cap2b.R")          # análises do Capítulo 2b (necessárias antes)
source("analysis/cap3b_relatorio_arkv/run_cap3b.R") # este relatório, menos de 1 minuto
```

| Script | O que faz | Produtos |
|---|---|---|
| `01_estacoes.R` | todos os dados, estação por estação | `table_c3b_01_dados`; Figuras C3b.1 e C3b.2 |
| `02_transectos_correlacoes.R` | comparação entre transectos, correlações e síntese | `table_c3b_02_transectos`, `table_c3b_03_correlacoes`, `table_c3b_04_sintese`; Figuras C3b.3 e C3b.4 |

Programas: R (R Core Team 2025) e `ggplot2` (Wickham 2016). Cada script é independente (pacotes, cores e constantes na seção 0). Tabelas em `output/cap3b/tables/` (em inglês, como todas as tabelas do projeto), figuras em `output/cap3b/figures/`. O `run_cap3b.R` confere o MD5 de `data/raw/ARKV.csv` e grava `output/cap3b/lineage.csv` e `output/cap3b/session_info.txt`.

---

## 10. Referências

Norma ABNT NBR 6023:2018. Lista completa do repositório em `papers/referencias_ABNT.md`.

- GRÖMPING, U. Estimators of relative importance in linear regression based on variance decomposition. **The American Statistician**, v. 61, n. 2, p. 139-147, 2007. DOI: 10.1198/000313007x188252. Disponível em: https://doi.org/10.1198/000313007x188252. Acesso em: 16 dez. 2026.
- HIRCHE, H.-J. **Produção de ovos de *Calanus finmarchicus*, clorofila integrada, cobertura de gelo e temperatura em 48 estações da expedição ARK V/2 (RV Polarstern, junho de 1988)**. Bremerhaven: Alfred-Wegener-Institut, [1988]. Dados não publicados (arquivo `ARKV.csv`), cedidos pelo autor ao orientador deste trabalho; comunicação pessoal, 2026.
- HIRCHE, H.-J. *et al*. Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. **Journal of Marine Systems**, v. 2, n. 3-4, p. 477-494, 1991. DOI: 10.1016/0924-7963(91)90048-Y. Disponível em: https://doi.org/10.1016/0924-7963(91)90048-Y. Acesso em: 10 dez. 2026.
- KOENKER, R. A note on studentizing a test for heteroscedasticity. **Journal of Econometrics**, v. 17, n. 1, p. 107-112, 1981. DOI: 10.1016/0304-4076(81)90062-2. Disponível em: https://doi.org/10.1016/0304-4076(81)90062-2. Acesso em: 16 dez. 2026.
- KRUSKAL, W. H.; WALLIS, W. A. Use of ranks in one-criterion variance analysis. **Journal of the American Statistical Association**, v. 47, n. 260, p. 583-621, 1952. DOI: 10.1080/01621459.1952.10483441. Disponível em: https://doi.org/10.1080/01621459.1952.10483441. Acesso em: 16 dez. 2026.
- R CORE TEAM. **R**: a language and environment for statistical computing. Vienna: R Foundation for Statistical Computing, 2025. Disponível em: https://www.R-project.org/. Acesso em: 10 dez. 2026. Versão usada e pacotes: `output/cap2a/session_info.txt`.
- RAMSEY, J. B. Tests for specification errors in classical linear least-squares regression analysis. **Journal of the Royal Statistical Society: Series B (Methodological)**, v. 31, n. 2, p. 350-371, 1969. DOI: 10.1111/j.2517-6161.1969.tb00796.x. Disponível em: https://doi.org/10.1111/j.2517-6161.1969.tb00796.x. Acesso em: 16 dez. 2026.
- SHAPIRO, S. S.; WILK, M. B. An analysis of variance test for normality (complete samples). **Biometrika**, v. 52, n. 3-4, p. 591-611, 1965. DOI: 10.1093/biomet/52.3-4.591. Disponível em: https://doi.org/10.1093/biomet/52.3-4.591. Acesso em: 16 dez. 2026.
- SPEARMAN, C. The proof and measurement of association between two things. **The American Journal of Psychology**, v. 15, n. 1, p. 72-101, 1904. DOI: 10.2307/1412159. Disponível em: https://doi.org/10.2307/1412159. Acesso em: 16 dez. 2026.
- SPINDLER, M. (ed.). **Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988**. Bremerhaven: Alfred-Wegener-Institut für Polar- und Meeresforschung, 1989. 197 p. (Berichte zur Polarforschung, 59). DOI: 10.2312/BzP_0059_1989. Disponível em: https://doi.org/10.2312/BzP_0059_1989. Acesso em: 10 dez. 2026.
- WICKHAM, H. **ggplot2**: elegant graphics for data analysis. 2. ed. Cham: Springer, 2016. (Use R!). DOI: 10.1007/978-3-319-24277-4. Disponível em: https://doi.org/10.1007/978-3-319-24277-4. Acesso em: 10 dez. 2026.
