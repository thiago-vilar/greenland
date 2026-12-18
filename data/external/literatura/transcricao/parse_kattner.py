"""Transcreve o relatório de nutrientes da ARK V/2 (Kattner, Becker & Rüte 1988)
a partir da camada de texto do PDF (modo layout). Uma linha por garrafa:
estação, profundidade, NO3, NO2, NH4, Si, PO4 (µmol L-1), página do relatório."""
import csv, re, subprocess, sys

pdf, out = sys.argv[1], sys.argv[2]
n = int(re.search(r'Pages:\s+(\d+)', subprocess.run(['pdfinfo', pdf], capture_output=True, text=True).stdout).group(1))
rows, station, date = [], None, None
for page in range(1, n + 1):
    txt = subprocess.run(['pdftotext', '-layout', '-f', str(page), '-l', str(page), pdf, '-'],
                         capture_output=True, text=True).stdout
    for line in txt.splitlines():
        m = re.match(r'\s*Station No\.\s+(\d+)', line)
        if m:
            station = int(m.group(1)); continue
        m = re.match(r'\s*Date / Time\s+(\S+)', line)
        if m:
            date = m.group(1); continue
        fixed = re.sub(r'(\d)\.\s+(\d)', r'\1.\2', line)      # "1. 83" -> "1.83"
        parts = fixed.split()
        if station is not None and len(parts) == 6 and re.fullmatch(r'\d+', parts[0]):
            try:
                vals = [float(x) for x in parts[1:]]
            except ValueError:
                continue
            rows.append([station, date, int(parts[0])] + vals + [page])
with open(out, 'w', newline='') as fo:
    w = csv.writer(fo)
    w.writerow(['station', 'date', 'depth_m', 'no3', 'no2', 'nh4', 'si', 'po4', 'report_page'])
    w.writerows(rows)
print(len(rows), 'garrafas em', len({r[0] for r in rows}), 'estações')
