# Roteiro de execução no RStudio

Este roteiro serve para **executar e entender** cada etapa, e não apenas gerar as figuras. Para cada script, ele indica: o objetivo, como rodar bloco a bloco, o que observar no RStudio, como conferir o resultado e o que registrar no GitHub.

Tempo estimado: 2 a 3 horas para percorrer tudo com calma.

---

## Antes de começar

### Os quatro painéis do RStudio

| Painel | Posição padrão | Para que serve neste roteiro |
|---|---|---|
| **Source** (editor) | superior esquerdo | onde os scripts são abertos e lidos |
| **Console** | inferior esquerdo | onde aparecem os resultados e as mensagens de cada comando |
| **Environment** | superior direito | lista dos objetos criados (tabelas, mapas); clicar numa tabela abre a visualização |
| **Files / Plots / Viewer** | inferior direito | navegar pelas pastas e ver as figuras |

### Duas formas de executar

- **Bloco a bloco (recomendada para aprender).** Selecione as linhas de um bloco com o mouse e pressione `Ctrl + Enter`. Só as linhas selecionadas rodam. Os scripts estão divididos em seções numeradas (`# 0. Preparação`, `# 1. ...`, `# 2. ...`). A seção 0 carrega os pacotes e define as cores e constantes do próprio script: cada script funciona sozinho, sem depender de outro arquivo de configuração. Ele só precisa que os arquivos de entrada (listados em `ENTRA`, no cabeçalho) já existam.
- **Script inteiro.** Botão **Source**, no canto superior direito do editor. Use depois de entender o script.

### Regra de ouro

Sempre abra o projeto pelo arquivo `greenland.Rproj`. Assim, o R "enxerga" a pasta do projeto, e os caminhos como `data/raw/ARKV.csv` funcionam. O nome *greenland* deve aparecer no canto superior direito do RStudio.

### Diário de bordo

Crie o arquivo `docs/diario.md`. Ao final de cada passo, escreva de 3 a 5 linhas com as suas palavras, seguindo o modelo:

```markdown
## Passo N – título (data)
- O que foi feito:
- O que observei:
- Dúvida ou decisão tomada:
```

Depois de cada passo, faça um **commit** na aba *Git* do RStudio, marcando os arquivos novos ou alterados e usando a mensagem sugerida. O histórico de commits passa a documentar, no GitHub, o que foi feito em cada etapa.

---

## Passo 1 · Importar e conferir os dados

**Script:** `analysis/cap1_descritivo/01_import_check.R`
**Objetivo:** ler o arquivo bruto, dar nomes simples às colunas e verificar se os dados estão completos e coerentes.

| Bloco | Execute | Observe |
|---|---|---|
| 0. Preparação | linhas da seção 0 | Cria as pastas de saída. (Este script não usa pacotes; os de figura carregam `ggplot2` etc. aqui.) |
| 1. Ler o arquivo | linhas do bloco 1 | Console: `48 6` e a estrutura (`str`). Repare que os nomes originais têm espaços. |
| 2. Nomes simples | bloco 2 | Clique em `arkv` no Environment: os nomes mudaram. `transect` agora é um fator (T1–T4). |
| 3. Conferências | bloco 3 | Se nada aparecer em vermelho, todas as condições do `stopifnot()` são verdadeiras. Console: `10 11 8 19` e `6` estações com produção zero. |
| 4–6. Salvar | blocos 4 a 6 | Painel *Files*: surgem `data/processed/arkv_clean.csv` e duas tabelas em `output/cap1/tables/`. |

**Verifique:** abra `output/cap1/tables/table2_summary_by_transect.csv`. Qual transecto tem a maior mediana de clorofila?
**Experimente:** mude uma condição do `stopifnot()` para algo falso (por exemplo, `nrow(arkv) == 50`) e rode de novo. Veja a mensagem de erro e depois desfaça a mudança.
**Commit:** `Passo 1: importação e controle de qualidade do ARKV.csv`

---

## Passo 2 · Encontrar a posição de cada estação

**Script:** `analysis/cap1_descritivo/02_station_coordinates.R`
**Objetivo:** associar cada estação à sua latitude e longitude reais, usando o número da estação.

| Bloco | Observe |
|---|---|
| 1. Cabeçalho do PANGAEA | Abra o arquivo `.tab` no painel *Files* (botão *View File*) e localize uma linha como `PS13/039-1 * LATITUDE: 71.658330 …`. O script extrai esses valores com uma "expressão regular" (um molde de texto). Console: `72` estações de CTD. |
| 2. Conferência cruzada | O mesmo cabeçalho é lido em dois arquivos do PANGAEA: CTD e nutrientes. Console: `idênticas em posição, data e profundidade: 47`. |
| 3. Posições do relatório | Abra `data/raw/cruise_report/stations_Spindler1989_annexA2.csv`: posições em graus e minutos (`71 39.7N`), como no relatório. A função `gm_para_graus()` converte para graus decimais. Console: a correção documentada da profundidade da estação 108. |
| 3. Conferência com o PANGAEA | Console: `mediana 0.9 km; máximo 7.2 km (estação 110)` e a lista das estações a mais de 3 km. Abra `output/cap1/tables/table4_position_check.csv`. Acima de 10 km, o script pararia. |
| 4. Juntar | `merge()` une as duas tabelas pela coluna `station`. Console: `48 de 48`. |
| 5. Distância | Para cada transecto, calcula os km até a estação mais a oeste. No Environment, abra `arkv_geo` e ordene por `dist_km`. |
| 6. Rota do navio | Cria `cruise_track.csv` (3669 posições). |

**Verifique:** em `arkv_geo`, qual a latitude das estações do T4? Por que o T4 é chamado de transecto do Estreito de Fram? Na Tabela 4, por que a estação 110 é a mais distante do PANGAEA? (Dica: compare início e fim da estação 110 no relatório.)
**Commit:** `Passo 2: coordenadas das 48 estações (relatório, conferidas com o PANGAEA)`

---

## Passo 3 · Nutrientes de cada estação

**Script:** `analysis/cap1_descritivo/03_nutrients_by_station.R` (roda logo depois do passo 2, porque as Figuras 3, 4, 6 e 8 usam o resultado dele)
**Objetivo:** resumir nitrato, silicato e fosfato de cada estação na camada de 0–80 m e achar a profundidade da nitraclina.

**Observe:** no Console, `48 de 48` estações, de 6 a 12 garrafas na camada de 0–80 m e as medianas por transecto. Abra `data/processed/nutrients_0_80m.csv`.
**Verifique:** qual transecto tem o nitrato mais baixo? Isso combina com a clorofila da Figura 4?
**Commit:** `Passo 03: nutrientes de 0–80 m por estação`

---

## Passo 4 · Salinidade de cada estação

**Script:** `analysis/cap1_descritivo/04_salinity_by_station.R` (roda logo depois do script 03, porque as Figuras 3, 4 e 6 usam o resultado dele)
**Objetivo:** calcular, para cada estação com CTD, a salinidade média de 0–80 m e a de superfície (5–10 m).

**Observe:** no Console, `47 de 48` estações (a 105 não tem CTD), de 15 a 16 medições na camada de 0–80 m e as medianas por transecto. Abra `data/processed/salinity_0_80m.csv`.
**Verifique:** as medianas de 0–80 m dos quatro transectos são parecidas? E a de superfície, é sempre menor?
**Commit:** `Passo 04: salinidade de 0–80 m por estação`

---

## Passo 5 · Figura 1, área de estudo

**Script:** `analysis/cap1_descritivo/05_fig1_study_area_map.R`

Um mapa em `ggplot2` é construído em **camadas**, somadas com `+`, de baixo para cima: batimetria → continentes → geleiras → rota → correntes → estações → rótulos.

**Para entender as camadas:** rode as seções 0 a 5. Depois, no Console, rode só o início do mapa e vá acrescentando uma camada de cada vez:

```r
ggplot() + geom_sf(data = batimetria, aes(fill = depth_class), colour = NA) +
  coord_sf(crs = projecao, xlim = lim_x, ylim = lim_y)
```

Veja o resultado no painel *Plots* e acrescente `+ geom_sf(data = terra)`, depois `+ geom_sf(data = est_sf)`.

**Rode o script inteiro** (Source) e abra `output/cap1/figures/fig1_study_area_map.png`.
**Experimente:** troque as cores de `cores_transecto` (seção 0 do script) por outras e rode de novo. Desfaça depois.
**Commit:** `Passo 5: Figura 1 – mapa da área de estudo`

---

## Passo 6 · Figura 2, desenho esquemático dos transectos

**Script:** `analysis/cap1_descritivo/06_fig2_transect_schematic.R`

| Bloco | Ideia |
|---|---|
| 1 | Monta o título de cada painel com latitude, datas e n. |
| 2 | Cria o "fundo do mar": um polígono que liga as profundidades medidas em cada estação. |
| 3 | Cria a faixa de gelo: um retângulo por estação, colorido pela fração de gelo. |
| 4 | Desenha. `facet_wrap(~ painel, ncol = 1)` gera um painel por transecto, todos com a mesma escala horizontal. |

**Verifique:** qual transecto é o mais longo? Em qual deles a plataforma continental (fundo raso) aparece com mais clareza?
**Commit:** `Passo 6: Figura 2 – perfis esquemáticos dos transectos`

---

## Passo 7 · Figura 3, mapas das variáveis

**Script:** `analysis/cap1_descritivo/07_fig3_variable_maps.R`

A seção 3 define a função `desenha_painel()`, que desenha um mapa para qualquer variável. A seção 4 chama a função oito vezes, cada uma com uma escala de cor própria. Repare nas escalas: raiz quadrada para os ovos, logarítmica para a clorofila e divergente (centrada em 0 °C) para a temperatura. O comentário no script explica a razão de cada uma.

**Experimente:** rode só `pa` no Console para ver um painel isolado. Depois troque `trans = "sqrt"` por nada (apague o argumento) e compare.
**Commit:** `Passo 7: Figura 3 – mapas das variáveis`

---

## Passos 8 a 10 · Figuras 4, 5 e 6

| Passo | Script | Pergunta a responder olhando a figura |
|---|---|---|
| 6 | `08_fig4_along_transects.R` | Do lado do gelo (0 km) para o mar aberto, o que acontece com a clorofila, com a salinidade e com os ovos? |
| 7 | `09_fig5_distributions.R` | Que transecto se destaca em clorofila? E em temperatura? |
| 8 | `10_fig6_relationships.R` | Os ovos acompanham melhor a clorofila, o gelo, a temperatura ou a salinidade? T1 segue o mesmo padrão dos outros? |

Registre as respostas no diário. Elas são a matéria-prima das hipóteses.
**Commits:** `Passo 8: Figura 4`, `Passo 9: Figura 5`, `Passo 10: Figura 6`

---

## Passo 11 · Figura 7, cortes de temperatura e salinidade

**Script:** `analysis/cap1_descritivo/11_fig7_ts_sections.R`

| Bloco | Observe |
|---|---|
| 1. Ler os perfis | Console: cerca de 24 700 medições. No Environment, abra `ctd`: cada linha é uma profundidade de uma estação. |
| 2. Filtrar | Console: `47 de 48` e `Sem CTD: 105`. |
| 3. Interpolar | Rode a função `interpola_transecto()` e depois `g_temp <- grade("temp")`. Abra `g_temp`: é uma grade regular (distância × profundidade). Para ver um perfil bruto, rode: `plot(temp ~ depth, data = ctd[ctd$station == 39, ], type = "l")` |
| 4–5. Desenhar | `geom_raster` pinta a grade; `geom_contour` traça a linha de 0 °C (ou 34,4). |

**Verifique:** em qual transecto a água atlântica (vermelha) chega mais perto da superfície? A água polar (azul, acima da linha preta) é mais espessa do lado da Groenlândia ou do lado do mar aberto?
**Experimente:** mude `PROF_MAX <- 500` para `200` e rode de novo.
**Commit:** `Passo 11: Figura 7 – cortes de temperatura e salinidade`

---

## Passo 12 · Qual camada de água a temperatura média representa?

**Script:** `analysis/cap1_descritivo/12_check_temperature_layer.R`

O `ARKV.csv` não diz sobre qual camada `temp_mean` foi calculada. O script calcula a temperatura média do CTD em várias camadas e compara cada uma com `temp_mean`.

**Observe:** no Console, a tabela com uma linha por camada. A menor `mean_abs_diff_C` indica a camada mais provável.
**Verifique:** qual camada vence? Ela coincide com a profundidade em que as fêmeas foram coletadas (80 m)?
**Commit:** `Passo 12: verificação da camada de temperatura`

---

## Passo 13 · Figura 8, cortes de nutrientes

**Script:** `analysis/cap1_descritivo/13_fig8_nutrient_sections.R`

Mesmo método da Figura 7, agora para nitrato e silicato nos 200 m superiores. Os círculos brancos marcam a nitraclina.

**Verifique:** onde a camada superficial está mais pobre em nitrato? Sob o gelo ou no mar aberto?
**Commit:** `Passo 13: Figura 8`

---

## Passo final · Das figuras às hipóteses

Leia `docs/methods.md` (descrição científica de cada script) e `docs/hypotheses.md` e compare com as respostas do seu diário. Para cada hipótese, anote:

1. qual figura sustenta a hipótese;
2. qual referência de `papers/README.md` sustenta a hipótese;
3. qual seria a hipótese nula.

**Commit:** `Passo final: hipóteses revisadas`

---

## Rastreabilidade: o que o `run_cap1.R` confere e registra

Ao rodar `analysis/cap1_descritivo/run_cap1.R`:

1. **Antes da análise**, o Console mostra `Arquivos de entrada conferidos com data/raw/MANIFEST.csv: 11 de 11`. Cada arquivo de dados é comparado com a sua "impressão digital" (MD5) registrada no manifesto.
2. **Depois da análise**, aparecem `output/cap1/lineage.csv` (cada figura e tabela, o script que a gerou e as entradas usadas) e `output/cap1/session_info.txt` (versões do R e dos pacotes).

Abra os dois arquivos no painel *Files* e localize, em `lineage.csv`, a linha da Figura 3: quais arquivos de entrada ela usa? Confira em `data/raw/MANIFEST.csv` de onde vem cada um.
**Commit:** `Registro de execução (linhagem e versões)`

---

## Capítulo 2b · Análises só com ARKV.csv

1. Digite no Console `source("analysis/cap2b_arkv/run_cap2b.R")`. Não depende de nenhum outro capítulo e leva menos de 1 minuto.
2. O Console mostra a conferência de `ARKV.csv` e os três passos: resumo das variáveis, cada variável contra a produção de ovos e o modelo com as três juntas.
3. Abra `output/cap2b/figures/fig_c2b_02_cada_variavel.png`: qual variável, sozinha, acompanha melhor a produção de ovos? Depois abra `fig_c2b_03_modelo_conjunto.png`: o gelo ainda tem efeito quando a temperatura entra no modelo?
4. A explicação de cada análise (o que, por quê, como, objetivo e resultado) está em `capitulo2-b_ARKV_estatistica.md`.

**Commit:** `Capítulo 2b: análises só com ARKV.csv`

---

## Capítulo 3b · Relatório da planilha

1. Com o Capítulo 2b já rodado, digite no Console `source("analysis/cap3b_relatorio_arkv/run_cap3b.R")`.
2. Abra `output/cap3b/figures/fig_c3b_01_estacoes.png`: em quais transectos aparecem as estações sem desova (marcadas com x)?
3. Abra `output/cap3b/tables/table_c3b_04_sintese.csv`: cada linha é uma conclusão do relatório com o teste que a sustenta.
4. O texto completo está em `Relatório_ARKV.md`.

**Commit:** `Capítulo 3b: relatório da planilha ARKV.csv`

---

## Capítulo 2a · Análises estatísticas com todas as fontes

1. Com o Capítulo 1 já rodado, abra `analysis/cap2a_estatistica/run_cap2a.R` e clique em *Source*. Leva alguns minutos (bootstraps de 9999 réplicas); para só testar o código, rode antes no Console `Sys.setenv(GREENLAND_NBOOT = 199)`.
2. O Console mostra a conferência dos dados brutos, dos dados da literatura e dos produtos do Capítulo 1, depois os passos 00 a 10 e, no fim, `Suplemento montado em supplement com … arquivos conferidos por MD5`.
3. Abra `supplement/INDEX.csv`: cada tabela tem um identificador (S01, S02…), o script que a gerou e o MD5. Escolha uma linha e confira o MD5 no Console: `tools::md5sum("supplement/tables/cap2a/table_c2a_05_saturacao.csv")`.
4. Os métodos e a leitura de cada tabela estão em `capitulo2-a_estatistica.md`.

**Commit:** `Capítulo 2a: análises e material suplementar`

---

## Quando algo dá errado

| Mensagem | Causa provável | Solução |
|---|---|---|
| `cannot open file 'data/raw/ARKV.csv'` | projeto não foi aberto pelo `.Rproj` | feche e abra `greenland.Rproj` |
| `object 'arkv' not found` | um bloco anterior não foi executado | rode o script desde o início |
| `cannot open file 'data/processed/…'` | passo anterior não foi executado | rode os passos em ordem (ou `run_cap1.R`) |
| `there is no package called …` | pacote ausente | `install.packages("nome")` no Console |
| `MD5 de … difere do registrado` (passo 11) | uma tabela foi editada depois da execução | rode de novo o capítulo que a gera |
| `Arquivo(s) de entrada ausente(s) ou diferente(s) do registrado` | um arquivo de `data/raw/` foi alterado, movido ou apagado | restaure o original com `git checkout -- data/raw/` ou, se a mudança for intencional, atualize `data/raw/MANIFEST.csv` |
