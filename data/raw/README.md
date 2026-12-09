# Dados originais (`data/raw/`)

Arquivos de entrada do estudo. Nenhum deles é editado pelos scripts; todos os produtos derivados são gravados em `data/processed/` e `output/`.

**`MANIFEST.csv`** registra, para cada arquivo: origem, DOI ou URL, licença, data e forma de obtenção, scripts que o usam e a impressão digital (MD5). O `analysis/run_all.R` confere esses MD5 antes de cada execução. Não edite estes arquivos à mão; ver `docs/data_provenance.md`, seção 5.

## Dados biológicos

| Arquivo | Dimensões | Colunas | Conteúdo |
|---|---|---|---|
| `ARKV.csv` | 48 linhas × 6 colunas | `Transect`, `Station`, `eggs fem day`, `ice cover`, `chl int`, `Tmean` | Produção de ovos de *Calanus finmarchicus* e variáveis ambientais em 48 estações da expedição ARK V/2 (RV *Polarstern*, junho de 1988); usada nos passos 01 a 10 |

## Outros dados de entrada

| Pasta | Conteúdo | Fonte |
|---|---|---|
| `pangaea/` | posições das estações e perfis CTD (Fahrbach 2010); rota do navio (Miller 2015); registro de coleta de nutrientes (Kattner et al. 2016) | PANGAEA |
| `cruise_report/` | posição de início da estação 105, usada como conferência | Spindler (1989), Anexo A.2 |
| `basemap/` | batimetria e geleiras recortadas para a área de estudo | ETOPO 2022; Natural Earth |

### Arquivo em espera: nutrientes

`pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab` contém nitrato, nitrito, amônio, silicato e fosfato por profundidade, nas 48 estações do estudo. Nesta fase, **apenas o cabeçalho do arquivo é usado**, para posicionar a estação 105 e conferir as posições das demais (script `02_station_coordinates.R`). Os valores de nutrientes estão arquivados em espera e não entram em nenhuma análise ou figura.

Referências completas em [`papers/README.md`](../../papers/README.md).
