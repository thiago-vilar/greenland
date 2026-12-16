# Proveniência dos dados: da fonte ao resultado

Este documento descreve, para cada resultado do estudo, de onde vieram os dados e por qual caminho chegaram até ele. A cadeia tem três elos, cada um com um registro verificável:

| Elo | Registro | O que garante |
|---|---|---|
| **Fonte → dado bruto** | `data/raw/MANIFEST.csv` | origem, DOI, licença, data e forma de obtenção, e a impressão digital (MD5) de cada arquivo de entrada |
| **Literatura → dado** | `data/external/literatura/MANIFEST.csv` | DOI, página e forma de conferência de cada valor tirado de artigos (Capítulo 2a) |
| **Dado bruto → produto** | scripts de `analysis/`, `output/cap1/lineage.csv` e `output/cap2a/lineage.csv` | qual script gerou cada tabela e figura, a partir de quais entradas, com o MD5 do produto |
| **Ambiente de execução** | `output/cap1/session_info.txt` e `output/cap2a/session_info.txt` | versões do R, dos pacotes e das bibliotecas espaciais usadas na execução |
| **Auditoria** | `supplement/INDEX.csv` | cópia de todas as tabelas, dados e registros acima, cada uma com identificador e MD5 conferido |

`analysis/cap1_descritivo/run_cap1.R` confere o primeiro elo antes de começar: se qualquer arquivo de `data/raw/` diferir do registrado (MD5), a execução para. Ao terminar, grava os registros do segundo e do terceiro elos. O arquivo `.gitattributes` impede que o Git altere os bytes dos dados de entrada (por exemplo, ao converter quebras de linha no Windows), de modo que os MD5 permanecem válidos em qualquer cópia do repositório.

## 1. Fluxo dos dados

```mermaid
flowchart LR
  subgraph FONTES["Fontes"]
    S1["Experimentos ARK V/2<br/>(Spindler 1989, §3.3.5.3)"]
    S2["PANGAEA 742613<br/>CTD (Fahrbach 2010)"]
    S3["PANGAEA 867129<br/>nutrientes (Kattner et al. 2016)"]
    S4["PANGAEA 855904<br/>rota (Miller 2015)"]
    S5["Spindler 1989<br/>Anexo A.2, p. 181–185"]
    S6["ggOceanMapsLargeData<br/>ETOPO 2022 / Natural Earth"]
  end
  subgraph RAW["data/raw/ (MANIFEST.csv)"]
    R1[ARKV.csv]
    R2[Fahrbach_2010_...tab]
    R3[Kattner_2016_...tab]
    R4[Miller_2015_...tab]
    R5[stations_Spindler1989_annexA2.csv]
    R6[basemap/*.gpkg]
  end
  S1 --> R1
  S2 --> R2
  S3 --> R3
  S4 --> R4
  S5 -- transcrição --> R5
  S6 -- "00_prepare_basemap.R" --> R6
  R1 -- 01 --> P1[arkv_clean.csv]
  P1 -- 02 --> P2[arkv_with_coordinates.csv]
  R5 -- "02 (posições)" --> P2
  R2 -- "02 (conferência)" --> T4[Tabela 4]
  R3 -- "02 (conferência)" --> T4
  R5 -- 02 --> T4
  R4 -- 02 --> P3[cruise_track.csv]
  R3 -- 03 --> P5[nutrients_0_80m.csv]
  P2 -- 03 --> P5
  P5 -- "07, 08, 10" --> F
  R2 -- 04 --> P6[salinity_0_80m.csv]
  P2 -- 04 --> P6
  P6 -- "07, 08, 10" --> F
  P5 -- 13 --> F8[Figura 8]
  P2 -- "05–10" --> F[Figuras 1–6]
  P3 -- 05 --> F
  R6 -- "05, 07" --> F
  R2 -- 11 --> P4[ctd_profiles_study_stations.csv]
  P4 -- 11 --> F7[Figura 7]
  P4 -- 12 --> T3[Tabela 3]
  P1 -- 12 --> T3
  P1 -- 01 --> T12[Tabelas 1–2]
  subgraph LIT["data/external/literatura/"]
    L1[Hirche 1991 Tab. 2 e Fig. 7c]
    L2[constantes_literatura.csv]
  end
  P2 -- "cap2a 00" --> A[tabela_analise.csv]
  P4 -- "cap2a 00" --> A
  P5 -- "cap2a 00" --> A
  L1 -- "cap2a 00, 01" --> A
  L2 -- "cap2a 00" --> A
  A -- "cap2a 01–10" --> C2[Tabelas e figuras do Capítulo 2a]
  R1 -- "cap2b 01–03" --> C2B[Tabelas e figuras do Capítulo 2b]
  R1 -- "cap3b 01–02" --> C3B[Relatório_ARKV: tabelas e figuras do Capítulo 3b]
  C2B -- "cap3b 02" --> C3B
  C2 -- "cap2a 11" --> SUP[supplement/]
  T12 -- "cap2a 11" --> SUP
```

## 2. Entradas (`data/raw/`)

Resumo de `data/raw/MANIFEST.csv`; o manifesto completo inclui o MD5 e o tamanho de cada arquivo.

| Arquivo | Origem | Obtenção | Licença | Usado por |
|---|---|---|---|---|
| `ARKV.csv` | experimentos de produção de ovos da ARK V/2 (Spindler 1989, §3.3.5.3; grupo de H.-J. Hirche); os valores de T4 coincidem com a Fig. 7c de Hirche et al. (1991) dividida por 0,23 µg C por ovo (ver `data/raw/README.md`, Origem do `ARKV.csv`). **Não publicado como conjunto de dados com DOI** | entregue por H.-J. Hirche ao orientador (comunicação pessoal), repassada em 2026-12-08 | dados não publicados; **redistribuição a autorizar pelo autor** | 01, 02, 04–10 |
| `pangaea/Fahrbach_2010_…` | PANGAEA, doi:10.1594/PANGAEA.742613 | download em 2026-12-09, sem edição | CC-BY 3.0 | 02 (conferência de posições), 09, 10 |
| `pangaea/Kattner_2016_…` | PANGAEA, doi:10.1594/PANGAEA.867129 | download em 2026-12-09, sem edição (renomeado) | CC-BY 3.0 | 02 (conferência de posições), 11, 12 |
| `pangaea/Miller_2015_…` | PANGAEA, doi:10.1594/PANGAEA.855904 | download em 2026-12-09, sem edição | CC-BY 3.0 | 02, 03 |
| `cruise_report/stations_Spindler1989_annexA2.csv` | Spindler (1989), Anexo A.2, p. 181–185 (48 estações: início e fim) | **transcrição manual** em 2026-12-10, a partir das imagens das páginas (PDF do AWI, p. 183–187); conferida com a Tab. 9 do mesmo relatório | fato extraído de documento aberto | 02 (posições) |
| `basemap/*.gpkg` | ggOceanMapsLargeData (`dd_bathy.rda`, `dd_glacier.rda`; MD5 registrados no script 00) | gerado por `analysis/cap1_descritivo/00_prepare_basemap.R`; a reconstrução a partir da fonte reproduz a geometria de forma idêntica | domínio público | 03, 05 |

A linha de costa vem do pacote R `rnaturalearthdata` (Natural Earth, domínio público); a versão fica registrada em `output/cap1/session_info.txt`.

## 2.1 Dados da literatura (`data/external/literatura/`)

Valores tirados de artigos, usados no Capítulo 2a. Cada arquivo tem fonte, DOI, página e forma de conferência em `data/external/literatura/MANIFEST.csv`; o `run_cap2a.R` confere os MD5 antes de rodar.

| Arquivo | Origem | Forma de obtenção |
|---|---|---|
| `hirche1991_tabela2_ARKV2.csv` | Hirche et al. (1991), Tabela 2 (p. 484): biomassa, pastejo e produção primária em T4 | transcrição, conferida linha a linha na imagem da página |
| `hirche1991_fig7c_leitura.csv` | Hirche et al. (1991), Figura 7c (p. 488): produção de ovos e clorofila em T4 | leitura em pixels da página renderizada a 400 dpi (precisão de cerca de ±0,03 e ±1 mg m⁻²) |
| `constantes_literatura.csv` | 8 constantes (critério de Água Polar, inclinação fisiológica da temperatura, carbono do ovo e outras) | lidas no texto, com página |

## 2.2 Material suplementar (`supplement/`)

Gerado pelo último passo do Capítulo 2a (`11_supplement.R`; refeito também por `run_cap2b.R` e `run_cap3b.R`). Reúne cópias de todas as tabelas CSV dos capítulos, dos dados brutos, processados e da literatura, dos manifestos, das linhagens e das versões do R. Cada cópia é conferida pelo MD5 registrado antes de ser gravada, e `supplement/INDEX.csv` dá para cada arquivo um identificador (S, D ou P), a descrição, o caminho original, o script ou a fonte que o produziu, as entradas e o MD5.

## 3. Passos que envolvem decisão ou intervenção manual

| Passo | O que foi feito | Onde está registrado |
|---|---|---|
| Associação estação ↔ coordenadas | os números de estação do `ARKV.csv` (39–114) foram tomados como a numeração do navio (PS13/039–114) | `02_station_coordinates.R`; a correspondência é confirmada pela coincidência de datas e transectos com Spindler (1989) e Hirche et al. (1991) |
| Fonte das posições | início de cada estação no relatório (Spindler 1989, Anexo A.2), para as 48 estações; data/hora e profundidade também do início | `02_station_coordinates.R`; `cruise_report/stations_Spindler1989_annexA2.csv` |
| Transcrição do Anexo A.2 | feita à mão a partir das imagens das páginas, que não têm camada de texto; conferida com a Tab. 9 do relatório (texto extraível; 41 das 48 estações) | `cruise_report/stations_Spindler1989_annexA2.csv` (coluna `printed_page`) |
| Conferência com o PANGAEA | as 47 estações presentes nos arquivos de CTD e de nutrientes devem ser idênticas entre si; a distância entre relatório e PANGAEA é calculada para as 48 (mediana 0,9 km; máximo 7,2 km, estação 110); o script para acima de 10 km | `02_station_coordinates.R`; `output/cap1/tables/table4_position_check.csv` |
| Médias de nutrientes de 0–80 m e nitraclina | interpolação linear e regra do trapézio; nitraclina = 1 µmol L⁻¹ acima do valor da garrafa mais rasa | `03_nutrients_by_station.R`; `docs/methods.md`, seção 11 |
| Salinidade de 0–80 m e de superfície | média simples das medições de CTD de 0–80 m (igual a `s80` do Capítulo 2a); superfície = medição mais rasa (4,9–9,9 m) | `04_salinity_by_station.R`; `docs/methods.md`, seção 13 |
| Recorte do mapa-base | caixa 34 °W–24 °E, 67–83 °N; simplificação Douglas-Peucker, tolerância de 800 m | `00_prepare_basemap.R` |
| Interpolação dos cortes T–S e de nutrientes | linear, grade de 2 km × 5 m, sem extrapolação lateral | `11_fig7_ts_sections.R`, `13_fig8_nutrient_sections.R`; `docs/methods.md` |

## 4. Pendências de proveniência

| Pendência | Ação necessária | Responsável |
|---|---|---|
| Condições de uso de `ARKV.csv` | origem conhecida (H.-J. Hirche, via orientador); T4 conferido com Hirche et al. (1991), T1–T3 sem publicação por estação. Obter do autor, via orientador, a autorização para redistribuir a tabela e a forma de citação | autor do repositório e orientador |
| Identificador permanente (DOI) | arquivar uma versão (*release*) do repositório no Zenodo | autor do repositório |

## 4.1 Divergências conhecidas entre as fontes

Registradas para conhecimento. As posições adotadas vêm do relatório; a única correção aplicada aos valores transcritos é a profundidade da estação 108.

| Estação | Divergência | Situação |
|---|---|---|
| 107 | o relatório dá 79°01,2′N, 01°18,4′W (Anexo A.2) e 79°01,3′N, 01°19,1′W (Tab. 9); o PANGAEA dá 78,987 °N, 1,11 °W, a 5,6 km, fora do trecho percorrido na estação | as duas tabelas do relatório concordam entre si; adotada a posição do relatório |
| 43 | o PANGAEA registra 10/06/1988 18:00; pelo relatório, a estação foi de 09/06 23:48 a 10/06 02:01 | posição concordante; horário do PANGAEA tratado como incorreto; adotado o do relatório |
| 105 | o relatório lista um lance de CTD (Tab. 9, CTD 063, até 500 m), mas o perfil não está no PANGAEA 742613; Hirche et al. (1991) também informam ausência de dados de CTD nessa estação | perfil indisponível; Figura 7 sem dados na 105 |
| 108 | profundidade de 3987 m no início e 2567 m no fim (relatório); 2681 m no PANGAEA; vizinhas 2741 m (107) e 2250 m (109) | o valor do início é incompatível com todos os demais; **única correção aplicada**: usa-se a profundidade do fim da estação (2567 m), no script 02 |

## 5. Como atualizar a cadeia

- **Novo arquivo de entrada:** colocar em `data/raw/`, acrescentar uma linha em `data/raw/MANIFEST.csv` (origem, DOI, licença, data, MD5 com `tools::md5sum()`) e citar o script que o usa.
- **Novo produto:** acrescentar uma linha em `LINEAGE`, em `R/provenance.R` (Capítulo 1), em `LINEAGE_CAP2A`, em `analysis/cap2a_estatistica/lineage_cap2a.R` (Capítulo 2a), ou em `LINEAGE_CAP2B`, em `analysis/cap2b_arkv/run_cap2b.R` (Capítulo 2b). Uma tabela nova entra no suplemento automaticamente; dê a ela uma descrição em `DESC`, no `11_supplement.R`.
- **Arquivo de entrada alterado:** nunca editar à mão; obter a nova versão da fonte, atualizar o MD5 no manifesto e registrar a mudança na mensagem do commit.
