# Capítulo 2a — Análises estatísticas com todas as fontes de dados

**O que determina a produção de ovos de *Calanus finmarchicus* nos mares ao largo da Groenlândia Oriental (RV *Polarstern*, ARK V/2, junho de 1988)?**

Este capítulo responde ao desafio estatístico com **todas as fontes de dados rastreadas** no projeto: a planilha `ARKV.csv`, os perfis de CTD (salinidade, massa d'água), os nutrientes, as posições e datas das estações e valores publicados na literatura. Também olha para cada transecto separadamente.

O [Capítulo 2b](capitulo2-b_ARKV_estatistica.md) faz a mesma pergunta usando **só** a planilha `ARKV.csv`, numa análise mais simples e geral. A descrição dos dados e as figuras 1 a 8 estão no [`README.md`](README.md) (Capítulo 1).

**Sumário**
1. [O desafio e as hipóteses](#1-o-desafio-e-as-hipóteses)
2. [Dados usados](#2-dados-usados)
3. [Como ler os resultados](#3-como-ler-os-resultados)
4. [Análises](#4-análises)
5. [Resposta à pergunta](#5-resposta-à-pergunta)
6. [Limitações](#6-limitações)
7. [Como rodar](#7-como-rodar)
8. [Referências](#8-referências)

---

## 1. O desafio e as hipóteses

**Pergunta.** O que determina a produtividade secundária (produção de ovos de copépodes) nos mares ao largo da Groenlândia?

**Variável explicada (resposta):** produção de ovos de *C. finmarchicus*, em ovos por fêmea por dia (EPR).

**Variáveis explicativas pedidas no desafio:** temperatura média da coluna d'água, cobertura de gelo (0 a 1) e clorofila *a* integrada (alimento). Neste capítulo entram também a **salinidade** e a **massa d'água** (do CTD), o **consumo de nitrato** (fase da floração), a **data** e o **transecto**.

**Análises pedidas:** (1) relacionar cada variável explicativa com a produção de ovos; (2) avaliar o efeito conjunto delas, para responder à pergunta e testar a hipótese.

**Hipótese geral.** *A massa d'água (melhor indicada pela salinidade) decide se as fêmeas desovam; onde elas desovam, o alimento (clorofila) decide quanto, e essa resposta satura. A temperatura só age pelo efeito fisiológico conhecido.* Ela foi dividida em partes testáveis:

| | Hipótese | Como é testada |
|---|---|---|
| H1 | A produção de ovos aumenta com a clorofila e satura | inclinação da clorofila no modelo conjunto; curva saturante contra reta pelo AIC |
| H2 | Com a mesma clorofila, a chance de desova é menor na Água Polar | regressão logística da desova |
| H3 | Entre as estações que desovam, o efeito da temperatura não passa do fisiológico | teste unilateral e teste de equivalência contra 0,169 por °C (Hirche et al. 1997) |
| H4 | O ambiente difere entre as massas d'água | PERMANOVA |
| H5 (exploratória) | O gelo atrasa a floração: menos clorofila e menos nitrato consumido sob o gelo | regressões do gelo contra clorofila e consumo de nitrato |

H1 a H4 são confirmatórias: seus quatro valores-p recebem a correção de Holm (que evita falsos positivos por fazer vários testes). H5 é exploratória porque foi formulada depois de olhar os dados.

---

## 2. Dados usados

Todas as análises usam uma tabela, `data/processed/cap2a/tabela_analise.csv`, com uma linha por estação (48 estações em 4 transectos), montada pelo script `00_tabela_analise.R`. Nenhum valor é digitado nos scripts.

| Variável | Fonte |
|---|---|
| Produção de ovos, clorofila integrada, gelo, temperatura média | `ARKV.csv` (H.-J. Hirche, dados não publicados) |
| Posição, data, distância ao longo do transecto | Spindler (1989), Anexo A.2 |
| Salinidade e temperatura de 0–80 m, massa d'água | perfis de CTD, Fahrbach (2010), PANGAEA 742613 |
| Consumo de nitrato (fase da floração) | nutrientes, Kattner et al. (2016), PANGAEA 867129 |
| Produção primária em T4; constantes biológicas | Hirche et al. (1991, 1997) e Hirche (1990), com página |

A origem, a licença e o MD5 de cada arquivo estão em `data/raw/MANIFEST.csv`, `data/external/literatura/MANIFEST.csv` e [`docs/data_provenance.md`](docs/data_provenance.md). Todas as tabelas de resultados estão em `output/cap2a/tables/` e, com MD5, em `supplement/`.

**Definições usadas:**

| Termo | Definição | Fonte |
|---|---|---|
| Desova | produção ≥ 0,1 ovo fêmea⁻¹ dia⁻¹ | escolha do estudo; 0,05 e 0,5 testados (seção 4.10) |
| Escala log | log(EPR + c), com c = 0,005, metade do menor valor positivo; c é necessário porque log(0) não existe | escolha do estudo; 0,1 e 1 testados |
| Água Polar | média de 0–80 m com temperatura < 0 °C e salinidade < 34,4 | Hirche et al. (1991), p. 481 |
| Consumo de nitrato | 1 − (nitrato mínimo em 0–10 m) ÷ (nitrato médio em 100–300 m); 0 = floração não começou, perto de 1 = nitrato esgotado | escolha do estudo |
| Efeito fisiológico da temperatura | 0,169 por °C em log natural (1,18 vez por °C), com alimento farto | Hirche et al. (1997), p. 611 |

A estação 105 não tem perfil de CTD: as análises com salinidade ou massa d'água usam 47 estações. Pela definição acima, 24 estações estão em Água Polar e 23 fora dela.

---

## 3. Como ler os resultados

**Sem treino e teste.** Todos os modelos são ajustados com **todas** as estações. Nenhuma estação é separada para "teste". Os modelos são comparados por critérios calculados no conjunto inteiro:

| Medida | O que diz | Como ler |
|---|---|---|
| **R²** | fração da variação da resposta que o modelo reproduz | de 0 a 1; 0,54 = 54% da variação |
| **AIC** (critério de Akaike; Akaike 1974) | qualidade do ajuste, penalizada pelo número de parâmetros | menor é melhor; só compara modelos com a mesma resposta na mesma escala |
| **ΔAIC** | diferença para o melhor modelo | 0 = melhor; até 2 = empate; acima de 10 = muito pior (Burnham & Anderson 2004) |
| **Valor-p** | chance de um efeito tão grande aparecer por acaso, se o efeito real fosse zero | p < 0,05 = efeito estatisticamente significativo |
| **IC 95%** (intervalo de confiança) | faixa de valores compatíveis com os dados | se não inclui o zero, o efeito é significativo |
| **rho de Spearman** (Spearman 1904) | correlação entre as ordens dos valores | de −1 a +1; não depende da forma da relação |
| **Efeito padronizado** | efeito de +1 desvio-padrão da variável | permite comparar variáveis com unidades diferentes |
| **Bootstrap** | sorteio repetido (9999 vezes) das estações, com reposição, para estimar a incerteza | dá o IC sem supor distribuição normal |

**Por que log.** A produção de ovos tem seis zeros e poucas estações com valores altos (distribuição assimétrica). Em log, essas poucas estações não dominam o ajuste e os resíduos ficam próximos da distribuição normal, o que valida os testes (seção 4.3).

---

## 4. Análises

Cada análise é um script em `analysis/cap2a_estatistica/`, comentado passo a passo. Para cada uma: **o que** foi feito, **por quê**, **como**, **objetivo** e **resultado**.

### 4.1 Conferência dos dados (passo 01)

- **O que:** procura valores extremos, zeros, variáveis muito correlacionadas entre si e estações que pesam demais no ajuste. Confere também a planilha com uma figura publicada.
- **Por quê:** um valor extremo ou duas variáveis quase iguais podem produzir conclusões falsas. Esse protocolo deve vir antes de qualquer modelo (Zuur et al. 2010).
- **Como:** resumos por variável; correlação de Spearman entre as variáveis explicativas; fator de inflação da variância (VIF); distância de Cook.
- **Objetivo:** garantir que os modelos seguintes partem de dados confiáveis.
- **Resultado:**
  - 6 estações sem ovos. Nenhum valor extremo de produção; a clorofila tem 4 valores extremos altos, todos em T1.
  - As variáveis ambientais andam juntas: a salinidade se correlaciona com a temperatura (0,76), o consumo de nitrato (0,68), o gelo (−0,64) e a clorofila (0,56).
  - No modelo de referência (log da produção contra log da clorofila, salinidade e gelo), os VIF são 1,4, 1,9 e 1,4: abaixo de 5, sem colinearidade grave.
  - Três estações têm alta influência (42, 87 e 109); a seção 4.10 refaz os resultados sem elas.
  - **Conferência com a literatura:** em T4, a produção do `ARKV.csv` é a Figura 7c de Hirche et al. (1991) dividida por 0,23 µg C por ovo (razão média de 4,34; esperado 4,35). Tabela `table_c2a_01_conferencia_hirche1991.csv`.

### 4.2 Cada variável contra a produção de ovos, no conjunto e por transecto (passo 01)

- **O que:** calcula a correlação de cada variável com a produção de ovos, em todas as estações e dentro de cada transecto.
- **Por quê:** é a primeira análise pedida no desafio. Olhar cada transecto mostra se a relação vale em todo lugar ou só em parte da área.
- **Como:** correlação de Spearman (usa a ordem dos valores; não é afetada por valores extremos), com teste de rho = 0. Dentro de um transecto há só 8 a 19 estações, por isso os valores-p por transecto são exploratórios.
- **Objetivo:** ver direção, força e consistência de cada relação antes de juntar as variáveis.

![Figura C2a.1](output/cap2a/figures/fig_c2a_01_correlacoes_transecto.png)

**Figura C2a.1.** Correlação de Spearman entre a produção de ovos e cada variável, em todas as estações e em cada transecto. Vermelho: as duas sobem juntas; azul: uma sobe e a outra desce. Negrito com asterisco: p < 0,05.

- **Resultado (todas as estações):** salinidade (rho = 0,71) e clorofila (0,67) têm as relações mais fortes; consumo de nitrato (0,46) e temperatura (0,38) vêm depois; o gelo (−0,25) não é significativo.
- **Por transecto:**
  - **T2 e T4** repetem o padrão geral com força: clorofila 0,75 e 0,68; salinidade 0,81 e 0,87; gelo −0,63 e −0,74.
  - **T1 é a exceção:** nenhuma variável se correlaciona com a produção (todas entre −0,33 e +0,12). Em T1 a clorofila era alta em quase todas as estações (mediana de 122 mg m⁻²), acima da saturação (seção 4.6): o alimento não limitava.
  - **T3** tem só 8 estações: as correlações vão na mesma direção, mas nenhuma é significativa.
  - Em T4, a temperatura tem a correlação mais alta de todas (0,90): ali a água atlântica, quente, ocupa o setor leste.

### 4.3 A forma da relação com o alimento (passo 02)

- **O que:** compara 10 modelos que ligam a produção de ovos à clorofila: retas, curvas que saturam (Michaelis-Menten, Ivlev, Holling tipo III, logística), modelos em log e um GLM Tweedie.
- **Por quê:** a clorofila é o alimento. A forma da relação diz algo biológico: uma reta significa "sempre mais ovos com mais alimento"; uma curva que satura significa que a fêmea tem um limite.
- **Como:** todos os modelos com as 48 estações. Modelos com a mesma resposta são comparados pelo AIC; o R² em ovos põe todos na mesma régua.
- **Objetivo:** escolher o melhor modelo de uma variável (univariado), como pedido pelo orientador.

![Figura C2a.2](output/cap2a/figures/fig_c2a_02_food_response_models.png)

**Figura C2a.2.** a) Produção de ovos contra clorofila, com as curvas ajustadas de quatro modelos. b) Diferença de AIC dos modelos na escala de ovos (0 = melhor; até 2 = empate) e R² em ovos.

| Modelo (escala de ovos) | ΔAIC | R² em ovos |
|---|---|---|
| Logística em log(Chl) | 0,0 | 0,38 |
| **Holling tipo III** | **0,9** | **0,34** |
| Ivlev | 3,7 | 0,30 |
| Reta em log(Chl) | 5,0 | 0,28 |
| Michaelis-Menten | 5,2 | 0,28 |
| Reta em Chl | 14,0 | 0,13 |

- **Resultado:** as curvas que saturam ajustam melhor que as retas. A logística e o Holling tipo III empatam (ΔAIC < 2); o **Holling tipo III é o preferido** por ter um parâmetro a menos e não degenerar num degrau. A reta em clorofila bruta é claramente pior (ΔAIC = 14).
- **Na escala log**, o melhor é log-log (log da produção contra log da clorofila): ΔAIC 13,5 à frente do log-linear, R² = 0,38 em log. Os resíduos em log são normais (teste de Shapiro & Wilk 1965, p = 0,13), ao contrário da escala de ovos (p < 0,0001). Por isso os testes de hipótese usam a escala log, e a curva de Holling serve para descrever a produção.

### 4.4 Todas as variáveis juntas (passo 03)

- **O que:** compara 14 modelos com várias variáveis, mede quanto cada variável explica e estima o efeito de cada uma no melhor modelo.
- **Por quê:** é a segunda análise pedida no desafio. Como as variáveis andam juntas (seção 4.1), só um modelo conjunto separa o efeito de cada uma.
- **Como:**
  - modelos com resposta em log comparados pelo AIC (lineares e GAM, que permitem curvas);
  - **partição de Shapley do R²** (Grömping 2007): divide a variância explicada entre as variáveis, de forma justa, inclusive a parte que elas compartilham;
  - coeficientes do melhor modelo por **regressão robusta MM** (pouco sensível a estações extremas), com IC por bootstrap robusto;
  - **I de Moran** dos resíduos: estações vizinhas têm resíduos parecidos? Se tivessem, os valores-p seriam otimistas.
- **Objetivo:** responder qual variável "manda" e qual o melhor modelo multivariado.

![Figura C2a.3](output/cap2a/figures/fig_c2a_03_variable_importance.png)

**Figura C2a.3.** a) Diferença de AIC dos modelos com resposta em log; entre parênteses, a variância explicada. b) Efeito padronizado de cada variável no melhor modelo, com IC 95%. c) Partição de Shapley do R².

- **Melhor modelo:** log(EPR + c) ~ log(Chl) + salinidade + gelo, com R² = 0,71. O GAM com as mesmas variáveis empata (ΔAIC 0,3), assim como o modelo que acrescenta a temperatura (ΔAIC 1,8): curvas e temperatura não acrescentam nada à salinidade. Os modelos com temperatura no lugar da salinidade ficam 12 a 22 unidades de AIC atrás.
- **Efeitos** (regressão robusta; efeito padronizado = mudança em desvios-padrão de log ovos por +1 desvio-padrão da variável):

| Variável | Estimativa | IC 95% (bootstrap robusto) | p | Efeito padronizado |
|---|---|---|---|---|
| Salinidade | 4,94 | 3,96 a 6,26 | < 0,001 | 0,75 |
| log(Chl) | 0,74 | 0,32 a 1,20 | 0,005 | 0,28 |
| Gelo | 1,51 | 0,18 a 2,92 | 0,038 | 0,21 |

- **Partição do R²** (modelo com log(Chl), temperatura, salinidade, gelo e transecto; R² = 0,73): salinidade 42%, clorofila 22%, transecto 18%, temperatura 13%, gelo 4%. Sozinha, a salinidade explica 62% (R² = 0,62); a clorofila, 40%; a massa d'água (Polar ou não), 39%.
- **O sinal do gelo muda.** Sozinho, mais gelo acompanha menos ovos (rho = −0,25). Com a salinidade no modelo, o efeito do gelo fica positivo. A explicação é estatística: o gelo e a água pouco salina andam juntos (rho = −0,64). Depois de descontar a salinidade, o que sobra do gelo é pequeno e não deve ser lido como "o gelo aumenta a desova".
- **Resíduos sem autocorrelação espacial:** I de Moran −0,066 (esperado −0,022), p = 0,57.
- **Escala de ovos:** os modelos em log reproduzem mal a quantidade de ovos quando voltam para a escala original (R² em ovos perto de zero). Eles acertam bem a separação entre estações com e sem desova, que domina a escala log. Na escala de ovos, os modelos com várias variáveis (Tweedie, Holling) explicam de 30% a 48% da variação; o melhor deles é um GAM Tweedie com clorofila e salinidade. O Holling só com clorofila explica 34%.

### 4.5 Se desovam e quanto: modelo em duas partes (passo 04)

- **O que:** separa duas perguntas: (1) as fêmeas desovaram ou não? (2) entre as que desovaram, quantos ovos?
- **Por quê:** a seção 4.4 mostrou que a escala log é dominada pela diferença entre desovar e não desovar. Separar as duas partes mostra o que governa cada uma.
- **Como:** (1) regressão logística com correção de Firth (necessária porque nenhuma estação fora da Água Polar deixou de desovar); (2) GLM Gamma com ligação log, adequado a valores positivos e assimétricos.
- **Objetivo:** testar H2 e medir o efeito do alimento na quantidade.

| Desova (47 estações) | Chl < 20 mg m⁻² | Chl ≥ 20 mg m⁻² |
|---|---|---|
| Água não Polar | 5 de 5 desovam | 18 de 18 desovam |
| Água Polar | 6 de 18 desovam | 6 de 6 desovam |

![Figura C2a.4](output/cap2a/figures/fig_c2a_04_spawning_probability.png)

**Figura C2a.4.** a) Probabilidade de desova prevista pela logística de Firth, por massa d'água; a área cinza marca a clorofila abaixo de 20 mg m⁻². b) Produção de ovos nas estações que desovaram, com o GLM Gamma por massa d'água.

- **Resultado (desova):** as 12 estações sem desova estão todas na Água Polar **e** com clorofila abaixo de 20 mg m⁻². Com a mesma clorofila, a Água Polar reduz a chance de desova: −2,97 em log-chances (IC −7,91 a −0,49).
- **Resultado (quantidade, 35 estações):** só o alimento tem efeito detectável: log(Chl) 0,43 (IC 0,06 a 0,81). A Água Polar (−0,43; IC −1,05 a 0,23), a salinidade e a temperatura não acrescentam. Esses modelos explicam só 12% a 17% da variação.

### 4.6 Saturação pelo alimento (passo 05)

- **O que:** estima a produção máxima (Emax) e a clorofila em que a produção chega à metade (C50) e a 90% (C90) do máximo.
- **Por quê:** a seção 4.3 mostrou que a resposta satura; falta dizer onde.
- **Como:** curva de Holling tipo III, Emax·Chl² / (K² + Chl²), com C50 = K e C90 = 3K; IC 95% por bootstrap das estações (9999 réplicas). Michaelis-Menten e Ivlev, para comparação.
- **Objetivo:** dar números biológicos interpretáveis.

![Figura C2a.5](output/cap2a/figures/fig_c2a_05_food_saturation.png)

**Figura C2a.5.** Curva de Holling tipo III com faixa de 95% por bootstrap. As linhas verticais marcam C50 e C90.

| Quantidade | Estimativa | IC 95% |
|---|---|---|
| Produção máxima (Emax) | 5,7 ovos fêmea⁻¹ dia⁻¹ | 3,9 a 8,6 |
| Meia-saturação (C50) | 21 mg m⁻² | 15 a 35 |
| Quase saturação (C90) | 64 mg m⁻² | 45 a 105 |

- **Resultado:** a produção chega à metade do máximo com cerca de 21 mg m⁻² de clorofila e se aproxima do máximo (cerca de 6 ovos por fêmea por dia) com 60–70 mg m⁻². A curva de Ivlev dá valores parecidos (C50 = 21, C90 = 70). Michaelis-Menten satura devagar demais (C90 ≈ 300 mg m⁻², acima da maior clorofila medida). Isso explica T1 (seção 4.2): com clorofila mediana de 122 mg m⁻², as fêmeas já estavam saturadas.

### 4.7 Temperatura: efeito fisiológico ou mais que isso? (passo 06)

- **O que:** compara o efeito da temperatura nos dados com o efeito fisiológico conhecido (0,169 por °C; Hirche et al. 1997).
- **Por quê:** a temperatura acelera o metabolismo. A pergunta é se ela age só por isso ou se marca outra coisa (a massa d'água).
- **Como:** GLM Gamma entre as estações que desovaram, com a clorofila no modelo; teste unilateral (o efeito é menor que o fisiológico?) e teste de equivalência TOST (o efeito está dentro de ±0,169?).
- **Objetivo:** testar H3.

| Modelo | Efeito por °C (log) | IC 95% | Vezes por °C |
|---|---|---|---|
| Todas as estações, escala log | 0,87 | 0,39 a 1,35 | 2,4 |
| Estações que desovam (Gamma) | 0,11 | −0,10 a 0,33 | 1,1 |
| Estações que desovam, só água não Polar | 0,04 | −0,20 a 0,29 | 1,0 |

- **Resultado:** com todas as estações, o efeito é forte (2,4 vezes por °C), mas vem das estações sem ovos na Água Polar fria. Entre as que desovam, o efeito (0,11) fica abaixo do fisiológico, mas o intervalo (−0,10 a 0,33) inclui 0,169. Não há evidência de efeito maior que o fisiológico (p = 0,69), e os dados também não mostram que ele é menor (p = 0,31; equivalência p = 0,31). **H3 fica inconclusiva.**

### 4.8 Ambiente, gelo e nutrientes (passo 07)

- **O que:** testa se o ambiente difere entre massas d'água e transectos, e se o gelo atrasa a floração.
- **Por quê:** H4 e H5.
- **Como:** PERMANOVA (compara grupos usando várias variáveis ao mesmo tempo, por permutação) e PERMDISP (compara a dispersão dos grupos); regressão robusta do gelo contra clorofila e consumo de nitrato.
- **Resultado:**
  - **Massa d'água:** pseudo-F = 25,6, R² = 0,36, p = 0,0001; dispersões iguais (PERMDISP p = 0,56). A diferença está nas médias, não na variabilidade.
  - **Transecto:** pseudo-F = 4,5, R² = 0,24, p = 0,0002; aqui as dispersões diferem (p = 0,0001), com T4 o mais disperso.
  - **Gelo:** mais gelo, menos nitrato consumido (−0,25; IC −0,37 a −0,12); o efeito do gelo na clorofila não difere de zero (−0,68; IC −1,60 a 0,18). Coerente com o gelo atrasando a floração, mas a clorofila do momento não mostra o atraso com clareza.

### 4.9 Fase da floração e data (passo 09)

- **O que:** compara a clorofila do dia, o consumo de nitrato (quanto a floração já produziu) e a data como explicações da desova e da quantidade de ovos.
- **Por quê:** a produção de ovos responde ao alimento com cerca de 2 dias de atraso (Hirche 1990). A clorofila é uma "fotografia"; o consumo de nitrato mede a fase sazonal.
- **Como:** com todas as estações, regressão logística (desova) e GLM Gamma (quantidade), comparados pelo AIC e pelo teste da razão de verossimilhança contra o modelo sem preditor. Em T4, correlação da produção de ovos com a produção primária medida por Hirche et al. (1991).
- **Resultado:**

| Preditor | Desova: AIC | Desova: R² de McFadden (1974) | Quantidade: deviance explicada | Quantidade: p |
|---|---|---|---|---|
| Clorofila (log) | 34,4 | 0,44 | 0,14 | 0,014 |
| Consumo de nitrato | 46,7 | 0,21 | 0,01 | 0,60 |
| Clorofila + consumo de nitrato | **31,1** | **0,54** | 0,14 | 0,050 |
| Dia do ano (referência) | 41,9 | 0,30 | 0,03 | 0,29 |
| Nenhum | 56,0 | 0 | 0 | — |

  - **Desova:** a clorofila explica mais que a fase da floração; somar a fase melhora (AIC 3,3 menor). O dia do ano fica no meio, por estar confundido com o transecto.
  - **Quantidade:** só a clorofila tem efeito significativo (p = 0,014), e explica 14% da variação.
  - **Data e alimento andam juntos** (Spearman −0,75 entre o dia do ano e o log da clorofila): T1, no início de junho, teve a maior clorofila. Data, latitude e fase da floração não se separam com estas 48 estações.
  - **Produção primária em T4** (18 estações): ovos × produção primária, rho = 0,68 (IC 0,34 a 0,84); ovos × clorofila, 0,64 (IC 0,25 a 0,86). As duas medidas de alimento são muito correlacionadas entre si (0,83), e não dá para dizer qual delas as fêmeas seguem.

### 4.10 Sensibilidade (passo 08)

- **O que:** refaz os resultados centrais mudando uma escolha de cada vez: sem cada transecto, outros valores de c, outros limiares de desova, sem as estações influentes, com o transecto como efeito fixo.
- **Por quê:** um resultado que só aparece com uma escolha específica não é confiável.
- **Resultado:**

| Resultado | O que muda |
|---|---|
| Meia-saturação K | fica entre 20 e 23 mg m⁻², menos sem T1 (29) |
| Efeito da clorofila (escala log) | sempre positivo; perde a significância com o transecto como efeito fixo, sem T1 e sem T4 |
| Efeito da Água Polar na desova | sempre negativo; perde a significância sem T4, sem T3 e com limiar de desova de 0,05 |
| Efeito da clorofila na quantidade | sempre positivo; perde a significância sem T1, T2 ou T4 e com o transecto como efeito fixo |

Os sinais nunca mudam, mas vários resultados dependem de T4, o transecto com mais estações e o único com água atlântica quente.

### 4.11 Quadro das hipóteses (passo 10)

| | Hipótese | Efeito principal | p (Holm) | Decisão |
|---|---|---|---|---|
| H1 | Alimento: a produção aumenta e satura | log(Chl) 0,74 (IC 0,32 a 1,20); AIC da curva saturante 238,7 contra 251,8 da reta | 0,015 | **sustentada** |
| H2 | Desova menor na Água Polar, com a mesma clorofila | −2,97 (IC −7,91 a −0,49) | 0,033 | **sustentada** |
| H3 | Temperatura não passa do fisiológico | 0,11 por °C (IC −0,10 a 0,33); equivalência p = 0,31 | 0,31 | **inconclusiva** |
| H4 | Ambiente difere entre massas d'água | pseudo-F 25,6, R² 0,36 | 0,0004 | **sustentada** |
| H5 (exploratória) | Gelo atrasa a floração | gelo × consumo de nitrato −0,25 (IC −0,37 a −0,12); gelo × clorofila −0,68 (IC −1,60 a 0,18) | sem correção | coerente em parte |

---

## 5. Resposta à pergunta

**O que determina a produção de ovos ao largo da Groenlândia, em junho de 1988?**

1. **A massa d'água, melhor medida pela salinidade, é a variável que mais explica** (42% do R² no modelo conjunto; 62% sozinha). Ela resume várias condições que andam juntas: água atlântica mais quente, menos gelo e floração mais avançada.
2. **A desova falha onde a Água Polar coincide com pouco alimento.** As 12 estações sem desova estão todas na Água Polar com clorofila abaixo de 20 mg m⁻²; na Água Polar com mais alimento, todas desovaram.
3. **Onde há desova, o alimento decide quanto, e a resposta satura:** metade do máximo com cerca de 21 mg m⁻² de clorofila, quase o máximo (cerca de 6 ovos fêmea⁻¹ dia⁻¹) com 60–70 mg m⁻². É um efeito fraco: explica 12% a 17% da variação da quantidade.
4. **A temperatura** não mostrou efeito além do fisiológico, mas os dados não bastam para provar que ele é menor.
5. **O gelo** não tem efeito direto detectável sobre a produção de ovos; está associado a menos nitrato consumido, coerente com uma floração atrasada.
6. **A relação muda entre transectos:** forte em T2 e T4, ausente em T1, onde o alimento já saturava.

**Melhor modelo univariado:** curva saturante de Holling tipo III, produção de ovos contra clorofila. **Melhor modelo multivariado:** linear, log(ovos + c) ~ log(clorofila) + salinidade + gelo (R² = 0,71); o GAM não melhora.

---

## 6. Limitações

- **Delineamento confundido.** Data, região, massa d'água e fase da floração variam juntas e não se separam do transecto. Vários resultados dependem de T4 (seção 4.10).
- **Tamanho amostral.** 47–48 estações, visitadas uma vez; efeitos moderados têm pouco poder de detecção, sobretudo dentro de cada transecto.
- **Escolha dos modelos.** Parte das análises (massa d'água como variável, curva sigmoide, modelo em duas partes) foi definida depois de uma exploração dos mesmos dados. Os valores-p medem apoio, não confirmação; a interpretação se apoia nos tamanhos de efeito, nos intervalos e em valores fixados pela literatura.
- **Ajuste dentro da amostra.** Sem treino e teste, R² e AIC descrevem o ajuste a estas estações. Não medem quão bem o modelo preveria estações novas.
- **Variáveis não medidas.** Maturação das gônadas, qualidade do alimento e história das fêmeas (Hirche et al. 1991; Jenkins et al. 2022).
- **Profundidade de integração da clorofila** não documentada para a ARK V/2.

---

## 7. Como rodar

No RStudio, com `greenland.Rproj` aberto, digite no Console:

```r
source("analysis/cap1_descritivo/run_cap1.R")     # Capítulo 1 (necessário antes)
source("analysis/cap2a_estatistica/run_cap2a.R")    # este capítulo, cerca de 3 minutos
```

O `run_cap2a.R` confere o MD5 dos dados de entrada, roda os passos 00 a 10, grava `output/cap2a/lineage.csv` e `output/cap2a/session_info.txt` e monta `supplement/`. Para só testar o código: `Sys.setenv(GREENLAND_NBOOT = 199)` antes de rodar.

| Script | Análise | Seção |
|---|---|---|
| `00_tabela_analise.R` | monta a tabela de análise | 2 |
| `01_auditoria_dados.R` | conferência dos dados; correlações por transecto | 4.1, 4.2 |
| `02_modelos_univariados.R` | forma da relação com o alimento | 4.3 |
| `03_modelos_multivariados.R` | todas as variáveis juntas | 4.4 |
| `04_desova_duas_partes.R` | se desovam e quanto | 4.5 |
| `05_resposta_alimento.R` | saturação | 4.6 |
| `06_temperatura_fisiologia.R` | temperatura | 4.7 |
| `07_estrutura_gelo_nutrientes.R` | ambiente, gelo e nutrientes | 4.8 |
| `08_sensibilidade.R` | sensibilidade | 4.10 |
| `09_fase_floracao.R` | fase da floração e data | 4.9 |
| `10_quadro_resumo.R` | quadro das hipóteses | 4.11 |
| `11_supplement.R` | pasta `supplement/` | 2 |

Programas: R ≥ 4.3, pacotes `robustbase`, `MASS`, `mgcv`, `statmod`, `tweedie`, `logistf`, `vegan`, `boot`, `ape`, `ggplot2` e `patchwork`; versões em `output/cap2a/session_info.txt`. Semente: 20261210.

---

## 8. Referências

Norma ABNT NBR 6023:2018. Inclui as obras citadas e as consultadas (pasta `papers/`), os dados, a cartografia e os pacotes do R. A mesma lista está em `papers/referencias_ABNT.md` e, em BibTeX, em `papers/referencias.bib`; links de acesso e uso de cada obra, em `papers/README.md`. Os PDFs não estão no repositório (direitos autorais).

**Dados e expedição**

- FAHRBACH, E. **Physical oceanography during POLARSTERN cruise ARK-V/2**. [*S. l.*]: PANGAEA, 2010. Conjunto de dados. Licença CC-BY 3.0. DOI: 10.1594/PANGAEA.742613. Disponível em: https://doi.org/10.1594/PANGAEA.742613. Acesso em: 10 dez. 2026.
- HIRCHE, H.-J. **Produção de ovos de *Calanus finmarchicus*, clorofila integrada, cobertura de gelo e temperatura em 48 estações da expedição ARK V/2 (RV Polarstern, junho de 1988)**. Bremerhaven: Alfred-Wegener-Institut, [1988]. Dados não publicados (arquivo `ARKV.csv`), cedidos pelo autor ao orientador deste trabalho; comunicação pessoal, 2026.
- HIRCHE, H.-J. *et al*. Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. **Journal of Marine Systems**, v. 2, n. 3-4, p. 477-494, 1991. DOI: 10.1016/0924-7963(91)90048-Y. Disponível em: https://doi.org/10.1016/0924-7963(91)90048-Y. Acesso em: 10 dez. 2026.
- HIRCHE, H.-J.; BOHRER, R. N. Reproduction of the Arctic copepod *Calanus glacialis* in Fram Strait. **Marine Biology**, v. 94, n. 1, p. 11-17, 1987. DOI: 10.1007/BF00392894. Disponível em: https://doi.org/10.1007/BF00392894. Acesso em: 10 dez. 2026.
- HIRCHE, H.-J.; MEYER, U. Towards a model of egg production in *Calanus finmarchicus*. I. Laboratory and field observations. *In*: ICES COUNCIL MEETING, 1990, [*S. l.*]. **ICES CM 1990/L:78**. Copenhagen: ICES, 1990. 10 p. Disponível em: https://hdl.handle.net/10013/epic.11986. Acesso em: 10 dez. 2026.
- KATTNER, G.; BECKER, H.; RÜTE, S. **Inorganic nutrients measured on water bottle samples during POLARSTERN cruise ARK-V/2**. [*S. l.*]: PANGAEA, 2016. Conjunto de dados. Licença CC-BY 3.0. DOI: 10.1594/PANGAEA.867129. Disponível em: https://doi.org/10.1594/PANGAEA.867129. Acesso em: 10 dez. 2026.
- KNUST, R. Polar Research and Supply Vessel POLARSTERN Operated by the Alfred-Wegener-Institute. **Journal of Large-Scale Research Facilities**, v. 3, art. A119, 2017. DOI: 10.17815/jlsrf-3-163. Disponível em: https://doi.org/10.17815/jlsrf-3-163. Acesso em: 10 dez. 2026.
- KÖNIG-LANGLO, G. **Meteorological observations during POLARSTERN cruise ARK-V/2**. [*S. l.*]: PANGAEA, 2005. Conjunto de dados. DOI: 10.1594/PANGAEA.269593. Disponível em: https://doi.org/10.1594/PANGAEA.269593. Acesso em: 10 dez. 2026.
- MILLER, H. **Station list and links to master tracks of POLARSTERN cruise ARK-V/2**. [*S. l.*]: PANGAEA, 2015. Conjunto de dados. Licença CC-BY 3.0. DOI: 10.1594/PANGAEA.855904. Disponível em: https://doi.org/10.1594/PANGAEA.855904. Acesso em: 10 dez. 2026.
- NATURAL EARTH. **Natural Earth**: free vector and raster map data at 1:10m, 1:50m, and 1:110m scales. [*S. l.*]: Natural Earth, [2024]. Domínio público. Disponível em: https://www.naturalearthdata.com. Acesso em: 10 dez. 2026. Sem DOI.
- NOAA NATIONAL CENTERS FOR ENVIRONMENTAL INFORMATION. **ETOPO 2022 15 arc-second global relief model**. Boulder: NOAA NCEI, 2022. Conjunto de dados. DOI: 10.25921/fd45-gt74. Disponível em: https://doi.org/10.25921/fd45-gt74. Acesso em: 10 dez. 2026.
- SPINDLER, M. (ed.). **Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988**. Bremerhaven: Alfred-Wegener-Institut für Polar- und Meeresforschung, 1989. 197 p. (Berichte zur Polarforschung, 59). DOI: 10.2312/BzP_0059_1989. Disponível em: https://doi.org/10.2312/BzP_0059_1989. Acesso em: 10 dez. 2026.
- VIHTAKARI, M. **ggOceanMapsLargeData**. [*S. l.*]: GitHub, [*s. d.*]. Repositório de dados geográficos do pacote ggOceanMaps; arquivos `dd_bathy.rda` e `dd_glacier.rda`, obtidos em 8 dez. 2026 (MD5 em `analysis/cap1_descritivo/00_prepare_basemap.R`). Disponível em: https://github.com/MikkoVihtakari/ggOceanMapsLargeData. Acesso em: 10 dez. 2026. Sem DOI.

**Biologia de *Calanus***

- CALBET, A.; AGUSTÍ, S. Latitudinal changes of copepod egg production rates in Atlantic waters: temperature and food availability as the main driving factors. **Marine Ecology Progress Series**, v. 181, p. 155-162, 1999. DOI: 10.3354/meps181155. Disponível em: https://doi.org/10.3354/meps181155. Acesso em: 10 dez. 2026.
- CARLOTTI, F.; HIRCHE, H. Growth and egg production of female *Calanus finmarchicus*: an individual-based physiological model and experimental validation. **Marine Ecology Progress Series**, v. 149, p. 91-104, 1997. DOI: 10.3354/meps149091. Disponível em: https://doi.org/10.3354/meps149091. Acesso em: 10 dez. 2026.
- HIRCHE, H. J. Egg production of the Arctic copepod *Calanus glacialis*: laboratory experiments. **Marine Biology**, v. 103, n. 3, p. 311-318, 1989. DOI: 10.1007/BF00397264. Disponível em: https://doi.org/10.1007/BF00397264. Acesso em: 10 dez. 2026.
- HIRCHE, H.-J. Egg production of *Calanus finmarchicus* at low temperature. **Marine Biology**, v. 106, n. 1, p. 53-58, 1990. DOI: 10.1007/BF02114674. Disponível em: https://doi.org/10.1007/BF02114674. Acesso em: 10 dez. 2026.
- HIRCHE, H.-J. The reproductive biology of the marine copepod, *Calanus finmarchicus*: a review. **Ophelia**, v. 44, n. 1-3, p. 111-128, 1996. DOI: 10.1080/00785326.1995.10429842. Disponível em: https://doi.org/10.1080/00785326.1995.10429842. Acesso em: 10 dez. 2026.
- HIRCHE, H.-J.; MEYER, U.; NIEHOFF, B. Egg production of *Calanus finmarchicus*: effect of temperature, food and season. **Marine Biology**, v. 127, n. 4, p. 609-620, 1997. DOI: 10.1007/s002270050051. Disponível em: https://doi.org/10.1007/s002270050051. Acesso em: 10 dez. 2026.
- HIRCHE, H.; BREY, T.; NIEHOFF, B. A high-frequency time series at Ocean Weather Ship Station M (Norwegian Sea): population dynamics of *Calanus finmarchicus*. **Marine Ecology Progress Series**, v. 219, p. 205-219, 2001. DOI: 10.3354/meps219205. Disponível em: https://doi.org/10.3354/meps219205. Acesso em: 10 dez. 2026.
- JENKINS, H. E. *et al*. Grazing, egg production and carbon budgets for *Calanus finmarchicus* across the Fram Strait. **Frontiers in Marine Science**, v. 9, art. 981461, 2022. DOI: 10.3389/fmars.2022.981461. Disponível em: https://doi.org/10.3389/fmars.2022.981461. Acesso em: 10 dez. 2026.
- KJELLERUP, S. *et al*. Effects of a future warmer ocean on the coexisting copepods *Calanus finmarchicus* and *C. glacialis* in Disko Bay, western Greenland. **Marine Ecology Progress Series**, v. 447, p. 87-108, 2012. DOI: 10.3354/meps09551. Disponível em: https://doi.org/10.3354/meps09551. Acesso em: 10 dez. 2026.
- MELLE, W. *et al*. The North Atlantic Ocean as habitat for *Calanus finmarchicus*: environmental factors and life history traits. **Progress in Oceanography**, v. 129, p. 244-284, 2014. DOI: 10.1016/j.pocean.2014.04.026. Disponível em: https://doi.org/10.1016/j.pocean.2014.04.026. Acesso em: 10 dez. 2026.
- MØLLER, E. F. *et al*. *Calanus finmarchicus* egg production at its northern border. **Journal of Plankton Research**, v. 38, n. 5, p. 1206-1214, 2016. DOI: 10.1093/plankt/fbw048. Disponível em: https://doi.org/10.1093/plankt/fbw048. Acesso em: 10 dez. 2026.
- PLOURDE, S.; RUNGE, J. Reproduction of the planktonic copepod *Calanus finmarchicus* in the Lower St. Lawrence Estuary: relation to the cycle of phytoplankton production and evidence for a *Calanus pump*. **Marine Ecology Progress Series**, v. 102, p. 217-227, 1993. DOI: 10.3354/meps102217. Disponível em: https://doi.org/10.3354/meps102217. Acesso em: 10 dez. 2026.
- RUNGE, J. A. Relationship of egg production of *Calanus pacificus* to seasonal changes in phytoplankton availability in Puget Sound, Washington. **Limnology and Oceanography**, v. 30, n. 2, p. 382-396, 1985. DOI: 10.4319/lo.1985.30.2.0382. Disponível em: https://doi.org/10.4319/lo.1985.30.2.0382. Acesso em: 10 dez. 2026.
- SØREIDE, J. E. *et al*. Timing of blooms, algal food quality and *Calanus glacialis* reproduction and growth in a changing Arctic. **Global Change Biology**, v. 16, n. 11, p. 3154-3163, 2010. DOI: 10.1111/j.1365-2486.2010.02175.x. Disponível em: https://doi.org/10.1111/j.1365-2486.2010.02175.x. Acesso em: 10 dez. 2026.

**Estatística e software**

- AKAIKE, H. A new look at the statistical model identification. **IEEE Transactions on Automatic Control**, v. 19, n. 6, p. 716-723, 1974. DOI: 10.1109/tac.1974.1100705. Disponível em: https://doi.org/10.1109/tac.1974.1100705. Acesso em: 16 dez. 2026.
- ANDERSON, M. J. A new method for non-parametric multivariate analysis of variance. **Austral Ecology**, v. 26, n. 1, p. 32-46, 2001. DOI: 10.1111/j.1442-9993.2001.01070.pp.x. Disponível em: https://doi.org/10.1111/j.1442-9993.2001.01070.pp.x. Acesso em: 10 dez. 2026.
- ANDERSON, M. J. Distance-Based Tests for Homogeneity of Multivariate Dispersions. **Biometrics**, v. 62, n. 1, p. 245-253, 2006. DOI: 10.1111/j.1541-0420.2005.00440.x. Disponível em: https://doi.org/10.1111/j.1541-0420.2005.00440.x. Acesso em: 10 dez. 2026.
- ANDERSON, M. J.; WALSH, D. C. I. PERMANOVA, ANOSIM, and the Mantel test in the face of heterogeneous dispersions: what null hypothesis are you testing? **Ecological Monographs**, v. 83, n. 4, p. 557-574, 2013. DOI: 10.1890/12-2010.1. Disponível em: https://doi.org/10.1890/12-2010.1. Acesso em: 10 dez. 2026.
- BENJAMINI, Y.; HOCHBERG, Y. Controlling the False Discovery Rate: A Practical and Powerful Approach to Multiple Testing. **Journal of the Royal Statistical Society: Series B (Methodological)**, v. 57, n. 1, p. 289-300, 1995. DOI: 10.1111/j.2517-6161.1995.tb02031.x. Disponível em: https://doi.org/10.1111/j.2517-6161.1995.tb02031.x. Acesso em: 10 dez. 2026.
- BOLKER, B. M. *et al*. Generalized linear mixed models: a practical guide for ecology and evolution. **Trends in Ecology & Evolution**, v. 24, n. 3, p. 127-135, 2009. DOI: 10.1016/j.tree.2008.10.008. Disponível em: https://doi.org/10.1016/j.tree.2008.10.008. Acesso em: 10 dez. 2026.
- BURNHAM, K. P.; ANDERSON, D. R. **Model selection and multimodel inference**: a practical information-theoretic approach. New York: Springer, 2004. DOI: 10.1007/b97636. Disponível em: https://doi.org/10.1007/b97636. Acesso em: 16 dez. 2026.
- CADE, B. S.; NOON, B. R. A gentle introduction to quantile regression for ecologists. **Frontiers in Ecology and the Environment**, v. 1, n. 8, p. 412-420, 2003. DOI: 10.1890/1540-9295(2003)001[0412:AGITQR]2.0.CO;2. Disponível em: https://doi.org/10.1890/1540-9295(2003)001[0412:AGITQR]2.0.CO;2. Acesso em: 10 dez. 2026.
- CAMERON, A. C.; GELBACH, J. B.; MILLER, D. L. Bootstrap-Based Improvements for Inference with Clustered Errors. **Review of Economics and Statistics**, v. 90, n. 3, p. 414-427, 2008. DOI: 10.1162/rest.90.3.414. Disponível em: https://doi.org/10.1162/rest.90.3.414. Acesso em: 10 dez. 2026.
- CANTY, A.; RIPLEY, B. **boot**: bootstrap functions. [*S. l.*]: CRAN, 1999. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.boot. Disponível em: https://doi.org/10.32614/CRAN.package.boot. Acesso em: 10 dez. 2026.
- DAVISON, A. C.; HINKLEY, D. V. **Bootstrap methods and their application**. Cambridge: Cambridge University Press, 1997. DOI: 10.1017/CBO9780511802843. Disponível em: https://doi.org/10.1017/CBO9780511802843. Acesso em: 10 dez. 2026.
- DORMANN, C. F. *et al*. Methods to account for spatial autocorrelation in the analysis of species distributional data: a review. **Ecography**, v. 30, n. 5, p. 609-628, 2007. DOI: 10.1111/j.2007.0906-7590.05171.x. Disponível em: https://doi.org/10.1111/j.2007.0906-7590.05171.x. Acesso em: 10 dez. 2026.
- DUNN, P. K. **tweedie**: evaluation of Tweedie exponential family models. [*S. l.*]: CRAN, 2004. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.tweedie. Disponível em: https://doi.org/10.32614/CRAN.package.tweedie. Acesso em: 10 dez. 2026.
- DUNN, P. K.; SMYTH, G. K. Series evaluation of Tweedie exponential dispersion model densities. **Statistics and Computing**, v. 15, n. 4, p. 267-280, 2005. DOI: 10.1007/s11222-005-4070-y. Disponível em: https://doi.org/10.1007/s11222-005-4070-y. Acesso em: 10 dez. 2026.
- EFRON, B. Bootstrap Methods: Another Look at the Jackknife. **The Annals of Statistics**, v. 7, n. 1, p. 1-26, 1979. DOI: 10.1214/aos/1176344552. Disponível em: https://doi.org/10.1214/aos/1176344552. Acesso em: 10 dez. 2026.
- FIRTH, D. Bias reduction of maximum likelihood estimates. **Biometrika**, v. 80, n. 1, p. 27-38, 1993. DOI: 10.1093/biomet/80.1.27. Disponível em: https://doi.org/10.1093/biomet/80.1.27. Acesso em: 10 dez. 2026.
- GRÖMPING, U. Estimators of relative importance in linear regression based on variance decomposition. **The American Statistician**, v. 61, n. 2, p. 139-147, 2007. DOI: 10.1198/000313007x188252. Disponível em: https://doi.org/10.1198/000313007x188252. Acesso em: 16 dez. 2026.
- HARRISON, X. A. *et al*. A brief introduction to mixed effects modelling and multi-model inference in ecology. **PeerJ**, v. 6, e4794, 2018. DOI: 10.7717/peerj.4794. Disponível em: https://doi.org/10.7717/peerj.4794. Acesso em: 10 dez. 2026.
- HEINZE, G. *et al*. **logistf**: Firth's bias-reduced logistic regression. [*S. l.*]: CRAN, 2003. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.logistf. Disponível em: https://doi.org/10.32614/CRAN.package.logistf. Acesso em: 10 dez. 2026.
- HOLM, S. A simple sequentially rejective multiple test procedure. **Scandinavian Journal of Statistics**, v. 6, n. 2, p. 65-70, 1979. Disponível em: https://www.jstor.org/stable/4615733. Acesso em: 10 dez. 2026.
- HUBER, P. J. Robust Estimation of a Location Parameter. **The Annals of Mathematical Statistics**, v. 35, n. 1, p. 73-101, 1964. DOI: 10.1214/aoms/1177703732. Disponível em: https://doi.org/10.1214/aoms/1177703732. Acesso em: 10 dez. 2026.
- KOENKER, R. A note on studentizing a test for heteroscedasticity. **Journal of Econometrics**, v. 17, n. 1, p. 107-112, 1981. DOI: 10.1016/0304-4076(81)90062-2. Disponível em: https://doi.org/10.1016/0304-4076(81)90062-2. Acesso em: 16 dez. 2026.
- KOLLER, M.; STAHEL, W. A. Sharpening Wald-type inference in robust regression for small samples. **Computational Statistics & Data Analysis**, v. 55, n. 8, p. 2504-2515, 2011. DOI: 10.1016/j.csda.2011.02.014. Disponível em: https://doi.org/10.1016/j.csda.2011.02.014. Acesso em: 10 dez. 2026.
- KRUSKAL, W. H.; WALLIS, W. A. Use of ranks in one-criterion variance analysis. **Journal of the American Statistical Association**, v. 47, n. 260, p. 583-621, 1952. DOI: 10.1080/01621459.1952.10483441. Disponível em: https://doi.org/10.1080/01621459.1952.10483441. Acesso em: 16 dez. 2026.
- LEFCHECK, J. S. piecewiseSEM: piecewise structural equation modelling in R for ecology, evolution, and systematics. **Methods in Ecology and Evolution**, v. 7, n. 5, p. 573-579, 2015. DOI: 10.1111/2041-210X.12512. Disponível em: https://doi.org/10.1111/2041-210X.12512. Acesso em: 10 dez. 2026.
- LEGENDRE, P. Spatial Autocorrelation: Trouble or New Paradigm?. **Ecology**, v. 74, n. 6, p. 1659-1673, 1993. DOI: 10.2307/1939924. Disponível em: https://doi.org/10.2307/1939924. Acesso em: 10 dez. 2026.
- MAECHLER, M. *et al*. **robustbase**: basic robust statistics. [*S. l.*]: CRAN, 2006. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.robustbase. Disponível em: https://doi.org/10.32614/CRAN.package.robustbase. Acesso em: 10 dez. 2026.
- MASSICOTTE, P.; SOUTH, A. **rnaturalearth**: world map data from Natural Earth. [*S. l.*]: CRAN, 2017. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.rnaturalearth. Disponível em: https://doi.org/10.32614/CRAN.package.rnaturalearth. Acesso em: 10 dez. 2026.
- MCFADDEN, D. Conditional logit analysis of qualitative choice behavior. *In*: ZAREMBKA, P. (ed.). **Frontiers in econometrics**. New York: Academic Press, 1974. p. 105-142. Sem DOI.
- OKSANEN, J. *et al*. **vegan**: community ecology package. [*S. l.*]: CRAN, 2001. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.vegan. Disponível em: https://doi.org/10.32614/CRAN.package.vegan. Acesso em: 10 dez. 2026.
- PARADIS, E.; SCHLIEP, K. ape 5.0: an environment for modern phylogenetics and evolutionary analyses in R. **Bioinformatics**, v. 35, n. 3, p. 526-528, 2019. DOI: 10.1093/bioinformatics/bty633. Disponível em: https://doi.org/10.1093/bioinformatics/bty633. Acesso em: 10 dez. 2026.
- PEDERSEN, T. L. **patchwork**: the composer of plots. [*S. l.*]: CRAN, 2019. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.patchwork. Disponível em: https://doi.org/10.32614/CRAN.package.patchwork. Acesso em: 10 dez. 2026.
- R CORE TEAM. **R**: a language and environment for statistical computing. Vienna: R Foundation for Statistical Computing, 2025. Disponível em: https://www.R-project.org/. Acesso em: 10 dez. 2026. Versão usada e pacotes: `output/cap2a/session_info.txt`.
- RAMSEY, J. B. Tests for specification errors in classical linear least-squares regression analysis. **Journal of the Royal Statistical Society: Series B (Methodological)**, v. 31, n. 2, p. 350-371, 1969. DOI: 10.1111/j.2517-6161.1969.tb00796.x. Disponível em: https://doi.org/10.1111/j.2517-6161.1969.tb00796.x. Acesso em: 16 dez. 2026.
- ROUSSEEUW, P. J.; LEROY, A. M. **Robust regression and outlier detection**. New York: Wiley, 1987. (Wiley Series in Probability and Statistics). DOI: 10.1002/0471725382. Disponível em: https://doi.org/10.1002/0471725382. Acesso em: 10 dez. 2026.
- SALIBIÁN-BARRERA, M.; ZAMAR, R. H. Bootstrapping robust estimates of regression. **The Annals of Statistics**, v. 30, n. 2, p. 556-582, 2002. DOI: 10.1214/aos/1021379865. Disponível em: https://doi.org/10.1214/aos/1021379865. Acesso em: 10 dez. 2026.
- SCHUIRMANN, D. J. A comparison of the two one-sided tests procedure and the power approach for assessing the equivalence of average bioavailability. **Journal of Pharmacokinetics and Biopharmaceutics**, v. 15, n. 6, p. 657-680, 1987. DOI: 10.1007/BF01068419. Disponível em: https://doi.org/10.1007/BF01068419. Acesso em: 10 dez. 2026.
- SHAPIRO, S. S.; WILK, M. B. An analysis of variance test for normality (complete samples). **Biometrika**, v. 52, n. 3-4, p. 591-611, 1965. DOI: 10.1093/biomet/52.3-4.591. Disponível em: https://doi.org/10.1093/biomet/52.3-4.591. Acesso em: 16 dez. 2026.
- SMYTH, G.; CHEN, L. **statmod**: statistical modeling. [*S. l.*]: CRAN, 2003. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.statmod. Disponível em: https://doi.org/10.32614/CRAN.package.statmod. Acesso em: 10 dez. 2026.
- SPEARMAN, C. The proof and measurement of association between two things. **The American Journal of Psychology**, v. 15, n. 1, p. 72-101, 1904. DOI: 10.2307/1412159. Disponível em: https://doi.org/10.2307/1412159. Acesso em: 16 dez. 2026.
- VIHTAKARI, M. **ggOceanMaps**: plot data on oceanographic maps using 'ggplot2'. [*S. l.*]: CRAN, 2021. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.ggOceanMaps. Disponível em: https://doi.org/10.32614/CRAN.package.ggOceanMaps. Acesso em: 10 dez. 2026.
- WASSERSTEIN, R. L.; LAZAR, N. A. The ASA statement on p-values: context, process, and purpose. **The American Statistician**, v. 70, n. 2, p. 129-133, 2016. DOI: 10.1080/00031305.2016.1154108. Disponível em: https://doi.org/10.1080/00031305.2016.1154108. Acesso em: 10 dez. 2026.
- WICKHAM, H. **ggplot2**: elegant graphics for data analysis. 2. ed. Cham: Springer, 2016. (Use R!). DOI: 10.1007/978-3-319-24277-4. Disponível em: https://doi.org/10.1007/978-3-319-24277-4. Acesso em: 10 dez. 2026.
- WOOD, S. **mgcv**: mixed GAM computation vehicle with automatic smoothness estimation. [*S. l.*]: CRAN, 2000. Pacote R. Versão usada em `output/cap2a/session_info.txt`. DOI: 10.32614/CRAN.package.mgcv. Disponível em: https://doi.org/10.32614/CRAN.package.mgcv. Acesso em: 10 dez. 2026.
- WOOD, S. N. Fast Stable Restricted Maximum Likelihood and Marginal Likelihood Estimation of Semiparametric Generalized Linear Models. **Journal of the Royal Statistical Society: Series B (Statistical Methodology)**, v. 73, n. 1, p. 3-36, 2011. DOI: 10.1111/j.1467-9868.2010.00749.x. Disponível em: https://doi.org/10.1111/j.1467-9868.2010.00749.x. Acesso em: 10 dez. 2026.
- YOHAI, V. J. High Breakdown-Point and High Efficiency Robust Estimates for Regression. **The Annals of Statistics**, v. 15, n. 2, p. 642-656, 1987. DOI: 10.1214/aos/1176350366. Disponível em: https://doi.org/10.1214/aos/1176350366. Acesso em: 10 dez. 2026.
- ZUUR, A. F.; IENO, E. N.; ELPHICK, C. S. A protocol for data exploration to avoid common statistical problems. **Methods in Ecology and Evolution**, v. 1, n. 1, p. 3-14, 2010. DOI: 10.1111/j.2041-210X.2009.00001.x. Disponível em: https://doi.org/10.1111/j.2041-210X.2009.00001.x. Acesso em: 10 dez. 2026.
