# Proveniência dos dados: da fonte ao resultado

Este documento descreve, para cada resultado do estudo, de onde vieram os dados e por qual caminho chegaram até ele. A cadeia tem três elos, cada um com um registro verificável:

| Elo | Registro | O que garante |
|---|---|---|
| **Fonte → dado bruto** | `data/raw/MANIFEST.csv` | origem, DOI, licença, data e forma de obtenção, e a impressão digital (MD5) de cada arquivo de entrada |
| **Dado bruto → produto** | scripts de `analysis/` e `output/lineage.csv` | qual script gerou cada tabela e figura, a partir de quais entradas, com o MD5 do produto |
| **Ambiente de execução** | `output/session_info.txt` | versões do R, dos pacotes e das bibliotecas espaciais usadas na execução |

`analysis/run_all.R` confere o primeiro elo antes de começar: se qualquer arquivo de `data/raw/` diferir do registrado (MD5), a execução para. Ao terminar, grava os registros do segundo e do terceiro elos. O arquivo `.gitattributes` impede que o Git altere os bytes dos dados de entrada (por exemplo, ao converter quebras de linha no Windows), de modo que os MD5 permanecem válidos em qualquer cópia do repositório.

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
  R3 -- 11 --> P5[nutrients_0_80m.csv]
  P2 -- 11 --> P5
  P5 -- "05, 06, 08" --> F
  P5 -- 12 --> F8[Figura 8]
  P2 -- "03–08" --> F[Figuras 1–6]
  P3 -- 03 --> F
  R6 -- "03, 05" --> F
  R2 -- 09 --> P4[ctd_profiles_study_stations.csv]
  P4 -- 09 --> F7[Figura 7]
  P4 -- 10 --> T3[Tabela 3]
  P1 -- 10 --> T3
  P1 -- 01 --> T12[Tabelas 1–2]
```

## 2. Entradas (`data/raw/`)

Resumo de `data/raw/MANIFEST.csv`; o manifesto completo inclui o MD5 e o tamanho de cada arquivo.

| Arquivo | Origem | Obtenção | Licença | Usado por |
|---|---|---|---|---|
| `ARKV.csv` | experimentos de produção de ovos da ARK V/2 (Spindler 1989, §3.3.5.3; grupo de H.-J. Hirche); subconjunto T4 analisado por Hirche et al. (1991). **Não publicado como conjunto de dados com DOI** | recebido do docente da disciplina em 2026-12-08 | **a confirmar** | 01, 02, 04–10 |
| `pangaea/Fahrbach_2010_…` | PANGAEA, doi:10.1594/PANGAEA.742613 | download em 2026-12-09, sem edição | CC-BY 3.0 | 02 (conferência de posições), 09, 10 |
| `pangaea/Kattner_2016_…` | PANGAEA, doi:10.1594/PANGAEA.867129 | download em 2026-12-09, sem edição (renomeado) | CC-BY 3.0 | 02 (conferência de posições), 11, 12 |
| `pangaea/Miller_2015_…` | PANGAEA, doi:10.1594/PANGAEA.855904 | download em 2026-12-09, sem edição | CC-BY 3.0 | 02, 03 |
| `cruise_report/stations_Spindler1989_annexA2.csv` | Spindler (1989), Anexo A.2, p. 181–185 (48 estações: início e fim) | **transcrição manual** em 2026-12-10, a partir das imagens das páginas (PDF do AWI, p. 183–187); conferida com a Tab. 9 do mesmo relatório | fato extraído de documento aberto | 02 (posições) |
| `basemap/*.gpkg` | ggOceanMapsLargeData (`dd_bathy.rda`, `dd_glacier.rda`; MD5 registrados no script 00) | gerado por `analysis/00_prepare_basemap.R`; a reconstrução a partir da fonte reproduz a geometria de forma idêntica | domínio público | 03, 05 |

A linha de costa vem do pacote R `rnaturalearthdata` (Natural Earth, domínio público); a versão fica registrada em `output/session_info.txt`.

## 3. Passos que envolvem decisão ou intervenção manual

| Passo | O que foi feito | Onde está registrado |
|---|---|---|
| Associação estação ↔ coordenadas | os números de estação do `ARKV.csv` (39–114) foram tomados como a numeração do navio (PS13/039–114) | `02_station_coordinates.R`; a correspondência é confirmada pela coincidência de datas e transectos com Spindler (1989) e Hirche et al. (1991) |
| Fonte das posições | início de cada estação no relatório (Spindler 1989, Anexo A.2), para as 48 estações; data/hora e profundidade também do início | `02_station_coordinates.R`; `cruise_report/stations_Spindler1989_annexA2.csv` |
| Transcrição do Anexo A.2 | feita à mão a partir das imagens das páginas, que não têm camada de texto; conferida com a Tab. 9 do relatório (texto extraível; 41 das 48 estações) | `cruise_report/stations_Spindler1989_annexA2.csv` (coluna `printed_page`) |
| Conferência com o PANGAEA | as 47 estações presentes nos arquivos de CTD e de nutrientes devem ser idênticas entre si; a distância entre relatório e PANGAEA é calculada para as 48 (mediana 0,9 km; máximo 7,2 km, estação 110); o script para acima de 10 km | `02_station_coordinates.R`; `output/tables/table4_position_check.csv` |
| Médias de nutrientes de 0–80 m e nitraclina | interpolação linear e regra do trapézio; nitraclina = 1 µmol L⁻¹ acima do valor da garrafa mais rasa | `11_nutrients_by_station.R`; `docs/methods.md`, seção 11 |
| Recorte do mapa-base | caixa 34 °W–24 °E, 67–83 °N; simplificação Douglas-Peucker, tolerância de 800 m | `00_prepare_basemap.R` |
| Interpolação dos cortes T–S e de nutrientes | linear, grade de 2 km × 5 m, sem extrapolação lateral | `09_fig7_ts_sections.R`, `12_fig8_nutrient_sections.R`; `docs/methods.md` |

## 4. Pendências de proveniência

| Pendência | Ação necessária | Responsável |
|---|---|---|
| Fonte primária e condições de uso de `ARKV.csv` | confirmar com o docente: quem compilou os dados, a partir de qual documento ou base, e se podem ser redistribuídos publicamente | autor do repositório |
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
- **Novo produto:** acrescentar uma linha em `LINEAGE`, em `R/provenance.R` (produto, script, entradas).
- **Arquivo de entrada alterado:** nunca editar à mão; obter a nova versão da fonte, atualizar o MD5 no manifesto e registrar a mudança na mensagem do commit.
