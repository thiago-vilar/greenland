# Dados originais (`data/raw/`)

Arquivos de entrada do estudo. Nenhum deles é editado pelos scripts; todos os produtos derivados são gravados em `data/processed/` e `output/`.

**`MANIFEST.csv`** registra, para cada arquivo: origem, DOI ou URL, licença, data e forma de obtenção, scripts que o usam e a impressão digital (MD5). O `analysis/run_all.R` confere esses MD5 antes de cada execução. Não edite estes arquivos à mão; ver `docs/data_provenance.md`, seção 5.

## Planilhas fornecidas

O conjunto de dados original foi entregue com quatro planilhas. Apenas `ARKV.csv` é usada nesta fase do estudo. As outras três são mantidas aqui para preservar o conjunto completo, tal como foi recebido.

| Arquivo | Dimensões | Colunas | Conteúdo | Uso |
|---|---|---|---|---|
| `ARKV.csv` | 48 linhas × 6 colunas | `Transect`, `Station`, `eggs fem day`, `ice cover`, `chl int`, `Tmean` | Produção de ovos de *Calanus finmarchicus* e variáveis ambientais em 48 estações da expedição ARK V/2 (RV *Polarstern*, junho de 1988) | **utilizada** (passos 01 a 10) |
| `camaroes.csv` | 37 linhas × 3 colunas | `CC`, `CT`, `Peso` | Medidas morfométricas de camarões: provavelmente comprimento do cefalotórax (`CC`), comprimento total (`CT`) e peso. Separador `;`. Em 14 valores de `CT`, o separador decimal é a vírgula e há um asterisco (por exemplo, `10,2*`); o significado do asterisco não é informado. | não utilizada |
| `d3.csv` | 100 linhas × 2 colunas | `x`, `y3` | Série de 100 valores: `x` é um índice de 1 a 100, e `y3` é uma variável numérica sem unidade informada. | não utilizada |
| `larvas.csv` | 30 linhas × 5 colunas | `Tocantins`, `Melgaco`, `Ourem`, `Irituia`, `Guama` | Valores numéricos inteiros (de 218 a 289) para cinco rios ou localidades do Pará; a variável medida e a unidade não são informadas. | não utilizada |

As três planilhas não utilizadas não têm relação identificada com a expedição ARK V/2: não contêm números de estação, coordenadas nem datas.

## Outros dados de entrada

| Pasta | Conteúdo | Fonte |
|---|---|---|
| `pangaea/` | posições das estações e perfis CTD (Fahrbach 2010); rota do navio (Miller 2015); registro de coleta de nutrientes (Kattner et al. 2016) | PANGAEA |
| `cruise_report/` | posição de início da estação 105, usada como conferência | Spindler (1989), Anexo A.2 |

### Arquivo em espera: nutrientes

`pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab` contém nitrato, nitrito, amônio, silicato e fosfato por profundidade, nas 48 estações do estudo. Nesta fase, **apenas o cabeçalho do arquivo é usado**, para posicionar a estação 105 e conferir as posições das demais (script `02_station_coordinates.R`). Os valores de nutrientes estão arquivados em espera e não entram em nenhuma análise ou figura.
| `basemap/` | batimetria e geleiras recortadas para a área de estudo | ETOPO 2022; Natural Earth |

Referências completas em [`papers/README.md`](../../papers/README.md).
