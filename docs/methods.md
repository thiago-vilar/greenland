# Métodos

Descrição científica do processamento dos dados e da construção das figuras. Cada seção corresponde a um script em `analysis/` e informa o objetivo, as entradas, os procedimentos e os produtos. Cada script é independente: carrega os próprios pacotes e define, na seção 0, as cores, a projeção e as constantes que usa.

---

## 0. Configurações comuns (repetidas na seção 0 de cada script)

- **Ambiente.** R (≥ 4.3), com os pacotes `ggplot2` (gráficos), `patchwork` (composição de painéis), `sf` (dados vetoriais), `rnaturalearth`/`rnaturalearthdata` (linha de costa), `ggspatial` (escala gráfica e indicação do norte) e `ragg` (exportação em PNG).
- **Projeção cartográfica.** Lambert Azimutal Equivalente centrada em 76 °N, 4 °W (`+proj=laea +lat_0=76 +lon_0=-4 +datum=WGS84`). A projeção conserva as áreas e minimiza a distorção de distâncias na área de estudo, que fica em alta latitude.
- **Limites dos mapas.** São calculados no sistema projetado, como o retângulo envolvente de pontos de controle definidos em coordenadas geográficas, acrescido de uma margem fixa.
- **Identidade visual.** Os transectos são identificados por cores da paleta Okabe-Ito, distinguível por pessoas com deficiência de visão de cores. As figuras são exportadas com 18,3 cm de largura (página inteira), em PNG a 300 dpi.
- **Camadas cartográficas.** Batimetria do ETOPO 2022 (NOAA NCEI 2022), vetorizada em classes de profundidade (ggOceanMapsLargeData), e geleiras do Natural Earth 1:10m. As duas camadas foram recortadas para 34 °W–24 °E, 67–83 °N e simplificadas com tolerância de 800 m (algoritmo de Douglas-Peucker, `sf::st_simplify`). A linha de costa é a do Natural Earth 1:50m.

## 0. Preparo do mapa-base (`00_prepare_basemap.R`, fora da execução normal)

- **Fonte:** `dd_bathy.rda` (ETOPO 2022 vetorizado em classes de profundidade) e `dd_glacier.rda` (Natural Earth 1:10m), do repositório de dados ggOceanMapsLargeData (M. Vihtakari), obtidos em 2026-12-08. Os MD5 dos arquivos de origem estão registrados no script, que avisa se a fonte mudar.
- **Procedimento:** recorte a 34 °W–24 °E, 67–83 °N; projeção LAEA do projeto; união dos polígonos por classe de profundidade; simplificação Douglas-Peucker com tolerância de 800 m.
- **Verificação:** por padrão, o script reconstrói as camadas numa pasta separada e compara a geometria (WKB) com as de `data/raw/basemap/`. A reconstrução de 2026-12-09 resultou idêntica.

## 1. Importação e controle de qualidade (`01_import_check.R`)

- **Entrada:** `data/raw/ARKV.csv` (48 linhas × 6 colunas).
- **Procedimentos:**
  - As colunas são renomeadas para identificadores sem espaços (`transect`, `station`, `egg_production`, `ice_cover`, `chl_integrated`, `temp_mean`).
  - O transecto é convertido em fator ordenado (T1–T4, do sul para o norte).
  - O script verifica, e interrompe a execução em caso de falha: o número de registros; a ausência de valores faltantes e de estações duplicadas; os domínios físicos (cobertura de gelo entre 0 e 1, clorofila positiva, produção de ovos não negativa).
  - Calcula estatísticas descritivas por transecto: mediana, mínimo e máximo.
- **Produtos:**
  - `data/processed/arkv_clean.csv`;
  - `output/cap1/tables/table1_data_dictionary.csv`, o dicionário de dados com descrição, unidade e papel de cada variável;
  - `output/cap1/tables/table2_summary_by_transect.csv`.

## 2. Georreferenciamento das estações (`02_station_coordinates.R`)

- **Entradas:**
  - `arkv_clean.csv`;
  - a lista de estações da ARK V/2 no relatório da expedição (Spindler 1989, Anexo A.2, p. 181–185), transcrita para `data/raw/cruise_report/stations_Spindler1989_annexA2.csv`: data, hora (GMT), posição e profundidade no início e no fim de cada uma das 48 estações, em graus e minutos, como no original;
  - o conjunto de dados de oceanografia física da ARK V/2 (Fahrbach 2010, PANGAEA 742613) e o registro de coleta de nutrientes (Kattner et al. 2016, PANGAEA 867129), dos quais se usam, nesta etapa, apenas os metadados de posição, data e profundidade, para conferência;
  - a rota do navio (Miller 2015, PANGAEA 855904).
- **Procedimentos:**
  - Os números de estação do arquivo de dados (39–114) correspondem à numeração do navio (PS13/039–PS13/114).
  - **Posição adotada:** o início de cada estação no Anexo A.2, convertido de graus e minutos para graus decimais. Data/hora e profundidade local também vêm do início da estação, com uma exceção documentada: na estação 108 a profundidade do início (3987 m) é incompatível com a do fim (2567 m), com as vizinhas e com o PANGAEA, e usa-se a do fim. Uma única fonte, documental e completa, cobre assim as 48 estações.
  - **Transcrição:** as páginas do anexo não têm camada de texto e foram transcritas por leitura das imagens (PDF do AWI, p. 183–187). A transcrição foi conferida com a Tab. 9 do mesmo relatório (lista de perfis CTD, com texto extraível), disponível para 41 das 48 estações.
  - **Conferência com o PANGAEA:** do cabeçalho dos dois arquivos PANGAEA são extraídos, por expressão regular, estação, latitude, longitude, data/hora (UTC) e elevação. As 47 estações presentes nos dois arquivos devem ser idênticas entre si (o script para em caso de divergência). Em seguida, calcula-se a distância geodésica entre a posição do relatório e a do PANGAEA (CTD para 47 estações; nutrientes para a 105). Resultado: mediana de 0,9 km e máximo de 7,2 km (estação 110, em que o navio derivou 9,4 km entre o início e o fim). O script é interrompido se alguma distância passar de 10 km. A tabela completa é gravada em `output/cap1/tables/table4_position_check.csv`.
  - Para cada estação, calcula-se a distância geodésica (WGS84) até a estação mais ocidental do mesmo transecto. Essa distância é a coordenada horizontal comum das Figuras 2, 4, 7 e 8.
  - A rota do navio (posições a cada 10 min, de 8 de junho a 5 de julho de 1988) é convertida em tabela.
- **Produtos:** `data/processed/arkv_with_coordinates.csv`, `data/processed/cruise_track.csv` e `output/cap1/tables/table4_position_check.csv`.

## 3. Nutrientes por estação (`03_nutrients_by_station.R`)

- **Entrada:** concentrações de nitrato (NO₃⁻), silicato (Si(OH)₄) e fosfato (PO₄³⁻) em amostras de garrafa (Kattner et al. 2016, PANGAEA 867129), nas 48 estações do estudo (864 amostras; 6 a 12 na camada de 0–80 m em cada estação; 1 valor de nitrato ausente).
- **Camada de 0–80 m:** é a camada de coleta das fêmeas (Hirche et al. 1991) e a que melhor reproduz `temp_mean` (passo 12).
- **Médias de 0–80 m:** o perfil de cada estação é interpolado linearmente de metro em metro (garrafas repetidas na mesma profundidade entram pela média; acima da garrafa mais rasa e abaixo da mais funda, repete-se o valor da garrafa mais próxima) e integrado pela regra do trapézio; a integral é dividida por 80 m.
- **Nitraclina:** primeira profundidade, até 300 m, em que o nitrato excede em 1 µmol L⁻¹ o valor da garrafa mais rasa. Foi encontrada em todas as estações (3 a 52 m).
- **Natureza:** descritiva. Os nutrientes não entram como variável explicativa da produção de ovos nesta fase.
- **Produtos:** `data/processed/nutrients_0_80m.csv` (um registro por estação) e `data/processed/nutrient_profiles_study_stations.csv` (perfis até 300 m).

## 4. Salinidade por estação (`04_salinity_by_station.R`)

- **Entrada:** perfis de CTD (Fahrbach 2010, PANGAEA 742613), lidos do arquivo bruto como no passo 11, até 500 m; 47 estações (a 105 não tem perfil).
- **Salinidade média de 0–80 m (`s_0_80`):** média simples das medições entre a superfície e 80 m (15 ou 16 por estação, a cada ~5 m), que equivale à média na profundidade. É a mesma camada de `temp_mean` (passo 12) e a mesma definição da variável `s80` do Capítulo 2a (diferença máxima de 0,0005, por arredondamento).
- **Salinidade de superfície (`s_surface`):** valor na medição mais rasa do perfil, entre 4,9 e 9,9 m. Indica a água de degelo.
- **Profundidade de 34,4 (`depth_s344_m`):** primeira profundidade em que a salinidade chega a 34,4; aproxima a espessura da camada menos salina.
- **Natureza:** descritiva. No Capítulo 1 a salinidade é apenas descrita (Figuras 3, 4 e 6); no Capítulo 2a ela entra nos modelos.
- **Produto:** `data/processed/salinity_0_80m.csv` (um registro por estação).


## 5. Figura 1, área de estudo (`05_fig1_study_area_map.R`)

- **Conteúdo:** mapa com as classes de profundidade, a linha de costa, as geleiras, a rota do navio, os quatro transectos e as 48 estações.
- **Correntes:** a Corrente da Groenlândia Oriental (EGC) e a Corrente de Spitsbergen Ocidental (WSC) aparecem como setas esquemáticas, com traçado baseado em Hirche et al. (1991, Fig. 1). Não representam medições.
- **Complementos:** paralelos (a cada 2°) e meridianos (a cada 10°) desenhados sobre a batimetria, escala gráfica, indicação do norte e mapa de localização em projeção estereográfica polar. Na projeção usada os paralelos são curvos; os rótulos dos eixos valem na borda do mapa.

## 6. Figura 2, cortes esquemáticos dos transectos (`06_fig2_transect_schematic.R`)

- **Representação:** cada transecto é visto em corte vertical, com a distância horizontal (km) a partir da estação mais ocidental.
- **Perfil do fundo:** é a linha que liga as profundidades locais registradas em cada estação. A representação é esquemática e independente da grade batimétrica.
- **Cobertura de gelo:** uma faixa acima da superfície mostra a cobertura em cada estação; cada retângulo se estende até o ponto médio entre estações vizinhas.
- **Escala:** os quatro painéis compartilham a escala horizontal, o que permite comparar diretamente o comprimento dos transectos e o espaçamento entre estações.

## 7. Figura 3, distribuição espacial das variáveis (`07_fig3_variable_maps.R`)

- **Representação:** oito mapas idênticos, recortados para a região amostrada. Em cada um, a cor das estações representa uma variável: as quatro do arquivo de dados; nos painéis (e) e (f), o nitrato e o silicato médios de 0–80 m (passo 03); nos painéis (g) e (h), a salinidade média de 0–80 m e a de superfície (passo 04).
- **Escalas de cor:** foram escolhidas segundo a distribuição de cada variável.
  - Produção de ovos: escala de raiz quadrada, para distinguir os valores baixos, que são frequentes.
  - Cobertura de gelo: sequencial de 0 a 1.
  - Clorofila integrada: escala logarítmica (amplitude de 7 a 211 mg m⁻²).
  - Temperatura: divergente, centrada em 0 °C.
  - Nitrato e silicato: sequencial, do amarelo (concentração baixa) ao azul-escuro.
  - Salinidade: divergente, centrada em 34,4, limite da Água Polar (Hirche et al. 1991); marrom abaixo (água polar e de degelo) e verde-azulado acima (água atlântica). Cada painel tem a sua faixa de valores, porque a salinidade de superfície desce até 32. A estação 105, sem CTD, aparece em cinza-claro.
- **Fundo e ordem de desenho:** a batimetria aparece em tons de cinza, para não competir com as escalas de cor dos dados. As estações são desenhadas em ordem crescente do valor, para que os valores altos não fiquem encobertos.

## 8. Figura 4, gradientes ao longo dos transectos (`08_fig4_along_transects.R`)

- **Representação:** as quatro variáveis do arquivo de dados, os nutrientes médios de 0–80 m (nitrato e silicato) e a salinidade média de 0–80 m em função da distância à estação mais ocidental, com um painel por variável e uma linha por transecto. No painel da salinidade, uma linha tracejada marca 34,4; a linha de T4 liga diretamente as estações 104 e 106, porque a 105 não tem CTD.
- **Finalidade:** evidenciar os gradientes entre o setor coberto de gelo, junto à Groenlândia, e o mar aberto. A clorofila é mostrada em escala logarítmica.

## 9. Figura 5, distribuições por transecto (`09_fig5_distributions.R`)

- **Representação:** diagramas de caixa (mediana, intervalo interquartil e extremos até 1,5 vez esse intervalo) sobrepostos às observações individuais.
- **Pontos:** as observações recebem deslocamento horizontal aleatório (*jitter*), com semente fixa (`set.seed(1)`) para garantir a reprodutibilidade do desenho.
- **Natureza:** representação descritiva; nenhum teste é aplicado.

## 10. Figura 6, relações entre variáveis (`10_fig6_relationships.R`)

- **Representação:** diagramas de dispersão da produção de ovos contra cada variável explicativa, e da clorofila contra a cobertura de gelo. Este último par permite examinar a associação entre duas variáveis explicativas, que é relevante para a especificação de modelos futuros. Os painéis (e) e (f) mostram o nitrato de 0–80 m contra a cobertura de gelo e a clorofila contra o nitrato, para descrever a hipótese H5 (limitação do fitoplâncton por luz ou por nutriente). Os painéis (g) e (h) mostram a produção de ovos e a cobertura de gelo contra a salinidade média de 0–80 m (47 estações), com uma linha tracejada em 34,4.
- **Natureza:** nenhuma reta ou curva é ajustada.

## 11. Figura 7, cortes de temperatura e salinidade (`11_fig7_ts_sections.R`)

- **Entrada:** perfis de CTD (Neil Brown Mark III B; Fahrbach 2010), com resolução vertical de cerca de 5 m, em 47 das 48 estações. A estação 105 não tem perfil publicado, embora o relatório registre um lance de CTD nela (Spindler 1989, Tab. 9). Foram usados os 500 m superiores. Cada perfil mantém a identidade da estação; a distância ao longo do transecto e o perfil do fundo vêm das posições e profundidades adotadas no passo 2.
- **Interpolação:** a seção é construída em duas etapas, ambas por interpolação linear (`approx`):
  1. cada perfil é levado a uma grade vertical regular (passo de 5 m);
  2. em cada nível, os valores são interpolados entre estações ao longo da distância (passo de 2 km).
  Não há extrapolação além da primeira e da última estação. A área abaixo do fundo é mascarada pelo perfil de profundidade das estações.
- **Massas d'água:** são identificadas pela isoterma de 0 °C e pela isoalina de 34,4. A Água Polar é definida por T < 0 °C e S < 34,4 (Hirche et al. 1991).
- **Produto auxiliar:** `data/processed/ctd_profiles_study_stations.csv`.

## 12. Verificação da camada de `temp_mean` (`12_check_temperature_layer.R`)

- **Objetivo:** identificar a camada da coluna d'água a que se refere a temperatura média do arquivo de dados, que não é informada.
- **Procedimento:** para cada estação com perfil CTD (n = 47), calcula-se a temperatura média entre a superfície e profundidades crescentes (20, 30, 50, 80, 100, 150, 200, 300 e 500 m) e compara-se com `temp_mean` pela diferença absoluta (média, mediana e fração de estações com diferença ≤ 0,1 °C).
- **Natureza:** comparação descritiva; nenhum teste é aplicado.
- **Produto:** `output/cap1/tables/table3_temperature_layer_check.csv`. A menor diferença média ocorre para 0–80 m (0,24 °C), seguida de 0–100 m (0,25 °C). Isso é compatível com a coleta das fêmeas nos 80 m superiores, com rede bongo (Hirche et al. 1991, Métodos).

## 13. Figura 8, cortes de nitrato e silicato (`13_fig8_nutrient_sections.R`)

- **Representação:** seções de nitrato e silicato nos 200 m superiores de cada transecto, construídas como as da Figura 7 (interpolação linear em grade de 2 km × 5 m, sem extrapolação lateral). Acima da garrafa mais rasa repete-se o valor dela, para que a cor chegue à superfície.
- **Elementos:** isolinhas a cada 2 µmol L⁻¹ (nitrato) e 1 µmol L⁻¹ (silicato); posição das estações; profundidade da nitraclina (círculos brancos).
- **Natureza:** descritiva; nenhum teste é aplicado.

---

## Capítulos 2a, 2b e 3b (análises estatísticas)

Os métodos de cada script de `analysis/cap2a_estatistica/` (00 a 11), as hipóteses e os resultados estão em [`capitulo2-a_estatistica.md`](../capitulo2-a_estatistica.md), seção 4 (Capítulo 2a, todas as fontes de dados). O passo 11 monta a pasta `supplement/`. Os modelos são comparados com todas as estações, pelo AIC e pelo R², sem separar estações para teste.

O Capítulo 2b (`analysis/cap2b_arkv/`, scripts 01 a 03) usa só `data/raw/ARKV.csv`: estatística descritiva, correlação de Spearman e regressão simples de cada variável, regressão múltipla de log(ovos + c) com log(clorofila), temperatura e gelo, partição de Shapley, diagnóstico dos resíduos e teste exploratório da interação alimento × temperatura. Métodos e resultados em [`capitulo2-b_ARKV_estatistica.md`](../capitulo2-b_ARKV_estatistica.md).

O Capítulo 3b (`analysis/cap3b_relatorio_arkv/`, scripts 01 e 02) é um relatório só com `data/raw/ARKV.csv`: todos os dados estação por estação, comparação entre transectos (Kruskal-Wallis, teste exato de Fisher), correlações de Spearman entre todas as variáveis e uma tabela-síntese com os números do Capítulo 2b. Texto em [`Relatório_ARKV.md`](../Relatório_ARKV.md).

## Rastreabilidade

- **Conferência das entradas:** `run_cap1.R` chama `verify_inputs()` (`R/provenance.R`), que compara o MD5 de cada arquivo de `data/raw/` com `data/raw/MANIFEST.csv` e interrompe a execução em caso de diferença ou ausência.
- **Registro da linhagem:** ao final, `write_run_record()` grava `output/cap1/lineage.csv` (produto, script, entradas e MD5 de cada produto) e `output/cap1/session_info.txt` (versões do R, dos pacotes e de GEOS/GDAL/PROJ).
- **Integridade no Git:** `.gitattributes` desativa a conversão de fim de linha em `data/raw/`, preservando os MD5 em qualquer clone.
- **Capítulo 2a:** `run_cap2a.R` confere também `data/external/literatura/MANIFEST.csv` e o MD5 dos produtos do Capítulo 1 que usa; grava `output/cap2a/lineage.csv`, `output/cap2a/session_info.txt` e a pasta `supplement/` com `INDEX.csv`.
- A cadeia completa está descrita em `docs/data_provenance.md`.

## Reprodutibilidade

- **Execução:** `analysis/cap1_descritivo/run_cap1.R` executa os passos 01 a 13 em sequência, a partir apenas dos arquivos em `data/raw/`. Os passos 03 (nutrientes) e 04 (salinidade) vêm antes das figuras porque as Figuras 3, 4, 6 e 8 usam o resultado deles.
- **Dados de entrada:** nenhum dado de entrada é alterado; todos os produtos intermediários são regenerados.
- **Rede:** nenhuma etapa requer acesso à internet.

## Referências

Ver [`papers/referencias_ABNT.md`](../papers/referencias_ABNT.md) (ABNT) e [`papers/README.md`](../papers/README.md) (links e uso).
