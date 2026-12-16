# Dados originais (`data/raw/`)

Arquivos de entrada do estudo. Nenhum deles é editado pelos scripts; todos os produtos derivados são gravados em `data/processed/` e `output/`.

**`MANIFEST.csv`** registra, para cada arquivo: origem, DOI ou URL, licença, data e forma de obtenção, scripts que o usam e a impressão digital (MD5). O `analysis/cap1_descritivo/run_cap1.R` confere esses MD5 antes de cada execução. Não edite estes arquivos à mão; ver `docs/data_provenance.md`, seção 5.

## Dados biológicos

| Arquivo | Dimensões | Colunas | Conteúdo |
|---|---|---|---|
| `ARKV.csv` | 48 linhas × 6 colunas | `Transect`, `Station`, `eggs fem day`, `ice cover`, `chl int`, `Tmean` | Produção de ovos de *Calanus finmarchicus* e variáveis ambientais em 48 estações da expedição ARK V/2 (RV *Polarstern*, junho de 1988); usada nos passos 01 a 12 |

### Origem do `ARKV.csv`

A tabela foi entregue pelo próprio H.-J. Hirche (AWI), chefe do grupo que fez os experimentos, ao orientador deste trabalho, que a repassou em 8 dez. 2026 (comunicação pessoal). São dados não publicados como conjunto. A cadeia abaixo confere o conteúdo da tabela com os documentos da expedição e os artigos do grupo.

| Evidência | O que mostra |
|---|---|
| Spindler (1989), seção 3.3.5.3 | O grupo de H.-J. Hirche (AWI) mediu a produção de ovos de *C. finmarchicus* em 48 estações de 4 transectos, com 30 a 50 fêmeas incubadas por 24 h, de arrastos de rede bongo. É o mesmo número de estações e de transectos do `ARKV.csv`. |
| Hirche et al. (1991), Métodos (p. 478–480) | Protocolo: 30 a 60 fêmeas de arrastos bongo de 0–80 m, 24 h à temperatura ambiente, em geral duas réplicas, segundo Hirche & Bohrer (1987). Só o transecto T4 (estações 96–114, 25–29 jun.) é analisado. |
| Hirche et al. (1991), Figura 7c (p. 488) | Mostra a produção de ovos e a clorofila de T4 estação a estação. A produção do `ARKV.csv` é igual à barra da figura dividida por 0,23 µg C, o carbono de um ovo usado pelo grupo (Hirche 1990, p. 53): a razão fica entre 4,2 e 4,5 em todas as 11 estações com barra legível (média 4,35 = 1/0,23). Leitura e conferência em `data/external/literatura/hirche1991_fig7c_leitura.csv` e `output/cap2a/tables/table_c2a_01_conferencia_hirche1991.csv`. |
| Hirche et al. (1991), texto (p. 489) | A maior taxa de T4 equivale a 37% do máximo de laboratório de 24,4 ovos fêmea⁻¹ d⁻¹ (≈ 9,0); no `ARKV.csv` é 8,91 (estação 100). A média nas estações com desova é 15% do máximo (≈ 3,7); no `ARKV.csv`, 3,6. A primeira desova aparece na última estação com gelo (106). |
| Hirche (1990) | As fêmeas de Água Polar da ARK V/2 (11 jun. 1988) foram levadas ao laboratório e desovaram a 0 °C com alimento farto. |

**O que falta.**
- **T1, T2 e T3:** não há valores publicados estação a estação nem conjunto de dados com DOI (buscas na PANGAEA e no repositório EPIC do AWI em 10 dez. 2026). Hirche & Meyer (1990, ICES CM 1990/L:78), consultado, mostra a produção de ovos de várias campanhas do Mar da Groenlândia em função da distância ao gelo (Fig. 6), sem número de estação.
- **Gelo e camada da clorofila:** nenhuma fonte diz como a cobertura de gelo foi estimada nem em que camada a clorofila foi integrada; a clorofila da Figura 7c de Hirche et al. (1991) é 1,1 a 1,7 vez a do `ARKV.csv`.
- **Uso:** a redistribuição pública da tabela no repositório deve ser autorizada pelo autor dos dados (H.-J. Hirche), via orientador. Até lá, cite-a como dados não publicados de H.-J. Hirche (comunicação pessoal).

## Outros dados de entrada

| Pasta | Conteúdo | Fonte |
|---|---|---|
| `cruise_report/` | `stations_Spindler1989_annexA2.csv`: início e fim das 48 estações (data, hora GMT, posição em graus e minutos, profundidade), transcritos à mão do Anexo A.2 (p. 181–185); fonte das posições usadas no estudo | Spindler (1989), Anexo A.2 |
| `pangaea/` | perfis CTD (Fahrbach 2010); rota do navio (Miller 2015); nutrientes em garrafas (Kattner et al. 2016); as posições dos dois primeiros arquivos de estação servem de conferência | PANGAEA |
| `basemap/` | batimetria e geleiras recortadas para a área de estudo | ETOPO 2022; Natural Earth |

### Nutrientes

`pangaea/Kattner_2016_ARK-V2_nutrients_PANGAEA-867129.tab` contém nitrato, nitrito, amônio, silicato e fosfato por profundidade, nas 48 estações do estudo. Nitrato, silicato e fosfato são **descritos** nesta fase: médias de 0–80 m e nitraclina (script `03_nutrients_by_station.R`) e cortes (Figura 8). Não entram como variável explicativa da produção de ovos. As posições do cabeçalho servem de conferência (script `02_station_coordinates.R`).

Referências completas em [`papers/README.md`](../../papers/README.md).
