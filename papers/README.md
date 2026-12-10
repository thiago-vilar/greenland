# Referências e fontes de dados

Documentos e conjuntos de dados citados neste estudo. Os artigos não são distribuídos com o repositório por estarem sujeitos a direitos autorais. Cada um pode ser obtido pelo link de acesso indicado.

## Documentos da expedição e artigos científicos

| Referência | Link de acesso | Acesso | Uso no estudo |
|---|---|---|---|
| Spindler, M. (ed.) (1989). *Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988.* Berichte zur Polarforschung 59, 197 pp. | https://doi.org/10.2312/BzP_0059_1989 | aberto | Relatório oficial da expedição. A seção 3.3.5.3 descreve os experimentos de produção de ovos de *C. finmarchicus* em 48 estações de 4 transectos, correspondentes ao conteúdo de `ARKV.csv`. O Anexo A.2 (p. 181–185) registra data, hora, posição e profundidade no início e no fim de cada estação da ARK V/2: é a fonte das posições das 48 estações deste estudo (transcrição em `data/raw/cruise_report/`). A Tab. 9 (lista de perfis CTD) serviu de conferência. Os mapas da campanha (por exemplo, Fig. 45) são esquemáticos e não foram usados para posicionar estações. |
| Hirche, H.-J., Baumann, M.E.M., Kattner, G. & Gradinger, R. (1991). Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. *Journal of Marine Systems* 2, 477–494. | https://doi.org/10.1016/0924-7963(91)90048-Y | restrito | Analisa o transecto T4 (estações 96–114, 79 °N, 25–29 jun 1988, segundo os Métodos) e identifica limitação por alimento. Também fornece o critério de Água Polar (T < 0 °C, S < 34,4), o traçado esquemático das correntes (Figuras 1 e 7) e a camada de coleta das fêmeas (rede bongo, 0–80 m). Fundamenta H1, H2 e H5. **Atenção:** a legenda da Fig. 1 do artigo troca os símbolos. Ela atribui os círculos à MIZEX 1984 e os losangos à ARK V/2, mas a Tabela 2 do próprio artigo lista as estações 96–114 (círculos no mapa) como ARK V/2 e as estações 245–300 (losangos) como MIZEX. A legenda também dá 26–30 de junho, enquanto o texto dá 25–29. |
| Hirche, H.-J. (1990). Egg production of *Calanus finmarchicus* at low temperature. *Marine Biology* 106, 53–58. | https://doi.org/10.1007/BF02114674 | restrito | Fêmeas coletadas na ARK V/2 (11 jun 1988) produziram ovos a 0 °C com alimento abundante. Fundamenta H3. |
| Hirche, H.-J. & Bohrer, R.N. (1987). Reproduction of the Arctic copepod *Calanus glacialis* in Fram Strait. *Marine Biology* 94, 11–17. | https://doi.org/10.1007/BF00392894 | restrito | Descreve o método de incubação de fêmeas e a dependência da produção de ovos em relação ao alimento. Fundamenta H1. |

"Restrito": exige assinatura da revista. Em instituições brasileiras, o acesso é possível pelo Portal de Periódicos CAPES (https://www.periodicos.capes.gov.br).

## Navio e imagem

| Referência | Link de acesso | Licença | Uso no estudo |
|---|---|---|---|
| Knust, R. (2017). Polar Research and Supply Vessel POLARSTERN operated by the Alfred-Wegener-Institute. *Journal of Large-Scale Research Facilities* 3, A119. | https://doi.org/10.17815/jlsrf-3-163 | CC-BY 4.0 | Descrição do navio (README, seção "A expedição ARK V/2"). |
| Fotografia do RV *Polarstern*. Alfred-Wegener-Institut / Folke Mehrtens. | https://www.eurekalert.org/multimedia/744221 | CC-BY 4.0 | Imagem do navio no README (`docs/img/polarstern_AWI_Mehrtens.jpg`). |

## Conjuntos de dados (incluídos em `data/raw/`)

| Referência | Link de acesso | Licença | Uso no estudo |
|---|---|---|---|
| Fahrbach, E. (2010). Physical oceanography during POLARSTERN cruise ARK-V/2. PANGAEA. | https://doi.org/10.1594/PANGAEA.742613 | CC-BY 3.0 | Perfis de temperatura e salinidade de 47 das 48 estações (Figura 7); posições usadas como conferência das do relatório. Arquivo: `data/raw/pangaea/Fahrbach_2010_ARK-V2_CTD_stations_PANGAEA-742613.tab`. |
| Miller, H. (2015). Station list and links to master tracks of POLARSTERN cruise ARK-V/2. PANGAEA. | https://doi.org/10.1594/PANGAEA.855904 | CC-BY 3.0 | Rota do navio (Figura 1). Arquivo: `data/raw/pangaea/Miller_2015_ARK-V2_cruise_track_PANGAEA-855904.tab`. |
| Kattner, G., Becker, H. & Rüte, S. (2016). Inorganic nutrients measured on water bottle samples during POLARSTERN cruise ARK-V/2. PANGAEA. | https://doi.org/10.1594/PANGAEA.867129 | CC-BY 3.0 | Nitrato, silicato e fosfato das 48 estações, descritos nesta fase (médias de 0–80 m, nitraclina, Figuras 3, 4, 6 e 8); NO₂⁻ e NH₄⁺ não são usados. Posições usadas como conferência. Arquivo: `data/raw/pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab`. |

## Conjunto de dados complementar (não incluído; sugerido para a próxima fase)

| Referência | Link de acesso | Licença | Possível uso |
|---|---|---|---|
| König-Langlo, G. (2005). Meteorological observations during POLARSTERN cruise ARK-V/2. PANGAEA. | https://doi.org/10.1594/PANGAEA.269593 | CC-BY 3.0 | vento e condições meteorológicas, para avaliar a mistura da coluna d'água |

## Camadas cartográficas (incluídas em `data/raw/basemap/`)

| Referência | Link de acesso | Licença | Uso no estudo |
|---|---|---|---|
| NOAA National Centers for Environmental Information (2022). ETOPO 2022 15 Arc-Second Global Relief Model. | https://doi.org/10.25921/fd45-gt74 | domínio público | Batimetria (Figuras 1 e 3), na versão vetorizada em classes de profundidade do pacote ggOceanMapsLargeData (https://github.com/MikkoVihtakari/ggOceanMapsLargeData). Recortada para 34 °W–24 °E, 67–83 °N e simplificada (tolerância de 800 m). |
| Natural Earth. Glaciated areas (1:10m) e países (1:50m). | https://www.naturalearthdata.com | domínio público | Geleiras e linha de costa (Figuras 1 e 3). |

## Cópias locais

Cópias em PDF dos documentos acima podem ser mantidas nesta pasta para consulta. Elas são ignoradas pelo controle de versão (`.gitignore`) e não são publicadas.
