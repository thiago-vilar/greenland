# Capítulo 2a — Análises estatísticas com todas as fontes de dados

**O que decide se as fêmeas de *Calanus finmarchicus* desovam, e quanto, no Mar da Groenlândia em junho de 1988 (RV *Polarstern*, ARK V/2)?**

Este capítulo refaz as análises estatísticas do projeto com todas as fontes de dados rastreadas: a planilha `ARKV.csv`, os perfis de CTD, os nutrientes, as posições das estações e valores publicados. A versão anterior (11 passos, 2026-12-16) está guardada em `analysis/_arquivo/cap2a_versao1/` e `output/_arquivo/cap2a_versao1/`. As razões da mudança estão na seção 1.

O [Capítulo 2b](capitulo2-b_ARKV_estatistica.md) usa só a planilha. O [Capítulo 3a](capitulo3-a_resultados_discussao.md) traz os resultados essenciais e a discussão. A descrição dos dados e as figuras 1 a 8 estão no [`README.md`](README.md) (Capítulo 1).

**Sumário**
1. [Por que refazer](#1-por-que-refazer)
2. [Dados usados](#2-dados-usados)
3. [Hipóteses](#3-hipóteses)
4. [Como ler os resultados](#4-como-ler-os-resultados)
5. [Análises, passo a passo](#5-análises-passo-a-passo)
6. [Quadro das hipóteses](#6-quadro-das-hipóteses)
7. [Limitações](#7-limitações)
8. [Como rodar](#8-como-rodar)
9. [Referências](#9-referências)

---

## 1. Por que refazer

Três achados mudaram o enquadramento do capítulo.

**Parte dos dados já está publicada.** A produção de ovos do transecto T4 (Estreito de Fram, estações 96–114, 25 a 29 de junho) é a Figura 7c de Hirche et al. (1991), convertida de carbono para ovos. Nesse artigo, Hirche et al. afirmaram que *C. finmarchicus* só desovou com clorofila acima de 20 (p. 489). Os transectos T1, T2 e T3 (29 estações, 9 a 22 de junho) não têm valores publicados por estação. A busca na literatura está resumida no Capítulo 3a, seção 1.

**Hipóteses da versão anterior foram escritas depois de olhar os dados.** O limiar de 20 mg m⁻² e a ideia de que a massa d'água decide a desova já estavam em Hirche et al. (1991) para T4. Em vez de redescobri-los nos mesmos dados, este capítulo os trata como hipóteses publicadas e os testa nos 29 pontos que Hirche et al. não usaram.

**A escala log com constante pequena misturava duas perguntas.** Na versão anterior, a resposta era log(ovos + 0,005). As 12 estações quase sem ovos viravam valores perto de −5 e dominavam o ajuste. O R² de 0,71 e a partição em que a salinidade explicava 42% mediam sobretudo a separação entre "desova" e "não desova". Agora as duas perguntas são separadas desde o início:

1. **Ocorrência:** a fêmea desovou (≥ 0,1 ovo fêmea⁻¹ dia⁻¹) ou não?
2. **Quantidade:** entre as estações com desova, quanto do potencial fisiológico foi usado?

Saíram as análises que não respondem a uma hipótese: a comparação de 14 modelos, a partição de Shapley, os 10 modelos univariados e a PERMANOVA.

---

## 2. Dados usados

Todas as análises leem uma tabela, `data/processed/cap2a/tabela_analise.csv` (uma linha por estação), montada pelo passo 00. Nenhum valor é digitado nos scripts: as constantes da literatura estão em `data/external/literatura/constantes_literatura.csv`, com fonte e página.

| Variável | Fonte |
|---|---|
| Produção de ovos, clorofila *a* integrada, gelo, temperatura média | `ARKV.csv` (H.-J. Hirche, dados não publicados; T4 publicado em Hirche et al. 1991) |
| Posição, data, distância ao longo do transecto | Spindler (1989), Anexo A.2 |
| Salinidade e temperatura de 0–80 m, massa d'água | CTD, Fahrbach (2010), PANGAEA 742613 |
| Consumo de nitrato (fase da floração) | Kattner et al. (2016), PANGAEA 867129 |
| Potencial fisiológico: EPRmax(T) = 20,414 × 10^(0,0735 T) | Hirche et al. (1997), p. 611 |
| Validação em outro ano: produção de ovos, posições e CTD do cruzeiro ARK IV/1 (maio–junho de 1987) | Hirche (1988), *Berichte zur Polarforschung* 44, transcrito em `data/external/literatura/ark4_1987/` |
| Conferência dos nutrientes: relatório impresso da ARK V/2 | Kattner, Becker & Rüte (1988), transcrito em `data/external/literatura/kattner1988_relatorio_nutrientes.csv` |
| Estágios de *C. finmarchicus*, copepoditos jovens e desova de *C. glacialis* em T4 | Hirche et al. (1991), Figuras 6c, 6d e 7c, lidas em `data/external/literatura/hirche1991_fig6_estagios.csv` e `hirche1991_fig7c_glacialis.csv` |

**Definições.**

| Termo | Definição | Fonte |
|---|---|---|
| Desova | produção ≥ 0,1 ovo fêmea⁻¹ dia⁻¹ | escolha do estudo; 0,05 e 0,5 testados (passo 06) |
| Água Polar | média de 0–80 m com T < 0 °C e S < 34,4 | Hirche et al. (1991), p. 481 |
| Consumo de nitrato | 1 − nitrato mínimo em 0–10 m ÷ nitrato médio em 100–300 m | escolha do estudo |
| Fração do potencial | produção medida ÷ EPRmax na temperatura da estação; 1 = máximo possível com alimento farto | Hirche et al. (1997) |
| Origem dos dados | `published_1991` para T4; `unpublished` para T1–T3 | Hirche et al. (1991), Fig. 7c |

A estação 105 não tem perfil de CTD. Por isso as análises com salinidade ou massa d'água usam 47 estações.

---

## 3. Hipóteses

Todas vêm da literatura e foram fixadas antes das análises deste capítulo.

| | Hipótese | Origem | Teste |
|---|---|---|---|
| H1 | O limiar de 20 mg m⁻² de clorofila prevê a desova também nos transectos inéditos | Hirche et al. (1991), p. 489 | acerto da regra em T1–T3 contra a previsão "todas desovam" (binomial unilateral) |
| H2 | A influência atlântica, medida pela salinidade de 0–80 m, explica a desova além do alimento | Hirche & Kosobokova (2007): *C. finmarchicus* é expatriada no Ártico e desova melhor onde há água atlântica de retorno | razão de verossimilhança da salinidade somada à clorofila; validação cruzada |
| H3 | A temperatura age só pelo efeito fisiológico | Hirche et al. (1997); Melle et al. (2014) | equivalência (TOST) do efeito de temperatura que sobra na fração do potencial |
| H4 | Entre as estações com desova, a fração do potencial cresce com a clorofila e satura | Hirche et al. (1991, 1997); Melle et al. (2014) | inclinação do log da clorofila num GLM Gama; curva de Holling tipo III |
| H5 | A salinidade também separa as estações com e sem desova em outro ano | Hirche (1988): mesma medida de produção de ovos em 1987 | razão de verossimilhança da salinidade só com os dados de 1987; modelo de 1988 aplicado a 1987 sem reajuste |
| H6 | A salinidade explica a desova além da fase da floração | Melle & Skjoldal (1998) leram salinidade, nitrato e temperatura juntos como fase da floração; Kattner & Becker (1991) acharam nitrato não consumido na Água Polar da ARK V/2 | razão de verossimilhança da salinidade num modelo que já tem alimento e consumo de nitrato |

Os seis valores-p recebem a correção de Holm (1979).

---

## 4. Como ler os resultados

| Medida | O que diz | Como ler |
|---|---|---|
| **Validação cruzada deixando um transecto de fora** | ajusta o modelo com três transectos e prevê o quarto, que ele nunca viu | mede se o modelo vale fora das estações em que foi ajustado |
| **Erro de Brier** (Brier 1950) | média de (probabilidade prevista − observado)² | 0 = perfeito; 0,25 = chutar 50% para todas |
| **AUC** | chance de uma estação com desova receber probabilidade maior que uma sem desova | 0,5 = acaso; 1 = separação perfeita |
| **Regressão de Firth** (Firth 1993; Heinze & Schemper 2002) | regressão logística com correção de viés | funciona quando um grupo nunca falha ("separação"), caso em que a logística comum dá coeficientes infinitos |
| **GLM Gama, ligação log** | regressão para valores positivos e assimétricos | coeficiente b: a resposta é multiplicada por exp(b) a cada unidade da variável |
| **TOST** (Schuirmann 1987) | teste de equivalência | p < 0,05 mostra que o efeito está dentro de uma margem fixada antes |
| **I de Moran** (Moran 1950) | estações vizinhas têm resíduos parecidos? | p < 0,05 indica dependência espacial: os valores-p ficam otimistas |
| **Valor-p de Holm** | valor-p corrigido para seis testes | < 0,05 sustenta a hipótese |

Não usamos o AIC para comparar as regressões de Firth: a penalidade da verossimilhança muda de modelo para modelo, e o AIC deixa de ser comparável.

---

## 5. Análises, passo a passo

Cada passo é um script em `analysis/cap2a_estatistica/`. Os scripts rodam sozinhos, sem funções escondidas: cada um carrega seus pacotes, lê a tabela de análise e grava suas tabelas e figuras.

### 5.1 Conhecer os dados (passo 01)

- **O que:** resume cada transecto, confere a origem do `ARKV.csv` e mede quais variáveis andam juntas.
- **Por quê:** antes de testar hipóteses, é preciso saber o que é novo e quais variáveis os modelos não conseguem separar (Zuur et al. 2010).
- **Como:** contagens e medianas por transecto; razão entre o `ARKV.csv` e a Figura 7c de Hirche et al. (1991); correlação de Spearman entre as variáveis ambientais.
- **Resultado:**

| Transecto | Origem | Estações | Dias do ano | Latitude média | Água Polar | Sem desova | Clorofila mediana (mg m⁻²) |
|---|---|---|---|---|---|---|---|
| T1 | inédito | 10 | 161–162 | 71,8 °N | 5 | 0 | 122,0 |
| T2 | inédito | 11 | 169–172 | 75,2 °N | 5 | 0 | 17,8 |
| T3 | inédito | 8 | 173–174 | 76,7 °N | 6 | 4 | 12,3 |
| T4 | publicado | 19 | 177–181 | 78,9 °N | 8 | 8 | 11,7 |

  - Em T4, o `ARKV.csv` dividido pela Figura 7c dá 4,34, contra 4,35 esperado (1 ÷ 0,23 µg C por ovo). As 19 estações de T4 são, portanto, as publicadas.
  - A clorofila da Figura 7c é, em mediana, 1,45 vez a do `ARKV.csv`. As duas medidas vêm de integrações ou métodos diferentes, e isso entra no teste de H1.
  - **Variáveis confundidas:** a clorofila cai com a data (rho = −0,74) e com a latitude (−0,63), porque o cruzeiro andou para o norte ao longo do mês. Temperatura e salinidade andam juntas (0,81), e as duas se opõem ao gelo (−0,64 a −0,69). A temperatura do `ARKV.csv` e a do CTD concordam (0,90).
  - Tabelas: `table_c2a_01_transectos.csv`, `table_c2a_01_conferencia_hirche1991.csv`, `table_c2a_01_correlacoes.csv`.

### 5.2 H1: o limiar de 20 mg m⁻² vale fora de T4? (passo 02)

- **O que:** aplica a regra "desova se clorofila ≥ 20; não desova se < 20" a cada estação e conta os acertos, separadamente em T4 e em T1–T3.
- **Por quê:** o limiar foi descrito para T4. Se ele é uma propriedade do alimento, deve valer também nos transectos que Hirche et al. (1991) não viram.
- **Como:** a regra é comparada com a previsão mais simples, "todas desovam" (teste binomial unilateral). Como a clorofila de Hirche et al. é 1,45 vez a do `ARKV.csv`, a regra também é testada com o limiar convertido para a escala do `ARKV.csv` (20 ÷ 1,45 = 13,8 mg m⁻²).

![Figura C2a.1](output/cap2a/figures/fig_c2a_02_limiar_hirche1991.png)

**Figura C2a.1.** Produção de ovos contra clorofila integrada (escala log) em T4 (a) e em T1–T3 (b). Triângulos: Água Polar; círculos: água não polar; linha tracejada: 20 mg m⁻².

| Origem | Limiar | Acerto da regra | Acerto de "todas desovam" | p (regra melhor) |
|---|---|---|---|---|
| T4 (publicado) | 20 | 15 de 19 (0,79) | 0,58 | 0,048 |
| T4 (publicado) | 13,8 (convertido) | 17 de 19 (0,89) | 0,58 | 0,003 |
| T1–T3 (inéditos) | 20 | 21 de 29 (0,72) | 0,86 | 0,99 |
| T1–T3 (inéditos) | 13,8 (convertido) | 23 de 29 (0,79) | 0,86 | 0,91 |

- **Resultado:** a regra funciona em T4, onde nasceu, e falha nos dados inéditos, com qualquer dos dois limiares. Em T1–T3 ela acerta menos que "todas desovam".
  - Em T1–T3, 6 das 10 estações de Água Polar com clorofila abaixo de 20 desovaram (IC 95% 0,26 a 0,88). As cinco estações polares de T2 desovaram com 9 a 18 mg m⁻².
  - Fora da Água Polar, as cinco estações com clorofila abaixo de 20 desovaram (três em T4, duas em T1–T3).
  - As 12 estações sem desova estão todas em Água Polar: 107 a 114 (T4) e 82, 84, 85 e 86 (T3).
  - **H1 não é sustentada.** Em T4 o limiar coincidiu com a fronteira da Água Polar: todas as estações polares de T4 tinham clorofila abaixo de 20. Ali não dava para separar alimento de massa d'água.
- Tabelas: `table_c2a_02_contagem.csv`, `table_c2a_02_regra.csv`.

### 5.3 H2: o que prevê a desova em transectos não vistos? (passo 03)

- **O que:** compara sete modelos de regressão logística de Firth, cada um com uma explicação da literatura.
- **Por quê:** se a falha de desova vem da massa d'água e não só do alimento, a salinidade (medida contínua da influência atlântica) deve prever melhor que a clorofila, e a vantagem deve aparecer em transectos que o modelo não viu.
- **Como:** validação cruzada deixando um transecto de fora (47 estações com CTD); transferência de T4 (publicado) para T1–T3 (inéditos); razão de verossimilhança penalizada da salinidade somada à clorofila.

| Modelo | Explicação testada | Brier (validação) | AUC | Acerto |
|---|---|---|---|---|
| 7 só salinidade | influência atlântica | **0,085** | 0,88 | 0,94 |
| 3 alimento + salinidade | alimento e influência atlântica | 0,092 | **0,94** | 0,87 |
| 4 alimento + temperatura | alimento e fisiologia | 0,115 | 0,83 | 0,85 |
| 1 alimento | limiar de alimento (Hirche et al. 1991) | 0,145 | 0,84 | 0,70 |
| 2 alimento + Água Polar (0/1) | massa d'água como classe | 0,150 | 0,84 | 0,68 |
| 5 alimento + fase da floração | floração atrasada, fome longa | 0,155 | 0,84 | 0,70 |
| 6 alimento + gelo | gelo | 0,213 | 0,63 | 0,72 |

![Figura C2a.2](output/cap2a/figures/fig_c2a_03_desova_salinidade.png)

**Figura C2a.2.** a) Erro de Brier de cada modelo no transecto deixado de fora. b) Estações com e sem desova contra a salinidade de 0–80 m; curva do modelo alimento + salinidade com a clorofila na mediana (22,2 mg m⁻²).

- **Resultado:**
  - Os dois modelos com salinidade erram menos nos transectos não vistos (Brier 0,085 e 0,092) que o modelo só com alimento (0,145).
  - A classe binária "Água Polar" não ajuda (0,150): a fronteira T < 0 °C e S < 34,4 põe na mesma classe estações que desovaram (T2) e que não desovaram (T3, T4).
  - A fase da floração (consumo de nitrato) e o gelo não acrescentam nada.
  - **Transferência de T4 para T1–T3:** o modelo com a classe "Água Polar" prevê 15 estações sem desova nos inéditos, onde houve 4. O modelo com temperatura prevê 27. O modelo alimento + salinidade tem o menor erro (Brier 0,110; acerto 0,79).
  - **Teste de H2:** somar a salinidade à clorofila melhora o ajuste (χ² = 10,3; p = 0,0013). Cada unidade de salinidade aumenta o log-chance de desova em 5,6 (IC 95% 1,8 a 11,7). Com a salinidade no modelo, o efeito da clorofila na ocorrência fica incerto (1,3; IC −0,4 a 4,9).
  - Com a clorofila na mediana, a chance de desova é de 50% em salinidade 33,9.
  - **H2 é sustentada.**
- Tabelas: `table_c2a_03_validacao.csv`, `table_c2a_03_transferencia.csv`, `table_c2a_03_coeficientes.csv`, `table_c2a_03_h2.csv`.

### 5.4 H3 e H4: quando desovam, quanto do potencial usam? (passo 04)

- **O que:** divide a produção de cada estação com desova pelo máximo fisiológico na temperatura da estação, com alimento farto (Hirche et al. 1997), e analisa essa fração.
- **Por quê:** a temperatura acelera a produção de ovos mesmo com alimento farto. Dividindo pelo máximo, tiramos o efeito fisiológico conhecido. Se a temperatura só age por fisiologia, não deve sobrar efeito dela na fração (H3). Se o alimento limita, a fração deve crescer com a clorofila (H4).
- **Como:** 36 estações com desova (inclui a 105, sem CTD); GLM Gama da fração; teste de equivalência do efeito que sobra da temperatura, com margem igual ao próprio efeito fisiológico (±0,169 por °C em log natural); curva de Holling tipo III, a·Chl² / (K² + Chl²), com IC por bootstrap de 9999 réplicas.

![Figura C2a.3](output/cap2a/figures/fig_c2a_04_fracao_potencial.png)

**Figura C2a.3.** Produção de ovos como porcentagem do máximo fisiológico na temperatura da estação, contra a clorofila integrada (escala log), nas 36 estações com desova. Curva cheia: Holling tipo III; faixa: 95% das curvas de bootstrap; tracejado: Holling tipo II.

| Quantidade | Estimativa | IC 95% |
|---|---|---|
| Fração mediana do potencial | 0,10 | — |
| Fração máxima observada | 0,75 (estação de Água Polar em T1) | — |
| Fração máxima da curva (a) | 0,32 | 0,20 a 0,50 |
| Meia-saturação (K = C50) | 23 mg m⁻² | 10 a 42 |
| Quase saturação (C90 = 3K) | 69 mg m⁻² | 31 a 125 |
| Efeito de log(clorofila) na fração (GLM Gama) | 0,55 | 0,19 a 0,92 |
| Efeito residual da temperatura | −0,06 por °C | −0,27 a 0,16 |
| Efeito da salinidade na fração | 0,25 | −1,10 a 1,57 |

- **Resultado:**
  - Só 4 das 36 estações passaram de metade do potencial. Na mediana, as fêmeas produziram 10% do que produziriam com alimento farto na mesma temperatura.
  - A fração cresce com a clorofila (p unilateral = 0,0014) e satura em cerca de um terço do potencial (a = 0,32), com meia-saturação perto de 23 mg m⁻². O alimento explica 19% da variação da fração.
  - Depois de descontar a fisiologia, a temperatura não tem efeito detectável (−0,06 por °C), e a salinidade também não. A massa d'água decide se há desova, mas não quanto.
  - **Forma da curva.** A curva sigmoide (Holling tipo III) e a de Michaelis–Menten (tipo II, usada por Bunker & Hirst 2004) se ajustam quase igualmente bem: diferença de AIC de 1,2, com peso de Akaike de 0,65 para o tipo III e 0,35 para o tipo II. Os dados mostram a saturação, mas não decidem entre as duas formas, e a fração máxima fica perto de um terço do potencial nas duas (0,32 e 0,38). As duas têm dois parâmetros e os mesmos dados, então aqui o AIC é comparável.
  - **H4 é sustentada.** **H3 fica inconclusiva:** não há sinal de efeito da temperatura além da fisiologia, mas o intervalo de 90% (−0,26 a 0,14) passa um pouco da margem do lado negativo, e o teste de equivalência não rejeita (p = 0,19).
- Tabelas: `table_c2a_04_fracao_resumo.csv`, `table_c2a_04_glm_fracao.csv`, `table_c2a_04_h3_tost.csv`, `table_c2a_04_holling.csv`, `table_c2a_04_holling_tipos.csv`.

### 5.5 O modelo de Hirche & Kosobokova (2007) vale em 1988? (passo 05)

- **O que:** ajusta aos dados da ARK V/2 o modelo publicado para estações da zona marginal do gelo de outro cruzeiro: log(EPR + 1) ~ log(clorofila) + temperatura (R² ajustado 0,48, n = 46; Hirche & Kosobokova 2007, p. 2736–2737).
- **Por quê:** se a relação alimento–temperatura for geral, deve dar resultado parecido em 1988 e com o mesmo sinal no transecto publicado e nos inéditos.

| Conjunto | n | R² ajustado | Efeito de log(clorofila) (IC 95%) | Efeito da temperatura (IC 95%) |
|---|---|---|---|---|
| Hirche & Kosobokova (2007) | 46 | 0,48 | — | — |
| ARK V/2, todas | 48 | 0,44 | 0,52 (0,33 a 0,72) | 0,09 (0,02 a 0,15) |
| T4 (publicado) | 19 | 0,84 | −0,07 (−0,58 a 0,44) | 0,21 (0,13 a 0,29) |
| T1–T3 (inéditos) | 29 | 0,28 | 0,45 (0,18 a 0,72) | −0,09 (−0,31 a 0,14) |

- **Resultado:** no conjunto, o R² repete o de 2007 (0,44 contra 0,48). A relação, porém, não é a mesma nas duas partes. Em T4 só a temperatura conta. Em T1–T3 só a clorofila conta, e a temperatura muda de sinal. O efeito da temperatura vem do contraste entre a água atlântica quente e a Água Polar fria, que em T4 coincide com o contraste entre desova e não desova.
- Tabela: `table_c2a_05_replica_hk2007.csv`.

### 5.6 Sensibilidade e dependência espacial (passo 06)

- **O que:** refaz os três números centrais mudando uma escolha de cada vez, e testa se estações vizinhas têm resíduos parecidos.

| Cenário | Efeito da salinidade na desova (IC 95%) | Efeito do log(clorofila) na fração (IC 95%) | a | K (mg m⁻²) |
|---|---|---|---|---|
| Referência | 5,6 (1,8 a 11,7) | 0,55 (0,19 a 0,92) | 0,32 | 23 |
| Corte de desova 0,05 | 4,4 (1,2 a 9,4) | 0,63 (0,25 a 1,01) | 0,32 | 24 |
| Corte de desova 0,5 | 5,5 (2,2 a 10,5) | 0,49 (0,15 a 0,84) | 0,35 | 24 |
| Sem T1 | 5,4 (1,7 a 11,5) | 0,80 (0,19 a 1,39) | 0,41 | 30 |
| Sem T2 | 5,0 (1,3 a 11,2) | 0,37 (0,01 a 0,72) | 0,30 | 27 |
| Sem T3 | 8,1 (2,3 a 36,7) | 0,73 (0,33 a 1,13) | 0,34 | 24 |
| Sem T4 | 3,0 (−2,8 a 10,2) | 0,49 (0,04 a 0,94) | 0,32 | 20 |
| Potencial com temperatura do CTD | 5,6 (1,8 a 11,7) | 0,53 (0,17 a 0,90) | 0,33 | 24 |

- **Resultado:**
  - Os sinais nunca mudam. O efeito da clorofila na fração e a fração máxima (0,30 a 0,41) são estáveis.
  - O efeito da salinidade perde a significância só sem T4, quando restam 4 estações sem desova.
  - **Dependência espacial:** os resíduos do modelo de desova se parecem entre estações vizinhas (I de Moran 0,13; esperado −0,02; p = 0,036). O valor-p de H2 deve ser lido como otimista; a validação cruzada por transecto, que não depende dessa suposição, dá a mesma conclusão. Os resíduos da fração não mostram dependência (p = 0,60).
- Tabelas: `table_c2a_06_sensibilidade.csv`, `table_c2a_06_moran.csv`.

### 5.7 A salinidade resiste a testes mais duros? (passo 09)

- **O que:** testa as duas críticas mais fortes a H2: (A) a salinidade seria só um retrato da data e da latitude, porque o cruzeiro foi para o norte ao longo do mês; (B) a salinidade baixa seria água doce do gelo derretido, e não a origem da água.
- **Como:**
  - regressões de Firth com a salinidade junto com o dia do ano, a latitude ou a seção como efeito fixo; esta última compara só estações da mesma seção, isto é, do mesmo período e da mesma latitude;
  - **teste de permutação dentro das seções:** a salinidade é sorteada de novo só entre estações da mesma seção, 9999 vezes, e o efeito é recalculado;
  - salinidade de 50% de chance de desova, com IC por bootstrap estratificado por seção;
  - **traçadores de origem** calculados dos perfis da própria expedição, cada um no lugar da salinidade de 0–80 m, comparados pela validação cruzada por seção: temperatura máxima entre 100 e 300 m (água atlântica de retorno por baixo), salinidade média entre 100 e 200 m e excesso de silicato em 0–80 m (silicato − nitrato; o relatório do cruzeiro registra que a razão nitrato/silicato separou as águas polar e atlântica, Spindler 1989).

![Figura C2a.4](output/cap2a/figures/fig_c2a_09_salinidade_origem.png)

**Figura C2a.4.** a) Efeito da salinidade na desova com a salinidade sorteada dentro de cada seção (9999 réplicas); linha: efeito observado. b) Erro de Brier de cada traçador de origem na seção deixada de fora.

| Controle | Efeito da salinidade (IC 95%) | χ² | p |
|---|---|---|---|
| dia do ano | 5,9 (2,6 a 11,8) | 17,4 | 0,00003 |
| latitude | 6,2 (2,9 a 11,9) | 22,2 | 0,000002 |
| seção (efeito fixo) | 5,6 (2,6 a 10,9) | 20,3 | 0,000007 |

| Traçador (no lugar da salinidade de 0–80 m) | Brier (validação) | Acerto | Efeito (IC 95%) |
|---|---|---|---|
| salinidade 100–200 m | **0,078** | 0,87 | 10,8 (3,0 a 22,9) |
| salinidade 0–80 m | 0,092 | 0,87 | 5,6 (1,8 a 11,7) |
| excesso de silicato 0–80 m | 0,139 | 0,72 | −0,6 (−1,6 a 0,1) |
| só alimento | 0,145 | 0,70 | — |
| temperatura máxima 100–300 m | 0,160 | 0,72 | 0,1 (−1,7 a 1,6) |

- **Resultado:**
  - **(A) Não é a data nem a latitude.** Com o dia do ano, a latitude ou a seção no modelo, o efeito da salinidade fica do mesmo tamanho (5,6 a 6,2) e continua claro (p ≤ 0,00003). No teste de permutação, nenhum embaralhamento dentro das seções chegou perto do efeito observado: 5,6 contra mediana de 0,5 e percentil 95% de 2,1 (p unilateral = 0,0002). Nas duas seções com falha de desova (T3 e T4), ela se concentrou nas estações menos salinas.
  - **Fronteira:** a chance de desova é de 50% com salinidade de 0–80 m de 34,01 (IC 95% 33,89 a 34,12), abaixo do limite clássico da Água Polar (34,4). A desova falha só na parte mais doce da Água Polar.
  - **(B) A origem da água, e não só a água doce de superfície.** A salinidade entre 100 e 200 m, abaixo da camada afetada pelo gelo derretido, previu a desova ainda melhor que a de 0–80 m (Brier 0,078). O excesso de silicato apontou na direção esperada (mais silicato, menos desova), mas sem efeito claro. A temperatura máxima entre 100 e 300 m não previu a desova: todas as estações sem desova tinham água acima de 0,5 °C em profundidade. O que separou os grupos foi a salinidade da coluna, não o calor do núcleo atlântico.
- Tabelas: `table_c2a_09_tracadores.csv`, `table_c2a_09_controles.csv`, `table_c2a_09_permutacao.csv`, `table_c2a_09_s50.csv`, `table_c2a_09_validacao_tracadores.csv`.

### 5.8 H5: a regra da salinidade vale em outro ano? (passo 10)

- **O que:** aplica os modelos ajustados com as 47 estações de 1988, sem reajuste, às estações do cruzeiro ARK IV/1 (18 de maio a 4 de junho de 1987).
- **Por quê:** até aqui o modelo foi ajustado e testado nos mesmos dados. O teste mais duro de uma relação é prever um conjunto que o modelo nunca viu, de outro ano.
- **Dados:** o relatório de Hirche (1988) traz a produção de ovos de *C. finmarchicus* em 75 estações, medida como na ARK V/2 (incubação de 24 h, fêmeas de 0–100 m, temperatura do local), e o CTD de 81 estações.
  - As tabelas foram transcritas e conferidas linha a linha. Uma linha do CTD só foi aceita se o sigma-t impresso batesse com o recalculado da salinidade e da temperatura. Detalhes em `data/external/literatura/ark4_1987/README.md`.
  - O cruzeiro cruzou a Frente Ártica a 74–75 °N e a Frente Polar a 77–79 °N.
  - Não há clorofila em tabela, então só entram modelos sem clorofila.
  - Para os dois anos serem comparáveis, os perfis foram interpolados de 5 em 5 m antes das médias de camada.
- **Como:** para cada traçador (salinidade de 0–80 m e de 100–200 m, temperatura de 0–80 m, temperatura máxima de 100–300 m), Firth desova ~ traçador em 1988; previsão de 1987 com os coeficientes de 1988; erro de Brier contra a previsão "sem traçador" (todas com a chance média de 1988). Depois, o mesmo modelo de salinidade ajustado só com 1987.

![Figura C2a.5](output/cap2a/figures/fig_c2a_10_validacao_1987.png)

**Figura C2a.5.** a) Desova contra a salinidade de 0–80 m em 1988 (círculos) e 1987 (triângulos), com a curva ajustada só com 1988; tracejado: S50 de 1988. b) Erro de Brier dos modelos de 1988 aplicados a 1987; tracejado: previsão sem traçador.

| Modelo de 1988 aplicado a 1987 | Estações | Brier | Brier sem traçador | AUC |
|---|---|---|---|---|
| salinidade 0–80 m | 61 | **0,042** | 0,089 | 0,66 |
| salinidade 100–200 m | 63 | 0,050 | 0,088 | 0,62 |
| temperatura 0–80 m | 61 | 0,053 | 0,089 | 0,64 |
| temperatura máxima 100–300 m | 63 | 0,094 | 0,088 | 0,72 |

| Ano | Estações | Sem desova | Efeito da salinidade (IC 95%) | p | S50 |
|---|---|---|---|---|---|
| 1988 (ARK V/2) | 47 | 12 | 7,7 (4,0 a 14,1) | 3 × 10⁻⁸ | 34,02 |
| 1987 (ARK IV/1) | 61 | 3 | 3,2 (0,2 a 6,4) | 0,040 | 33,76 |

- **Resultado:**
  - Em 1987, quase todas as estações desovaram: só 4 das 75 ficaram abaixo de 0,1 ovo fêmea⁻¹ dia⁻¹ (63, 69, 133 e 163), e 3 delas têm salinidade de 0–80 m. Duas estão na Água Polar da caixa oeste (133 e 163, esta no gelo), e uma (69) está em água atlântica, a leste da Frente Ártica.
  - O modelo de salinidade de 1988, sem reajuste, cortou o erro de Brier em 1987 pela metade (0,042 contra 0,089). A temperatura de 0–80 m ajudou quase o mesmo; o calor do núcleo atlântico em profundidade não ajudou, como em 1988.
  - Ajustado só com 1987, o efeito da salinidade tem o mesmo sinal, metade do tamanho, e a fronteira de 50% fica perto da de 1988 (33,76 contra 34,02).
  - A AUC é modesta (0,66) porque a estação 69, em água atlântica, não desovou. Com 3 estações sem desova, uma exceção pesa muito.
  - **H5 vai na mesma direção, mas não é sustentada depois da correção de Holm** (p = 0,040; Holm 0,12). O teste tem pouca força: em maio e início de junho de 1987 a falha de desova foi rara, e o cruzeiro foi três semanas mais cedo na estação que a ARK V/2.
- Tabelas: `table_c2a_10_estacoes_1987.csv`, `table_c2a_10_transferencia.csv`, `table_c2a_10_s50_anos.csv`.

### 5.9 Água atlântica por baixo, definições de Água Polar e fase da floração (passo 11)

- **O que:** testa três leituras da literatura sobre o que a salinidade está medindo.
- **Por quê e como:**
  - **(A) Água atlântica por baixo da camada polar.** As frentes da Água Polar só chegam a cerca de 100 m (van Aken et al. 1991). Abaixo corre a Corrente Atlântica de Retorno, com S de 34,9 a 35,0 (Paquette et al. 1985). Hirche & Kosobokova (2007) só acharam estágios jovens onde a água atlântica afunda sob a polar. Teste com uma variável 0/1 definida pela literatura: a salinidade máxima entre 100 e 200 m chega a 34,9.
  - **(B) Definição de Água Polar.** Quatro definições da literatura, cada uma como variável 0/1 somada ao alimento: T < 0 °C e S < 34,4 (Hirche et al. 1991); T < 0 °C e S < 34,5 (Bourke et al. 1987); S < 34,5 a 50 m (Aagaard & Coachman, citado por Paquette et al. 1985); T < 0 °C e S < 34,7 (van Aken et al. 1991).
  - **(D) Salinidade ou temperatura.** As duas andam juntas na camada de 0–80 m (ρ = 0,80). Cada uma é testada depois da outra.
  - **(C) Fase da floração.** Melle & Skjoldal (1998) acharam um eixo que juntava salinidade, nitrato e temperatura e o leram como fase da floração. Na ARK V/2, a Água Polar ainda tinha nitrato na superfície (Kattner & Becker 1991). Aqui a salinidade e o consumo de nitrato (ρ = 0,67) são testados um depois do outro.
  - Razão de verossimilhança penalizada (Firth) para cada variável acrescentada, e validação cruzada por seção (46 estações com todas as variáveis).

![Figura C2a.6](output/cap2a/figures/fig_c2a_11_massa_dagua.png)

**Figura C2a.6.** a) Salinidade de 0–80 m contra a salinidade máxima de 100–200 m; tracejado: núcleo atlântico (34,9); pontilhado: limites de Água Polar da literatura. b) Erro de Brier de cada modelo na seção deixada de fora.

| Teste | Efeito (IC 95%) | χ² | p |
|---|---|---|---|
| (A) água atlântica 0/1 a 100–200 m, além do alimento | 1,3 (−0,5 a 3,1) | 2,0 | 0,16 |
| (B1) Água Polar, Hirche et al. (1991) | −3,0 (−7,9 a −0,5) | 5,7 | 0,017 |
| (B2) Água Polar, Bourke et al. (1987) | −2,5 (−7,5 a 0,1) | 3,4 | 0,065 |
| (B3) Água Polar, Aagaard & Coachman | −1,7 (−4,1 a 0,4) | 2,5 | 0,11 |
| (B4) Água Polar, van Aken et al. (1991) | −2,5 (−7,7 a 0,3) | 3,1 | 0,080 |
| (C1) **salinidade, além do alimento e da floração** | 4,8 (0,8 a 13,2) | 6,3 | **0,012** |
| (C2) floração, além do alimento e da salinidade | 0,6 (−11,7 a 11,7) | 0,01 | 0,91 |
| (D1) salinidade 0–80 m, além do alimento e da temperatura | 5,2 (−1,1 a 14,9) | 2,4 | 0,12 |
| (D2) temperatura 0–80 m, além do alimento e da salinidade | −0,2 (−2,5 a 4,2) | 0,03 | 0,87 |

| Modelo (validação cruzada) | Brier |
|---|---|
| alimento + salinidade 100–200 m | **0,079** |
| alimento + salinidade 0–80 m | 0,094 |
| alimento + temperatura + salinidade 0–80 m | 0,105 |
| alimento + temperatura 0–80 m | 0,118 |
| alimento + floração + salinidade 0–80 m | 0,119 |
| alimento | 0,148 |
| alimento + Água Polar (Hirche et al. 1991) | 0,153 |
| alimento + floração | 0,158 |
| alimento + água atlântica por baixo (0/1) | 0,164 |
| alimento + Água Polar (Bourke; Aagaard & Coachman) | 0,175 e 0,176 |
| alimento + Água Polar (van Aken et al. 1991) | 0,226 |

- **Resultado:**
  - **(C) Não é a fase da floração.** Com o consumo de nitrato no modelo, a salinidade continua explicando a desova (p = 0,012). O consumo de nitrato não acrescenta nada quando a salinidade já está (p = 0,91). **H6 é sustentada** (Holm 0,050, no limite).
  - **(D) Salinidade e temperatura de superfície não se separam nestes dados.** Com a temperatura no modelo, o efeito da salinidade de 0–80 m perde a significância (p = 0,12); com a salinidade no modelo, a temperatura não acrescenta nada (p = 0,87). Pela previsão, a salinidade sozinha erra menos (Brier 0,094) que a temperatura sozinha (0,118) e que as duas juntas (0,105). Três resultados favorecem a salinidade como marcador: essa vantagem na previsão; a transferência de T4 para T1–T3, em que o modelo com temperatura previu 27 estações sem desova onde houve 4 (passo 03); e a camada de 100–200 m, em que a salinidade previu bem e o calor não previu nada (passo 09).
  - **(B) O que conta é o gradiente, não a classe.** Pelas quatro definições, as 12 estações sem desova estão dentro da Água Polar (pela de Aagaard & Coachman, 11 de 12). Mas metade ou mais das estações "polares" desovou, e nenhuma classe binária previu melhor que o alimento sozinho (Brier de 0,153 a 0,226, contra 0,148). A desova falha na parte mais doce da Água Polar, abaixo de S ≈ 34,0 (passo 09), e não na Água Polar como um todo.
  - **(A) A salinidade de baixo conta como gradiente, não como presença de água atlântica.** Três estações sem desova (82, 84 e 107) tinham água com S ≥ 34,9 entre 100 e 200 m, debaixo de uma camada superior doce. A variável 0/1 "há água atlântica por baixo" não separou os grupos (p = 0,16). A salinidade média de 100–200 m, contínua, continua a melhor previsão (Brier 0,079).
- Tabelas: `table_c2a_11_tracadores.csv`, `table_c2a_11_agua_atlantica.csv`, `table_c2a_11_definicoes_polar.csv`, `table_c2a_11_floracao.csv`, `table_c2a_11_salinidade_temperatura.csv`, `table_c2a_11_validacao.csv`.

### 5.10 Os nutrientes do PANGAEA são os do relatório de 1988? (passo 12)

- **O que:** compara, garrafa por garrafa, o arquivo do PANGAEA (Kattner et al. 2016), que alimenta o consumo de nitrato e o excesso de silicato, com o relatório impresso em 1988 (Kattner, Becker & Rüte 1988).
- **Como:** junção por estação, profundidade e réplica; um valor confere se a diferença for no máximo 0,005 µmol L⁻¹. As divergências nas estações do estudo foram conferidas contra a imagem das páginas do relatório.
- **Resultado:**
  - As 1.300 garrafas do relatório estão no PANGAEA (que tem 28 a mais). Das 6.500 comparações (5 nutrientes), 16 divergem; 8 caem em estações do estudo, em 4.265 comparações.
  - As divergências conferidas contra a imagem são do PANGAEA, não da transcrição. Por exemplo, na estação 45 a 6 m o relatório imprime NO₃ = 6,16 e o PANGAEA traz 6,46; na estação 73 a 100 m, PO₄ = 0,83 contra 0,73.
  - Nenhuma divergência muda as variáveis usadas. O nitrato de superfície é o mínimo de 0–10 m; na única divergência de nitrato nessa faixa (estação 45, 6 m), o mínimo está na garrafa de 0 m, que confere. As divergências que entram no excesso de silicato de 0–80 m (estações 46, 67 e 72) são de 0,01 a 0,03 µmol L⁻¹. As maiores (NH₄ na estação 66, PO₄ na 73) são de nutrientes que as análises não usam.
- Tabelas: `table_c2a_12_nutrientes_resumo.csv`, `table_c2a_12_nutrientes_divergencias.csv`.

### 5.11 Onde não houve desova, havia fêmeas? Havia jovens? Outra espécie desovou? (passo 13)

- **Por que:** a explicação proposta para o efeito da salinidade é que as fêmeas trazidas na água mais doce ainda não estavam prontas para desovar. Os dados de maturação das gônadas não existem, mas Hirche et al. (1991) publicaram, só para T4, a abundância dos estágios de *C. finmarchicus* (Fig. 6c), dos copepoditos jovens CI–CIII de *Calanus* spp. (Fig. 6d) e a desova de *C. glacialis* (Fig. 7c). Três perguntas se respondem com eles:
  - **(A)** Copepoditos jovens são filhos de desovas das semanas anteriores. Se faltam, a falha não é só do dia da coleta nem um defeito da incubação de 24 h.
  - **(B)** Se havia fêmeas onde não houve desova, a falha não é ausência da espécie. A fração de fêmeas indica se a população estava atrasada.
  - **(C)** Se *C. glacialis* desovou onde *C. finmarchicus* não desovou, o alimento sozinho não explica a falha.
- **Como:** as barras das figuras foram medidas em pixels (precisão de cerca de ±1 ind. m⁻³ na Fig. 6c e ±3 na Fig. 6d; `data/external/literatura/README.md`). São 18 estações (a 98 não está na Fig. 6), 17 com CTD. Para cada variável: diferença das médias entre estações com e sem desova, com p por permutação das etiquetas (9.999 sorteios), e correlação de Spearman com a salinidade de 0–80 m. São testes auxiliares: não entram no quadro de hipóteses nem na correção de Holm.
- **Resultado:**

| Variável | Com desova (n = 10): mediana (intervalo) | Sem desova (n = 8): mediana (intervalo) | p (permutação) | ρ com S 0–80 m (p) |
|---|---|---|---|---|
| CI–CIII de *Calanus* spp. (ind. m⁻³) | 146,5 (49 a 784) | 0 (0 a 9) | 0,0002 | 0,84 (< 0,001) |
| Fêmeas de *C. finmarchicus* (ind. m⁻³) | 11,5 (1,0 a 58,7) | 10,9 (3,9 a 16,3) | 0,31 | 0,19 (0,47) |
| CIV + CV + fêmeas (ind. m⁻³) | 63 (27 a 168) | 83 (35 a 156) | 0,87 | 0,05 (0,86) |
| Fração de fêmeas em CIV + CV + fêmeas | 0,19 (0,04 a 0,35) | 0,11 (0,09 a 0,16) | 0,054 | 0,39 (0,12) |

  - **(A) Não havia jovens.** Nas 8 estações sem desova, CI–CIII ficou entre 0 e 9 ind. m⁻³; nas 10 com desova, entre 49 e 784. A separação é completa e acompanha a salinidade (ρ = 0,84). A falta de desova, portanto, já durava semanas: não foi um acaso do experimento.
  - **(B) Havia fêmeas.** O número de fêmeas e o de CIV + CV + fêmeas não diferiram entre os grupos. A população estava na Água Polar e não se reproduzia. A fração de fêmeas foi menor sem desova (0,11 contra 0,19), com a população dominada por CV, mas a diferença fica no limite (p = 0,054).
  - **(C) *C. glacialis* desovou onde *C. finmarchicus* não desovou.** Nas estações 113 e 107, as duas com barra de *C. glacialis* na Fig. 7c, *C. glacialis* produziu 0,30 e 0,25 µg C fêmea⁻¹ d⁻¹, e *C. finmarchicus*, nada (0,00 e 0,03 ovo fêmea⁻¹ d⁻¹ no `ARKV.csv`). Só quatro experimentos foram feitos com *C. glacialis* (Hirche et al. 1991, p. 488), e a figura mostra dois. Por isso não há teste, e estação sem barra não quer dizer produção zero.
- **O que isso muda:** os três resultados são o que a explicação das fêmeas imaturas prevê, e nenhum deles a prova. A maturação das gônadas continua sem medida.
- **Limites:** só T4; a Fig. 6d junta as espécies de *Calanus*; valores lidos de figura; n = 2 para *C. glacialis*.
- Tabelas: `table_c2a_13_estagios_T4.csv`, `table_c2a_13_testes.csv`, `table_c2a_13_glacialis.csv`. Figura: `fig_c2a_13_estagios_glacialis.png`.

---

## 6. Quadro das hipóteses

| | Hipótese | Efeito principal | p | p (Holm) | Decisão |
|---|---|---|---|---|---|
| H1 | O limiar de 20 mg m⁻² prevê a desova em T1–T3 | acerto 0,72 contra 0,86 de "todas desovam"; 6 de 10 estações polares com chl < 20 desovaram | 0,99 | 0,99 | não sustentada |
| H2 | A salinidade explica a desova além do alimento | 5,6 por unidade de salinidade (IC 1,8 a 11,7); Brier 0,092 contra 0,145 | 0,0013 | 0,008 | sustentada |
| H3 | A temperatura não age além do efeito fisiológico | −0,06 por °C (IC 90% −0,26 a 0,14); margem ±0,169 | 0,19 | 0,37 | inconclusiva |
| H4 | A fração do potencial cresce com a clorofila | a = 0,32 (IC 0,20 a 0,50); C50 = 23 mg m⁻² | 0,0014 | 0,008 | sustentada |
| H5 | A salinidade também separa a desova em 1987 | 3,2 por unidade (IC 0,2 a 6,4); S50 33,76 contra 34,02 em 1988; só 3 de 61 estações sem desova | 0,040 | 0,12 | mesma direção, não sustentada |
| H6 | A salinidade explica a desova além da fase da floração | 4,8 por unidade (IC 0,8 a 13,2) com o consumo de nitrato no modelo | 0,012 | 0,050 | sustentada |

Tabela: `table_c2a_07_hipoteses.csv`.

**Resposta à pergunta do capítulo.** Em junho de 1988, a desova de *C. finmarchicus* no Mar da Groenlândia foi decidida em dois níveis. Se a fêmea desova ou não depende da influência atlântica na coluna d'água, medida pela salinidade, e não de um limiar de clorofila. O efeito da salinidade resiste ao controle por data, latitude e seção (passo 09). O efeito também não é a fase da floração (passo 11) e vai na mesma direção em 1987, com fronteira de 50% parecida, embora com pouca força estatística (passo 10). O que separa os grupos é o gradiente de salinidade dentro da Água Polar, e não a pertença a uma classe de massa d'água. Em T4, onde a desova faltou havia fêmeas, mas não havia copepoditos jovens, e *C. glacialis* desovou em duas dessas estações (passo 13): a falha durava semanas e era da espécie, não do alimento. Quanto ela desova, quando desova, depende do alimento, que satura em cerca de um terço do máximo fisiológico. Depois de descontada a fisiologia, a temperatura não acrescenta nada detectável.

---

## 7. Limitações

- **Salinidade e temperatura juntas.** Na camada de 0–80 m, as duas têm ρ = 0,80, e um modelo com as duas não separa os efeitos (passo 11). A preferência pela salinidade vem da previsão em seções não vistas e da camada de 100–200 m, não de um teste em que uma vence a outra no mesmo modelo.
- **Delineamento confundido.** Latitude, data e fase sazonal avançam juntas ao longo do cruzeiro (passo 01), e a falta de desova aparece só em T3 e T4. O efeito da salinidade se mantém dentro das seções (passo 09), mas os dados não excluem que o momento da estação some ao efeito da água.
- **Poucas estações sem desova.** São 12, todas em dois transectos; sem T4 restam 4. Os intervalos dos efeitos na ocorrência são largos.
- **Dependência espacial.** Os resíduos do modelo de desova têm I de Moran significativo; o p de H2 é otimista.
- **Validação em outro ano com pouca força.** Em 1987 só 4 de 75 estações não desovaram, e o cruzeiro foi de três semanas a um mês mais cedo na estação. Os dados de 1987 vieram de um relatório escaneado, transcrito e conferido por regras internas (sigma-t); o próprio relatório pede consulta ao autor antes de citar os dados.
- **Estágios só em T4.** Os estágios e a desova de *C. glacialis* (passo 13) vêm de figuras publicadas só para T4, lidas em pixels. Os CI–CIII juntam as espécies de *Calanus*, e *C. glacialis* tem só duas estações com valor.
- **Variáveis não medidas.** Maturação das gônadas, condição e lipídios das fêmeas, qualidade do alimento e identificação genética da espécie (Niehoff & Hirche 1996; Jónasdóttir et al. 2002; Choquet et al. 2017).
- **Escala da clorofila.** A clorofila do `ARKV.csv` é cerca de 1,45 vez menor que a da Figura 7c de Hirche et al. (1991); a profundidade de integração não está documentada. O teste de H1 foi feito nas duas escalas.
- **Potencial fisiológico.** EPRmax(T) vem de fêmeas da Groenlândia e do Mar da Noruega em laboratório (Hirche et al. 1997), entre −1,5 e 8 °C. Fêmeas do campo podem ter outro tamanho e outra história.

---

## 8. Como rodar

No RStudio, com `greenland.Rproj` aberto, digite no Console:

```r
source("analysis/cap1_descritivo/run_cap1.R")      # Capítulo 1 (necessário antes)
source("analysis/cap2a_estatistica/run_cap2a.R")   # este capítulo, cerca de 2 minutos
```

O `run_cap2a.R` confere o MD5 dos dados de entrada, roda os passos 00 a 06, 09 a 13 e, por último, o 07 (que junta as hipóteses de todos), grava `output/cap2a/lineage.csv` e `output/cap2a/session_info.txt` e monta `supplement/` (passo 08). Para só testar o código: `Sys.setenv(GREENLAND_NBOOT = 199)` antes de rodar.

| Script | O que faz | Seção |
|---|---|---|
| `00_tabela_analise.R` | monta a tabela de análise | 2 |
| `01_conferencia_dados.R` | resumo por transecto, conferência com Hirche et al. (1991), correlações | 5.1 |
| `02_limiar_hirche1991.R` | H1: limiar de 20 mg m⁻² | 5.2 |
| `03_desova_validacao.R` | H2: modelos de desova, validação cruzada e transferência | 5.3 |
| `04_quantidade_potencial.R` | H3 e H4: fração do potencial fisiológico | 5.4 |
| `05_replica_hk2007.R` | modelo de Hirche & Kosobokova (2007) | 5.5 |
| `06_sensibilidade.R` | sensibilidade e I de Moran | 5.6 |
| `07_quadro_hipoteses.R` | quadro das hipóteses com Holm | 6 |
| `09_salinidade_origem.R` | salinidade contra data, latitude e seção; permutação; traçadores de origem | 5.7 |
| `10_validacao_1987.R` | H5: modelos de 1988 aplicados ao cruzeiro de 1987 | 5.8 |
| `11_massa_dagua_floracao.R` | H6: água atlântica por baixo, definições de Água Polar, fase da floração | 5.9 |
| `12_conferencia_nutrientes.R` | PANGAEA contra o relatório de nutrientes de 1988 | 5.10 |
| `13_estagios_glacialis_T4.R` | estágios de *C. finmarchicus* e desova de *C. glacialis* em T4 | 5.11 |
| `08_supplement.R` | pasta `supplement/` | 2 |

Programas: R ≥ 4.3 e os pacotes `logistf`, `ape`, `ggplot2`, `patchwork` e `ragg`; versões em `output/cap2a/session_info.txt`. Semente: 20261210.

---

## 9. Referências

Norma ABNT NBR 6023:2018. As referências de dados (Fahrbach 2010; Kattner et al. 2016; Spindler 1989; Miller 2015) e dos pacotes do R estão completas em `papers/referencias_ABNT.md`.

- BOURKE, R. H. *et al*. Circulation and water masses of the East Greenland shelf. **Journal of Geophysical Research: Oceans**, v. 92, n. C7, p. 6729-6740, 1987. DOI: 10.1029/JC092iC07p06729.
- BRIER, G. W. Verification of forecasts expressed in terms of probability. **Monthly Weather Review**, v. 78, n. 1, p. 1-3, 1950. DOI: 10.1175/1520-0493(1950)078<0001:VOFEIT>2.0.CO;2.
- BUNKER, A. J.; HIRST, A. G. Fecundity of marine planktonic copepods: global rates and patterns in relation to chlorophyll *a*, temperature and body weight. **Marine Ecology Progress Series**, v. 279, p. 161-181, 2004. DOI: 10.3354/meps279161.
- CHOQUET, M. *et al*. Genetics redraws pelagic biogeography of *Calanus*. **Biology Letters**, v. 13, n. 12, 20170588, 2017. DOI: 10.1098/rsbl.2017.0588.
- FIRTH, D. Bias reduction of maximum likelihood estimates. **Biometrika**, v. 80, n. 1, p. 27-38, 1993. DOI: 10.1093/biomet/80.1.27.
- HEINZE, G.; SCHEMPER, M. A solution to the problem of separation in logistic regression. **Statistics in Medicine**, v. 21, n. 16, p. 2409-2419, 2002. DOI: 10.1002/sim.1047.
- HIRCHE, H.-J. (ed.). **Data report of RV "Polarstern" cruise ARK IV/1, 1987 to the Arctic and Polar Fronts**. Bremerhaven: Alfred-Wegener-Institut, 1988. (Berichte zur Polarforschung, 44). DOI: 10.2312/BzP_0044_1988.
- HIRCHE, H.-J. *et al*. Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. **Journal of Marine Systems**, v. 2, n. 3-4, p. 477-494, 1991. DOI: 10.1016/0924-7963(91)90048-Y.
- HIRCHE, H.-J.; KOSOBOKOVA, K. Distribution of *Calanus finmarchicus* in the northern North Atlantic and Arctic Ocean: expatriation and potential colonization. **Deep Sea Research Part II**, v. 54, n. 23-26, p. 2729-2747, 2007. DOI: 10.1016/j.dsr2.2007.08.006.
- HIRCHE, H.-J.; MEYER, U.; NIEHOFF, B. Egg production of *Calanus finmarchicus*: effect of temperature, food and season. **Marine Biology**, v. 127, n. 4, p. 609-620, 1997. DOI: 10.1007/s002270050051.
- HOLM, S. A simple sequentially rejective multiple test procedure. **Scandinavian Journal of Statistics**, v. 6, n. 2, p. 65-70, 1979.
- JÓNASDÓTTIR, S. H. *et al*. Diet composition and quality for *Calanus finmarchicus* egg production and hatching success off south-west Iceland. **Marine Biology**, v. 140, n. 6, p. 1195-1206, 2002. DOI: 10.1007/s00227-002-0782-0.
- KATTNER, G.; BECKER, H. Nutrients and organic nitrogenous compounds in the marginal ice zone of the Fram Strait. **Journal of Marine Systems**, v. 2, n. 3-4, p. 385-394, 1991. DOI: 10.1016/0924-7963(91)90043-T.
- KATTNER, G.; BECKER, H.; RÜTE, S. **Nutrient data report F.S. "Polarstern" ARKTIS V/2, 5 June to 5 July 1988**. Bremerhaven: Alfred-Wegener-Institut, 1988. Disponível em: https://epic.awi.de/id/eprint/41960/1/ARK-V_2_Nutrient_data_report.pdf.
- MELLE, W.; SKJOLDAL, H. R. Reproduction and development of *Calanus finmarchicus*, *C. glacialis* and *C. hyperboreus* in the Barents Sea. **Marine Ecology Progress Series**, v. 169, p. 211-228, 1998. DOI: 10.3354/meps169211.
- MELLE, W. *et al*. The North Atlantic Ocean as habitat for *Calanus finmarchicus*: environmental factors and life history traits. **Progress in Oceanography**, v. 129, p. 244-284, 2014. DOI: 10.1016/j.pocean.2014.04.026.
- MORAN, P. A. P. Notes on continuous stochastic phenomena. **Biometrika**, v. 37, n. 1-2, p. 17-23, 1950. DOI: 10.2307/2332142.
- NIEHOFF, B.; HIRCHE, H.-J. Oogenesis and gonad maturation in the copepod *Calanus finmarchicus* and the prediction of egg production from preserved samples. **Polar Biology**, v. 16, n. 8, p. 601-612, 1996. DOI: 10.1007/BF02329058.
- PAQUETTE, R. G. *et al*. The East Greenland Polar Front in autumn. **Journal of Geophysical Research: Oceans**, v. 90, n. C3, p. 4866-4882, 1985. DOI: 10.1029/JC090iC03p04866.
- SCHUIRMANN, D. J. A comparison of the two one-sided tests procedure and the power approach for assessing the equivalence of average bioavailability. **Journal of Pharmacokinetics and Biopharmaceutics**, v. 15, n. 6, p. 657-680, 1987. DOI: 10.1007/BF01068419.
- SPINDLER, M. (ed.). **Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988**. Bremerhaven: Alfred-Wegener-Institut, 1989. (Berichte zur Polarforschung, 59). DOI: 10.2312/BzP_0059_1989.
- VAN AKEN, H. M.; QUADFASEL, D.; WARPAKOWSKI, A. The Arctic front in the Greenland Sea during February 1989: hydrographic and biological observations. **Journal of Geophysical Research: Oceans**, v. 96, n. C3, p. 4739-4750, 1991. DOI: 10.1029/90JC02271.
- ZUUR, A. F.; IENO, E. N.; ELPHICK, C. S. A protocol for data exploration to avoid common statistical problems. **Methods in Ecology and Evolution**, v. 1, n. 1, p. 3-14, 2010. DOI: 10.1111/j.2041-210X.2009.00001.x.
