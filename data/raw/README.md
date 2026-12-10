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
| `cruise_report/` | `stations_Spindler1989_annexA2.csv`: início e fim das 48 estações (data, hora GMT, posição em graus e minutos, profundidade), transcritos à mão do Anexo A.2 (p. 181–185); fonte das posições usadas no estudo | Spindler (1989), Anexo A.2 |
| `pangaea/` | perfis CTD (Fahrbach 2010); rota do navio (Miller 2015); nutrientes em garrafas (Kattner et al. 2016); as posições dos dois primeiros arquivos de estação servem de conferência | PANGAEA |
| `basemap/` | batimetria e geleiras recortadas para a área de estudo | ETOPO 2022; Natural Earth |

### Nutrientes

`pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab` contém nitrato, nitrito, amônio, silicato e fosfato por profundidade, nas 48 estações do estudo. Nitrato, silicato e fosfato são **descritos** nesta fase: médias de 0–80 m e nitraclina (script `11_nutrients_by_station.R`) e cortes (Figura 8). Não entram como variável explicativa da produção de ovos. As posições do cabeçalho servem de conferência (script `02_station_coordinates.R`).

Referências completas em [`papers/README.md`](../../papers/README.md).
