# -*- coding: utf-8 -*-
"""
Leitura das Figuras 6c, 6d e 7c de Hirche et al. (1991, J. Mar. Syst. 2: 477-494).

Rodado uma vez, em 17/12/2026, para gerar:
  ../hirche1991_fig6_estagios.csv
  ../hirche1991_fig7c_glacialis.csv
Não faz parte da análise em R; fica aqui só para registrar como os números saíram.

Como foi feito:
  1. As páginas 487 (Fig. 6) e 488 (Fig. 7) do PDF foram renderizadas a 300 dpi
     (pdftoppm -r 300 -f 11 -l 12).
  2. Cada painel foi recortado. As marcas do eixo y deram a escala em pixels:
       Fig. 6c: 0 -> linha 571, 80 -> linha 35   (6,7 px por indivíduo m-3)
       Fig. 6d: 0 -> linha 536,5, 800 -> linha 50,5 (0,61 px por indivíduo m-3)
       Fig. 7c: 0 -> linha 635, 2,0 -> linha 82,5 (276 px por unidade)
  3. Para cada coluna de pixels, a altura da barra é a primeira linha escura
     (cinza < 128) acima da base; a altura de cada barra é a mediana das colunas.
     Barras vizinhas de mesma altura (CV e CIV nas estações 108 e 101) foram lidas juntas.
  4. Áreas com título e legenda foram excluídas da busca.
Precisão: cerca de ±1 indivíduo m-3 na Fig. 6c, ±3 na Fig. 6d e ±0,02 na Fig. 7c.
Na Fig. 6d, as estações 111 e 107 têm uma barra visível menor que 10; as demais
estações de 107 a 114 não mostram barra (registradas como 0).
Na Fig. 7c, só as barras hachuradas de C. glacialis (estações 113 e 107) são novas;
as barras de C. finmarchicus já estavam em ../hirche1991_fig7c_leitura.csv.
O texto do artigo diz que só quatro experimentos foram feitos com C. glacialis;
a figura mostra duas barras. Estação sem barra não significa produção zero.

Uso: python3 digitaliza_hirche1991_fig6_fig7c.py <png> <y0_px> <yv_px> <valor_yv> <x_ini> <x_fim> <y_topo> <y_base>
"""
import sys
import numpy as np
from PIL import Image


def alturas(png, y0, yv, valor, x_ini, x_fim, y_topo, y_base, limiar=128):
    a = np.array(Image.open(png).convert("L"))
    escala = valor / (y0 - yv)
    topos = []
    for x in range(x_ini, x_fim):
        escuros = np.where(a[y_topo:y_base, x] < limiar)[0]
        topos.append(y_topo + escuros[0] if len(escuros) else None)
    barras, atual = [], []
    for i, t in enumerate(topos):
        if t is None or t >= y_base - 2 or (atual and abs(t - atual[-1][1]) > 3):
            if len(atual) >= 5:
                barras.append(atual)
            atual = [] if t is None or t >= y_base - 2 else [(x_ini + i, t)]
            continue
        atual.append((x_ini + i, t))
    if len(atual) >= 5:
        barras.append(atual)
    for b in barras:
        t = np.median([p[1] for p in b])
        print(b[0][0], b[-1][0], round((y0 - t) * escala, 2))


if __name__ == "__main__":
    png = sys.argv[1]
    nums = [float(v) for v in sys.argv[2:5]] + [int(v) for v in sys.argv[5:9]]
    alturas(png, *nums)
