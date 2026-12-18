# Dados de 1987 (RV Polarstern, ARK IV/1) para a validação externa do Capítulo 2a

Fonte: Hirche, H.-J. (ed.) (1988). *Data report of RV "Polarstern" cruise ARK IV/1, 1987 to the Arctic and Polar Fronts.* Berichte zur Polarforschung 44. https://doi.org/10.2312/BzP_0044_1988

O próprio relatório diz que os dados "são propriedade dos autores e não podem ser citados sem referência prévia ao autor". Antes de publicar qualquer resultado com eles, consultar H.-J. Hirche.

## Arquivos

| Arquivo | O que é | Como foi obtido |
|---|---|---|
| `hirche1988_egg_production.csv` | Produção de ovos de *Calanus finmarchicus* (ovos fêmea⁻¹ dia⁻¹), 75 estações | Digitado da tabela da p. 222 (H.-J. Hirche & R.N. Bohrer). Conferido contra a imagem da página e contra uma OCR independente (as três divergências da OCR eram erros dela) |
| `hirche1988_stations.csv` | Data, hora de início e posição (graus e minutos) das 75 estações | Digitado da lista de estações (p. 6–21), página por página contra a imagem |
| `hirche1988_ctd_ocr.csv` | Perfis de CTD de 0 a 500 dbar: pressão, temperatura, temperatura potencial, condutividade, salinidade (PSS-78) e sigma-t | OCR (Tesseract 5, 300 dpi) das tabelas das p. 25–108, com conferência automática linha a linha (abaixo) |
| `hirche1988_ctd_ocr_rejeitadas.csv` | As 70 linhas da OCR que falharam na conferência | Ficam fora da análise; a maioria está abaixo de 200 dbar |
| `transcricao/parse_ctd.py` | Programa que leu a OCR e fez a conferência | Rodado uma vez na transcrição; não faz parte da análise em R e não precisa ser rodado de novo |

## Conferência das linhas do CTD

Cada linha impressa traz seis números que dependem uns dos outros. Uma linha só foi aceita se passou em duas conferências:

1. o sigma-t recalculado da salinidade e da temperatura (equação de estado EOS-80, pressão 0) difere do impresso em no máximo 0,006 kg m⁻³;
2. a temperatura potencial difere da temperatura em no máximo 0,05 °C (até 500 dbar a diferença real é menor que 0,03 °C).

Um erro de OCR na salinidade ou na temperatura quebra a primeira conferência, e um sinal de menos perdido quebra uma das duas. Foram aceitas 4.737 linhas de 81 estações e rejeitadas 70. A página da estação 132 foi conferida inteira contra a imagem, sem nenhuma divergência.

## Cuidados no uso

- A pressão em dbar é tratada como profundidade em metros (a diferença é menor que 1% até 500 m).
- Em 1987, o CTD registrou a cada 2 dbar até 50 dbar, a cada 4 dbar até 100 dbar e a cada 20 dbar até 500 dbar (p. 24). Por isso as médias de camada do passo 10 interpolam o perfil numa grade regular antes de calcular a média.
- O CTD da estação 065 começa em 32 dbar e o da 072 em 22 dbar, então essas duas ficam sem a média de 0–80 m.
- No cabeçalho da lista de estações, a longitude troca de "E" para "W" a partir da estação 115. Dentro da caixa oeste, as estações a leste de Greenwich trazem "E" escrito ao lado. Nas estações 141 e 151, o hemisfério ou a longitude de início foram deduzidos do mapa da p. 23 ou da posição do fim da estação (coluna `note`).
- A clorofila de 1987 só existe como gráficos de fluorescência (p. 189–218), por isso a validação usa modelos sem clorofila.
- O cruzeiro foi de 18 de maio a 4 de junho de 1987, mais cedo na estação que a ARK V/2 (9 de junho a 29 de junho de 1988).
