# Métodos

Descrição científica do processamento dos dados e da construção das figuras. Cada seção corresponde a um script em `analysis/` e informa o objetivo, as entradas, os procedimentos e os produtos. Todos os scripts carregam as configurações comuns de `R/setup.R`.

---

## 0. Configurações comuns (`R/setup.R`)

- **Ambiente.** R (≥ 4.3), com os pacotes `ggplot2` (gráficos), `patchwork` (composição de painéis), `sf` (dados vetoriais), `rnaturalearth`/`rnaturalearthdata` (linha de costa), `ggspatial` (escala gráfica e indicação do norte) e `ragg` (exportação em PNG).
- **Projeção cartográfica.** Lambert Azimutal Equivalente centrada em 76 °N, 4 °W (`+proj=laea +lat_0=76 +lon_0=-4 +datum=WGS84`). A projeção conserva as áreas e minimiza a distorção de distâncias na área de estudo, que fica em alta latitude.
- **Limites dos mapas.** São calculados no sistema projetado, como o retângulo envolvente de pontos de controle definidos em coordenadas geográficas, acrescido de uma margem fixa (função `map_limits`).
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
  - `output/tables/table1_data_dictionary.csv`, o dicionário de dados com descrição, unidade e papel de cada variável;
  - `output/tables/table2_summary_by_transect.csv`.

## 2. Georreferenciamento das estações (`02_station_coordinates.R`)

- **Entradas:**
  - `arkv_clean.csv`;
  - o conjunto de dados de oceanografia física da ARK V/2 (Fahrbach 2010, PANGAEA 742613);
  - a rota do navio (Miller 2015, PANGAEA 855904);
  - o registro de coleta de nutrientes da ARK V/2 (Kattner et al. 2016, PANGAEA 867129), do qual são usados apenas os metadados de posição, data e profundidade; os valores de nutrientes não são analisados nesta fase;
  - a posição de início da estação 105, transcrita do relatório da expedição (Spindler 1989, Anexo A.2, p. 185), usada só como conferência.
- **Procedimentos:**
  - Os números de estação do arquivo de dados (39–114) correspondem à numeração do navio (PS13/039–PS13/114).
  - Do cabeçalho do arquivo PANGAEA são extraídos, por expressão regular, o rótulo do evento, a latitude, a longitude, a data/hora (UTC) e a elevação (profundidade local) de cada estação de CTD (72 eventos).
  - Os mesmos campos são extraídos do arquivo de nutrientes (48 estações do estudo). Para as 47 estações presentes nos dois arquivos, exige-se que posição, data/hora e profundidade sejam idênticas; o script é interrompido se houver qualquer divergência.
  - As posições são associadas aos dados biológicos pelo número da estação (*join*): 47 estações pelo arquivo de CTD e a estação 105, sem perfil de CTD, pelo arquivo de nutrientes. A posição registrada no PANGAEA para a estação 105 (78,963 °N; 0,295 °E) corresponde à posição de fim da estação no relatório; a distância até a posição de início é calculada e informada.
  - Para cada estação, calcula-se a distância geodésica (WGS84) até a estação mais ocidental do mesmo transecto. Essa distância é a coordenada horizontal comum das Figuras 2, 4 e 7.
  - A rota do navio (posições a cada 10 min, de 8 de junho a 5 de julho de 1988) é convertida em tabela.
- **Produtos:** `data/processed/arkv_with_coordinates.csv` e `data/processed/cruise_track.csv`.

## 3. Figura 1, área de estudo (`03_fig1_study_area_map.R`)

- **Conteúdo:** mapa com as classes de profundidade, a linha de costa, as geleiras, a rota do navio, os quatro transectos e as 48 estações.
- **Correntes:** a Corrente da Groenlândia Oriental (EGC) e a Corrente de Spitsbergen Ocidental (WSC) aparecem como setas esquemáticas, com traçado baseado em Hirche et al. (1991, Fig. 1). Não representam medições.
- **Complementos:** escala gráfica, indicação do norte e mapa de localização em projeção estereográfica polar.

## 4. Figura 2, cortes esquemáticos dos transectos (`04_fig2_transect_schematic.R`)

- **Representação:** cada transecto é visto em corte vertical, com a distância horizontal (km) a partir da estação mais ocidental.
- **Perfil do fundo:** é a linha que liga as profundidades locais registradas em cada estação. A representação é esquemática e independente da grade batimétrica.
- **Cobertura de gelo:** uma faixa acima da superfície mostra a cobertura em cada estação; cada retângulo se estende até o ponto médio entre estações vizinhas.
- **Escala:** os quatro painéis compartilham a escala horizontal, o que permite comparar diretamente o comprimento dos transectos e o espaçamento entre estações.

## 5. Figura 3, distribuição espacial das variáveis (`05_fig3_variable_maps.R`)

- **Representação:** quatro mapas idênticos, recortados para a região amostrada. Em cada um, a cor das estações representa uma variável.
- **Escalas de cor:** foram escolhidas segundo a distribuição de cada variável.
  - Produção de ovos: escala de raiz quadrada, para distinguir os valores baixos, que são frequentes.
  - Cobertura de gelo: sequencial de 0 a 1.
  - Clorofila integrada: escala logarítmica (amplitude de 7 a 211 mg m⁻²).
  - Temperatura: divergente, centrada em 0 °C.
- **Fundo e ordem de desenho:** a batimetria aparece em tons de cinza, para não competir com as escalas de cor dos dados. As estações são desenhadas em ordem crescente do valor, para que os valores altos não fiquem encobertos.

## 6. Figura 4, gradientes ao longo dos transectos (`06_fig4_along_transects.R`)

- **Representação:** as quatro variáveis em função da distância à estação mais ocidental, com um painel por variável e uma linha por transecto.
- **Finalidade:** evidenciar os gradientes entre o setor coberto de gelo, junto à Groenlândia, e o mar aberto. A clorofila é mostrada em escala logarítmica.

## 7. Figura 5, distribuições por transecto (`07_fig5_distributions.R`)

- **Representação:** diagramas de caixa (mediana, intervalo interquartil e extremos até 1,5 vez esse intervalo) sobrepostos às observações individuais.
- **Pontos:** as observações recebem deslocamento horizontal aleatório (*jitter*), com semente fixa (`set.seed(1)`) para garantir a reprodutibilidade do desenho.
- **Natureza:** representação descritiva; nenhum teste é aplicado.

## 8. Figura 6, relações entre variáveis (`08_fig6_relationships.R`)

- **Representação:** diagramas de dispersão da produção de ovos contra cada variável explicativa, e da clorofila contra a cobertura de gelo. Este último par permite examinar a associação entre duas variáveis explicativas, que é relevante para a especificação de modelos futuros.
- **Natureza:** nenhuma reta ou curva é ajustada.

## 9. Figura 7, cortes de temperatura e salinidade (`09_fig7_ts_sections.R`)

- **Entrada:** perfis de CTD (Neil Brown Mark III B; Fahrbach 2010), com resolução vertical de cerca de 5 m, em 47 das 48 estações (sem perfil na estação 105). Foram usados os 500 m superiores.
- **Interpolação:** a seção é construída em duas etapas, ambas por interpolação linear (`approx`):
  1. cada perfil é levado a uma grade vertical regular (passo de 5 m);
  2. em cada nível, os valores são interpolados entre estações ao longo da distância (passo de 2 km).
  Não há extrapolação além da primeira e da última estação. A área abaixo do fundo é mascarada pelo perfil de profundidade das estações.
- **Massas d'água:** são identificadas pela isoterma de 0 °C e pela isoalina de 34,4. A Água Polar é definida por T < 0 °C e S < 34,4 (Hirche et al. 1991).
- **Produto auxiliar:** `data/processed/ctd_profiles_study_stations.csv`.

## 10. Verificação da camada de `temp_mean` (`10_check_temperature_layer.R`)

- **Objetivo:** identificar a camada da coluna d'água a que se refere a temperatura média do arquivo de dados, que não é informada.
- **Procedimento:** para cada estação com perfil CTD (n = 47), calcula-se a temperatura média entre a superfície e profundidades crescentes (20, 30, 50, 80, 100, 150, 200, 300 e 500 m) e compara-se com `temp_mean` pela diferença absoluta (média, mediana e fração de estações com diferença ≤ 0,1 °C).
- **Natureza:** comparação descritiva; nenhum teste é aplicado.
- **Produto:** `output/tables/table3_temperature_layer_check.csv`. A menor diferença média ocorre para 0–80 m (0,24 °C), seguida de 0–100 m (0,25 °C). Isso é compatível com a coleta das fêmeas nos 80 m superiores (Spindler 1989).

---

## Rastreabilidade

- **Conferência das entradas:** `run_all.R` chama `verify_inputs()` (`R/provenance.R`), que compara o MD5 de cada arquivo de `data/raw/` com `data/raw/MANIFEST.csv` e interrompe a execução em caso de diferença ou ausência.
- **Registro da linhagem:** ao final, `record_run()` grava `output/lineage.csv` (produto, script, entradas e MD5 de cada produto) e `output/session_info.txt` (versões do R, dos pacotes e de GEOS/GDAL/PROJ).
- **Integridade no Git:** `.gitattributes` desativa a conversão de fim de linha em `data/raw/`, preservando os MD5 em qualquer clone.
- A cadeia completa está descrita em `docs/data_provenance.md`.

## Reprodutibilidade

- **Execução:** `analysis/run_all.R` executa os passos 1 a 10 em sequência, a partir apenas dos arquivos em `data/raw/`.
- **Dados de entrada:** nenhum dado de entrada é alterado; todos os produtos intermediários são regenerados.
- **Rede:** nenhuma etapa requer acesso à internet.

## Referências

Ver a lista completa no [README](../README.md#referências) e em [`papers/README.md`](../papers/README.md).
