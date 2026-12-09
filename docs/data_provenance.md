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
    S5["Spindler 1989<br/>Anexo A.2, p. 185"]
    S6["ggOceanMapsLargeData<br/>ETOPO 2022 / Natural Earth"]
  end
  subgraph RAW["data/raw/ (MANIFEST.csv)"]
    R1[ARKV.csv]
    R2[Fahrbach_2010_...tab]
    R3[Kattner_2016_...tab]
    R4[Miller_2015_...tab]
    R5[station105_...csv]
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
  R2 -- 02 --> P2
  R3 -- "02 (só posições)" --> P2
  R5 -- "02 (conferência)" --> P2
  R4 -- 02 --> P3[cruise_track.csv]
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
| `pangaea/Fahrbach_2010_…` | PANGAEA, doi:10.1594/PANGAEA.742613 | download em 2026-12-09, sem edição | CC-BY 3.0 | 02, 09, 10 |
| `pangaea/Kattner_2016_…` | PANGAEA, doi:10.1594/PANGAEA.867129 | download em 2026-12-09, sem edição (renomeado) | CC-BY 3.0 | 02 (só o cabeçalho: posições) |
| `pangaea/Miller_2015_…` | PANGAEA, doi:10.1594/PANGAEA.855904 | download em 2026-12-09, sem edição | CC-BY 3.0 | 02, 03 |
| `cruise_report/station105_…` | Spindler (1989), Anexo A.2, p. 185 | **transcrição manual** em 2026-12-09 | fato extraído de documento aberto | 02 (conferência) |
| `basemap/*.gpkg` | ggOceanMapsLargeData (`dd_bathy.rda`, `dd_glacier.rda`; MD5 registrados no script 00) | gerado por `analysis/00_prepare_basemap.R`; a reconstrução a partir da fonte reproduz a geometria de forma idêntica | domínio público | 03, 05 |
| `camaroes.csv`, `d3.csv`, `larvas.csv` | não documentada | recebidos com `ARKV.csv` em 2026-12-08 | **a confirmar** | não usados |

A linha de costa vem do pacote R `rnaturalearthdata` (Natural Earth, domínio público); a versão fica registrada em `output/session_info.txt`.

## 3. Passos que envolvem decisão ou intervenção manual

| Passo | O que foi feito | Onde está registrado |
|---|---|---|
| Associação estação ↔ coordenadas | os números de estação do `ARKV.csv` (39–114) foram tomados como a numeração do navio (PS13/039–114) | `02_station_coordinates.R`; a correspondência é confirmada pela coincidência de datas e transectos com Spindler (1989) e Hirche et al. (1991) |
| Posição da estação 105 | sem perfil CTD; posição do registro de nutrientes do PANGAEA (posição de fim da estação), conferida com a posição de início do relatório (diferença calculada e impressa pelo script) | `02_station_coordinates.R`; `cruise_report/station105_…` |
| Conferência cruzada de posições | as 47 estações presentes nos arquivos de CTD e de nutrientes devem ter posição, data/hora e profundidade idênticas; caso contrário, o script para | `02_station_coordinates.R` |
| Recorte do mapa-base | caixa 34 °W–24 °E, 67–83 °N; simplificação Douglas-Peucker, tolerância de 800 m | `00_prepare_basemap.R` |
| Interpolação dos cortes T–S | linear, grade de 2 km × 5 m, sem extrapolação | `09_fig7_ts_sections.R`; `docs/methods.md` |

## 4. Pendências de proveniência

| Pendência | Ação necessária | Responsável |
|---|---|---|
| Fonte primária e condições de uso de `ARKV.csv` | confirmar com o docente: quem compilou os dados, a partir de qual documento ou base, e se podem ser redistribuídos publicamente | autor do repositório |
| Origem de `camaroes.csv`, `d3.csv`, `larvas.csv` | mesma consulta | autor do repositório |
| Identificador permanente (DOI) | arquivar uma versão (*release*) do repositório no Zenodo | autor do repositório |

## 5. Como atualizar a cadeia

- **Novo arquivo de entrada:** colocar em `data/raw/`, acrescentar uma linha em `data/raw/MANIFEST.csv` (origem, DOI, licença, data, MD5 com `tools::md5sum()`) e citar o script que o usa.
- **Novo produto:** acrescentar uma linha em `LINEAGE`, em `R/provenance.R` (produto, script, entradas).
- **Arquivo de entrada alterado:** nunca editar à mão; obter a nova versão da fonte, atualizar o MD5 no manifesto e registrar a mudança na mensagem do commit.
