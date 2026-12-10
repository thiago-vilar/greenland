# Capítulo 2 — Análises estatísticas da produção de ovos de *Calanus finmarchicus* (ARK V/2, junho de 1988)

Este documento descreve os métodos e os resultados estatísticos do projeto. A descrição dos dados, da área de estudo e das figuras 1 a 8 está no [`README.md`](README.md) (Capítulo 1).

**Sumário**
1. [Pergunta e escopo](#1-pergunta-e-escopo)
2. [Dados e rastreabilidade](#2-dados-e-rastreabilidade)
3. [Métodos](#3-métodos)
4. [Resultados](#4-resultados)
5. [Resposta à pergunta central](#5-resposta-à-pergunta-central)
6. [Limitações](#6-limitações)
7. [Reprodução e organização do código](#7-reprodução-e-organização-do-código)
8. [Referências](#8-referências)

---

## 1. Pergunta e escopo

**Pergunta:** o que determina a produção de ovos de *C. finmarchicus* (ovos fêmea⁻¹ dia⁻¹) nos mares ao largo da Groenlândia Oriental, em junho de 1988?

**Coleta:** cruzeiro ARK V/2 do RV *Polarstern*. São 48 estações em 4 transectos, cada uma visitada uma vez:

| Transecto | Datas (1988) | Estações |
|---|---|---|
| T1 | 9–10 de junho | 10 |
| T2 | 17–20 de junho | 11 |
| T3 | 21–22 de junho | 8 |
| T4 | 25–29 de junho | 19 |

**Protocolo de produção de ovos:**
- 30 a 60 fêmeas foram triadas da rede bongo, puxada nos 80 m superiores.
- Ficaram incubadas por 24 h à temperatura ambiente, em geral com duas réplicas (Hirche et al. 1991, p. 478–480; Hirche & Bohrer 1987).
- O relatório do cruzeiro registra experimentos com *C. finmarchicus* em 48 estações (Spindler 1989, seção 3.3.5.3).

**Contexto biológico:**
- No Ártico, *C. finmarchicus* tem uma geração por ano e desova ligada à floração do fitoplâncton (Hirche 1996).
- Junho é período de desova, mas as estações estavam em fases diferentes da floração. Sob o gelo e na Água Polar a floração começava; na água aberta já estava avançada (Spindler 1989).
- As fêmeas de Água Polar desta mesma expedição, mantidas a 0 °C com alimento farto, desovaram como as fêmeas atlânticas (Hirche 1990). Isso indica que o frio, sozinho, não impede a desova.
- A produção de ovos responde ao alimento com cerca de 2 dias de atraso: para 2 dias após o início da fome e volta 2 dias após a volta do alimento (Hirche 1990, p. 53). A clorofila medida no dia da estação, portanto, não é necessariamente a que as fêmeas encontraram nos dias anteriores.

**Sazonalidade:**
- No Mar da Groenlândia a 75 °N a desova já ocorre em abril; no Estreito de Fram (78 °N) não houve produção de ovos em março e abril (síntese de Hirche 1996, Tabela 2). Em junho de 1988, portanto, as estações do sul e da água aberta estavam mais adiantadas no ciclo do que as do norte e as sob gelo.
- O relatório do cruzeiro descreve uma sucessão no fitoplâncton: diatomáceas penadas na parte oeste, com gelo, e *Chaetoceros* e *Thalassiosira* na parte leste, aberta (Spindler 1989).
- Hirche et al. (1991, p. 489) atribuem a produção baixa em estações de muita clorofila (96, 97 e 104) a um atraso entre a floração e a maturação das fêmeas ou à qualidade do alimento.
- Nos dados, a data e a clorofila andam juntas (Spearman −0,75 entre o dia do ano e o log da clorofila): T1, no início de junho, teve a maior clorofila. Data, latitude e fase da floração não podem ser separadas com estas 48 estações (ver seção 4.9).

---

## 2. Dados e rastreabilidade

Todas as análises usam uma única tabela, `data/processed/cap2/tabela_analise.csv`, com uma linha por estação. Ela é gerada por `analysis/cap2_estatistica/00_tabela_analise.R`. Nenhum valor é digitado nos scripts: tudo vem dos arquivos abaixo, conferidos por MD5 antes de cada execução.

| Origem | Arquivo | Registro |
|---|---|---|
| Produção de ovos, clorofila, gelo, temperatura | `data/raw/ARKV.csv`, via produtos do Capítulo 1 | `data/raw/MANIFEST.csv` |
| Posições e datas | Spindler (1989), Anexo A.2 | `data/raw/MANIFEST.csv` |
| CTD (temperatura, salinidade) | Fahrbach (2010), PANGAEA 742613 | `data/raw/MANIFEST.csv` |
| Nutrientes | Kattner et al. (2016), PANGAEA 867129 | `data/raw/MANIFEST.csv` |
| Produção primária e biomassa de herbívoros (T4) | Hirche et al. (1991), Tabela 2, p. 484 | `data/external/literatura/MANIFEST.csv` |
| Constantes da literatura | Hirche et al. (1991, 1997), Hirche (1990), com página | `data/external/literatura/MANIFEST.csv` |

| Conferência da origem do `ARKV.csv` (T4) | Hirche et al. (1991), Figura 7c, p. 488 (leitura em pixels) | `data/external/literatura/MANIFEST.csv` |

O dicionário de colunas, com unidade, origem e valores ausentes de cada coluna, está em `output/cap2/tables/table_c2_00_dicionario.csv`.

**Origem do `ARKV.csv`.** A tabela foi entregue pelo próprio H.-J. Hirche (AWI) ao orientador deste trabalho (comunicação pessoal); são dados não publicados como conjunto. Os experimentos são os do grupo de H.-J. Hirche (AWI) descritos no relatório do cruzeiro (Spindler 1989, seção 3.3.5.3: 48 estações, 4 transectos). Para T4, os valores coincidem com os publicados: a produção do `ARKV.csv` é a barra da Figura 7c de Hirche et al. (1991) dividida por 0,23 µg C, o carbono de um ovo usado pelo grupo (Hirche 1990). A razão fica entre 4,2 e 4,5 em todas as estações com barra legível (`table_c2_01_conferencia_hirche1991.csv`), e o texto do artigo confirma o máximo (≈ 9,0 contra 8,91 no `ARKV.csv`) e a média das estações com desova (≈ 3,7 contra 3,6). Para T1 a T3 não há valores publicados por estação; Hirche & Meyer (1990, ICES CM 1990/L:78) mostra esses dados só em gráfico, misturados com outras campanhas. A profundidade de integração da clorofila não está documentada: a da Figura 7c é 1,1 a 1,7 vez maior que a do `ARKV.csv`. Detalhes em `data/raw/README.md`.

**Material suplementar.** Todas as tabelas CSV dos dois capítulos, os dados brutos, processados e da literatura, os manifestos, as linhagens e as versões do R estão em `supplement/`, cada arquivo com identificador e MD5 em `supplement/INDEX.csv`.

**Definições usadas nas análises:**

| Termo | Definição | Fonte |
|---|---|---|
| Produção de ovos (EPR) | ovos fêmea⁻¹ dia⁻¹ de *C. finmarchicus* | `ARKV.csv` |
| Desova | EPR ≥ 0,1 ovo fêmea⁻¹ dia⁻¹ | escolha do estudo; 0,05 e 0,5 testados na sensibilidade |
| Escala log | log(EPR + c), com c = 0,005 (metade do menor EPR positivo) | escolha do estudo; 0,1 e 1 testados |
| Água Polar | média de 0–80 m com T < 0 °C e S < 34,4 | Hirche et al. (1991), p. 481 |
| Consumo de nitrato (fase da floração) | 1 − (nitrato mínimo em 0–10 m) ÷ (nitrato médio em 100–300 m) | escolha do estudo |
| Efeito fisiológico da temperatura | 0,169 por °C em ln (10^0,0735 = 1,18 vez por °C), com alimento ótimo | Hirche et al. (1997), p. 611 |

A estação 105 não tem perfil de CTD. Por isso, as análises com salinidade ou massa d'água usam 47 estações.

Pela definição acima, 24 estações estão em Água Polar e 23 em água não Polar, distribuídas assim:

| Transecto | Água Polar | Não Polar |
|---|---|---|
| T1 | 5 | 5 |
| T2 | 5 | 6 |
| T3 | 6 | 2 |
| T4 | 8 | 10 |

---

## 3. Métodos

Cada passo é um script em `analysis/cap2_estatistica/`. Cada tabela e figura é registrada em `output/cap2/lineage.csv`, com o script e as entradas que a geraram.

| Passo | Script | O que faz |
|---|---|---|
| 00 | `00_tabela_analise.R` | monta a tabela de análise e o dicionário |
| 01 | `01_auditoria_dados.R` | extremos, zeros, colinearidade e influência (protocolo de Zuur et al. 2010); conferência do `ARKV.csv` com Hirche et al. (1991) |
| 02 | `02_modelos_univariados.R` | compara 10 modelos de ovos × clorofila |
| 03 | `03_modelos_multivariados.R` | compara 14 modelos com várias variáveis; partição do R²; coeficientes robustos; autocorrelação espacial dos resíduos |
| 04 | `04_desova_duas_partes.R` | modelo em duas partes: se as fêmeas desovam, e quanto |
| 05 | `05_resposta_alimento.R` | curvas de saturação e clorofila de meia-saturação e de quase saturação |
| 06 | `06_temperatura_fisiologia.R` | compara o efeito da temperatura com o fisiológico (testes unilaterais e de equivalência) |
| 07 | `07_estrutura_gelo_nutrientes.R` | PERMANOVA por massa d'água; efeito do gelo na clorofila e no consumo de nitrato |
| 08 | `08_sensibilidade.R` | refaz os resultados centrais mudando uma escolha de cada vez |
| 09 | `09_fase_floracao.R` | sazonalidade: fase da floração (consumo de nitrato) contra clorofila como preditor; produção primária de T4 |
| 10 | `10_quadro_resumo.R` | quadro das hipóteses (correção de Holm) e síntese |
| 11 | `11_supplement.R` | monta `supplement/` com cópias conferidas por MD5 e `INDEX.csv` |

**Comparação de modelos (passos 02 e 03).**
- O critério é o erro de previsão deixando uma estação de fora (LOO). Ele é calculado em duas escalas:
  - em ovos fêmea⁻¹ dia⁻¹, o que se quer prever;
  - em log(EPR + c), onde aparecem as estações com produção quase nula.
- Modelos ajustados em log voltam para a escala de ovos pela mediana, exp(previsão) − c.
- O AIC só é comparado entre modelos da mesma escala e família.

**Estimação robusta.** A regressão MM (`robustbase::lmrob`, configuração KS2014) é usada com:
- o teste de Wald, construído para amostras pequenas (Koller & Stahel 2011);
- intervalos pelo bootstrap robusto rápido (Salibián-Barrera & Zamar 2002), com a escala residual fixa.

O bootstrap robusto rápido substitui a reamostragem clássica. Na clássica, algumas réplicas sorteiam mais valores extremos do que o estimador tolera, o que distorce os intervalos.

**Modelo em duas partes (passo 04).**
- **Ocorrência da desova:** regressão logística com correção de Firth (`logistf`; Firth 1993). A correção é necessária porque nenhuma estação fora da Água Polar deixou de desovar (separação quase completa). Os intervalos vêm da verossimilhança perfilada.
- **Quantidade de ovos entre as estações que desovam:** GLM Gamma com ligação log.

**Autocorrelação espacial (passo 03).** Estações vizinhas no mesmo transecto podem ter resíduos parecidos, o que tornaria os valores-p otimistas. O I de Moran dos resíduos do melhor modelo usa pesos 1/distância ao longo do transecto, só entre estações do mesmo transecto (pacote `ape`).

**Curvas de saturação (passo 05).** Três curvas, com intervalos de 95% por bootstrap de estações (9999 réplicas):

| Curva | Fórmula | C50 | C90 |
|---|---|---|---|
| Holling tipo III | Emax·Chl² / (K² + Chl²) | K | 3K |
| Michaelis–Menten | Emax·Chl / (K + Chl) | K | 9K |
| Ivlev | a·(1 − e^(−b·Chl)) | ln 2 / b | ln 10 / b |

C50 é a clorofila em que a produção chega a 50% do máximo; C90, a clorofila em que chega a 90%.

**Fase da floração (passo 09).** Compara, pelo erro LOO, a clorofila, o consumo de nitrato (que mede quanto a floração já produziu), os dois juntos e o dia do ano como preditores: da desova, pela log-perda de uma logística de Firth; da quantidade entre as estações que desovam, pelo RMSE de um GLM Gamma. Um modelo sem preditor serve de referência. Em T4, compara também as correlações de Spearman da produção de ovos com a produção primária medida por Hirche et al. (1991) e com a clorofila (IC por bootstrap).

**Hipóteses (passo 10).** Quatro hipóteses confirmatórias, com correção de Holm nos quatro valores-p, e uma exploratória:

| | Hipótese | Teste | Considerada sustentada se |
|---|---|---|---|
| H1 | A produção aumenta com a clorofila e satura | `lmrob` de log(EPR + c) ~ log(Chl) + salinidade + gelo; erro LOO de curvas saturantes contra a reta | inclinação > 0 com p de Holm < 0,05 e IC sem o zero, **e** uma curva saturante com erro LOO menor que a reta |
| H2 | Com a mesma clorofila, a chance de desova é menor na Água Polar | logística de Firth, desova ~ log(Chl) + massa d'água | coeficiente < 0 com p de Holm < 0,05 e IC sem o zero |
| H3 | Entre as estações que desovam, o efeito da temperatura não passa do fisiológico | GLM Gamma, EPR ~ log(Chl) + temperatura; Wald unilateral de H0: β ≥ 0,169 contra β < 0,169; equivalência (TOST, Schuirmann 1987) com margem ±0,169 | p de Holm < 0,05; se não, inconclusiva (um p alto no teste contrário não prova a hipótese) |
| H4 | O ambiente difere entre as massas d'água | PERMANOVA com seis variáveis padronizadas e PERMDISP, 9999 permutações | p de Holm < 0,05 |
| H5 (exploratória) | O gelo atrasa a floração: menos clorofila e menos nitrato consumido sob o gelo | `lmrob` de log(Chl) ~ gelo e de consumo de nitrato ~ gelo | descrita pelas inclinações e IC; sem correção, por ser exploratória |

**Programas.** R 4.5, com os pacotes `robustbase`, `MASS`, `mgcv`, `statmod`, `tweedie`, `logistf`, `vegan`, `boot`, `ape`, `ggplot2` e `patchwork`. As versões ficam em `output/cap2/session_info.txt`. A semente é 20261210.

---

## 4. Resultados

### 4.1 Auditoria dos dados (passo 01)

- Há 6 estações com produção zero. Nenhum valor extremo de produção foi encontrado; a clorofila tem 4 valores extremos altos, todos em T1.
- A salinidade se correlaciona com a temperatura (Spearman 0,76), com o consumo de nitrato (0,68), com o gelo (−0,64) e com a clorofila (0,56). As variáveis ambientais andam juntas.
- No modelo de referência, log(EPR + c) ~ log(Chl) + salinidade + gelo, os VIF são 1,4, 1,9 e 1,4. Não há colinearidade grave.
- Três estações têm alta influência (distância de Cook > 4/n): 42, 87 e 109. Elas são retiradas no passo 08 para testar a sensibilidade.
- **Conferência com a literatura (`table_c2_01_conferencia_hirche1991.csv`).** Nas 11 estações de T4 com barra legível na Figura 7c de Hirche et al. (1991), a razão entre o `ARKV.csv` e a figura vai de 4,23 a 4,53 (média 4,34), o inverso de 0,23 µg C por ovo. As 8 estações sem desova no `ARKV.csv` (107 a 114) também estão sem barra na figura. A clorofila da figura é 1,10 a 1,74 vez a do `ARKV.csv`, com as maiores diferenças nas estações de pouca clorofila.

### 4.2 Melhor modelo univariado (passo 02, `table_c2_02_univariados.csv`)

| Modelo | Erro LOO em ovos | Erro LOO em log |
|---|---|---|
| Logístico em log(Chl), inclinação livre | 2,84 (1 ajuste falhou) | 2,86 |
| **Holling tipo III** | **2,87** | **2,40** |
| Ivlev | 2,96 | 2,60 |
| Linear, EPR ~ log(Chl) | 3,00 | 2,45 |
| Michaelis–Menten | 3,00 | 2,62 |
| Linear, EPR ~ Chl | 3,34 | 2,75 |
| GLM Tweedie, EPR ~ log(Chl) | 3,74 | 2,46 |
| Log-log, log(EPR + c) ~ log(Chl) | 5,64 | 2,03 |
| `lmrob` log-log | 5,69 | 2,04 |

- **Melhor modelo para prever ovos: a curva sigmoide de Holling tipo III.** O logístico com inclinação livre erra um pouco menos, mas é instável (um ajuste não convergiu) e degenera num degrau.
- **Clorofila em log:** é sempre melhor que a clorofila bruta.
- **Ovos em log:** os modelos em log acertam melhor as estações quase sem produção, e os resíduos ficam normais (Shapiro p = 0,13, contra p < 0,0001 na escala de ovos). Mas preveem mal a quantidade de ovos. O log é adequado para testes, e a curva de Holling para descrever a produção.

![Figura C2.1](output/cap2/figures/fig_c2_02_food_response_models.png)

**Figura C2.1.** Erro de previsão dos 10 modelos univariados (validação deixando uma estação de fora): a) em ovos fêmea⁻¹ dia⁻¹; b) em escala log. Cor = família do modelo; a barra mais escura é a melhor de cada painel.

### 4.3 Melhor modelo multivariado e importância das variáveis (passo 03)

- **Na escala log, o melhor modelo é linear:** log(EPR + c) ~ log(Chl) + salinidade + gelo, com R² = 0,71 e erro LOO de 1,45.
  - O GAM equivalente não melhora (erro 1,55).
  - O modelo com temperatura e transecto fica atrás (erro 1,70).
  - A versão robusta dá os mesmos coeficientes:

| Termo | Estimativa | IC 95% (bootstrap robusto) | p (Wald) | Efeito padronizado |
|---|---|---|---|---|
| log(Chl) | 0,74 | 0,32 a 1,20 | 0,005 | 0,28 |
| Salinidade | 4,94 | 3,96 a 6,26 | < 0,001 | 0,75 |
| Gelo | 1,51 | 0,18 a 2,92 | 0,038 | 0,21 |

- **Resíduos sem autocorrelação espacial** (`table_c2_03_moran.csv`): I de Moran −0,066 (esperado −0,022), p = 0,57. Estações vizinhas no mesmo transecto não têm resíduos parecidos, e os valores-p do modelo não ficam otimistas por isso.
- **Na escala de ovos, nenhum modelo multivariado prevê melhor que a curva de Holling só com clorofila.** O melhor deles, Holling com a produção máxima variando com a temperatura, erra 3,00, contra 2,87.

**Partição do R² (Shapley)**, no modelo com log(Chl), temperatura, salinidade, gelo e transecto (R² = 0,73):

| Variável | Parte do R² | R² sozinha |
|---|---|---|
| Salinidade | 42% | 0,62 |
| Clorofila | 22% | 0,40 |
| Transecto | 18% | 0,22 |
| Temperatura | 13% | 0,17 |
| Gelo | 4% | 0,06 |

A massa d'água sozinha, como classe Polar ou não Polar, tem R² = 0,39.

![Figura C2.2](output/cap2/figures/fig_c2_03_variable_importance.png)

**Figura C2.2.** a) Erro de previsão dos 14 modelos multivariados; b) efeito padronizado de cada variável no melhor modelo, com IC de 95%; c) partição do R² (Shapley).

### 4.4 Se desovam e quanto (passo 04)

**Desova por massa d'água e clorofila (47 estações):**

| | Chl < 20 mg m⁻² | Chl ≥ 20 mg m⁻² |
|---|---|---|
| Água não Polar | 5 de 5 desovam | 18 de 18 desovam |
| Água Polar | 6 de 18 desovam | 6 de 6 desovam |

As 12 estações sem desova estão todas na Água Polar com clorofila baixa.

**Chance de desova** (logística de Firth, log-chances):

| Modelo | log(Chl) | Outra variável |
|---|---|---|
| Só clorofila | 3,34 (IC 1,50 a 6,36) | — |
| Clorofila + massa d'água | 2,32 (IC 0,65 a 5,96) | Água Polar −2,97 (IC −7,91 a −0,49), p = 0,017 |
| Clorofila + salinidade | 1,34 (IC −0,44 a 4,85) | salinidade 5,57 (IC 1,83 a 11,73) |
| Clorofila + consumo de nitrato | 3,04 (IC 1,13 a 6,20) | consumo de nitrato 5,33 (IC −0,37 a 12,74) |

**Quantidade, entre as estações que desovam** (GLM Gamma, n = 35):

| Termo | Estimativa | IC 95% |
|---|---|---|
| log(Chl) | 0,43 | 0,06 a 0,81 |
| Água Polar | −0,43 | −1,05 a 0,23 |
| Salinidade (modelo alternativo) | 0,98 | −0,30 a 2,24 |
| Temperatura (modelo alternativo) | 0,11 | −0,09 a 0,33 |

Esses modelos explicam só 12% a 17% da variação da quantidade de ovos. Fora da amostra, nenhum preditor erra menos que a média simples (seção 4.9).

![Figura C2.3](output/cap2/figures/fig_c2_04_spawning_probability.png)

**Figura C2.3.** a) Probabilidade de desova prevista pela logística de Firth, por massa d'água; pontos no alto = estações com desova, embaixo = sem desova. b) Produção de ovos nas estações com desova, com o GLM Gama por massa d'água.

### 4.5 Saturação pelo alimento (passo 05, `table_c2_05_saturacao.csv`)

Curva de Holling tipo III ajustada às 48 estações:

| Quantidade | Estimativa | IC 95% |
|---|---|---|
| Produção máxima (Emax) | 5,7 ovos fêmea⁻¹ dia⁻¹ | 3,9 a 8,6 |
| Meia-saturação (C50) | 21 mg m⁻² | 15 a 35 |
| Quase saturação (C90) | 64 mg m⁻² | 45 a 105 |

- A curva de Ivlev dá valores parecidos: C50 de 21 mg m⁻² e C90 de 70 mg m⁻².
- Michaelis–Menten satura muito devagar, com C90 em torno de 300 mg m⁻², acima da clorofila máxima medida.
- Hirche et al. (1991, p. 489) relatam desova "só acima de 20" no transecto T4, mas a unidade impressa (µg L⁻¹) não é compatível com clorofila integrada. O valor de 20 coincide com C50, não com a saturação.

![Figura C2.4](output/cap2/figures/fig_c2_05_food_saturation.png)

**Figura C2.4.** Curva de Holling tipo III, com faixa de 95% por bootstrap. As linhas verticais marcam C50 (meia-saturação) e C90 (90% do máximo).

### 4.6 Temperatura (passo 06, `table_c2_06_temperatura.csv`)

| Modelo | Efeito em ln por °C | IC 95% | Vezes por °C |
|---|---|---|---|
| Todas as estações, escala log | 0,87 | 0,39 a 1,35 | 2,4 |
| Estações com desova, Gamma | 0,11 | −0,10 a 0,33 | 1,1 |
| Estações com desova, só água não Polar | 0,04 | −0,20 a 0,29 | 1,0 |

O efeito fisiológico de referência é 0,169 por °C (1,18 vez por °C). O efeito forte nos dados com todas as estações vem das estações quase sem produção na Água Polar fria.

Entre as fêmeas que desovam, a estimativa (0,11) fica abaixo do efeito fisiológico, mas o intervalo vai de −0,10 a 0,33 e inclui 0,169:
- o teste de que o efeito passa do fisiológico dá p = 0,69 (nenhuma evidência de excesso);
- o teste de que o efeito fica abaixo do fisiológico dá p = 0,31, e o de equivalência (TOST, margem ±0,169) também p = 0,31, com IC de 90% de −0,10 a 0,31, fora da margem.

Com 36 estações, os dados não detectam efeito da temperatura além do fisiológico, mas também não conseguem mostrar que ele é menor.

### 4.7 Estrutura ambiental, gelo e nutrientes (passo 07)

**Massa d'água:** PERMANOVA com pseudo-F = 25,6, R² = 0,36 e p = 0,0001. As dispersões são semelhantes (PERMDISP p = 0,56), então a diferença está nos centros dos grupos, não na variabilidade.

**Transecto:** PERMANOVA com pseudo-F = 4,5, R² = 0,24 e p = 0,0002. Aqui as dispersões diferem (p = 0,0001). T4 é o grupo maior e o mais disperso, o que torna o teste conservador (Anderson & Walsh 2013).

**Gelo:**
- Mais gelo, menos consumo de nitrato: inclinação −0,25 (IC −0,37 a −0,12).
- O efeito do gelo sobre a clorofila não difere de zero: −0,68 (IC −1,60 a 0,18).
- Isso é coerente com o gelo atrasando a floração (menos nitrato consumido), mas a clorofila do momento não mostra o atraso com clareza. Como H5 foi reformulada depois de ver estes dados, é tratada como exploratória.

### 4.8 Sensibilidade (passo 08, `table_c2_08_sensibilidade.csv`)

| Resultado | O que muda |
|---|---|
| Meia-saturação K | Fica entre 20 e 23 mg m⁻² em todas as variantes, menos sem T1, quando sobe para 29 |
| log(Chl) no modelo robusto (escala log) | Sempre positivo. Perde a significância com o transecto como efeito fixo, sem T1 e sem T4 |
| Efeito da Água Polar na desova | Sempre negativo. Perde a significância sem T4 (p = 0,36), sem T3 (p = 0,09) e com limiar de desova de 0,05 (p = 0,057) |
| log(Chl) na quantidade, entre as que desovam | Sempre positivo. Perde a significância sem T1, T2 ou T4 e com o transecto como efeito fixo |

Numa das variantes, os limites de confiança perfilados do intercepto e de log(Chl) na logística não convergiram. A tabela de sensibilidade relata só as estimativas e os valores-p.

### 4.9 Sazonalidade e fase da floração (passo 09)

**Data, fase e alimento andam juntos** (`table_c2_09_correlacoes_tempo.csv`, Spearman):

| | Dia do ano | Consumo de nitrato | log(Chl) | Gelo |
|---|---|---|---|---|
| Consumo de nitrato | −0,19 | | | |
| log(Chl) | −0,75 | 0,36 | | |
| Gelo | −0,03 | −0,35 | −0,22 | |
| Salinidade | −0,30 | 0,68 | 0,56 | −0,64 |

**Fase da floração contra clorofila como preditor** (`table_c2_09_fase_floracao.csv`, erro LOO):

| Preditor | Desova (log-perda) | Quantidade entre as que desovam (RMSE, ovos) |
|---|---|---|
| Clorofila (log) | 0,356 | 3,58 |
| Consumo de nitrato (fase da floração) | 0,492 | 3,57 |
| Clorofila + consumo de nitrato | **0,324** | 3,69 |
| Dia do ano (referência) | 0,433 | 3,55 |
| Nenhum (constante) | 0,562 | **3,40** |

- **Desova:** a clorofila prevê melhor que a fase da floração; somar a fase melhora pouco (0,356 → 0,324). O dia do ano fica no meio, porque está confundido com o transecto.
- **Quantidade:** nenhum preditor, nem a clorofila, erra menos fora da amostra do que a média simples das estações que desovam (3,40 ovos). O efeito positivo da clorofila na quantidade (seção 4.4) existe dentro da amostra, mas não serve para prever estações novas.

**Produção primária em T4** (`table_c2_09_producao_primaria_T4.csv`, 18 estações, Hirche et al. 1991, Tabela 2):

| Par | Spearman | IC 95% |
|---|---|---|
| Ovos × produção primária | 0,68 | 0,34 a 0,84 |
| Ovos × clorofila | 0,64 | 0,25 a 0,86 |
| Produção primária × clorofila | 0,83 | 0,61 a 0,93 |
| Produção primária × consumo de nitrato | 0,48 | 0,06 a 0,72 |

A produção de ovos acompanha a produção primária tanto quanto a clorofila; com 18 estações e as duas variáveis tão correlacionadas, não dá para dizer qual delas as fêmeas seguem.

### 4.10 Quadro das hipóteses (passo 10, `table_c2_10_hipoteses.csv`)

| | Hipótese | Efeito principal | p (Holm) | Decisão |
|---|---|---|---|---|
| H1 | Alimento: a produção aumenta e satura | log(Chl) 0,74 (IC 0,32 a 1,20); curva saturante erra 2,87 contra 3,34 da reta | 0,015 | sustentada |
| H2 | Desova menor na Água Polar, com a mesma clorofila | −2,97 (IC −7,91 a −0,49) | 0,033 | sustentada |
| H3 | Temperatura não passa do fisiológico | 0,11 por °C (IC −0,10 a 0,33); equivalência p = 0,31 | 0,31 | inconclusiva |
| H4 | Ambiente difere entre massas d'água | pseudo-F 25,6, R² 0,36 | 0,0004 | sustentada |
| H5 (exploratória) | Gelo atrasa a floração | gelo × consumo de nitrato −0,25 (IC −0,37 a −0,12); gelo × clorofila −0,68 (IC −1,60 a 0,18) | sem correção | coerente em parte |

**Mudanças em relação à versão anterior deste quadro.**
- H3 passou de "sustentada" a "inconclusiva". Antes, um p alto no teste de excesso era lido como apoio à hipótese, o que confunde ausência de evidência com evidência de ausência. Agora H3 é testada na direção certa (efeito abaixo do fisiológico) e com equivalência, e os dados não bastam.
- H5 passou a exploratória e saiu da correção de Holm, que agora vale para quatro valores-p. Por isso o p de Holm de H2 caiu de 0,050 para 0,033; o p bruto não mudou (0,017).

---

## 5. Resposta à pergunta central

A afirmação testada foi: *"quem manda é a massa d'água, medida melhor pela salinidade. Ela decide se as fêmeas desovam ou não. Onde elas desovam, o alimento decide quanto, e essa resposta satura por volta de 20 mg m⁻² de clorofila."*

| Parte da afirmação | Resultado | Situação |
|---|---|---|
| "Quem manda é a massa d'água, medida melhor pela salinidade" | A salinidade é a variável mais importante (42% do R² explicado; R² = 0,62 sozinha). Ela marca a massa d'água, mas também acompanha temperatura, gelo e fase da floração. | **Verdadeira,** com a ressalva de que a salinidade resume várias condições, não age por si |
| "Ela decide se as fêmeas desovam ou não" | As 12 estações sem desova estão todas na Água Polar **e** com clorofila < 20 mg m⁻². Na Água Polar com clorofila ≥ 20, todas desovaram. A desova depende da massa d'água e do alimento juntos. O efeito da Água Polar depende do transecto T4. | **Parcialmente verdadeira** |
| "Onde desovam, o alimento decide quanto" | O alimento é o único fator detectado (0,43; IC 0,06 a 0,81); massa d'água, salinidade e temperatura não acrescentam. Mas explica só 12% a 17% da variação, não resiste à retirada de alguns transectos e não prevê estações novas melhor que a média (seção 4.9). | **Fraca: associação, não previsão** |
| "A resposta satura por volta de 20 mg m⁻²" | 21 mg m⁻² é a **meia-saturação** (C50; IC 15 a 35). A produção só chega perto do máximo em torno de **64 mg m⁻²** (C90; IC 45 a 105). | **Incorreta como escrita** |

**Formulação corrigida:** a desova falha onde a Água Polar coincide com pouco alimento (clorofila abaixo de cerca de 20 mg m⁻²). A massa d'água, melhor indicada pela salinidade, é a variável que mais explica a produção de ovos. Entre as fêmeas que desovam, a quantidade aumenta com o alimento, chega à metade do máximo com cerca de 21 mg m⁻² e se aproxima do máximo (cerca de 6 ovos fêmea⁻¹ dia⁻¹) com 60–70 mg m⁻². Não se detectou efeito da temperatura além do fisiológico, mas os dados não conseguem mostrar que ele é menor.

---

## 6. Limitações

- **Delineamento confundido.** Data, região, massa d'água e fase da floração variam juntas. Os efeitos da massa d'água e da fase da floração não podem ser separados do efeito do transecto. Vários resultados dependem do transecto T4 (seção 4.8). A clorofila cai com a data (Spearman −0,75), de modo que "mais alimento" e "mais cedo no mês, mais ao sul" não se separam (seção 4.9).
- **Tamanho amostral.** São 47–48 estações, visitadas uma vez. Efeitos moderados têm baixo poder de detecção.
- **Escolha dos modelos.** A forma das análises foi definida depois de uma exploração inicial dos mesmos dados: a massa d'água como variável, a curva sigmoide e o modelo em duas partes. Os valores-p devem ser lidos como medidas de apoio, não como testes confirmatórios. Por isso, a interpretação se apoia em três coisas:
  - nos tamanhos de efeito e intervalos;
  - no erro de previsão fora da amostra;
  - em valores fixados pela literatura (definição de Água Polar; efeito fisiológico da temperatura).
- **Previsão da quantidade de ovos.** Entre as estações que desovam, nenhum preditor prevê melhor que a média (seção 4.9). As conclusões sobre "quanto" descrevem estas 36 estações e não devem ser usadas para prever outras.
- **Origem do `ARKV.csv`.** A tabela vem do autor dos experimentos (H.-J. Hirche), mas só os valores de T4 foram conferidos com uma publicação (seção 2). A redistribuição pública deve ser autorizada por ele.
- **Variáveis não medidas.** Faltam a maturação das gônadas, a qualidade do alimento e a história das fêmeas, que a literatura aponta como importantes (Hirche et al. 1991; Jenkins et al. 2022).
- **Unidade do limiar de Hirche et al. (1991).** O valor de 20 é impresso em µg L⁻¹, o que impede uma comparação direta com a clorofila integrada.
- **Profundidade de integração da clorofila.** A camada usada no ARK V/2 não foi encontrada nas fontes consultadas.

---

## 7. Reprodução e organização do código

```
analysis/
├── cap1_descritivo/          Capítulo 1: preparo dos dados e figuras 1-8
│   ├── 00 ... 12_*.R
│   └── run_cap1.R
└── cap2_estatistica/         Capítulo 2: análises estatísticas
    ├── 00_tabela_analise.R
    ├── 01_auditoria_dados.R
    ├── 02_modelos_univariados.R
    ├── 03_modelos_multivariados.R
    ├── 04_desova_duas_partes.R
    ├── 05_resposta_alimento.R
    ├── 06_temperatura_fisiologia.R
    ├── 07_estrutura_gelo_nutrientes.R
    ├── 08_sensibilidade.R
    ├── 09_fase_floracao.R
    ├── 10_quadro_resumo.R
    ├── 11_supplement.R       monta supplement/
    ├── lineage_cap2.R        produto -> script -> entradas
    └── run_cap2.R
R/
├── setup.R                   comum aos dois capítulos (cores, tema das figuras)
├── cap2_setup.R              pacotes, constantes e funções do Capítulo 2
└── provenance.R              conferência de MD5 e registro de linhagem
data/
├── raw/                      dados brutos + MANIFEST.csv
├── external/literatura/      valores tirados de artigos + MANIFEST.csv
└── processed/                produtos do Capítulo 1; cap2/ = tabela de análise
output/
├── cap1/                     figuras 1-8, tabelas 1-4, lineage.csv, session_info.txt
└── cap2/                     tabelas table_c2_*, figuras fig_c2_*, lineage.csv, session_info.txt
supplement/                   cópias conferidas de tabelas, dados e registros; INDEX.csv; README.md
papers/                       referências: README.md, referencias_ABNT.md, referencias.bib
```

**Como rodar no RStudio,** com `greenland.Rproj` aberto:

1. `analysis/cap1_descritivo/run_cap1.R` (cerca de 1 minuto).
2. `analysis/cap2_estatistica/run_cap2.R` (cerca de 3 minutos).

O `run_cap2.R` não roda o Capítulo 1. Antes de começar, ele confere três coisas e para com uma mensagem se alguma não bater:
- os MD5 dos dados brutos;
- os MD5 dos dados da literatura;
- que os produtos do Capítulo 1 que usa são idênticos aos registrados em `output/cap1/lineage.csv`.

Ao terminar, grava `output/cap2/lineage.csv` e `output/cap2/session_info.txt` e monta `supplement/`. Cada arquivo do suplemento só é copiado se o seu MD5 bater com o registrado.

Para só testar o código, rode antes `Sys.setenv(GREENLAND_NBOOT = 199)`. Os números finais vêm da execução padrão, com 9999 réplicas.

**Figuras do Capítulo 2** (geradas por `run_cap2.R` e mostradas na seção 4):

| Arquivo | Conteúdo |
|---|---|
| `fig_c2_02_food_response_models.png` | erro de previsão dos 10 modelos univariados, nas escalas de ovos e log |
| `fig_c2_03_variable_importance.png` | comparação dos modelos multivariados, efeito de cada variável e partição do R² |
| `fig_c2_04_spawning_probability.png` | desova sim/não e quantidade de ovos, por massa d'água |
| `fig_c2_05_food_saturation.png` | curva de Holling tipo III com C50 e C90 |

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

- ANDERSON, M. J. A new method for non-parametric multivariate analysis of variance. **Austral Ecology**, v. 26, n. 1, p. 32-46, 2001. DOI: 10.1111/j.1442-9993.2001.01070.pp.x. Disponível em: https://doi.org/10.1111/j.1442-9993.2001.01070.pp.x. Acesso em: 10 dez. 2026.
- ANDERSON, M. J. Distance-Based Tests for Homogeneity of Multivariate Dispersions. **Biometrics**, v. 62, n. 1, p. 245-253, 2006. DOI: 10.1111/j.1541-0420.2005.00440.x. Disponível em: https://doi.org/10.1111/j.1541-0420.2005.00440.x. Acesso em: 10 dez. 2026.
- ANDERSON, M. J.; WALSH, D. C. I. PERMANOVA, ANOSIM, and the Mantel test in the face of heterogeneous dispersions: what null hypothesis are you testing? **Ecological Monographs**, v. 83, n. 4, p. 557-574, 2013. DOI: 10.1890/12-2010.1. Disponível em: https://doi.org/10.1890/12-2010.1. Acesso em: 10 dez. 2026.
- BENJAMINI, Y.; HOCHBERG, Y. Controlling the False Discovery Rate: A Practical and Powerful Approach to Multiple Testing. **Journal of the Royal Statistical Society: Series B (Methodological)**, v. 57, n. 1, p. 289-300, 1995. DOI: 10.1111/j.2517-6161.1995.tb02031.x. Disponível em: https://doi.org/10.1111/j.2517-6161.1995.tb02031.x. Acesso em: 10 dez. 2026.
- BOLKER, B. M. *et al*. Generalized linear mixed models: a practical guide for ecology and evolution. **Trends in Ecology & Evolution**, v. 24, n. 3, p. 127-135, 2009. DOI: 10.1016/j.tree.2008.10.008. Disponível em: https://doi.org/10.1016/j.tree.2008.10.008. Acesso em: 10 dez. 2026.
- CADE, B. S.; NOON, B. R. A gentle introduction to quantile regression for ecologists. **Frontiers in Ecology and the Environment**, v. 1, n. 8, p. 412-420, 2003. DOI: 10.1890/1540-9295(2003)001[0412:AGITQR]2.0.CO;2. Disponível em: https://doi.org/10.1890/1540-9295(2003)001[0412:AGITQR]2.0.CO;2. Acesso em: 10 dez. 2026.
- CAMERON, A. C.; GELBACH, J. B.; MILLER, D. L. Bootstrap-Based Improvements for Inference with Clustered Errors. **Review of Economics and Statistics**, v. 90, n. 3, p. 414-427, 2008. DOI: 10.1162/rest.90.3.414. Disponível em: https://doi.org/10.1162/rest.90.3.414. Acesso em: 10 dez. 2026.
- CANTY, A.; RIPLEY, B. **boot**: bootstrap functions. [*S. l.*]: CRAN, 1999. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.boot. Disponível em: https://doi.org/10.32614/CRAN.package.boot. Acesso em: 10 dez. 2026.
- DAVISON, A. C.; HINKLEY, D. V. **Bootstrap methods and their application**. Cambridge: Cambridge University Press, 1997. DOI: 10.1017/CBO9780511802843. Disponível em: https://doi.org/10.1017/CBO9780511802843. Acesso em: 10 dez. 2026.
- DORMANN, C. F. *et al*. Methods to account for spatial autocorrelation in the analysis of species distributional data: a review. **Ecography**, v. 30, n. 5, p. 609-628, 2007. DOI: 10.1111/j.2007.0906-7590.05171.x. Disponível em: https://doi.org/10.1111/j.2007.0906-7590.05171.x. Acesso em: 10 dez. 2026.
- DUNN, P. K. **tweedie**: evaluation of Tweedie exponential family models. [*S. l.*]: CRAN, 2004. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.tweedie. Disponível em: https://doi.org/10.32614/CRAN.package.tweedie. Acesso em: 10 dez. 2026.
- DUNN, P. K.; SMYTH, G. K. Series evaluation of Tweedie exponential dispersion model densities. **Statistics and Computing**, v. 15, n. 4, p. 267-280, 2005. DOI: 10.1007/s11222-005-4070-y. Disponível em: https://doi.org/10.1007/s11222-005-4070-y. Acesso em: 10 dez. 2026.
- EFRON, B. Bootstrap Methods: Another Look at the Jackknife. **The Annals of Statistics**, v. 7, n. 1, p. 1-26, 1979. DOI: 10.1214/aos/1176344552. Disponível em: https://doi.org/10.1214/aos/1176344552. Acesso em: 10 dez. 2026.
- FIRTH, D. Bias reduction of maximum likelihood estimates. **Biometrika**, v. 80, n. 1, p. 27-38, 1993. DOI: 10.1093/biomet/80.1.27. Disponível em: https://doi.org/10.1093/biomet/80.1.27. Acesso em: 10 dez. 2026.
- HARRISON, X. A. *et al*. A brief introduction to mixed effects modelling and multi-model inference in ecology. **PeerJ**, v. 6, e4794, 2018. DOI: 10.7717/peerj.4794. Disponível em: https://doi.org/10.7717/peerj.4794. Acesso em: 10 dez. 2026.
- HEINZE, G. *et al*. **logistf**: Firth's bias-reduced logistic regression. [*S. l.*]: CRAN, 2003. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.logistf. Disponível em: https://doi.org/10.32614/CRAN.package.logistf. Acesso em: 10 dez. 2026.
- HOLM, S. A simple sequentially rejective multiple test procedure. **Scandinavian Journal of Statistics**, v. 6, n. 2, p. 65-70, 1979. Disponível em: https://www.jstor.org/stable/4615733. Acesso em: 10 dez. 2026.
- HUBER, P. J. Robust Estimation of a Location Parameter. **The Annals of Mathematical Statistics**, v. 35, n. 1, p. 73-101, 1964. DOI: 10.1214/aoms/1177703732. Disponível em: https://doi.org/10.1214/aoms/1177703732. Acesso em: 10 dez. 2026.
- KOLLER, M.; STAHEL, W. A. Sharpening Wald-type inference in robust regression for small samples. **Computational Statistics & Data Analysis**, v. 55, n. 8, p. 2504-2515, 2011. DOI: 10.1016/j.csda.2011.02.014. Disponível em: https://doi.org/10.1016/j.csda.2011.02.014. Acesso em: 10 dez. 2026.
- LEFCHECK, J. S. piecewiseSEM: piecewise structural equation modelling in R for ecology, evolution, and systematics. **Methods in Ecology and Evolution**, v. 7, n. 5, p. 573-579, 2015. DOI: 10.1111/2041-210X.12512. Disponível em: https://doi.org/10.1111/2041-210X.12512. Acesso em: 10 dez. 2026.
- LEGENDRE, P. Spatial Autocorrelation: Trouble or New Paradigm?. **Ecology**, v. 74, n. 6, p. 1659-1673, 1993. DOI: 10.2307/1939924. Disponível em: https://doi.org/10.2307/1939924. Acesso em: 10 dez. 2026.
- MAECHLER, M. *et al*. **robustbase**: basic robust statistics. [*S. l.*]: CRAN, 2006. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.robustbase. Disponível em: https://doi.org/10.32614/CRAN.package.robustbase. Acesso em: 10 dez. 2026.
- MASSICOTTE, P.; SOUTH, A. **rnaturalearth**: world map data from Natural Earth. [*S. l.*]: CRAN, 2017. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.rnaturalearth. Disponível em: https://doi.org/10.32614/CRAN.package.rnaturalearth. Acesso em: 10 dez. 2026.
- OKSANEN, J. *et al*. **vegan**: community ecology package. [*S. l.*]: CRAN, 2001. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.vegan. Disponível em: https://doi.org/10.32614/CRAN.package.vegan. Acesso em: 10 dez. 2026.
- PARADIS, E.; SCHLIEP, K. ape 5.0: an environment for modern phylogenetics and evolutionary analyses in R. **Bioinformatics**, v. 35, n. 3, p. 526-528, 2019. DOI: 10.1093/bioinformatics/bty633. Disponível em: https://doi.org/10.1093/bioinformatics/bty633. Acesso em: 10 dez. 2026.
- PEDERSEN, T. L. **patchwork**: the composer of plots. [*S. l.*]: CRAN, 2019. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.patchwork. Disponível em: https://doi.org/10.32614/CRAN.package.patchwork. Acesso em: 10 dez. 2026.
- R CORE TEAM. **R**: a language and environment for statistical computing. Vienna: R Foundation for Statistical Computing, 2025. Disponível em: https://www.R-project.org/. Acesso em: 10 dez. 2026. Versão usada e pacotes: `output/cap2/session_info.txt`.
- ROUSSEEUW, P. J.; LEROY, A. M. **Robust regression and outlier detection**. New York: Wiley, 1987. (Wiley Series in Probability and Statistics). DOI: 10.1002/0471725382. Disponível em: https://doi.org/10.1002/0471725382. Acesso em: 10 dez. 2026.
- SALIBIÁN-BARRERA, M.; ZAMAR, R. H. Bootstrapping robust estimates of regression. **The Annals of Statistics**, v. 30, n. 2, p. 556-582, 2002. DOI: 10.1214/aos/1021379865. Disponível em: https://doi.org/10.1214/aos/1021379865. Acesso em: 10 dez. 2026.
- SCHUIRMANN, D. J. A comparison of the two one-sided tests procedure and the power approach for assessing the equivalence of average bioavailability. **Journal of Pharmacokinetics and Biopharmaceutics**, v. 15, n. 6, p. 657-680, 1987. DOI: 10.1007/BF01068419. Disponível em: https://doi.org/10.1007/BF01068419. Acesso em: 10 dez. 2026.
- SMYTH, G.; CHEN, L. **statmod**: statistical modeling. [*S. l.*]: CRAN, 2003. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.statmod. Disponível em: https://doi.org/10.32614/CRAN.package.statmod. Acesso em: 10 dez. 2026.
- VIHTAKARI, M. **ggOceanMaps**: plot data on oceanographic maps using 'ggplot2'. [*S. l.*]: CRAN, 2021. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.ggOceanMaps. Disponível em: https://doi.org/10.32614/CRAN.package.ggOceanMaps. Acesso em: 10 dez. 2026.
- WASSERSTEIN, R. L.; LAZAR, N. A. The ASA statement on p-values: context, process, and purpose. **The American Statistician**, v. 70, n. 2, p. 129-133, 2016. DOI: 10.1080/00031305.2016.1154108. Disponível em: https://doi.org/10.1080/00031305.2016.1154108. Acesso em: 10 dez. 2026.
- WICKHAM, H. **ggplot2**: elegant graphics for data analysis. 2. ed. Cham: Springer, 2016. (Use R!). DOI: 10.1007/978-3-319-24277-4. Disponível em: https://doi.org/10.1007/978-3-319-24277-4. Acesso em: 10 dez. 2026.
- WOOD, S. **mgcv**: mixed GAM computation vehicle with automatic smoothness estimation. [*S. l.*]: CRAN, 2000. Pacote R. Versão usada em `output/cap2/session_info.txt`. DOI: 10.32614/CRAN.package.mgcv. Disponível em: https://doi.org/10.32614/CRAN.package.mgcv. Acesso em: 10 dez. 2026.
- WOOD, S. N. Fast Stable Restricted Maximum Likelihood and Marginal Likelihood Estimation of Semiparametric Generalized Linear Models. **Journal of the Royal Statistical Society: Series B (Statistical Methodology)**, v. 73, n. 1, p. 3-36, 2011. DOI: 10.1111/j.1467-9868.2010.00749.x. Disponível em: https://doi.org/10.1111/j.1467-9868.2010.00749.x. Acesso em: 10 dez. 2026.
- YOHAI, V. J. High Breakdown-Point and High Efficiency Robust Estimates for Regression. **The Annals of Statistics**, v. 15, n. 2, p. 642-656, 1987. DOI: 10.1214/aos/1176350366. Disponível em: https://doi.org/10.1214/aos/1176350366. Acesso em: 10 dez. 2026.
- ZUUR, A. F.; IENO, E. N.; ELPHICK, C. S. A protocol for data exploration to avoid common statistical problems. **Methods in Ecology and Evolution**, v. 1, n. 1, p. 3-14, 2010. DOI: 10.1111/j.2041-210X.2009.00001.x. Disponível em: https://doi.org/10.1111/j.2041-210X.2009.00001.x. Acesso em: 10 dez. 2026.
