# Capítulo 3a — A água decide se *Calanus finmarchicus* desova no Mar da Groenlândia; o alimento decide quanto

Resultados e discussão do caminho **a** (todas as fontes de dados). Os métodos completos, as tabelas e os scripts em R estão no [Capítulo 2a](capitulo2-a_estatistica.md). Aqui ficam o desenho do estudo, as evidências que respondem à pergunta, a discussão e o grau de certeza de cada conclusão.

A referência marcada com † foi usada a partir do resumo e precisa ser conferida no texto completo antes da versão final.

**Sumário**
1. [Introdução](#1-introdução)
2. [Material e métodos](#2-material-e-métodos)
3. [Resultados](#3-resultados)
4. [Discussão](#4-discussão)
5. [Grau de certeza das conclusões](#5-grau-de-certeza-das-conclusões)
6. [Limitações e como superá-las](#6-limitações-e-como-superá-las)
7. [Conclusões](#7-conclusões)
8. [Referências](#8-referências)

---

## Resumo

*Calanus finmarchicus* é o copépode dominante do Atlântico Norte e chega ao Mar da Groenlândia e ao Ártico levado pelas correntes atlânticas. Se a espécie consegue se reproduzir fora do Atlântico decide se essas populações se mantêm ou apenas atravessam a região. Em junho de 1988, o cruzeiro ARK V/2 do RV *Polarstern* mediu a produção de ovos em 48 estações, em quatro seções entre 72 °N e 79 °N. Só a seção do Estreito de Fram (19 estações) foi publicada, com a conclusão de que a espécie desova apenas com clorofila acima de 20 mg m⁻².

Testamos essa regra nas 29 estações inéditas e comparamos explicações alternativas pela previsão em seções que o modelo não viu. A regra falhou fora da seção em que foi descrita: 6 de 10 estações de Água Polar com menos de 20 mg m⁻² desovaram. A salinidade da coluna d'água previu a desova melhor que a clorofila (erro de Brier 0,092 com a salinidade de 0–80 m e 0,078 com a de 100–200 m, contra 0,145 só com a clorofila). O efeito da salinidade se manteve com a data, a latitude, a seção ou a fase da floração no modelo, e num teste de permutação dentro das seções (P = 0,0002). A falha de desova ficou restrita à parte mais doce da Água Polar, abaixo de salinidade ≈ 34,0 nos 80 m superiores. A pertença à Água Polar, por quatro definições da literatura, previu mal. A temperatura de superfície anda junto com a salinidade e não pôde ser separada dela num mesmo modelo, mas previu pior e falhou quando o modelo foi levado de uma seção para as outras. Num cruzeiro de outro ano (maio–junho de 1987), o modelo de 1988 reduziu à metade o erro de previsão, com a fronteira de 50% de desova quase no mesmo lugar (33,8 contra 34,0). Como só 4 de 75 estações de 1987 não desovaram, essa confirmação ainda é fraca. No Estreito de Fram, as estações sem desova tinham tantas fêmeas quanto as com desova, mas quase nenhum copepodito jovem, e *Calanus glacialis* desovou em duas delas: a falha durava semanas e não se explica só pelo alimento. Entre as estações com desova, a produção cresceu com a clorofila e saturou em cerca de um terço do máximo fisiológico para a temperatura (0,32; IC 95% 0,20–0,50), sem efeito adicional da temperatura ou da salinidade.

A reprodução de *C. finmarchicus* na margem do Ártico parece controlada em dois níveis: a água liga ou desliga a desova, e o alimento regula a quantidade, bem abaixo do potencial.

---

## 1. Introdução

### 1.1 Por que a reprodução na margem importa

*Calanus finmarchicus* liga o fitoplâncton aos peixes e às aves em todo o Atlântico Norte subpolar (Melle et al. 2014). No Mar da Groenlândia, a espécie vive no contato entre duas águas:
- a leste, a Corrente de Spitsbergen Ocidental leva para o norte água atlântica, quente e salina;
- a oeste, a Corrente da Groenlândia Oriental traz do Ártico, para o sul, Água Polar fria e pouco salina, e gelo (Rudels et al. 2005).

Parte da água atlântica recircula no Estreito de Fram e afunda sob a Água Polar como Corrente Atlântica de Retorno, com núcleo de salinidade 34,9 a 35,0 (Paquette et al. 1985). Junto com ela vão os copépodes atlânticos. A fronteira entre as duas águas é nítida: as frentes que limitam a Água Polar chegam a cerca de 100 m de profundidade, e as da água atlântica a 600 m, e as espécies de copépodes se distribuem de acordo com elas (van Aken et al. 1991). Dentro da Água Polar, a salinidade aumenta em direção à quebra da plataforma, onde ela se mistura com a água atlântica intermediária (Bourke et al. 1987).

Hirche & Kosobokova (2007) mostraram que *C. finmarchicus* chega a todo o Oceano Ártico com a água atlântica, mas ali não completa o ciclo de vida: é uma espécie expatriada. Eles propuseram que a falha vem da chegada tardia do alimento, e não do frio, e notaram que a espécie se reproduz melhor na Corrente Atlântica de Retorno e na zona marginal do gelo do Mar da Groenlândia, apesar da água muito fria. No laboratório, fêmeas coletadas em Água Polar em junho de 1988, nesta mesma expedição, desovaram a 0 °C tanto quanto fêmeas atlânticas quando receberam alimento farto (Hirche 1990). A capacidade de desovar no frio existe. A pergunta é o que impede a desova no campo.

### 1.2 O que já se sabe sobre este conjunto de dados

A produção de ovos da seção do Estreito de Fram (T4, estações 96 a 114, 25 a 29 de junho de 1988) foi publicada por Hirche et al. (1991, Fig. 7c). Os autores relataram que *C. finmarchicus* só desovou com clorofila acima de 20 e que, mesmo onde houve desova, a produção ficou em média em 15% do máximo. Atribuíram a falta de desova em Água Polar a longos períodos de fome causados pelo atraso da floração (Hirche et al. 1991, p. 489–491).

Nessa seção, porém, as oito estações de Água Polar tinham todas menos de 20 mg m⁻² de clorofila, e 7 das 10 estações fora dela tinham mais. O limiar de alimento e a fronteira da massa d'água quase coincidiam, e os dados de T4 não permitiam separá-los. As três seções mais ao sul (T1 a T3, de 72 °N a 76,5 °N, 29 estações, 9 a 22 de junho) foram medidas no mesmo cruzeiro, pelo mesmo grupo e com o mesmo método, mas não foram publicadas estação por estação. Nelas há Água Polar com clorofila baixa e alta, e água atlântica também. Elas permitem o teste que T4 sozinha não permite.

### 1.3 Pergunta e hipóteses

Perguntamos o que decide se as fêmeas desovam e, quando desovam, quanto. As hipóteses vieram da literatura e foram fixadas antes das análises:

| | Hipótese | Origem |
|---|---|---|
| H1 | O limiar de 20 mg m⁻² de clorofila prevê a desova também nas seções inéditas | Hirche et al. (1991) |
| H2 | A influência atlântica, medida pela salinidade de 0–80 m, explica a desova além do alimento | Hirche & Kosobokova (2007) |
| H3 | A temperatura age só pelo efeito fisiológico medido em laboratório | Hirche et al. (1997) |
| H4 | Entre as estações com desova, a fração do potencial fisiológico cresce com a clorofila e satura | Hirche et al. (1991, 1997); Melle et al. (2014) |
| H5 | A salinidade também separa as estações com e sem desova em outro ano | Hirche (1988), dados de 1987 |
| H6 | A salinidade explica a desova além da fase da floração | Melle & Skjoldal (1998); Kattner & Becker (1991) |

---

## 2. Material e métodos

### 2.1 Campanhas e área

**ARK V/2 (1988).** O RV *Polarstern* fez quatro seções perpendiculares à borda do gelo, da Água Polar da Corrente da Groenlândia Oriental até a água atlântica (Spindler 1989):

| Seção | Latitude | Estações | Dias do ano (1988) | Situação |
|---|---|---|---|---|
| T1 | ~72 °N | 10 | 161–162 (9–10 de junho) | inédita |
| T2 | ~75 °N | 11 | 169–172 (17–20 de junho) | inédita |
| T3 | ~76,5 °N | 8 | 173–174 (21–22 de junho) | inédita |
| T4 | ~79 °N, Estreito de Fram | 19 | 177–181 (25–29 de junho) | publicada (Hirche et al. 1991) |

**ARK IV/1 (1987), validação externa.** O mesmo navio cruzou a Frente Ártica a 74–75 °N e a Frente Polar a 77–79 °N, de 18 de maio a 4 de junho de 1987. O relatório de dados (Hirche 1988) traz a produção de ovos de *C. finmarchicus* em 75 estações, medida com o mesmo método, e o CTD de 81 estações.

### 2.2 Medida da produção de ovos

Em 1988, 30 a 50 fêmeas coletadas com rede bongo (malha de 500 µm) nos 80 m superiores foram incubadas por 24 h na temperatura do local, e os ovos foram contados (Spindler 1989, p. 166; Hirche et al. 1991). Em 1987, o procedimento foi o mesmo, com 40 a 60 fêmeas dos 100 m superiores (Hirche 1988). A produção é dada em ovos fêmea⁻¹ dia⁻¹. Consideramos que houve desova quando ela foi de pelo menos 0,1 ovo fêmea⁻¹ dia⁻¹; os cortes de 0,05 e 0,5 foram testados na análise de sensibilidade.

### 2.3 Fontes de dados

| Dado | Fonte | Como foi conferido |
|---|---|---|
| Produção de ovos, clorofila *a* integrada, gelo e temperatura média, 48 estações de 1988 | planilha `ARKV.csv`, cedida por H.-J. Hirche (AWI) | os valores de T4 são os da Fig. 7c de Hirche et al. (1991) convertidos de carbono para ovos (razão 4,34; esperado 1/0,23 = 4,35) |
| Posição, data e hora das estações de 1988 | Spindler (1989), Anexo A.2 | conferida com a Tab. 9 do mesmo relatório |
| Perfis de temperatura e salinidade de 1988 | Fahrbach (2010), PANGAEA 742613 | — |
| Nutrientes de 1988 | Kattner et al. (2016), PANGAEA 867129 | conferidos garrafa por garrafa contra o relatório impresso de Kattner, Becker & Rüte (1988) |
| Produção de ovos, posições e CTD de 1987 | Hirche (1988), *Berichte zur Polarforschung* 44, p. 6–21, 25–108 e 222 | produção e posições digitadas e conferidas contra a imagem de cada página; CTD por OCR, com cada linha aceita só se o sigma-t impresso batesse com o recalculado (EOS-80) |
| Máximo fisiológico de produção de ovos | Hirche et al. (1997, p. 611) | — |
| Estágios de *C. finmarchicus*, copepoditos CI–CIII de *Calanus* spp. e desova de *C. glacialis*, só em T4 | Hirche et al. (1991), Figuras 6c, 6d e 7c | barras medidas em pixels e convertidas pelas marcas dos eixos (±1 ind. m⁻³ na Fig. 6c, ±3 na 6d, ±0,02 na 7c) |

### 2.4 Variáveis

| Variável | Definição |
|---|---|
| Salinidade e temperatura de 0–80 m | média de cada perfil de CTD nos 80 m superiores |
| Salinidade de 100–200 m | média do perfil entre 100 e 200 m, abaixo da camada afetada pelo gelo derretido |
| Temperatura máxima de 100–300 m | marca do núcleo de água atlântica por baixo da Água Polar |
| Água Polar | quatro definições da literatura: T < 0 °C e S < 34,4 (Hirche et al. 1991); T < 0 °C e S < 34,5 (Bourke et al. 1987); S < 34,5 a 50 m (Aagaard & Coachman, citado por Paquette et al. 1985); T < 0 °C e S < 34,7 (van Aken et al. 1991) |
| Fase da floração | consumo de nitrato: 1 − (nitrato mínimo em 0–10 m ÷ nitrato médio em 100–300 m) |
| Fração do potencial | produção medida ÷ EPRmax(T), com EPRmax = 20,414 × 10^(0,0735 T) ovos fêmea⁻¹ dia⁻¹, o máximo com alimento farto na temperatura da estação (Hirche et al. 1997) |

### 2.5 Análise estatística

A análise separou duas perguntas.

**Ocorrência: a fêmea desova ou não?**
- Regressão logística com correção de Firth (Firth 1993; Heinze & Schemper 2002). A correção funciona quando uma explicação separa os grupos quase perfeitamente, caso em que a regressão logística comum dá coeficientes infinitos.
- Cada modelo representa uma explicação da literatura. Os modelos foram comparados pelo erro das previsões na seção deixada de fora (validação cruzada por seção; erro de Brier, Brier 1950). Não usamos o AIC, que não é comparável entre regressões de Firth.
- Cada variável foi testada pela razão de verossimilhança penalizada, depois do alimento e, quando cabia, depois da variável rival (data, latitude, seção, fase da floração, temperatura).
- Teste de permutação: a salinidade foi sorteada de novo só entre estações da mesma seção, 9.999 vezes.
- Salinidade de 50% de chance de desova (S50), com IC por bootstrap estratificado por seção.
- Transferência entre conjuntos: modelos ajustados em T4 e aplicados a T1–T3; modelos ajustados com as 47 estações de 1988 e aplicados, sem reajuste, às estações de 1987. Para comparar os dois anos, os perfis foram interpolados de 5 em 5 m antes das médias de camada.

**Quantidade: quando desova, quanto do potencial a fêmea usa?**
- A fração do potencial retira o efeito fisiológico conhecido da temperatura.
- GLM Gama com ligação log, para valores positivos e assimétricos.
- Curvas de saturação de Holling tipo III (a·Chl² / (K² + Chl²)) e tipo II (a·Chl / (K + Chl)), comparadas pelo AIC (as duas têm dois parâmetros e os mesmos dados). IC por bootstrap de 9.999 réplicas.
- Teste de equivalência (TOST; Schuirmann 1987) para o efeito da temperatura que sobra depois de descontada a fisiologia, com margem igual ao próprio efeito fisiológico (±0,169 por °C em log natural).

**Estágios em T4 (análise auxiliar).** Para as 18 estações de T4 com estágios publicados, comparamos estações com e sem desova pela diferença de médias, com p por permutação das etiquetas (9.999 sorteios), e calculamos a correlação de Spearman com a salinidade de 0–80 m. Esses testes não entram na correção de Holm.

**Hipóteses, robustez e dependência espacial.** Os seis valores-p das hipóteses receberam a correção de Holm (1979). A análise de sensibilidade refez os resultados centrais mudando uma escolha de cada vez: o corte de desova, a seção retirada e a temperatura usada no potencial. A dependência espacial dos resíduos foi medida pelo I de Moran.

**Reprodutibilidade.** Todas as análises foram feitas em R, em scripts numerados que rodam sozinhos, sem funções escondidas (`analysis/cap2a_estatistica/`). O script `run_cap2a.R` confere o MD5 de cada dado de entrada, roda os passos na ordem, grava a linhagem de cada produto e monta o material suplementar. Semente: 20261210.

---

## 3. Resultados

### 3.1 O limiar de 20 mg m⁻² não se repete fora do Estreito de Fram

A desova falhou em 12 das 48 estações, todas em Água Polar: as oito estações polares de T4 (107 a 114) e quatro de T3 (82, 84, 85 e 86). Nenhuma estação de T1 ou T2 deixou de desovar (Fig. 1).

Em T4, a regra "desova se clorofila ≥ 20 mg m⁻²" acertou 15 de 19 estações, mais que a previsão "todas desovam" (0,58; teste binomial, P = 0,048). Nas seções inéditas, acertou 21 de 29 (0,72), menos que essa previsão simples (0,86; P = 0,99; Holm P = 0,99). Com o limiar convertido para a escala de clorofila da planilha (13,8 mg m⁻²), o resultado foi o mesmo.

Os erros da regra têm um padrão. Nas seções inéditas, 6 das 10 estações de Água Polar com menos de 20 mg m⁻² desovaram (IC 95% 0,26–0,88), incluindo as cinco estações polares de T2, com 9 a 18 mg m⁻². Fora da Água Polar, as cinco estações com menos de 20 mg m⁻² desovaram, três delas em T4, com até 7,4 mg m⁻². **H1 não é sustentada.**

![Figura 1](output/cap2a/figures/fig_c2a_02_limiar_hirche1991.png)

**Figura 1 | Desova abaixo de 20 mg m⁻² de clorofila nas seções inéditas.** Produção de ovos de *C. finmarchicus* contra clorofila *a* integrada (escala log) em T4, publicada por Hirche et al. (1991) (a, n = 19), e em T1–T3, inéditas (b, n = 29). Triângulos: Água Polar (0–80 m com T < 0 °C e S < 34,4); círculos: água não polar; quadrado: estação 105, sem CTD. Linha tracejada: 20 mg m⁻².

### 3.2 A salinidade prevê a desova em seções que o modelo não viu

Entre os sete modelos de ocorrência, os dois com salinidade erraram menos nas seções deixadas de fora (Brier 0,085 só com salinidade e 0,092 com salinidade e clorofila) do que o modelo só com clorofila (0,145) (Fig. 2a). A classe binária "Água Polar" (0,150), a fase da floração (0,155) e a cobertura de gelo (0,213) não melhoraram a previsão.

Os modelos ajustados só com T4 foram aplicados às seções inéditas, onde 4 estações não desovaram. O modelo com a classe "Água Polar" previu 15 estações sem desova, e o modelo com temperatura previu 27. O modelo com salinidade e clorofila previu 6 e teve o menor erro (Brier 0,110).

Somar a salinidade à clorofila melhorou o ajuste (χ² = 10,3; 1 g.l.; P = 0,0013; Holm P = 0,008). Cada unidade de salinidade aumentou o log-chance de desova em 5,6 (IC 95% 1,8–11,7). Com a salinidade no modelo, o efeito da clorofila sobre a ocorrência ficou incerto (1,3; IC −0,4 a 4,9). **H2 é sustentada.**

![Figura 2](output/cap2a/figures/fig_c2a_03_desova_salinidade.png)

**Figura 2 | A salinidade prevê a desova em seções não usadas no ajuste.** a, Erro de Brier de sete regressões logísticas de Firth na seção deixada de fora (n = 47 estações com CTD; 0,25 equivale a prever 50% para todas). b, Estações com desova (alto) e sem desova (baixo) contra a salinidade média de 0–80 m, por seção; curva do modelo salinidade + clorofila, com a clorofila na mediana (22,2 mg m⁻²).

### 3.3 O efeito da salinidade não é a data, a latitude nem a fase da floração

O cruzeiro foi para o norte ao longo do mês, e a salinidade baixa poderia ser só um retrato da data. Com o dia do ano, a latitude ou a seção no modelo, o efeito da salinidade ficou do mesmo tamanho (5,6 a 6,2 por unidade; P ≤ 0,00003). Quando a salinidade foi sorteada de novo só entre estações da mesma seção, nenhuma das 9.999 réplicas chegou ao efeito observado: 5,6 contra percentil 95% de 2,1 (P = 0,0002) (Fig. 3a).

A salinidade e o consumo de nitrato andam juntos (ρ = 0,67). Com o consumo de nitrato no modelo, a salinidade continuou explicando a desova (4,8 por unidade; IC 0,8–13,2; P = 0,012; Holm P = 0,050). O consumo de nitrato não acrescentou nada quando a salinidade já estava (P = 0,91). **H6 é sustentada, no limite da correção de Holm.**

A chance de desova foi de 50% com salinidade de 0–80 m de 34,0 (IC 95% 33,9–34,1), abaixo do limite clássico de 34,4 da Água Polar.

![Figura 3](output/cap2a/figures/fig_c2a_09_salinidade_origem.png)

**Figura 3 | O efeito da salinidade resiste ao controle por seção, e a salinidade de 100–200 m prevê melhor.** a, Efeito da salinidade sobre a desova (regressão de Firth, com o log da clorofila) em 9.999 réplicas com a salinidade sorteada só entre estações da mesma seção; linha: efeito observado. b, Erro de Brier na seção deixada de fora para modelos em que cada traçador de origem substitui a salinidade de 0–80 m (n = 47).

### 3.4 O que separa os grupos é o gradiente de salinidade, não a classe de água nem a temperatura

**Classe de Água Polar.** Pelas quatro definições da literatura, as 12 estações sem desova estão dentro da Água Polar (11 de 12 pela definição de Aagaard & Coachman). Mas metade ou mais das estações "polares" desovou, de 12 de 24 a 24 de 36 conforme a definição. Nenhuma classe binária previu melhor que o alimento sozinho: Brier de 0,153 a 0,226, contra 0,148 (Fig. 4b).

**Camada de baixo.** A salinidade entre 100 e 200 m, abaixo da camada afetada pelo gelo derretido, foi o melhor previsor da desova (Brier 0,079; efeito 10,8 por unidade, IC 3,0–22,9). A simples presença de água atlântica nessa camada não bastou. Três estações sem desova (82, 84 e 107) tinham água com S ≥ 34,9 entre 100 e 200 m, sob uma camada superior doce, e a variável 0/1 "há água atlântica por baixo" não separou os grupos (P = 0,16) (Fig. 4a). A temperatura máxima entre 100 e 300 m não previu nada (P = 0,92): todas as estações sem desova tinham água acima de 0,5 °C em profundidade.

**Salinidade ou temperatura.** Na camada de 0–80 m, salinidade e temperatura andam juntas (ρ = 0,80), e os dados não as separam num mesmo modelo. Com a temperatura no modelo, o efeito da salinidade perdeu a significância (5,2; IC −1,1 a 14,9; P = 0,12). Com a salinidade no modelo, a temperatura não acrescentou nada (−0,2; IC −2,5 a 4,2; P = 0,87). Pela previsão em seções não vistas, a salinidade sozinha errou menos (0,094) que a temperatura sozinha (0,118) e que as duas juntas (0,105).

![Figura 4](output/cap2a/figures/fig_c2a_11_massa_dagua.png)

**Figura 4 | O gradiente de salinidade separa melhor que qualquer classe de água.** a, Salinidade média de 0–80 m contra a salinidade máxima de 100–200 m nas 46 estações com as duas camadas; círculos: desova; triângulos: sem desova. Tracejado: núcleo atlântico (34,9; Paquette et al. 1985); pontilhado: limites de Água Polar de Hirche et al. (1991), Bourke et al. (1987) e van Aken et al. (1991). b, Erro de Brier de cada modelo na seção deixada de fora.

### 3.5 Em 1987, a regra de 1988 vai na mesma direção, com pouca força

Em maio e início de junho de 1987, quase todas as fêmeas desovaram: só 4 das 75 estações ficaram abaixo de 0,1 ovo fêmea⁻¹ dia⁻¹. Duas estão na Água Polar da caixa oeste: 133 (S de 0–80 m 34,43) e 163 (S 33,85, no gelo). Uma (69) está em água atlântica a leste da Frente Ártica, e uma (63) não tem CTD. Outras duas estações de água doce desovaram muito pouco: 132 (0,3 ovo fêmea⁻¹ dia⁻¹; S 33,96) e 149 (0,6; S 34,14).

Os modelos ajustados com 1988 e aplicados sem reajuste às 61 estações de 1987 com CTD reduziram o erro de previsão (Fig. 5b). A salinidade de 0–80 m teve Brier 0,042, contra 0,089 de uma previsão sem traçador. A temperatura de 0–80 m ficou próxima (0,053), e a temperatura máxima de 100–300 m não ajudou (0,094). Ajustado só com 1987, o efeito da salinidade teve o mesmo sinal e metade do tamanho de 1988 (3,2; IC 0,2–6,4; P = 0,040). A fronteira de 50% ficou perto da de 1988: 33,76 contra 34,02 (Fig. 5a). A AUC foi modesta (0,66), porque a estação 69, em água atlântica, não desovou. **H5 vai na mesma direção, mas não é sustentada depois da correção de Holm (P = 0,12)**: com 3 estações sem desova, o teste tem pouca força.

![Figura 5](output/cap2a/figures/fig_c2a_10_validacao_1987.png)

**Figura 5 | A curva de 1988 aplicada a outro ano.** a, Desova (0/1) contra a salinidade de 0–80 m em 1988 (círculos, n = 47) e 1987 (triângulos, n = 61); pontos espalhados na vertical só para não se sobreporem. Curva: regressão de Firth ajustada só com 1988; tracejado: S50 de 1988. b, Erro de Brier em 1987 de cada modelo de 1988 aplicado sem reajuste; tracejado: previsão sem traçador. 1987: ARK IV/1, 18 de maio a 4 de junho (Hirche 1988).

### 3.6 Onde desovaram, as fêmeas produziram cerca de um terço do potencial

Nas 36 estações com desova, a produção mediana foi de 10% do máximo esperado na mesma temperatura com alimento farto, e só 4 estações passaram de 50%. A maior fração, 0,75, foi medida numa estação de Água Polar de T1 (estação 47, a −1,4 °C, com 65 mg m⁻² de clorofila).

A fração cresceu com a clorofila (GLM Gama: 0,55 por unidade de log da clorofila; IC 95% 0,19–0,92; P unilateral = 0,0014; Holm P = 0,008) e saturou (Fig. 6). **H4 é sustentada.**
- A curva de Holling tipo III estimou um teto de 0,32 do potencial (IC 95% 0,20–0,50). A meia-saturação ficou em 23 mg m⁻² (IC 10–42), e 90% do teto foi atingido com 69 mg m⁻² (IC 31–125).
- A clorofila explicou 19% da variação da fração.
- O tipo II (Michaelis–Menten) se ajustou quase tão bem: diferença de AIC 1,2; pesos de Akaike 0,65 para o tipo III e 0,35 para o tipo II. Os dados mostram a saturação, mas não decidem a forma da curva.
- O teto ficou entre 0,30 e 0,41 em todas as escolhas da análise de sensibilidade.

Depois de descontado o efeito fisiológico, a temperatura não teve efeito detectável sobre a fração (−0,06 por °C; IC 95% −0,27 a 0,16). O teste de equivalência não rejeitou (P = 0,19; Holm P = 0,37): os dados não mostram efeito além da fisiologia, mas não excluem um efeito negativo de até −0,26 por °C. **H3 fica inconclusiva.** A salinidade também não acrescentou nada à quantidade (0,25; IC −1,10 a 1,57).

![Figura 6](output/cap2a/figures/fig_c2a_04_fracao_potencial.png)

**Figura 6 | Com alimento farto, a produção saturou em cerca de um terço do máximo fisiológico.** Produção de ovos como porcentagem do máximo esperado na temperatura da estação com alimento farto (Hirche et al. 1997), contra clorofila *a* integrada (escala log), nas 36 estações com desova. Curva cheia: Holling tipo III; faixa: 95% de 9.964 curvas de bootstrap das estações; tracejado: Holling tipo II. Símbolos como na Fig. 1.

### 3.7 Robustez e qualidade dos dados

- **Sensibilidade.** O efeito da salinidade sobre a desova manteve o sinal com cortes de 0,05 e 0,5 ovo fêmea⁻¹ dia⁻¹ e sem qualquer uma das seções. Perdeu a significância só sem T4, quando restam 4 estações sem desova (3,0; IC −2,8 a 10,2).
- **Dependência espacial.** Os resíduos do modelo de desova se parecem entre estações vizinhas (I de Moran 0,13; P = 0,036). Os valores-p da ocorrência devem ser lidos como otimistas. A validação cruzada por seção não depende dessa suposição e dá a mesma conclusão. Os resíduos da fração do potencial não mostram dependência (P = 0,60).
- **Nutrientes.** As 1.300 garrafas do relatório de 1988 estão no PANGAEA. Das 6.500 comparações, 16 divergem, nenhuma numa variável usada nas análises.

### 3.8 A relação clorofila–temperatura de 2007 repete-se no conjunto, mas não nas partes

O modelo de Hirche & Kosobokova (2007), log(EPR + 1) ~ log(clorofila) + temperatura, explicou nos dados de 1988 quase o mesmo que no conjunto original (R² ajustado 0,44, contra 0,48). A semelhança esconde duas relações opostas. Em T4, só a temperatura teve efeito (0,21; IC 0,13–0,29). Nas seções inéditas, só a clorofila teve efeito (0,45; IC 0,18–0,72), e a temperatura mudou de sinal (−0,09; IC −0,31 a 0,14).

### 3.9 Em T4, onde não houve desova havia fêmeas, mas não havia jovens

Nas 8 estações de T4 sem desova, os copepoditos CI–CIII de *Calanus* spp. ficaram entre 0 e 9 ind. m⁻³; nas 10 com desova, entre 49 e 784 (P = 0,0002; Fig. 7a). Os jovens acompanharam a salinidade de 0–80 m (ρ de Spearman 0,84; P < 0,001; n = 17). As fêmeas não faltaram: a mediana foi de 10,9 ind. m⁻³ sem desova e de 11,5 com desova (P = 0,31), e o total de CIV, CV e fêmeas também não diferiu (P = 0,87). Sem desova, a população era dominada por CV, com fração de fêmeas de 0,11 contra 0,19, no limite da significância (P = 0,054; Fig. 7b).

*C. glacialis* desovou em duas estações de Água Polar onde *C. finmarchicus* não desovou: 113 e 107, com 0,30 e 0,25 µg C fêmea⁻¹ dia⁻¹ (Fig. 7c). Só quatro experimentos foram feitos com *C. glacialis* (Hirche et al. 1991, p. 488), e a figura mostra dois valores. Por isso não há teste.

![Figura 7](output/cap2a/figures/fig_c2a_13_estagios_glacialis.png)

**Figura 7 | Onde *C. finmarchicus* não desovou, havia fêmeas, mas não havia jovens.** Seção T4, Estreito de Fram, junho de 1988; estágios e desova de *C. glacialis* lidos das Figuras 6c, 6d e 7c de Hirche et al. (1991). a, Copepoditos CI–CIII de *Calanus* spp. (todas as espécies; escala log) contra a salinidade de 0–80 m. b, Fração de fêmeas em CIV + CV + fêmeas de *C. finmarchicus*. a e b: n = 17 estações com CTD. c, Desova das duas espécies ao longo da seção, na unidade da Fig. 7c (carbono de ovos); estação sem barra de *C. glacialis* não significa produção zero.

---

## 4. Discussão

### 4.1 O limiar de alimento era uma fronteira de água

O limiar de 20 mg m⁻² descrito para o Estreito de Fram (Hirche et al. 1991) não previu a desova nas seções mais ao sul. Lá, fêmeas em Água Polar desovaram com 9 a 18 mg m⁻², e fêmeas em água atlântica desovaram com até 7 mg m⁻² também em T4. Em T4 o limiar funcionou porque coincidia com a fronteira da Água Polar. Com as 29 estações inéditas as duas coisas se separam, e quem prevê a desova é a água.

O resultado concorda com o quadro do Atlântico Norte. Na síntese de Melle et al. (2014), a produção de ovos cresce com a clorofila até saturar, e o modelo sem limiar ajustou tão bem quanto o modelo com limiar em todas as regiões. Fora da Água Polar, os dados de 1988 se comportam do mesmo modo: não há uma clorofila mínima abaixo da qual as fêmeas parem de desovar.

### 4.2 Salinidade, temperatura e o que elas marcam

Nos 80 m superiores, salinidade e temperatura andam juntas, e um modelo com as duas não decide qual delas importa. Três resultados, porém, apontam para a salinidade como o melhor marcador da água desfavorável.

1. **Previsão.** A salinidade previu melhor as seções que o modelo não viu.
2. **Transferência.** Levado de T4 para as seções inéditas, o modelo com temperatura previu 27 estações sem desova onde houve 4. Em T4, água fria e falha de desova coincidiam; mais ao sul, fêmeas desovaram em água igualmente fria, mas mais salgada.
3. **Camada de baixo.** Entre 100 e 200 m, a salinidade previu bem e o calor da água atlântica não previu nada.

O frio em si não impede a desova. Fêmeas desta mesma expedição desovaram a 0 °C no laboratório quando alimentadas (Hirche 1990). A estação com a maior fração do potencial (0,75) estava em Água Polar a −1,4 °C. Hirche & Kosobokova (2007) já tinham observado reprodução melhor na água muito fria da Corrente Atlântica de Retorno.

A salinidade tampouco age como uma fronteira de classe. As quatro definições de Água Polar previram mal, porque põem na mesma classe estações que desovaram e que não desovaram. A falha de desova se concentrou na parte mais doce da Água Polar, abaixo de S ≈ 34,0. Isso é coerente com o que se sabe da física da região: a Água Polar fica mais salgada à medida que se mistura com a água atlântica, em direção à quebra da plataforma (Bourke et al. 1987). A salinidade funciona, então, como uma medida contínua de quanto da coluna d'água é de origem atlântica.

### 4.3 Por que a desova falha na Água Polar mais doce

Três explicações foram propostas para esse padrão. Os dados enfraquecem duas delas e são coerentes com a terceira, sem prová-la.

**Fase da floração e fome recente.** Hirche et al. (1991) atribuíram a falha em Água Polar a longos períodos sem alimento por causa do atraso da floração. Melle & Skjoldal (1998) também leram salinidade, nitrato e temperatura juntos como fase da floração no Mar de Barents. Na ARK V/2, a Água Polar coberta de gelo ainda tinha cerca de 4 µM de nitrato na superfície (Kattner & Becker 1991), sinal de floração atrasada. Mas o consumo de nitrato não acrescentou nada quando a salinidade já estava no modelo, e a salinidade continuou explicando a desova com ele. A fase da floração, medida assim, não explica o padrão.

**Momento da estação.** As seções foram feitas de sul para norte ao longo de três semanas, e a falta de desova aparece só nas duas mais tardias. Parte da falha pode ser fim do período reprodutivo: Hirche (1990) encontrou mais fêmeas esgotadas na Água Polar de junho de 1988 que na água atlântica de abril de 1989. Mas o efeito da salinidade não diminuiu com a data ou a seção no modelo, e embaralhar a salinidade dentro das seções nunca reproduziu o efeito observado. O momento da estação pode somar-se ao efeito da água, mas não o substitui.

**Fêmeas trazidas de longe, ainda imaturas (hipótese).** A Água Polar mais doce do Estreito de Fram acabou de sair do Oceano Ártico, onde *C. finmarchicus* não completa o ciclo de vida (Hirche & Kosobokova 2007). Fêmeas trazidas nessa água teriam outra origem e outra história. Elas estariam ainda imaturas, ou com as gônadas reabsorvidas, e não desovariam mesmo com algum alimento. Mais ao sul, onde a Água Polar se mistura com a água atlântica de retorno, as fêmeas viriam de populações com outra história. Na região da Frente Polar do Mar de Barents, a população de *C. finmarchicus* se desenvolveu mais tarde, e a desova não acompanhou a floração (Melle & Skjoldal 1998). Só as fêmeas no último estágio de maturação desovam nas 24 h seguintes à coleta (Niehoff & Hirche 1996). Por isso uma incubação de 24 h registra "sem desova" para uma população imatura. A salinidade, nesse quadro, seria um traçador da origem das fêmeas. Esta é a explicação mais coerente com os dados, mas **não foi testada**: o conjunto não tem estágio de maturação das gônadas.

**O que os estágios de T4 acrescentam.** Três observações das figuras de Hirche et al. (1991) vão na direção prevista por essa hipótese. Primeiro, a espécie estava presente: nas estações sem desova havia tantas fêmeas quanto nas com desova. A falha foi de reprodução, não de ausência. Segundo, quase não havia copepoditos jovens na água mais doce. Como CI–CIII nascem de desovas das semanas anteriores, a falha não foi um acaso da incubação de 24 h; ela já durava semanas. Terceiro, a população da água mais doce era dominada por CV, com menos fêmeas, como numa população atrasada, embora essa diferença fique no limite da significância. Uma ressalva: os CI–CIII da figura juntam as espécies de *Calanus*. A falta de jovens vale para o gênero, não só para *C. finmarchicus*.

A desova de *C. glacialis* nas estações 113 e 107 pesa contra a fome como causa única. As duas espécies estavam na mesma água, com o mesmo alimento, e só a espécie ártica desovou. O argumento tem dois limites. São só duas estações. E *C. glacialis* pode desovar usando reservas de lipídios, sem depender do alimento do momento (Hirche et al. 1991; Hirche & Kattner 1993), de modo que sua desova não prova que o alimento bastava para *C. finmarchicus*. O que ela mostra é que a Água Polar daquele momento não impedia a reprodução de um copépode adaptado a ela.

### 4.4 Por que as fêmeas ficam em um terço do potencial

Mesmo com clorofila acima de 70 mg m⁻², a produção saturou em cerca de 32% do máximo de laboratório na mesma temperatura. A falta de clorofila, portanto, não explica tudo: acima de cerca de 70 mg m⁻² a produção para de subir, e o teto continua baixo. A literatura aponta três causas.
- **Qualidade do alimento.** No sudoeste da Islândia, a produção de ovos acompanhou, além da biomassa, indicadores de fitoplâncton saudável e de ácidos graxos de diatomáceas (Jónasdóttir et al. 2002). No Estreito de Fram, Hirche et al. (1991) observaram comunidades dominadas por *Phaeocystis* e por células pequenas.
- **Maturação das gônadas.** Fêmeas de maio com alimento ótimo nunca passaram de 25% da taxa esperada a 5 °C, o que Hirche et al. (1997) interpretaram como controle interno.
- **Estado das fêmeas.** No mesmo Estreito de Fram, em 2018, a produção de ovos não se correlacionou com o alimento nem com a ingestão em 18 estações. Os autores atribuíram isso ao processo de maturação das gônadas no momento da coleta (Jenkins et al. 2022).

O teto de um terço e a falta de desova na Água Polar mais doce podem ser faces do mesmo processo. O estado reprodutivo das fêmeas, que depende da sua história, regularia a resposta ao alimento do momento.

### 4.5 A temperatura age pela fisiologia, e a relação de 2007 precisa ser relida

Depois de dividir a produção pelo máximo fisiológico de cada temperatura, não sobrou efeito detectável da temperatura sobre a quantidade de ovos. Melle et al. (2014) também não encontraram efeito consistente da temperatura sobre os desvios da relação entre produção de ovos e clorofila no Atlântico Norte. Na Baía de Disko, Groenlândia Ocidental, a temperatura baixa explicou por que a produção foi menor que mais ao sul, apesar da clorofila alta (Møller et al. 2016). É esse efeito fisiológico que a fração do potencial retira.

O modelo clorofila–temperatura de Hirche & Kosobokova (2007) repetiu o seu R² em 1988, mas por razões diferentes em cada parte do conjunto. Em T4, o efeito da temperatura vinha do contraste entre a água atlântica quente, onde as fêmeas desovaram, e a Água Polar fria, onde não desovaram. Nas seções inéditas, onde houve desova também na água fria, a temperatura deixou de ter efeito. Um modelo único para os ovos mistura a decisão de desovar com a quantidade. Um bom R² pode vir de um contraste entre massas d'água, e não de um efeito da temperatura sobre a fisiologia.

### 4.6 O que isso sugere para um Ártico em atlantificação

Esta seção é interpretação, não resultado. Se a desova de *C. finmarchicus* na margem do Ártico depende da proporção de água atlântica na coluna d'água, a expansão da água atlântica para o norte (Ingvaldsen et al. 2021†) deve ampliar a área onde a espécie se reproduz. Isso é coerente com a proposta de que *C. finmarchicus* pode substituir em parte *C. glacialis* com o aquecimento (Hirche & Kosobokova 2007). Também é coerente com a evidência de que, no Estreito de Fram, áreas perto da borda do gelo ficam cada vez mais favoráveis à espécie desde os anos 1980 (Tarling et al. 2022). Os dados de 1987 e 1988 servem de linha de base anterior à atlantificação. O teto de um terço do potencial indica, porém, que mais área de desova não significa produção proporcionalmente maior: a quantidade de ovos continua presa ao alimento e ao estado das fêmeas.

---

## 5. Grau de certeza das conclusões

Nem todas as conclusões têm o mesmo apoio. A tabela separa o que os dados mostram com folga do que ainda depende de mais evidência.

| Conclusão | Evidência | Certeza |
|---|---|---|
| O limiar de 20 mg m⁻² não prevê a desova fora de T4 | regra pior que "todas desovam" nas 29 estações inéditas; 6 de 10 estações polares com pouca clorofila desovaram | **alta** |
| Em 1988, a salinidade da coluna d'água separa as estações com e sem desova | razão de verossimilhança (Holm P = 0,008); validação cruzada por seção; controle por data, latitude e seção; permutação dentro das seções (P = 0,0002); salinidade de 100–200 m | **alta** |
| Não é a fase da floração | a salinidade resiste ao consumo de nitrato (P = 0,012); o inverso não (P = 0,91) | **moderada** (Holm P = 0,050, no limite) |
| O que conta é o gradiente de salinidade, não a classe "Água Polar" | quatro definições da literatura preveem pior que o alimento sozinho | **alta** |
| A salinidade marca a água melhor que a temperatura | previsão melhor, transferência T4 → T1–T3, camada de 100–200 m; mas as duas não se separam num mesmo modelo (ρ = 0,80) | **moderada** |
| A regra vale em outro ano | mesma direção e fronteira parecida em 1987; P = 0,040, Holm P = 0,12; só 3 estações sem desova com CTD | **baixa a moderada** |
| Onde desovam, as fêmeas usam cerca de um terço do potencial, e a fração cresce com o alimento | GLM Gama (Holm P = 0,008); teto estável entre 0,30 e 0,41 na sensibilidade | **alta** |
| A temperatura age só pela fisiologia | sem efeito detectável, mas o teste de equivalência não rejeita | **inconclusiva** |
| Onde não houve desova, havia fêmeas, mas a reprodução já falhava havia semanas (T4) | fêmeas em número igual; CI–CIII quase ausentes (P = 0,0002; ρ = 0,84 com a salinidade); valores lidos de figura, só T4, CI–CIII de todas as espécies | **moderada** |
| As fêmeas da água mais doce não desovam por estarem imaturas | coerente com a literatura, com a falta de jovens e com a desova de *C. glacialis* na mesma água; nenhuma medida de gônadas | **hipótese, não testada** |

---

## 6. Limitações e como superá-las

Duas ressalvas limitam o quanto se pode afirmar. A explicação proposta, de que fêmeas trazidas na água mais doce ainda estariam imaturas, é uma hipótese: os dados não têm maturação das gônadas para testá-la. E a confirmação em 1987 aponta na mesma direção, mas ainda é fraca estatisticamente.

| Limitação | Por que limita | Como superar |
|---|---|---|
| **Sem maturação das gônadas.** A hipótese da imaturidade não pôde ser testada. | Sem o estado das fêmeas, não se distingue "não desovou porque é imatura" de "não desovou por outro motivo". | (1) Pedir a H.-J. Hirche e ao arquivo do AWI as amostras preservadas da ARK V/2: o relatório do cruzeiro registra que a biomassa e os estágios de *Calanus* foram amostrados em todas as estações (Spindler 1989). (2) Classificar a maturação em fêmeas preservadas pelo método de Niehoff & Hirche (1996), que funciona com amostras fixadas, e prever a desova a partir delas. (3) Em campanhas novas, medir a maturação das gônadas junto com a incubação, como fizeram Jenkins et al. (2022) no Estreito de Fram. |
| **Confirmação de 1987 fraca.** Só 4 de 75 estações não desovaram (3 com CTD), e o cruzeiro foi três semanas mais cedo na estação. | Com tão poucos casos de falha, o teste tem pouca força, e uma única exceção (estação 69, em água atlântica) pesa muito. | (1) Juntar mais anos com produção de ovos e CTD na Frente Polar e analisar todos num só modelo com efeito de ano. (2) Procurar nos arquivos do AWI e no PANGAEA outros cruzeiros com o mesmo método. (3) Planejar amostragem que atravesse a Frente Polar no mesmo dia, com estações suficientes dos dois lados. Antes, calcular o número de estações sem desova necessário para detectar o efeito observado em 1988. |
| **Salinidade e temperatura juntas.** Nos 80 m superiores, ρ = 0,80. | Um modelo não decide qual das duas importa. | (1) Amostrar onde as duas se separam, como camadas de degelo aquecidas no verão ou água atlântica resfriada. (2) Fazer experimentos de troca: incubar fêmeas atlânticas em água polar e fêmeas polares em água atlântica, com o mesmo alimento e a mesma temperatura. |
| **Data, latitude e seção confundidas.** O cruzeiro de 1988 foi para o norte ao longo do mês, e a falha aparece só nas seções finais. | O efeito da salinidade se mantém dentro das seções, mas um efeito adicional do momento da estação não pode ser excluído. | Repetir as mesmas seções em datas diferentes, ou percorrê-las em ordem inversa. |
| **Poucas estações sem desova em 1988.** São 12, em duas seções; sem T4 restam 4. | Os intervalos dos efeitos sobre a ocorrência são largos. | Mais estações na Água Polar mais doce, onde a falha acontece. |
| **Dependência espacial.** I de Moran 0,13 (P = 0,036). | Os valores-p da ocorrência são otimistas. | A validação cruzada por seção já contorna o problema. Com mais dados, usar modelos com efeito espacial explícito (Dormann et al. 2007). |
| **Estágios só em T4, lidos de figura.** Os estágios e a desova de *C. glacialis* vêm das Figuras 6 e 7c de Hirche et al. (1991); os CI–CIII juntam as espécies de *Calanus*, e *C. glacialis* tem só duas estações com valor. | Não se sabe se o padrão se repete em T1–T3, nem se os jovens ausentes eram de *C. finmarchicus*. | Pedir a H.-J. Hirche as contagens de estágios por espécie de todas as seções. O relatório registra que foram amostradas em todas as estações (Spindler 1989). |
| **Identidade da espécie.** *C. finmarchicus* e *C. glacialis* se confundem pelo tamanho (Choquet et al. 2017). | Na Água Polar, parte das fêmeas incubadas pode ter sido de *C. glacialis*, que tem outro calendário reprodutivo. | Identificação genética de uma amostra das fêmeas incubadas, em material preservado ou em campanhas novas. |
| **Escala da clorofila.** A clorofila da planilha é 1,45 vez menor que a publicada para T4, e a profundidade de integração não está documentada. | Limiares de clorofila não se comparam diretamente entre fontes. | Consultar H.-J. Hirche sobre o método. O limiar foi testado nas duas escalas, com o mesmo resultado. |
| **Potencial fisiológico.** EPRmax(T) vem de fêmeas de laboratório entre −1,5 e 8 °C (Hirche et al. 1997). | Fêmeas do campo podem ter outro tamanho e outra história. | Medir o comprimento do prossomo das fêmeas incubadas e ajustar o potencial pelo tamanho (Bunker & Hirst 2004). |
| **Dados de 1987 transcritos de um relatório escaneado.** | Erros de transcrição poderiam mudar a validação. | Cada linha do CTD foi conferida pelo sigma-t, e a produção e as posições foram conferidas contra a imagem. O ideal é obter do AWI os arquivos digitais originais. O relatório pede consulta ao autor antes de citar os dados. |

---

## 7. Conclusões

1. O limiar de 20 mg m⁻² de clorofila descrito para o Estreito de Fram não vale nas três seções inéditas mais ao sul. Lá, fêmeas desovaram em Água Polar com 9 a 18 mg m⁻², e na água atlântica nenhuma clorofila mínima parou a desova.
2. Em junho de 1988, a salinidade da coluna d'água foi o melhor marcador da água favorável à desova. Ela previu a desova em seções não usadas no ajuste, e o efeito se manteve com a data, a latitude, a seção ou a fase da floração no modelo.
3. A desova falhou só na parte mais doce da Água Polar, abaixo de S ≈ 34,0 nos 80 m superiores. O que importa é o gradiente de salinidade, não a pertença a uma classe de massa d'água.
4. A temperatura de superfície anda junto com a salinidade e não pôde ser separada dela num mesmo modelo. Previu pior, falhou na transferência entre seções e, em profundidade, não previu nada.
5. Em 1987, o modelo de 1988 reduziu à metade o erro de previsão, com a fronteira de 50% quase no mesmo lugar. A confirmação vai na mesma direção, mas ainda é fraca estatisticamente.
6. Onde houve desova, a produção cresceu com a clorofila e saturou em cerca de um terço do máximo fisiológico. Descontada a fisiologia, a temperatura não teve efeito detectável.
7. A reprodução de *C. finmarchicus* na margem do Ártico tem dois níveis de controle: a água decide se a desova acontece, e o alimento regula quanto, bem abaixo do potencial.
8. No Estreito de Fram, onde a desova falhou havia fêmeas, mas quase nenhum copepodito jovem, e *C. glacialis* desovou em duas dessas estações. A falha durava semanas e era da espécie, não da ausência de fêmeas.
9. A explicação mais coerente é que as fêmeas da água mais doce vêm de longe e ainda estão imaturas. É uma hipótese: testá-la exige a maturação das gônadas, que pode vir das amostras preservadas da própria expedição.

---

## 8. Referências

Norma ABNT NBR 6023:2018. † = usada a partir do resumo; conferir no texto completo.

- BOURKE, R. H. *et al*. Circulation and water masses of the East Greenland shelf. **Journal of Geophysical Research: Oceans**, v. 92, n. C7, p. 6729-6740, 1987. DOI: 10.1029/JC092iC07p06729.
- BRIER, G. W. Verification of forecasts expressed in terms of probability. **Monthly Weather Review**, v. 78, n. 1, p. 1-3, 1950. DOI: 10.1175/1520-0493(1950)078<0001:VOFEIT>2.0.CO;2.
- BUNKER, A. J.; HIRST, A. G. Fecundity of marine planktonic copepods: global rates and patterns in relation to chlorophyll *a*, temperature and body weight. **Marine Ecology Progress Series**, v. 279, p. 161-181, 2004. DOI: 10.3354/meps279161.
- CHOQUET, M. *et al*. Genetics redraws pelagic biogeography of *Calanus*. **Biology Letters**, v. 13, n. 12, 20170588, 2017. DOI: 10.1098/rsbl.2017.0588.
- DORMANN, C. F. *et al*. Methods to account for spatial autocorrelation in the analysis of species distributional data: a review. **Ecography**, v. 30, n. 5, p. 609-628, 2007. DOI: 10.1111/j.2007.0906-7590.05171.x.
- FAHRBACH, E. **Physical oceanography during POLARSTERN cruise ARK-V/2**. PANGAEA, 2010. DOI: 10.1594/PANGAEA.742613.
- FIRTH, D. Bias reduction of maximum likelihood estimates. **Biometrika**, v. 80, n. 1, p. 27-38, 1993. DOI: 10.1093/biomet/80.1.27.
- HEINZE, G.; SCHEMPER, M. A solution to the problem of separation in logistic regression. **Statistics in Medicine**, v. 21, n. 16, p. 2409-2419, 2002. DOI: 10.1002/sim.1047.
- HIRCHE, H.-J. (ed.). **Data report of RV "Polarstern" cruise ARK IV/1, 1987 to the Arctic and Polar Fronts**. Bremerhaven: Alfred-Wegener-Institut, 1988. (Berichte zur Polarforschung, 44). DOI: 10.2312/BzP_0044_1988.
- HIRCHE, H.-J. Egg production of *Calanus finmarchicus* at low temperature. **Marine Biology**, v. 106, n. 1, p. 53-58, 1990. DOI: 10.1007/BF02114674.
- HIRCHE, H.-J. *et al*. Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. **Journal of Marine Systems**, v. 2, n. 3-4, p. 477-494, 1991. DOI: 10.1016/0924-7963(91)90048-Y.
- HIRCHE, H.-J.; BOHRER, R. N. Reproduction of the Arctic copepod *Calanus glacialis* in Fram Strait. **Marine Biology**, v. 94, n. 1, p. 11-17, 1987. DOI: 10.1007/BF00392894.
- HIRCHE, H.-J.; KATTNER, G. Egg production and lipid content of *Calanus glacialis* in spring: indication of a food-dependent and food-independent reproductive mode. **Marine Biology**, v. 117, n. 4, p. 615-622, 1993. DOI: 10.1007/BF00349773.
- HIRCHE, H.-J.; KOSOBOKOVA, K. Distribution of *Calanus finmarchicus* in the northern North Atlantic and Arctic Ocean: expatriation and potential colonization. **Deep Sea Research Part II**, v. 54, n. 23-26, p. 2729-2747, 2007. DOI: 10.1016/j.dsr2.2007.08.006.
- HIRCHE, H.-J.; MEYER, U.; NIEHOFF, B. Egg production of *Calanus finmarchicus*: effect of temperature, food and season. **Marine Biology**, v. 127, n. 4, p. 609-620, 1997. DOI: 10.1007/s002270050051.
- HOLM, S. A simple sequentially rejective multiple test procedure. **Scandinavian Journal of Statistics**, v. 6, n. 2, p. 65-70, 1979.
- INGVALDSEN, R. B. *et al*. Physical manifestations and ecological implications of Arctic Atlantification. **Nature Reviews Earth & Environment**, v. 2, p. 874-889, 2021. DOI: 10.1038/s43017-021-00228-x. †
- JENKINS, H. E. *et al*. Grazing, egg production and carbon budgets for *Calanus finmarchicus* across the Fram Strait. **Frontiers in Marine Science**, v. 9, 981461, 2022. DOI: 10.3389/fmars.2022.981461.
- JÓNASDÓTTIR, S. H. *et al*. Diet composition and quality for *Calanus finmarchicus* egg production and hatching success off south-west Iceland. **Marine Biology**, v. 140, n. 6, p. 1195-1206, 2002. DOI: 10.1007/s00227-002-0782-0.
- KATTNER, G.; BECKER, H. Nutrients and organic nitrogenous compounds in the marginal ice zone of the Fram Strait. **Journal of Marine Systems**, v. 2, n. 3-4, p. 385-394, 1991. DOI: 10.1016/0924-7963(91)90043-T.
- KATTNER, G.; BECKER, H.; RÜTE, S. **Nutrient data report F.S. "Polarstern" ARKTIS V/2, 5 June to 5 July 1988**. Bremerhaven: Alfred-Wegener-Institut, 1988. Disponível em: https://epic.awi.de/id/eprint/41960/1/ARK-V_2_Nutrient_data_report.pdf.
- KATTNER, G.; BECKER, H.; RÜTE, S. **Inorganic nutrients measured on water bottle samples during POLARSTERN cruise ARK-V/2**. PANGAEA, 2016. DOI: 10.1594/PANGAEA.867129.
- MELLE, W.; SKJOLDAL, H. R. Reproduction and development of *Calanus finmarchicus*, *C. glacialis* and *C. hyperboreus* in the Barents Sea. **Marine Ecology Progress Series**, v. 169, p. 211-228, 1998. DOI: 10.3354/meps169211.
- MELLE, W. *et al*. The North Atlantic Ocean as habitat for *Calanus finmarchicus*: environmental factors and life history traits. **Progress in Oceanography**, v. 129, p. 244-284, 2014. DOI: 10.1016/j.pocean.2014.04.026.
- MØLLER, E. F. *et al*. *Calanus finmarchicus* egg production at its northern border. **Journal of Plankton Research**, v. 38, n. 5, p. 1206-1214, 2016. DOI: 10.1093/plankt/fbw048.
- NIEHOFF, B.; HIRCHE, H.-J. Oogenesis and gonad maturation in the copepod *Calanus finmarchicus* and the prediction of egg production from preserved samples. **Polar Biology**, v. 16, n. 8, p. 601-612, 1996. DOI: 10.1007/BF02329058.
- PAQUETTE, R. G. *et al*. The East Greenland Polar Front in autumn. **Journal of Geophysical Research: Oceans**, v. 90, n. C3, p. 4866-4882, 1985. DOI: 10.1029/JC090iC03p04866.
- RUDELS, B. *et al*. The interaction between waters from the Arctic Ocean and the Nordic Seas north of Fram Strait and along the East Greenland Current: results from the Arctic Ocean-02 Oden expedition. **Journal of Marine Systems**, v. 55, n. 1-2, p. 1-30, 2005. DOI: 10.1016/j.jmarsys.2004.06.008.
- SCHUIRMANN, D. J. A comparison of the two one-sided tests procedure and the power approach for assessing the equivalence of average bioavailability. **Journal of Pharmacokinetics and Biopharmaceutics**, v. 15, n. 6, p. 657-680, 1987. DOI: 10.1007/BF01068419.
- SPINDLER, M. (ed.). **Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988**. Bremerhaven: Alfred-Wegener-Institut, 1989. (Berichte zur Polarforschung, 59). DOI: 10.2312/BzP_0059_1989.
- TARLING, G. A. *et al*. Can a key boreal *Calanus* copepod species now complete its life-cycle in the Arctic? Evidence and implications for Arctic food-webs. **Ambio**, v. 51, n. 2, p. 333-344, 2022. DOI: 10.1007/s13280-021-01667-y.
- VAN AKEN, H. M.; QUADFASEL, D.; WARPAKOWSKI, A. The Arctic front in the Greenland Sea during February 1989: hydrographic and biological observations. **Journal of Geophysical Research: Oceans**, v. 96, n. C3, p. 4739-4750, 1991. DOI: 10.1029/90JC02271.
