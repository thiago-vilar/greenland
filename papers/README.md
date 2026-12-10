# Referências e fontes de dados

Lista formatada (ABNT NBR 6023:2018): [`referencias_ABNT.md`](referencias_ABNT.md). BibTeX: [`referencias.bib`](referencias.bib).

Documentos e conjuntos de dados citados neste estudo. Os artigos não são distribuídos com o repositório por estarem sujeitos a direitos autorais. Cada um pode ser obtido pelo link de acesso indicado.

## Documentos da expedição e artigos científicos

| Referência | Link de acesso | Acesso | Uso no estudo |
|---|---|---|---|
| Spindler, M. (ed.) (1989). *Die Expedition ARKTIS V/1a, 1b und 2 mit FS "Polarstern" 1988.* Berichte zur Polarforschung 59, 197 pp. | https://doi.org/10.2312/BzP_0059_1989 | aberto | Relatório oficial da expedição. A seção 3.3.5.3 descreve os experimentos de produção de ovos de *C. finmarchicus* em 48 estações de 4 transectos, correspondentes ao conteúdo de `ARKV.csv`. O Anexo A.2 (p. 181–185) registra data, hora, posição e profundidade no início e no fim de cada estação da ARK V/2: é a fonte das posições das 48 estações deste estudo (transcrição em `data/raw/cruise_report/`). A Tab. 9 (lista de perfis CTD) serviu de conferência. Os mapas da campanha (por exemplo, Fig. 45) são esquemáticos e não foram usados para posicionar estações. |
| Hirche, H.-J., Baumann, M.E.M., Kattner, G. & Gradinger, R. (1991). Plankton distribution and the impact of copepod grazing on primary production in Fram Strait, Greenland Sea. *Journal of Marine Systems* 2, 477–494. | https://doi.org/10.1016/0924-7963(91)90048-Y | restrito | Analisa o transecto T4 (estações 96–114, 79 °N, 25–29 jun 1988, segundo os Métodos) e identifica limitação por alimento. Também fornece o critério de Água Polar (T < 0 °C, S < 34,4), o traçado esquemático das correntes (Figuras 1 e 7) e a camada de coleta das fêmeas (rede bongo, 0–80 m). Fundamenta H1, H2 e H5. **Atenção:** a legenda da Fig. 1 do artigo troca os símbolos. Ela atribui os círculos à MIZEX 1984 e os losangos à ARK V/2, mas a Tabela 2 do próprio artigo lista as estações 96–114 (círculos no mapa) como ARK V/2 e as estações 245–300 (losangos) como MIZEX. A legenda também dá 26–30 de junho, enquanto o texto dá 25–29. |
| Hirche, H.-J. & Meyer, U. (1990). Towards a model of egg production in *Calanus finmarchicus*. I. Laboratory and field observations. ICES CM 1990/L:78, 10 p. | https://hdl.handle.net/10013/epic.11986 | aberto (PDF na pasta local, não distribuído) | Consultado. Traz a produção de ovos de várias campanhas do Mar da Groenlândia em função da distância ao gelo (Fig. 6), sem número de estação; não contém a tabela do `ARKV.csv`. |
| Hirche, H.-J. (1990). Egg production of *Calanus finmarchicus* at low temperature. *Marine Biology* 106, 53–58. | https://doi.org/10.1007/BF02114674 | restrito | Fêmeas coletadas na ARK V/2 (11 jun 1988) produziram ovos a 0 °C com alimento abundante. Fundamenta H3. |
| Hirche, H.-J. & Bohrer, R.N. (1987). Reproduction of the Arctic copepod *Calanus glacialis* in Fram Strait. *Marine Biology* 94, 11–17. | https://doi.org/10.1007/BF00392894 | restrito | Descreve o método de incubação de fêmeas e a dependência da produção de ovos em relação ao alimento. Fundamenta H1. |

"Restrito": exige assinatura da revista. Em instituições brasileiras, o acesso é possível pelo Portal de Periódicos CAPES (https://www.periodicos.capes.gov.br).

**Dados de produção de ovos (`data/raw/ARKV.csv`).** Dados não publicados de H.-J. Hirche (AWI), entregues pelo próprio autor ao orientador deste trabalho (comunicação pessoal). O conteúdo de T4 confere com Hirche et al. (1991, Fig. 7c); a metodologia está em Spindler (1989, seção 3.3.5.3), Hirche et al. (1991, Métodos) e Hirche & Bohrer (1987).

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

## Capítulo 2: produção de ovos e métodos estatísticos

Referências usadas no plano e na discussão do Capítulo 2 ([`Readme2.md`](../Readme2.md)). Todas com acesso pelo DOI.

| Referência | DOI | Uso |
|---|---|---|
| Runge (1985), *Limnology and Oceanography* 30: 382–396 | https://doi.org/10.4319/lo.1985.30.2.0382 | resposta saturante da produção de ovos ao alimento (H1) |
| Hirche, Meyer & Niehoff (1997), *Marine Biology* 127: 609–620 | https://doi.org/10.1007/s002270050051 | efeito de temperatura e alimento na produção de ovos de *C. finmarchicus* (H3) |
| Calbet & Agustí (1999), *Marine Ecology Progress Series* 181: 155–162 | https://doi.org/10.3354/meps181155 | modelos de produção de ovos com clorofila e temperatura |
| Møller et al. (2016), *Journal of Plankton Research* 38: 1206–1214 | https://doi.org/10.1093/plankt/fbw048 | produção de ovos no limite norte da espécie |
| Jenkins et al. (2022), *Frontiers in Marine Science* 9: 981461 | https://doi.org/10.3389/fmars.2022.981461 | produção de ovos no Estreito de Fram em 2018, comparação com T4 |
| Zuur, Ieno & Elphick (2010), *Methods in Ecology and Evolution* 1: 3–14 | https://doi.org/10.1111/j.2041-210X.2009.00001.x | protocolo de auditoria dos dados |
| Anderson (2001), *Austral Ecology* 26: 32–46 | https://doi.org/10.1111/j.1442-9993.2001.01070.pp.x | PERMANOVA |
| Anderson (2006), *Biometrics* 62: 245–253 | https://doi.org/10.1111/j.1541-0420.2005.00440.x | PERMDISP (betadisper) |
| Anderson & Walsh (2013), *Ecological Monographs* 83: 557–574 | https://doi.org/10.1890/12-2010.1 | PERMANOVA com dispersões heterogêneas |
| Huber (1964), *Annals of Mathematical Statistics* 35: 73–101 | https://doi.org/10.1214/aoms/1177703732 | estimador M (rlm) |
| Yohai (1987), *Annals of Statistics* 15: 642–656 | https://doi.org/10.1214/aos/1176350366 | estimador MM |
| Koller & Stahel (2011), *Computational Statistics & Data Analysis* 55: 2504–2515 | https://doi.org/10.1016/j.csda.2011.02.014 | configuração KS2014 do lmrob |
| Davison & Hinkley (1997), *Bootstrap Methods and their Application* | https://doi.org/10.1017/CBO9780511802843 | bootstrap e intervalos BCa |
| Dunn & Smyth (2005), *Statistics and Computing* 15: 267–280 | https://doi.org/10.1007/s11222-005-4070-y | distribuição Tweedie |
| Wood (2011), *Journal of the Royal Statistical Society B* 73: 3–36 | https://doi.org/10.1111/j.1467-9868.2010.00749.x | GAM com REML (mgcv) |
| Lefcheck (2016), *Methods in Ecology and Evolution* 7: 573–579 | https://doi.org/10.1111/2041-210X.12512 | piecewiseSEM |
| Harrison et al. (2018), *PeerJ* 6: e4794 | https://doi.org/10.7717/peerj.4794 | efeitos fixos e aleatórios com poucos níveis |
| Wasserstein & Lazar (2016), *The American Statistician* 70: 129–133 | https://doi.org/10.1080/00031305.2016.1154108 | relato por efeito e intervalo, não só p |

## Cópias locais

Cópias em PDF dos documentos acima podem ser mantidas nesta pasta para consulta. Elas são ignoradas pelo controle de versão (`.gitignore`) e não são publicadas.
