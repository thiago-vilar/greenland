# Dados tirados da literatura (Capítulo 2a)

Valores transcritos de artigos publicados e usados nas análises do Capítulo 2. Cada arquivo está registrado em `MANIFEST.csv` (MD5, fonte, DOI, página, forma de conferência). O script `analysis/cap2a_estatistica/run_cap2a.R` confere o MD5 antes de rodar e para se algum arquivo tiver sido alterado.

Os PDFs dos artigos não estão no repositório (direitos autorais). As referências completas estão em [`papers/README.md`](../../../papers/README.md).

## `hirche1991_tabela2_ARKV2.csv`

Tabela 2 de Hirche et al. (1991), parte "ARK V/2", p. 484. São 18 estações do transecto T4 (a estação 98 não está na tabela original).

| Coluna | Significado (como no artigo) |
|---|---|
| `station` | número da estação |
| `biomass_mgC_m2` | biomassa de copepoditos e adultos de *C. finmarchicus*, *C. glacialis*, *C. hyperboreus* e *Metridia longa* (mg C m⁻²) |
| `CR_mgC_m2` | carbono necessário para a respiração (mg C m⁻²) |
| `CE_mgC_m2` | carbono necessário para produção de ovos e crescimento (mg C m⁻²) |
| `CR_plus_CE_mgC_m2` | soma das duas anteriores |
| `PP_mgC_m2_d` | produção primária (mg C m⁻² d⁻¹), método do ¹⁴C sob condições padronizadas |
| `grazing_pct_PP` | pastejo como porcentagem da produção primária |

**Transcrição e conferência:** os valores vieram da camada de texto do PDF. Cada linha foi conferida contra a imagem da página do artigo, sem divergência.

## `hirche1991_fig7c_leitura.csv`

Leitura da Figura 7c de Hirche et al. (1991, p. 488), com produção de ovos e clorofila nas 19 estações do transecto ARK V/2 (T4).

**Como foi feita:**
- A página foi renderizada a 400 dpi.
- A altura de cada barra e a posição da linha foram medidas em pixels e convertidas pelas marcas dos eixos.
- A precisão é de cerca de ±0,03 na produção e ±1 mg m⁻² na clorofila.

| Coluna | Significado |
|---|---|
| `station` | número da estação |
| `epr_fig7c` | barra de *C. finmarchicus*, na unidade impressa no eixo ("eggs female⁻¹ d⁻¹") |
| `chl_fig7c_mg_m2` | linha contínua de clorofila *a* (mg m⁻²) |

**Para que serve:** conferir a origem do `data/raw/ARKV.csv`. O passo 01 do Capítulo 2 gera a comparação em `output/cap2a/tables/table_c2a_01_conferencia_hirche1991.csv`.

**O que mostra:**
- **Produção de ovos:** em T4, a produção de ovos do `ARKV.csv` é a barra da figura dividida por 0,23. Esse é o carbono de um ovo (0,23 µg C) usado pelo mesmo grupo (Hirche 1990, p. 53). Em todas as estações com barra ≥ 0,1, a razão `ARKV.csv`/figura fica entre 4,2 e 4,5, com média 4,35 = 1/0,23. A figura, portanto, mostra carbono de ovos (µg C fêmea⁻¹ d⁻¹), apesar do rótulo do eixo.
- **Escala confirmada pelo texto:** a maior taxa equivale a 37% do máximo de 24,4 ovos fêmea⁻¹ d⁻¹, ou cerca de 9,0 ovos (Hirche et al. 1991, p. 489). No `ARKV.csv`, a maior taxa de T4 é 8,91.
- **Clorofila:** a da figura é 1,1 a 1,7 vez a do `ARKV.csv`, com a maior diferença onde a clorofila é baixa. Isso indica uma integração mais profunda na figura. A profundidade de integração da clorofila do `ARKV.csv` não está documentada nas fontes consultadas.

## `constantes_literatura.csv`

Valores fixados pela literatura antes da análise, usados como referência externa nas hipóteses (por exemplo, o efeito fisiológico máximo da temperatura de Hirche et al. 1997). A coluna `how_checked` diz como cada valor foi conferido; `used_in` diz qual script o usa.

**Ressalva:** a constante `spawning_chl_threshold` (desova só acima de 20) vem de Hirche et al. (1991, p. 489). A unidade impressa, µg l⁻¹, não é compatível com clorofila integrada. Pela Figura 7c, cujo eixo é mg m⁻², o valor está na escala da clorofila da figura, que é 1,1 a 1,7 vez maior que a do `ARKV.csv`. No `ARKV.csv`, as estações 105 e 106 desovaram com 9,1 e 7,4 mg m⁻². Por isso o valor é usado só como referência de comparação, nunca como limiar fixo nos modelos.

## `ark4_1987/` (dados do cruzeiro ARK IV/1, 1987)

Produção de ovos, lista de estações e perfis de CTD do relatório de dados de Hirche (1988, *Berichte zur Polarforschung* 44), usados no passo 10 do Capítulo 2a para testar em outro ano o modelo de desova de 1988. A forma de transcrição e as conferências estão em [`ark4_1987/README.md`](ark4_1987/README.md). O relatório pede consulta prévia ao autor antes de citar os dados.

## `kattner1988_relatorio_nutrientes.csv`

Nutrientes da ARK V/2 garrafa por garrafa (NO₃, NO₂, NH₄, Si, PO₄, µmol L⁻¹), transcritos da camada de texto do relatório impresso de Kattner, Becker & Rüte (1988). Servem para conferir, no passo 12, o arquivo do PANGAEA (Kattner et al. 2016) que alimenta as análises. O programa de transcrição está em `transcricao/parse_kattner.py`. Ele foi rodado uma vez e não faz parte da análise em R.

| Coluna | Significado |
|---|---|
| `station`, `date` | estação e data, como no relatório |
| `depth_m` | profundidade da garrafa (m) |
| `no3`, `no2`, `nh4`, `si`, `po4` | concentrações (µmol L⁻¹) |
| `report_page` | página do PDF do relatório |
