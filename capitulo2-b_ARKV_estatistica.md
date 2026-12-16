# Capítulo 2b — Análises estatísticas só com a planilha ARKV.csv

**O que determina a produção de ovos de *Calanus finmarchicus* ao largo da Groenlândia? Uma análise geral, apenas com as quatro variáveis da planilha.**

Este capítulo usa **somente** o arquivo `data/raw/ARKV.csv`: 48 estações, cada uma com produção de ovos, clorofila integrada, cobertura de gelo e temperatura média. Nenhum outro dado entra aqui (nem posição, salinidade, nutrientes ou literatura). As estações são analisadas **em conjunto**, sem separar transectos. É a resposta mais direta ao desafio. O [Capítulo 2a](capitulo2-a_estatistica.md) refaz a pergunta com todas as fontes de dados e por transecto.

**Sumário**
1. [O desafio e a hipótese](#1-o-desafio-e-a-hipótese)
2. [Os dados](#2-os-dados)
3. [Como ler os resultados](#3-como-ler-os-resultados)
4. [Análise 1: conhecer as variáveis](#4-análise-1-conhecer-as-variáveis)
5. [Análise 2: cada variável contra a produção de ovos](#5-análise-2-cada-variável-contra-a-produção-de-ovos)
6. [Análise 3: as três variáveis juntas](#6-análise-3-as-três-variáveis-juntas)
7. [Análise 4: o modelo é confiável?](#7-análise-4-o-modelo-é-confiável)
8. [Análise 5 (exploratória): o efeito do alimento depende da temperatura](#8-análise-5-exploratória-o-efeito-do-alimento-depende-da-temperatura)
9. [Resposta à pergunta](#9-resposta-à-pergunta)
10. [Limitações](#10-limitações)
11. [Como rodar](#11-como-rodar)
12. [Referências](#12-referências)

---

## 1. O desafio e a hipótese

**Pergunta.** O que determina a produtividade secundária dos mares ao largo da Groenlândia?

| Papel | Variável | Unidade |
|---|---|---|
| Variável explicada (resposta) | Produção de ovos de copépode | ovos por fêmea por dia |
| Variável explicativa | Clorofila *a* integrada (alimento) | mg m⁻² |
| Variável explicativa | Temperatura média da coluna d'água | °C |
| Variável explicativa | Cobertura de gelo | fração de 0 (sem gelo) a 1 (gelo fechado) |

**Hipótese.** *A produção de ovos aumenta com o alimento (clorofila) e com a temperatura, e diminui com a cobertura de gelo; o alimento é o fator que mais explica a produção.*

Ela foi dividida em quatro partes testáveis:

| | Hipótese | Teste |
|---|---|---|
| H1 | Mais clorofila → mais ovos | coeficiente da clorofila no modelo conjunto > 0 |
| H2 | Água mais quente → mais ovos | coeficiente da temperatura > 0 |
| H3 | Mais gelo → menos ovos | coeficiente do gelo < 0 |
| H4 | O alimento é o fator que mais explica | maior parcela do R² (partição de Shapley) |

Os testes de H1 a H3 são unilaterais (a hipótese diz a direção do efeito) e recebem a correção de Holm (Holm 1979), que evita falsos positivos por fazer três testes ao mesmo tempo.

---

## 2. Os dados

| Coluna no arquivo | Nome usado | Descrição |
|---|---|---|
| Transect | `transect` | T1 a T4 (só para identificar; não entra nos modelos) |
| Station | `station` | número da estação |
| eggs fem day | `egg_production` | ovos por fêmea por dia |
| ice cover | `ice_cover` | cobertura de gelo, 0 a 1 |
| chl int | `chl_integrated` | clorofila *a* integrada, mg m⁻² |
| Tmean | `temp_mean` | temperatura média da coluna d'água, °C |

**Origem:** tabela entregue por H.-J. Hirche (Alfred-Wegener-Institut) ao orientador deste trabalho; dados não publicados. O arquivo é conferido pelo MD5 registrado em `data/raw/MANIFEST.csv` antes de cada execução.

**Duas transformações.** A produção de ovos e a clorofila são muito assimétricas: poucas estações têm valores muito altos (seção 4). Por isso as análises usam:
- **log(clorofila)**, em log natural;
- **log(ovos + c)**, com c = 0,005 ovo fêmea⁻¹ dia⁻¹, metade do menor valor positivo. A constante é necessária porque há 6 estações sem ovos, e log(0) não existe. A seção 6 mostra que as conclusões não mudam com outros valores de c.

---

## 3. Como ler os resultados

**Sem treino e teste.** Todos os modelos usam as 48 estações. Nenhuma estação é separada para teste.

| Medida | O que diz | Como ler |
|---|---|---|
| **rho de Spearman** (Spearman 1904) | se duas variáveis sobem ou descem juntas, usando só a ordem dos valores | −1 a +1; 0 = sem relação; não é afetada por valores extremos |
| **R²** | fração da variação de log(ovos + c) que o modelo explica | 0,54 = 54% |
| **Coeficiente** | quanto log(ovos + c) muda por unidade da variável, com as outras fixas | sinal = direção; tamanho = força |
| **Fator por unidade** | exp(coeficiente): por quanto a produção típica de ovos é multiplicada | 2,4 = produção 2,4 vezes maior |
| **Efeito padronizado** | efeito de +1 desvio-padrão da variável | compara variáveis com unidades diferentes |
| **Valor-p** | chance de um efeito tão grande aparecer por acaso, se o efeito real fosse zero | p < 0,05 = significativo |
| **IC 95%** | faixa de valores compatíveis com os dados | se não inclui o zero, o efeito é significativo |
| **Bootstrap** | sorteia as 48 estações com reposição 9999 vezes e recalcula | dá o IC sem supor distribuição normal (Efron 1979) |

---

## 4. Análise 1: conhecer as variáveis

**Script:** `analysis/cap2b_arkv/01_descricao.R`

- **O que foi feito:** resumo de cada variável (média, desvio-padrão, mediana, quartis, mínimo, máximo, zeros, assimetria) e histogramas.
- **Por quê:** antes de qualquer teste, é preciso conhecer a forma dos dados. Se uma variável tem poucos valores muito altos, eles dominam a média e a regressão.
- **Como:** funções básicas do R; histogramas com `ggplot2`. A assimetria vale 0 para uma distribuição simétrica e passa de 1 quando há cauda longa à direita.
- **Objetivo:** decidir a escala das análises.

![Figura C2b.1](output/cap2b/figures/fig_c2b_01_distribuicoes.png)

**Figura C2b.1.** Distribuição das quatro variáveis (48 estações). Linha cheia: média; tracejada: mediana. Em b e d, a produção de ovos e a clorofila em log.

| Variável | Média | Mediana | Mínimo | Máximo | Zeros | Assimetria |
|---|---|---|---|---|---|---|
| Produção de ovos (ovos fêmea⁻¹ dia⁻¹) | 2,82 | 1,36 | 0 | 11,96 | 6 | 1,28 |
| Clorofila *a* integrada (mg m⁻²) | 39,9 | 20,0 | 7,0 | 210,6 | 0 | 1,96 |
| Temperatura média (°C) | −0,40 | −0,88 | −1,67 | 2,75 | 0 | 1,14 |
| Cobertura de gelo (0–1) | 0,31 | 0,17 | 0 | 1 | 16 | 0,66 |

- **Resultado e interpretação:** a produção de ovos e a clorofila têm cauda longa à direita (assimetria 1,28 e 1,96); a média fica bem acima da mediana. Em log, a clorofila fica quase simétrica (0,61). A produção de ovos em log fica com assimetria −0,80, por causa das 6 estações sem ovos, que se separam à esquerda. A maior parte das estações tem água fria (mediana −0,9 °C), e 16 não têm gelo.

---

## 5. Análise 2: cada variável contra a produção de ovos

**Script:** `analysis/cap2b_arkv/02_cada_variavel.R`

- **O que foi feito:** cada variável explicativa, sozinha, contra a produção de ovos.
- **Por quê:** é a primeira análise pedida no desafio. Mostra a direção e a força de cada relação isolada.
- **Como:** duas medidas complementares:
  1. **correlação de Spearman**, com IC 95% por bootstrap;
  2. **regressão linear simples** de log(ovos + c) contra a variável: inclinação, R² e teste t da inclinação.
- **Objetivo:** ver qual variável, sozinha, acompanha melhor a produção de ovos.

![Figura C2b.2](output/cap2b/figures/fig_c2b_02_cada_variavel.png)

**Figura C2b.2.** Cada variável contra a produção de ovos (eixo y em escala log). Linha: regressão simples; faixa: IC 95% da reta.

| Variável | rho de Spearman (IC 95%) | R² | Fator por unidade | p |
|---|---|---|---|---|
| Clorofila (log) | **0,67** (0,48 a 0,79) | **0,38** | 4,97 | < 0,001 |
| Temperatura | 0,38 (0,09 a 0,62) | 0,17 | 2,25 por °C | 0,004 |
| Cobertura de gelo | −0,25 (−0,51 a 0,03) | 0,06 | 0,16 de 0 a 1 | 0,089 |

- **Resultado e interpretação:**
  - **Clorofila:** a relação mais forte. Sozinha, explica 38% da variação de log(ovos). Dobrar a clorofila multiplica a produção típica de ovos por cerca de 3 (2^1,60).
  - **Temperatura:** relação positiva e significativa, mais fraca (17%). Cada °C a mais multiplica a produção típica por 2,25.
  - **Gelo:** relação negativa fraca e **não significativa** (p = 0,089; o IC de rho inclui zero).

---

## 6. Análise 3: as três variáveis juntas

**Script:** `analysis/cap2b_arkv/03_modelo_conjunto.R`

- **O que foi feito:** um único modelo com as três variáveis:

  log(ovos + c) = b₀ + b₁·log(clorofila) + b₂·temperatura + b₃·gelo + erro

- **Por quê:** é a segunda análise pedida no desafio. As variáveis explicativas não são independentes: onde há gelo, a água é mais fria (rho = −0,68 entre gelo e temperatura). Na análise de uma por vez, o efeito do gelo pode ser o da temperatura, ou o contrário. O modelo conjunto estima o efeito de cada variável **com as outras duas mantidas fixas**.
- **Como:**
  - regressão linear múltipla com as 48 estações; IC 95% pela teoria normal e, para conferir, por bootstrap;
  - **teste F parcial:** cada variável melhora o modelo que já tem as outras duas?
  - **partição de Shapley do R²** (Grömping 2007): divide a variância explicada entre as variáveis, inclusive a parte que elas compartilham;
  - **VIF** (fator de inflação da variância): mede se as variáveis são parecidas demais entre si (acima de 5 seria preocupante);
  - **sensibilidade à constante c** do log: refaz o modelo com c = 0,1 e c = 1.
- **Objetivo:** testar a hipótese e dizer qual variável "manda".

![Figura C2b.3](output/cap2b/figures/fig_c2b_03_modelo_conjunto.png)

**Figura C2b.3.** a) Efeito padronizado de cada variável, com IC 95% e valor-p. b) Parcela do R² de cada variável (Shapley). c) Efeito parcial de cada variável: cada ponto é uma estação, com o efeito das outras duas variáveis descontado; a reta tem a inclinação do modelo conjunto.

| Variável | Coeficiente | IC 95% | IC 95% (bootstrap) | Fator por unidade | Efeito padronizado | p |
|---|---|---|---|---|---|---|
| Clorofila (log) | 1,61 | 1,07 a 2,15 | 1,07 a 2,22 | 5,0 | **0,62** | < 0,001 |
| Temperatura | 0,87 | 0,39 a 1,35 | 0,45 a 1,25 | 2,4 por °C | **0,44** | < 0,001 |
| Cobertura de gelo | 0,71 | −1,09 a 2,52 | −1,02 a 2,42 | — | 0,10 | 0,43 |

**R² = 0,54** (R² ajustado = 0,51); teste F do modelo inteiro: p < 0,001. VIF entre 1,04 e 1,44: sem colinearidade.

| Parcela do R² (Shapley) | % do explicado |
|---|---|
| Clorofila (log) | **68%** |
| Temperatura | 27% |
| Cobertura de gelo | 5% |

| Hipótese | Coeficiente | p unilateral (Holm) | Decisão |
|---|---|---|---|
| H1: mais clorofila → mais ovos | +1,61 | < 0,001 | **apoiada** |
| H2: água mais quente → mais ovos | +0,87 | < 0,001 | **apoiada** |
| H3: mais gelo → menos ovos | +0,71 (sinal oposto) | 0,79 | **não apoiada** |
| H4: o alimento é o fator que mais explica | 68% do R² | — | **apoiada** |

- **Resultado e interpretação:**
  - O **alimento** é o fator principal: o maior efeito padronizado (0,62) e 68% da variância explicada. Com a temperatura e o gelo fixos, dobrar a clorofila multiplica a produção típica de ovos por cerca de 3 (2^1,61).
  - A **temperatura** soma um efeito próprio: cada °C a mais multiplica a produção típica por 2,4, com o alimento e o gelo fixos.
  - O **gelo não tem efeito próprio.** A relação negativa fraca da análise 2 desaparece quando a temperatura entra no modelo (p = 0,43). O gelo "parecia" reduzir a produção porque está onde a água é fria.
  - **Sensibilidade a c** (`table_c2b_03_sensibilidade_c.csv`): com c = 0,1 e c = 1, clorofila e temperatura continuam positivas e significativas (p ≤ 0,013) e o gelo continua sem efeito (p ≥ 0,43). As conclusões não dependem da escolha de c.

---

## 7. Análise 4: o modelo é confiável?

**Script:** `analysis/cap2b_arkv/03_modelo_conjunto.R` (mesma execução)

- **O que foi feito:** diagnóstico dos resíduos (resíduo = valor observado − valor ajustado pelo modelo).
- **Por quê:** os intervalos e valores-p da regressão só valem se os resíduos se comportam como o modelo supõe: distribuição normal, variância constante e nenhuma curva esquecida.
- **Como:**
  - **Shapiro-Wilk** (Shapiro & Wilk 1965): os resíduos seguem a distribuição normal?
  - **Breusch-Pagan**, versão de Koenker (1981): a variância dos resíduos é constante?
  - **RESET de Ramsey** (Ramsey 1969): sobrou alguma curvatura que as retas não capturam?
  - **Distância de Cook:** alguma estação muda demais o ajuste?
- **Objetivo:** saber até onde confiar nas conclusões da análise 3.

![Figura C2b.4](output/cap2b/figures/fig_c2b_04_diagnostico.png)

**Figura C2b.4.** a) Observado contra ajustado. b) Resíduos contra ajustado, com tendência suavizada. c) Resíduos contra a distribuição normal. d) Distância de Cook de cada estação.

| Teste | Resultado | Leitura |
|---|---|---|
| Normalidade (Shapiro-Wilk) | p = 0,82 | resíduos normais |
| Variância constante (Breusch-Pagan) | p = 0,25 | variância constante |
| Curvatura (RESET) | **p < 0,001** | **há curvatura não modelada** |
| Termo quadrático da clorofila | negativo, p = 0,045 | a resposta ao alimento satura |
| Estações influentes | 1 (estação 41) | sem ela, as conclusões não mudam |

- **Resultado e interpretação:** os resíduos são normais e de variância constante, o que valida os testes. Mas eles formam um arco (Figura C2b.4b): o modelo de retas subestima as estações intermediárias e superestima as dos extremos. Duas causas, ambas confirmadas:
  1. **a resposta ao alimento satura:** a produção deixa de subir quando há muito alimento (termo quadrático negativo, p = 0,045). O [Capítulo 2a](capitulo2-a_estatistica.md#46-saturação-pelo-alimento-passo-05) estima a meia-saturação em 21 mg m⁻² de clorofila;
  2. **o efeito do alimento depende da temperatura** (análise 5).
  
  O modelo de retas é, portanto, uma **aproximação**: serve para dizer a direção e a importância relativa de cada variável, mas não para prever o número exato de ovos.

---

## 8. Análise 5 (exploratória): o efeito do alimento depende da temperatura

**Script:** `analysis/cap2b_arkv/03_modelo_conjunto.R`

- **O que foi feito:** testa se o efeito da clorofila muda com a temperatura (ou com o gelo), acrescentando ao modelo o produto das duas variáveis, chamado **interação**.
- **Por quê:** o diagnóstico (análise 4) mostrou curvatura. Uma interação é uma das explicações possíveis.
- **Como:**
  - teste F do modelo com interação contra o modelo sem ela;
  - **análise estratificada:** as estações são separadas em três classes de temperatura, e a correlação ovos × clorofila é calculada dentro de cada uma;
  - **robustez:** o teste é refeito com outros valores de c, sem as 6 estações sem ovos e sem as estações influentes.
- **Objetivo:** descrever um padrão que **não estava na hipótese**. Por isso o resultado é **exploratório**: sugere uma hipótese para estudos futuros, sem confirmá-la.

![Figura C2b.5](output/cap2b/figures/fig_c2b_05_interacao.png)

**Figura C2b.5.** a) Produção de ovos contra clorofila dentro de cada classe de temperatura, com a regressão simples e a correlação de Spearman. b) Efeito da clorofila em cada temperatura, pelo modelo com interação, com IC 95%.

| Classe de temperatura | Estações | rho ovos × clorofila | p |
|---|---|---|---|
| Fria (< −1 °C) | 22 | **0,73** | < 0,001 |
| Intermediária (−1 a 0 °C) | 13 | **0,70** | 0,008 |
| Quente (> 0 °C) | 13 (11 de T4) | 0,09 | 0,76 |

| Teste da interação clorofila × temperatura | p | ΔAIC |
|---|---|---|
| Todas as estações, c = 0,005 | **0,002** | −8,8 |
| c = 0,1 | 0,008 | −6,1 |
| c = 0,5 | 0,042 | −2,7 |
| c = 1 | 0,088 | −1,3 |
| Sem as 6 estações sem ovos | 0,021 | −4,2 |
| Sem a estação influente | < 0,001 | −12,9 |

A interação clorofila × gelo não é significativa (p = 0,97).

- **Resultado e interpretação:** na água fria e na intermediária, a produção de ovos sobe com o alimento; na água quente, não acompanha a clorofila. A interação melhora o modelo (R² de 0,54 para 0,63) e resiste à retirada das estações sem ovos e da estação influente. Ela enfraquece quando c aumenta (p = 0,09 com c = 1), porque c maior aproxima as estações sem ovos das demais. **Cuidado na leitura:** quase todas as estações quentes são do transecto T4 (Estreito de Fram, água atlântica, fim de junho). Com estes dados, "água quente" não se separa de "T4 no fim do mês", e o padrão pode ser efeito do lugar e da data, não da temperatura em si.

---

## 9. Resposta à pergunta

**O que determina a produção de ovos, segundo a planilha ARKV.csv?**

1. **O alimento (clorofila) é o principal determinante.** Sozinho, explica 38% da variação; no modelo conjunto, 68% da variância explicada. Dobrar a clorofila multiplica a produção típica de ovos por cerca de 3.
2. **A temperatura tem efeito positivo próprio,** menor que o do alimento: 27% da variância explicada; cada °C a mais multiplica a produção típica por 2,4.
3. **O gelo não tem efeito próprio.** A relação negativa fraca que aparece sozinha é explicada pela água fria sob o gelo.
4. **O efeito do alimento satura** e, de forma exploratória, **parece depender da temperatura:** forte na água fria, ausente na água quente (quase toda em T4).

**Hipótese:** apoiada em H1 (alimento), H2 (temperatura) e H4 (alimento como fator principal); **não apoiada** em H3 (gelo). As três variáveis juntas explicam 54% da variação de log(ovos); a interação alimento × temperatura eleva para 63%.

**Comparação com o Capítulo 2a.** Com mais fontes de dados, o Capítulo 2a mostra que a **salinidade**, indicador da massa d'água, explica mais do que a temperatura e a clorofila, e que a desova falha onde a Água Polar coincide com pouco alimento. As duas análises concordam no essencial: o alimento importa, satura por volta de 20–60 mg m⁻² de clorofila, e o gelo não age diretamente.

---

## 10. Limitações

- **Só quatro variáveis.** Variáveis importantes ficam de fora (salinidade, massa d'água, fase da floração, data); parte do efeito atribuído à temperatura pode ser deles (ver Capítulo 2a).
- **Análise coletiva.** As 48 estações são tratadas como independentes. Estações vizinhas no mesmo transecto podem ser parecidas; no Capítulo 2a, o teste de autocorrelação espacial (I de Moran) não encontrou esse problema no modelo equivalente.
- **Ajuste dentro da amostra.** Sem treino e teste, o R² descreve o ajuste a estas 48 estações, não a capacidade de prever estações novas.
- **Modelo de retas.** Há curvatura nos resíduos (análise 4): os coeficientes descrevem tendências médias, não valores exatos.
- **Resultado exploratório.** A interação alimento × temperatura não estava na hipótese e depende de poucas estações quentes, quase todas de T4.
- **Dados não publicados.** A planilha vem do autor dos experimentos; só os valores de T4 foram conferidos com uma publicação (Hirche et al. 1991).

---

## 11. Como rodar

No RStudio, com `greenland.Rproj` aberto, digite no Console:

```r
source("analysis/cap2b_arkv/run_cap2b.R")
```

Não depende de nenhum outro capítulo e leva menos de 1 minuto. O script confere o MD5 de `data/raw/ARKV.csv`, roda os passos 01 a 03 e grava `output/cap2b/lineage.csv` e `output/cap2b/session_info.txt`. Se o Capítulo 2a já tiver sido rodado, refaz `supplement/` para incluir as tabelas deste capítulo. Para só testar o código: `Sys.setenv(GREENLAND_NBOOT = 199)` antes de rodar.

| Script | Análise | Produtos |
|---|---|---|
| `01_descricao.R` | 1 | `table_c2b_01_resumo`, Figura C2b.1 |
| `02_cada_variavel.R` | 2 | `table_c2b_02_cada_variavel`, Figura C2b.2 |
| `03_modelo_conjunto.R` | 3, 4 e 5 | `table_c2b_03_coeficientes`, `_testes`, `_shapley`, `_sensibilidade_c`, `_hipoteses`, `_interacao`; Figuras C2b.3 a C2b.5 |

Cada script lê o ARKV.csv e define as próprias transformações, cores e constantes na seção 0; nenhum depende de arquivo de configuração. Tabelas em `output/cap2b/tables/`, figuras em `output/cap2b/figures/`. Programas: R (R Core Team 2025), com os pacotes `ggplot2` (Wickham 2016), `patchwork` (Pedersen 2019) e `scales`; versões em `output/cap2b/session_info.txt`. Semente: 20261216.

---

## 12. Referências

Norma ABNT NBR 6023:2018. Lista completa do repositório em `papers/referencias_ABNT.md`.

- EFRON, B. Bootstrap Methods: Another Look at the Jackknife. **The Annals of Statistics**, v. 7, n. 1, p. 1-26, 1979. DOI: 10.1214/aos/1176344552. Disponível em: https://doi.org/10.1214/aos/1176344552. Acesso em: 10 dez. 2026.
- GRÖMPING, U. Estimators of relative importance in linear regression based on variance decomposition. **The American Statistician**, v. 61, n. 2, p. 139-147, 2007. DOI: 10.1198/000313007x188252. Disponível em: https://doi.org/10.1198/000313007x188252. Acesso em: 16 dez. 2026.
- HIRCHE, H.-J. **Produção de ovos de *Calanus finmarchicus*, clorofila integrada, cobertura de gelo e temperatura em 48 estações da expedição ARK V/2 (RV Polarstern, junho de 1988)**. Bremerhaven: Alfred-Wegener-Institut, [1988]. Dados não publicados (arquivo `ARKV.csv`), cedidos pelo autor ao orientador deste trabalho; comunicação pessoal, 2026.
- HIRCHE, H.-J. *et al*. Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. **Journal of Marine Systems**, v. 2, n. 3-4, p. 477-494, 1991. DOI: 10.1016/0924-7963(91)90048-Y. Disponível em: https://doi.org/10.1016/0924-7963(91)90048-Y. Acesso em: 10 dez. 2026.
- HOLM, S. A simple sequentially rejective multiple test procedure. **Scandinavian Journal of Statistics**, v. 6, n. 2, p. 65-70, 1979. Disponível em: https://www.jstor.org/stable/4615733. Acesso em: 10 dez. 2026.
- KOENKER, R. A note on studentizing a test for heteroscedasticity. **Journal of Econometrics**, v. 17, n. 1, p. 107-112, 1981. DOI: 10.1016/0304-4076(81)90062-2. Disponível em: https://doi.org/10.1016/0304-4076(81)90062-2. Acesso em: 16 dez. 2026.
- PEDERSEN, T. L. **patchwork**: the composer of plots. [*S. l.*]: CRAN, 2019. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.patchwork. Disponível em: https://doi.org/10.32614/CRAN.package.patchwork. Acesso em: 10 dez. 2026.
- R CORE TEAM. **R**: a language and environment for statistical computing. Vienna: R Foundation for Statistical Computing, 2025. Disponível em: https://www.R-project.org/. Acesso em: 10 dez. 2026. Versão usada e pacotes: `output/cap2a/session_info.txt`.
- RAMSEY, J. B. Tests for specification errors in classical linear least-squares regression analysis. **Journal of the Royal Statistical Society: Series B (Methodological)**, v. 31, n. 2, p. 350-371, 1969. DOI: 10.1111/j.2517-6161.1969.tb00796.x. Disponível em: https://doi.org/10.1111/j.2517-6161.1969.tb00796.x. Acesso em: 16 dez. 2026.
- SHAPIRO, S. S.; WILK, M. B. An analysis of variance test for normality (complete samples). **Biometrika**, v. 52, n. 3-4, p. 591-611, 1965. DOI: 10.1093/biomet/52.3-4.591. Disponível em: https://doi.org/10.1093/biomet/52.3-4.591. Acesso em: 16 dez. 2026.
- SPEARMAN, C. The proof and measurement of association between two things. **The American Journal of Psychology**, v. 15, n. 1, p. 72-101, 1904. DOI: 10.2307/1412159. Disponível em: https://doi.org/10.2307/1412159. Acesso em: 16 dez. 2026.
- WICKHAM, H. **ggplot2**: elegant graphics for data analysis. 2. ed. Cham: Springer, 2016. (Use R!). DOI: 10.1007/978-3-319-24277-4. Disponível em: https://doi.org/10.1007/978-3-319-24277-4. Acesso em: 10 dez. 2026.
