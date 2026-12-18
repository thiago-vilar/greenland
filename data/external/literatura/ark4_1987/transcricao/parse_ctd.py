"""Transcreve as tabelas de CTD de Hirche (1988, BzP 44, p. 24-108) a partir da OCR.

Cada linha tem 6 números: pressão, temperatura, temperatura potencial,
condutividade, salinidade e sigma-t. A linha é aceita só se passar em
duas conferências internas, que não dependem da OCR:
  1. sigma-t recalculado da salinidade e da temperatura (EOS-80, pressão 0)
     difere do impresso em no máximo 0,006;
  2. temperatura potencial difere da temperatura em no máximo 0,05 °C
     (até 500 dbar a diferença real é < 0,03 °C).
Linhas reprovadas vão para um arquivo à parte, para conferência manual.
"""
import csv, glob, re, sys

def rho_eos80_p0(S, T):
    # UNESCO (1981) densidade à pressão zero, kg m-3
    rw = (999.842594 + 6.793952e-2*T - 9.095290e-3*T**2 + 1.001685e-4*T**3
          - 1.120083e-6*T**4 + 6.536332e-9*T**5)
    A = 8.24493e-1 - 4.0899e-3*T + 7.6438e-5*T**2 - 8.2467e-7*T**3 + 5.3875e-9*T**4
    B = -5.72466e-3 + 1.0227e-4*T - 1.6546e-6*T**2
    C = 4.8314e-4
    return rw + A*S + B*S**1.5 + C*S**2

def clean(line):
    line = line.replace(',', '.').replace('—', '-').replace('–', '-')
    line = re.sub(r'[~‘’`\'"|]', ' -', line)          # o til da OCR é sinal de menos
    line = re.sub(r'-\s*-', '-', line)
    line = re.sub(r'-\s+(\d)', r'-\1', line)
    return line

rows, rejected, pages = [], [], []
for f in sorted(glob.glob(sys.argv[1] + '/c-*.txt')):
    page = int(re.search(r'c-(\d+)', f).group(1))
    station = None
    for raw in open(f, encoding='utf-8', errors='ignore'):
        m = re.search(r'CTD\s*Stat\w*\s*([0-9OoIl]{2,3}[a-z]?)', raw, re.IGNORECASE)
        if m:
            station = m.group(1).replace('O', '0').replace('o', '0').replace('I', '1').replace('l', '1')
            continue
        nums = re.findall(r'-?\d+\.\d+', clean(raw))
        if len(nums) != 6 or station is None:
            if re.search(r'\d+\.\d{3}', raw) and station is not None:
                rejected.append([page, station, raw.strip(), 'não tem 6 números'])
            continue
        p, t, th, c, s, sg = map(float, nums)
        p, c, s, sg = abs(p), abs(c), abs(s), abs(sg)   # só as temperaturas podem ser negativas
        aceito = None
        for st in (1, -1):
            for sth in (1, -1):
                tt, tth = st * abs(t), sth * abs(th)
                sg_calc = rho_eos80_p0(s, tt) - 1000
                if abs(sg_calc - sg) <= 0.006 and abs(tt - tth) <= 0.05:
                    if aceito is None or abs(sg_calc - sg) < abs(aceito[1] - sg):
                        aceito = (tt, sg_calc, tth)
        if aceito is not None:
            rows.append([station, page, p, aceito[0], aceito[2], c, s, sg, round(aceito[1], 3)])
        else:
            rejected.append([page, station, raw.strip(), 'falhou nas conferências de sigma-t e temperatura potencial'])

with open(sys.argv[2], 'w', newline='') as fo:
    w = csv.writer(fo)
    w.writerow(['station', 'report_page', 'pressure_dbar', 'temp', 'theta', 'cond', 'sal', 'sigmat_printed', 'sigmat_eos80'])
    w.writerows(rows)
with open(sys.argv[3], 'w', newline='') as fo:
    w = csv.writer(fo)
    w.writerow(['report_page', 'station', 'ocr_line', 'reason'])
    w.writerows(rejected)
print('linhas aceitas', len(rows), '| rejeitadas', len(rejected))
