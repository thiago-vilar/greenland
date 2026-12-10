# Produção de ovos de *Calanus finmarchicus* e condições ambientais no Mar da Groenlândia (junho de 1988)

Estudo descritivo sobre os fatores ambientais associados à produção secundária do copépode *Calanus finmarchicus* no Mar da Groenlândia e no Estreito de Fram. Os dados vêm de 48 estações amostradas pelo navio de pesquisa *Polarstern* durante a expedição ARK V/2, entre 9 e 29 de junho de 1988.

Este repositório reúne os dados, os scripts em R, as figuras e a documentação da **fase descritiva**, que vai da organização dos dados à formulação de hipóteses. A inferência estatística (testes e modelos) é a fase seguinte.

---

## Sumário

1. [Pergunta de pesquisa](#1-pergunta-de-pesquisa)
2. [Contexto científico](#2-contexto-científico)
3. [A expedição ARK V/2](#3-a-expedição-ark-v2)
4. [Dados](#4-dados)
5. [Área de estudo](#5-área-de-estudo)
6. [Métodos](#6-métodos)
7. [Resultados descritivos](#7-resultados-descritivos)
8. [Limitações](#8-limitações)
9. [Reprodutibilidade](#9-reprodutibilidade)
10. [Próxima etapa: hipóteses para a fase inferencial](#10-próxima-etapa-hipóteses-para-a-fase-inferencial)
11. [Proveniência, licença e citação](#11-proveniência-licença-e-citação)
12. [Referências](#12-referências)

---

## 1. Pergunta de pesquisa

> Qual destes três fatores está mais associado à produção de ovos de *C. finmarchicus*: a disponibilidade de alimento (clorofila *a*), a cobertura de gelo ou a temperatura da água?

## 2. Contexto científico

Os copépodes do gênero *Calanus* são o principal elo entre o fitoplâncton e os níveis tróficos superiores nos mares do Atlântico Norte e do Ártico. A taxa de produção de ovos das fêmeas (ovos por fêmea por dia) responde em poucos dias à disponibilidade de alimento e, por isso, é usada como medida direta da produção secundária (Hirche & Bohrer 1987; Hirche 1990).

No verão, o Mar da Groenlândia apresenta fortes gradientes ambientais:

- **a oeste**, a Corrente da Groenlândia Oriental (EGC) transporta para o sul água polar, fria e pouco salina, e gelo marinho;
- **a leste**, a Corrente de Spitsbergen Ocidental (WSC) transporta para o norte água atlântica, mais quente e salina;
- **entre as duas**, a zona marginal do gelo concentra florações de fitoplâncton, associadas ao derretimento e à estratificação da coluna d'água.

Esses gradientes reúnem, numa área relativamente pequena, condições contrastantes de alimento, cobertura de gelo e temperatura. Isso torna a região adequada para comparar os três fatores.

## 3. A expedição ARK V/2

![RV Polarstern](docs/img/polarstern_AWI_Mehrtens.jpg)

*O navio de pesquisa quebra-gelo* Polarstern. *Foto: Alfred-Wegener-Institut / Folke Mehrtens (CC-BY 4.0).*

### 3.1 O navio

O *Polarstern* é o navio de pesquisa e abastecimento polar operado pelo Alfred-Wegener-Institut (AWI), em Bremerhaven, Alemanha, e está em operação desde 1982. É um quebra-gelo projetado para trabalhar em mares cobertos de gelo nas duas regiões polares e pode permanecer até 90 dias no mar. É a principal plataforma do programa alemão de pesquisa polar (Knust 2017).

### 3.2 A expedição ARKTIS V

A quinta expedição ártica do *Polarstern* (ARKTIS V, ou ARK V) foi realizada entre 26 de abril e 29 de agosto de 1988. Teve três etapas e percorreu 16 809 milhas náuticas (Spindler 1989).

| Etapa | Período (1988) | Percurso | Chefe científico | Foco |
|---|---|---|---|---|
| ARK V/1a e 1b | 26 abr – 4 jun | Bremerhaven – Akureyri – Reykjavík | M. Spindler | interação oceano–gelo–atmosfera a oeste de Spitsbergen; fontes hidrotermais ao norte da Islândia |
| **ARK V/2** | **6 jun – 4 jul** | **Reykjavík – Tromsø** | **J. Meincke** | **Greenland Sea Project: oceanografia e biologia na zona coberta de gelo** |
| ARK V/3a e 3b | 6 jul – 29 ago | margem da Groenlândia Oriental, com troca de equipe em Reykjavík; fim em Bremerhaven | – | sísmica da margem continental e geologia (relatada em volume separado) |

### 3.3 O Greenland Sea Project

A etapa ARK V/2 integrou o *International Greenland Sea Project*. O objetivo do programa era descrever, ao longo das estações do ano, o estado físico, químico e biológico do Mar da Groenlândia, e entender o papel da região no clima global, por causa da convecção profunda que ocorre ali no inverno (Spindler 1989). Os navios dividiram o trabalho: o *Polarstern* amostrou as estações na faixa coberta de gelo da Groenlândia Oriental, enquanto o *Valdivia* e o *Haakon Mosby* trabalharam em águas abertas.

### 3.4 Cronologia da ARK V/2 e relação com este estudo

| Data (1988) | Evento | Neste estudo |
|---|---|---|
| 6 jun | Partida de Reykjavík | – |
| 9–10 jun | Corte hidrobiológico a ~72 °N | Transecto **T1** (estações 39–48) |
| 17–20 jun | Corte a ~75 °N | Transecto **T2** (estações 65–75) |
| 21–22 jun | Corte a ~76,5 °N | Transecto **T3** (estações 80–87) |
| 24 jun | Conclusão da grade de estações na zona de gelo | – |
| 25–29 jun | Corte através do Estreito de Fram, ~79 °N | Transecto **T4** (estações 96–114) |
| 3 jul | Estação de intercalibração com o *Haakon Mosby* | – |
| 4 jul | Chegada a Tromsø | – |

### 3.5 Origem das medições biológicas

O grupo de zooplâncton da etapa (H.-J. Hirche, K. Knickmeier, N. Mumm e S. Nehring) fez três tipos de medição (Spindler 1989, seção 3.3.5.3):

- **Clorofila *a*:** medida em 6 a 10 intervalos de profundidade, em 50 estações de 4 transectos hidrobiológicos.
- **Coleta dos copépodes:** fêmeas de *C. finmarchicus* coletadas com rede bongo nos 80 m superiores.
- **Produção de ovos:** grupos de 30 a 50 fêmeas incubados, com os ovos postos contados após 24 horas. Os experimentos com *C. finmarchicus* foram feitos em **48 estações**, o que corresponde ao conteúdo do arquivo `ARKV.csv`.

### 3.6 Confiabilidade da fonte

A origem e a localização dos dados se apoiam em três fontes independentes e verificáveis, que concordam entre si:

1. **Relatório oficial da expedição**, publicado na série institucional *Berichte zur Polarforschung* do AWI (Spindler 1989). Descreve o número de estações e de transectos e o método de medição.
   O Anexo A.2 do relatório lista, para cada estação, data, hora, posição e profundidade no início e no fim; é dele que vêm as posições usadas neste estudo.
2. **Banco de dados PANGAEA** (Fahrbach 2010; Kattner et al. 2016; Miller 2015), repositório de dados ambientais com DOI, mantido pelo AWI e pelo MARUM. Os números de estação do `ARKV.csv` coincidem com a numeração oficial do navio. Dois conjuntos independentes (perfis CTD e amostras de nutrientes) registram posição, data e profundidade idênticas para as 47 estações que têm em comum, e essas posições ficam a uma mediana de 0,9 km (máximo de 7,2 km) das do relatório (Tabela 4).
3. **Literatura revisada por pares.** O método de incubação foi publicado por Hirche & Bohrer (1987). Os resultados do transecto T4 (estações 96–114, 25–29 de junho de 1988) foram analisados por Hirche et al. (1991), com datas e estações compatíveis com as deste conjunto de dados.

## 4. Dados

### 4.1 Variáveis

| Variável | Descrição | Unidade | Papel |
|---|---|---|---|
| `egg_production` | Taxa de produção de ovos de *C. finmarchicus* | ovos fêmea⁻¹ dia⁻¹ | resposta |
| `chl_integrated` | Clorofila *a* integrada na coluna d'água | mg m⁻² | explicativa |
| `ice_cover` | Fração da superfície do mar coberta por gelo | 0–1 | explicativa |
| `temp_mean` | Temperatura média da coluna d'água | °C | explicativa |
| `no3_0_80`, `si_0_80`, `po4_0_80` | Nitrato, silicato e fosfato médios de 0–80 m (Kattner et al. 2016; calculados no passo 11) | µmol L⁻¹ | descritiva (contexto do fitoplâncton) |
| `nitracline_m` | Profundidade da nitraclina (passo 11) | m | descritiva |
| `transect` | Transecto hidrobiológico (T1 a T4, de sul para norte) | – | agrupamento |
| `station` | Número da estação do navio (PS13/xxx) | – | identificador |

### 4.2 Fontes

| Conjunto | Arquivo | Conteúdo |
|---|---|---|
| Dados biológicos | `data/raw/ARKV.csv` | 48 estações, 4 transectos, sem coordenadas geográficas |
| Posições das estações | `data/raw/cruise_report/stations_Spindler1989_annexA2.csv` | início e fim das 48 estações (data, hora, posição, profundidade), transcritos do Anexo A.2 de Spindler (1989), p. 181–185; posição adotada: início da estação |
| Perfis CTD | `data/raw/pangaea/Fahrbach_2010_…` | perfis de temperatura e salinidade de 47 estações; posições usadas como conferência |
| Rota do navio | `data/raw/pangaea/Miller_2015_…` | posições a cada 10 minutos |
| Nutrientes | `data/raw/pangaea/Kattner_2016_…` | nitrato, nitrito, amônio, silicato e fosfato em garrafas, nas 48 estações; nitrato, silicato e fosfato são descritos (passo 11 e Figura 8); posições usadas como conferência |
| Camadas cartográficas | `data/raw/basemap/` | batimetria (ETOPO 2022) e geleiras (Natural Earth), recortadas para a área de estudo |

Cada arquivo de entrada está registrado em [`data/raw/MANIFEST.csv`](data/raw/MANIFEST.csv), com origem, DOI, licença, data de obtenção e impressão digital (MD5); ver a seção 11. As referências completas estão em [`papers/referencias_ABNT.md`](papers/referencias_ABNT.md) (ABNT NBR 6023:2018) e [`papers/referencias.bib`](papers/referencias.bib); links de acesso, licenças e o uso de cada uma no estudo, em [`papers/README.md`](papers/README.md). Todas as tabelas, os dados e os registros de origem estão reunidos, com MD5, em [`supplement/`](supplement/). Os artigos em PDF não são distribuídos com o repositório por estarem sujeitos a direitos autorais.

## 5. Área de estudo

![Figura 1](output/cap1/figures/fig1_study_area_map.png)

| Transecto | Latitude | Período (1988) | Estações | Extensão |
|---|---|---|---|---|
| T1 | 71,7–72,0 °N | 9–10 de junho | 10 | 168 km |
| T2 | 74,9–75,5 °N | 17–20 de junho | 11 | 199 km |
| T3 | 76,3–76,9 °N | 21–22 de junho | 8 | 84 km |
| T4 | 78,7–79,0 °N (Estreito de Fram) | 25–29 de junho | 19 | 312 km |

Posições do início de cada estação, segundo o relatório da expedição (Spindler 1989, Anexo A.2). Os mapas antigos da campanha são esquemáticos; as posições usadas aqui vêm das tabelas numéricas do relatório e foram conferidas com o PANGAEA.

Em todos os transectos, o navio trabalhou de leste (mar aberto) para oeste (plataforma da Groenlândia, coberta de gelo).

## 6. Métodos

O processamento é feito em doze scripts de R, executados em sequência por `analysis/cap1_descritivo/run_cap1.R` (o passo 11 roda logo após o 2), que antes confere os dados de entrada e, ao final, registra a linhagem dos resultados (seção 11). Um script adicional, `00_prepare_basemap.R`, documenta e refaz o recorte do mapa-base; ele precisa de internet e não faz parte da execução normal.

| Passo | Script | Procedimento | Produto |
|---|---|---|---|
| 1 | `01_import_check.R` | leitura, padronização dos nomes e controle de qualidade | `arkv_clean.csv`, tabelas 1 e 2 |
| 2 | `02_station_coordinates.R` | associação de cada estação à sua posição (relatório da expedição), conferência com o PANGAEA e cálculo da distância ao longo do transecto | `arkv_with_coordinates.csv`, Tabela 4 |
| 11 | `11_nutrients_by_station.R` | médias de nitrato, silicato e fosfato em 0–80 m e profundidade da nitraclina | `nutrients_0_80m.csv` |
| 3 | `03_fig1_study_area_map.R` | mapa da área de estudo | Figura 1 |
| 4 | `04_fig2_transect_schematic.R` | cortes esquemáticos dos transectos | Figura 2 |
| 5 | `05_fig3_variable_maps.R` | mapas das variáveis e dos nutrientes | Figura 3 |
| 6 | `06_fig4_along_transects.R` | gradientes ao longo dos transectos | Figura 4 |
| 7 | `07_fig5_distributions.R` | distribuições por transecto | Figura 5 |
| 8 | `08_fig6_relationships.R` | relações entre as variáveis | Figura 6 |
| 9 | `09_fig7_ts_sections.R` | cortes de temperatura e salinidade (interpolação linear dos perfis CTD) | Figura 7 |
| 10 | `10_check_temperature_layer.R` | comparação de `temp_mean` com a temperatura média do CTD em camadas de 0–20 m a 0–500 m, para identificar a camada de referência | Tabela 3 |
| 12 | `12_fig8_nutrient_sections.R` | cortes de nitrato e silicato (interpolação linear das garrafas) | Figura 8 |

Todos os mapas usam a projeção Lambert Azimutal Equivalente centrada em 76 °N, 4 °W. A descrição completa de cada procedimento (parâmetros, escalas, critérios) está em [`docs/methods.md`](docs/methods.md).

Esta fase usa apenas **estatística descritiva** (medianas, amplitudes e gráficos). Nenhum teste de hipótese foi aplicado.

## 7. Resultados descritivos

### Figura 2. Cortes esquemáticos dos transectos

![Figura 2](output/cap1/figures/fig2_transect_schematic.png)

Cada transecto visto em corte, com a profundidade local de cada estação e a cobertura de gelo na superfície.

### Figura 3. Distribuição espacial das variáveis

![Figura 3](output/cap1/figures/fig3_variable_maps.png)

### Figura 4. Gradientes ao longo dos transectos

![Figura 4](output/cap1/figures/fig4_along_transects.png)

Variação de cada variável entre o setor coberto de gelo, junto à Groenlândia (0 km), e o mar aberto.

### Figura 5. Distribuições por transecto

![Figura 5](output/cap1/figures/fig5_distributions.png)

### Figura 6. Relações entre as variáveis

![Figura 6](output/cap1/figures/fig6_relationships.png)

### Figura 7. Massas d'água

![Figura 7](output/cap1/figures/fig7_ts_sections.png)

Temperatura e salinidade nos 500 m superiores. As linhas pretas delimitam a Água Polar (T < 0 °C e S < 34,4).

### Figura 8. Nutrientes

![Figura 8](output/cap1/figures/fig8_nutrient_sections.png)

Nitrato e silicato nos 200 m superiores, com a profundidade da nitraclina em cada estação.

### 7.1 Principais padrões

| Padrão | Evidência |
|---|---|
| **Clorofila.** A produção de ovos acompanha a disponibilidade de alimento: nas 24 estações com clorofila < 20 mg m⁻², a mediana é de 0,1 ovo fêmea⁻¹ dia⁻¹; nas demais 24, de 4,4. | Fig. 4c, 6a |
| **Produção nula.** As seis estações sem produção de ovos ficam no setor ocidental de T3 e T4, em água fria (< −1,2 °C) e com pouca clorofila (< 18 mg m⁻²). | Fig. 3, 4 |
| **Gelo.** Em T2 e T4, o setor coberto de gelo tem menos clorofila e menor produção. T1 é a exceção: cobertura de gelo alta e, ao mesmo tempo, a maior clorofila (mediana de 122 mg m⁻²) e a maior produção. | Fig. 4b, 5, 6c–d |
| **Temperatura.** Valores acima de 0 °C ocorrem quase só no setor oriental de T4. As estações frias de T1 têm as maiores taxas de produção. | Fig. 3d, 6b |
| **Massas d'água.** A Água Polar ocupa a camada superficial, mais espessa junto à Groenlândia. Abaixo dela, e no setor oriental de T4, predomina água de origem atlântica. Temperatura e massa d'água variam juntas. | Fig. 7 |
| **Diferenças entre transectos.** Os transectos diferem em clorofila e produção de ovos e foram amostrados em datas sucessivas, de 9 a 29 de junho. | Fig. 5 |
| **Nutrientes sob o gelo.** Nas 32 estações com gelo, a mediana de nitrato em 0–80 m é de 7,1 µmol L⁻¹ e a de silicato, de 4,6; nas 16 sem gelo, de 6,0 e 3,0. A clorofila mediana é menor sob o gelo (16,8 contra 26,3 mg m⁻²). Sob o gelo sobra nutriente e há menos fitoplâncton, padrão compatível com limitação por luz. | Fig. 3e–f, 6e |
| **Consumo de nutrientes.** Os menores valores de nitrato (< 4 µmol L⁻¹ em 0–80 m) aparecem no setor oriental, sem gelo, de T3 (estações 80 e 82) e de T4 (96 e 98), e nas estações 105 e 106, junto à borda do gelo em T4. Em todas as estações a camada superficial já está empobrecida: a nitraclina fica entre 3 e 52 m. | Fig. 4e–f, 8 |
| **T1, alta clorofila sem esgotamento.** T1 tem a maior clorofila e, ao mesmo tempo, nitrato médio de 6,9 a 9,2 µmol L⁻¹ em 0–80 m, com nitraclina rasa (5 a 21 m). O nutriente foi consumido só nos primeiros metros. | Fig. 6f, 8 |

A descrição de cada figura está em [`docs/figures.md`](docs/figures.md).

## 8. Limitações

Esta seção indica o que os dados não permitem afirmar com segurança, e o que foi feito para reduzir cada limitação.

| Limitação | O que significa | Consequência | Situação |
|---|---|---|---|
| **Camada da temperatura média** | O `ARKV.csv` não informa sobre qual camada `temp_mean` foi calculada. | Sem essa informação, não se sabe a qual massa d'água a temperatura corresponde. | **Reduzida.** A comparação com os perfis CTD (script 10, Tabela 3) mostra que `temp_mean` coincide melhor com a média de 0–80 m (diferença absoluta média de 0,24 °C), camada em que as fêmeas foram coletadas. A concordância não é exata, o que indica pequenas diferenças de cálculo ou de horário entre as medições. |
| **Profundidade de integração da clorofila** | O arquivo não informa até que profundidade a clorofila foi somada. | Valores integrados em camadas diferentes não seriam comparáveis entre si. | **Em aberto.** Hirche et al. (1991) trabalham com os 100 m superiores, o que torna provável a integração em 0–100 m, mas isso não está declarado para a ARK V/2. Não foram encontrados perfis de clorofila desta etapa no PANGAEA. |
| **Fundo marinho esquemático** | O perfil do fundo na Figura 2 liga, por retas, as profundidades medidas em cada estação. | Relevos entre estações (cânions, elevações) não aparecem. | **Em aberto.** Pode ser reduzida com uma grade batimétrica completa ao longo dos transectos (ver seção 10.2). |
| **Local e data confundidos** | Cada transecto foi amostrado em lugar e semana diferentes (9 a 29 de junho). | Diferenças entre transectos misturam o efeito da região com o do avanço da estação do ano. | **Inerente ao delineamento.** Não pode ser eliminada; deve ser considerada na interpretação de qualquer efeito de transecto. |
| **Estação 105** | É a única estação sem perfil CTD publicado (o relatório registra um lance de CTD, mas o perfil não está no PANGAEA). | Na Figura 7, temperatura e salinidade nesse ponto são interpoladas entre as estações 104 e 106. | **Reduzida.** Posição, data e profundidade vêm do relatório, como para as demais estações; os nutrientes foram medidos normalmente. Só os dados de CTD continuam ausentes. |
| **Posições transcritas à mão** | As posições vêm de uma tabela do relatório sem camada de texto, transcrita a partir da imagem das páginas. | Um erro de leitura deslocaria uma estação. | **Reduzida.** A transcrição foi conferida com a Tab. 9 do relatório (41 estações) e com o PANGAEA (48 estações; mediana de 0,9 km, máximo de 7,2 km; o script para acima de 10 km). As divergências conhecidas entre as fontes (estações 43, 105, 107 e 108) estão em [`docs/data_provenance.md`](docs/data_provenance.md), seção 4.1. |
| **Tamanho amostral** | 48 estações, com 8 a 19 por transecto; estações vizinhas são semelhantes. | Baixo poder para detectar efeitos fracos; estimativas menos precisas nos transectos com poucas estações. | **Inerente aos dados.** Deve orientar a escolha de modelos simples na fase inferencial. |

## 9. Reprodutibilidade

### 9.1 Como executar

Requisitos: R ≥ 4.3 e RStudio. Os pacotes necessários são instalados automaticamente na primeira execução.

1. Clone o repositório: `git clone https://github.com/thiago-vilar/greenland.git`
2. Abra `greenland.Rproj` no RStudio.
3. Execute `analysis/cap1_descritivo/run_cap1.R` (botão **Source**). O script confere os dados de entrada contra `data/raw/MANIFEST.csv`, gera todas as tabelas e as oito figuras em menos de um minuto, a partir apenas dos arquivos de `data/raw/` e sem acesso à internet, e registra a execução em `output/cap1/lineage.csv` e `output/cap1/session_info.txt`.

Para executar e compreender cada etapa separadamente, siga o roteiro [`docs/tutorial_rstudio.md`](docs/tutorial_rstudio.md).

### 9.2 Estrutura do repositório

```
greenland/
├── README.md
├── LICENSE.md                      licenças (código, documentação, dados de terceiros)
├── CITATION.cff                    como citar este repositório e as fontes de dados
├── R/setup.R                       configurações comuns (pacotes, projeção, cores, estilo)
├── R/cap2_setup.R                  pacotes, constantes e funções do Capítulo 2
├── R/provenance.R                  conferência das entradas e registro da linhagem
├── analysis/
│   ├── cap1_descritivo/            Capítulo 1: scripts 00 a 12 e run_cap1.R
│   └── cap2_estatistica/           Capítulo 2: scripts 00 a 11 e run_cap2.R (ver capitulo2_estatistica.md)
├── data/
│   ├── raw/                        dados originais (não editados) e MANIFEST.csv
│   ├── external/literatura/        valores tirados de artigos, com fonte, página e MANIFEST.csv
│   └── processed/                  tabelas geradas pelos scripts (cap2/ = tabela de análise)
├── output/
│   ├── cap1/                       Figuras 1 a 8, Tabelas 1 a 4, lineage.csv, session_info.txt
│   └── cap2/                       tabelas, figuras e registro de execução do Capítulo 2
├── supplement/                     material suplementar: tabelas CSV, dados e registros, com INDEX.csv (MD5)
├── capitulo2_estatistica.md                      Capítulo 2: métodos, resultados e limitações das análises estatísticas
├── docs/
│   ├── methods.md                  descrição científica dos procedimentos
│   ├── data_provenance.md          cadeia completa: fonte → dado bruto → produto
│   ├── figures.md                  descrição das figuras
│   ├── hypotheses.md               desenvolvimento das hipóteses
│   ├── tutorial_rstudio.md         roteiro de execução passo a passo
│   └── img/                        imagens da documentação
└── papers/
    ├── README.md                   fontes, links de acesso e uso de cada referência no estudo
    ├── referencias_ABNT.md         lista única de referências (ABNT NBR 6023:2018)
    └── referencias.bib             a mesma lista em BibTeX
```

## 10. Próxima etapa: hipóteses para a fase inferencial

> **Capítulo 2.** As análises estatísticas, com métodos, resultados e limitações, estão em [`capitulo2_estatistica.md`](capitulo2_estatistica.md). Lá as hipóteses abaixo foram reformuladas para incluir a massa d'água e a fase da floração; esta seção fica como registro da formulação inicial.

As hipóteses abaixo decorrem dos padrões da seção 7 e da literatura da própria campanha. Elas orientam a fase seguinte, em que serão testadas formalmente. O desenvolvimento completo está em [`docs/hypotheses.md`](docs/hypotheses.md).

| | Hipótese | Hipótese nula (H₀) | Predição testável | Base |
|---|---|---|---|---|
| **H1** | **Alimento.** A produção de ovos aumenta com a clorofila integrada, porque as fêmeas são limitadas por alimento. | A produção de ovos não está associada à clorofila. | Coeficiente positivo para a clorofila (em escala logarítmica). | Fig. 4, 6a; Hirche & Bohrer (1987); Hirche et al. (1991) |
| **H2** | **Gelo, efeito indireto.** O gelo reduz a produção de ovos principalmente ao reduzir a biomassa de fitoplâncton. | O gelo tem efeito sobre a produção de ovos mesmo depois de considerada a clorofila. | O efeito do gelo diminui, ou desaparece, quando a clorofila entra no modelo; gelo e clorofila são negativamente associados em T2 a T4. | Fig. 4b, 6c–d |
| **H2b** | **Gelo, efeito dependente do contexto.** O efeito do gelo varia entre transectos: na zona marginal do gelo (T1), o derretimento pode favorecer florações. | O efeito do gelo é o mesmo em todos os transectos. | Interação gelo × transecto. | Fig. 5, 6d; Hirche et al. (1991) |
| **H3** | **Temperatura.** Na faixa observada (−1,7 a 2,8 °C), a temperatura não limita a produção de ovos independentemente do alimento. A associação aparente reflete a massa d'água atlântica. | A produção de ovos aumenta com a temperatura mesmo depois de considerada a clorofila. | Efeito da temperatura não distinguível de zero em um modelo que inclua a clorofila. | Fig. 6b, 7; Hirche (1990) |
| **H4** | **Estrutura espacial e temporal.** Região e data de amostragem explicam parte da variação, e estações vizinhas não são independentes. | As observações são independentes entre si e entre transectos. | Variância entre transectos maior que zero; autocorrelação espacial nos resíduos. | Fig. 4, 5 |
| **H5** | **Luz ou nutriente limitam a clorofila.** Sob o gelo, o fitoplâncton é limitado pela luz e os nutrientes sobram; em águas abertas, o crescimento consome os nutrientes da camada superior. A produção de ovos responde à clorofila (H1), e não diretamente aos nutrientes. | Nitrato e clorofila não diferem entre estações com e sem gelo. | Nitrato de 0–80 m maior e clorofila menor sob o gelo; nitrato associado negativamente à clorofila nas estações sem gelo; nenhum efeito do nitrato sobre a produção de ovos depois de considerada a clorofila. | Fig. 3e–f, 6e–f, 8; Hirche et al. (1991) |

### 10.1 Considerações para a fase inferencial

- **Independência das observações (H4).** Tratar as 48 estações como independentes superestima o número efetivo de observações e aumenta a probabilidade de **erro tipo I**, isto é, de detectar um efeito inexistente. O transecto deve entrar na estrutura do modelo, por exemplo como efeito aleatório, e a autocorrelação espacial dos resíduos deve ser verificada.
- **Colinearidade.** Gelo e clorofila, e temperatura e massa d'água, estão associados entre si (Fig. 6d e 7). Testes de uma variável por vez podem atribuir a uma delas o efeito de outra. Por isso, os efeitos devem ser avaliados em conjunto.
- **Distribuição da resposta.** A produção de ovos é assimétrica, com muitos valores próximos de zero e seis zeros exatos (Fig. 5a). Isso pede uma distribuição adequada à variável resposta ou uma transformação justificada.
- **Comparações múltiplas.** Com cinco hipóteses e possíveis comparações entre transectos, a taxa de erro tipo I global deve ser controlada.
- **Variável derivada.** Os perfis CTD permitem classificar cada estação pela massa d'água da camada superficial (Polar ou Atlântica). Essa classificação pode substituir a temperatura média ou complementá-la no teste de H3.

### 10.2 Dados complementares que podem reduzir as limitações

| Necessidade | Fonte possível | O que resolveria |
|---|---|---|
| Batimetria contínua ao longo dos transectos | grade ETOPO 2022 completa (NOAA), obtida no R, por exemplo com o pacote `marmap` | fundo marinho real entre estações (Figura 2) |
| Profundidade de integração da clorofila | relatório de dados biológicos da ARK V/2 ou contato com o AWI | confirmar a camada (provavelmente 0–100 m) |
| Vento e condições meteorológicas | König-Langlo (2005), PANGAEA, https://doi.org/10.1594/PANGAEA.269593 | avaliar a mistura da coluna d'água pelo vento |

## 11. Proveniência, licença e citação

A rastreabilidade da fonte até cada resultado é garantida por três registros, descritos em [`docs/data_provenance.md`](docs/data_provenance.md), que inclui o diagrama completo do fluxo de dados:

| Elo | Registro |
|---|---|
| Fonte → dado bruto | [`data/raw/MANIFEST.csv`](data/raw/MANIFEST.csv): origem, DOI, licença, data e forma de obtenção e MD5 de cada arquivo de entrada; conferido automaticamente no início de cada execução |
| Dado bruto → resultado | scripts de `analysis/` e `output/cap1/lineage.csv`: qual script gerou cada tabela e figura, a partir de quais entradas |
| Ambiente | `output/cap1/session_info.txt`: versões do R, dos pacotes e das bibliotecas espaciais |

**Pendência.** A fonte primária e as condições de redistribuição de `ARKV.csv` ainda precisam ser confirmadas com quem forneceu os dados. Até lá, esse arquivo não é relicenciado por este repositório.

**Licença.** Código sob MIT; documentação, figuras e tabelas geradas sob CC-BY 4.0; dados de terceiros sob as licenças originais. Detalhes em [`LICENSE.md`](LICENSE.md).

**Como citar.** Ver [`CITATION.cff`](CITATION.cff), que também lista as fontes de dados a citar.

## 12. Referências

- Fahrbach, E. (2010). Physical oceanography during POLARSTERN cruise ARK-V/2. PANGAEA. https://doi.org/10.1594/PANGAEA.742613
- Hirche, H.-J. (1990). Egg production of *Calanus finmarchicus* at low temperature. *Marine Biology* 106, 53–58. https://doi.org/10.1007/BF02114674
- Hirche, H.-J. & Bohrer, R.N. (1987). Reproduction of the Arctic copepod *Calanus glacialis* in Fram Strait. *Marine Biology* 94, 11–17. https://doi.org/10.1007/BF00392894
- Hirche, H.-J., Baumann, M.E.M., Kattner, G. & Gradinger, R. (1991). Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. *Journal of Marine Systems* 2, 477–494. https://doi.org/10.1016/0924-7963(91)90048-Y
- Kattner, G., Becker, H. & Rüte, S. (2016). Inorganic nutrients measured on water bottle samples during POLARSTERN cruise ARK-V/2. PANGAEA. https://doi.org/10.1594/PANGAEA.867129
- Knust, R. (2017). Polar Research and Supply Vessel POLARSTERN operated by the Alfred-Wegener-Institute. *Journal of Large-Scale Research Facilities* 3, A119. https://doi.org/10.17815/jlsrf-3-163
- König-Langlo, G. (2005). Meteorological observations during POLARSTERN cruise ARK-V/2. PANGAEA. https://doi.org/10.1594/PANGAEA.269593
- Miller, H. (2015). Station list and links to master tracks of POLARSTERN cruise ARK-V/2. PANGAEA. https://doi.org/10.1594/PANGAEA.855904
- NOAA National Centers for Environmental Information (2022). ETOPO 2022 15 Arc-Second Global Relief Model. https://doi.org/10.25921/fd45-gt74
- Spindler, M. (ed.) (1989). Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988. *Berichte zur Polarforschung* 59. https://doi.org/10.2312/BzP_0059_1989
- Vihtakari, M. ggOceanMapsLargeData. https://github.com/MikkoVihtakari/ggOceanMapsLargeData

Imagem do navio: Alfred-Wegener-Institut / Folke Mehrtens, licença CC-BY 4.0 (https://www.eurekalert.org/multimedia/744221).
