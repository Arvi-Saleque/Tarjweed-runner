"""Two tables of tests/level_perf.gd side by side: py -3 tools/perf_compare.py before.csv after.csv out.csv"""
import csv, sys
a, b = ({r['place']: r for r in csv.DictReader(open(p, encoding='utf-8'))} for p in sys.argv[1:3])
K = ['draw_calls', 'triangles', 'texture_mb', 'buffer_mb', 'static_mb', 'load_ms', 'median_ms', 'p95_ms', 'p99_ms', 'worst_ms', 'cpu_render_ms']
rows = [[p, b[p]['preset']] + [v for k in K for v in (a[p][k], b[p][k])] for p in a if p in b]
w = csv.writer(open(sys.argv[3], 'w', encoding='utf-8-sig', newline='')); w.writerow(['place', 'preset'] + [x for k in K for x in (k + ' before', k + ' after')]); w.writerows(rows)
q = lambda v, p: sorted(v)[min(len(v) - 1, int(len(v) * p))]
print(len(rows), 'places')
for i, k in enumerate(K):
    x = [float(r[2 + 2 * i]) for r in rows]; y = [float(r[3 + 2 * i]) for r in rows]
    print(f'{k:14} median {q(x,.5):>9} -> {q(y,.5):<9} p95 {q(x,.95):>9} -> {q(y,.95):<9} most {max(x):>9} -> {max(y)}')
print('over 150 draw calls:', sum(float(r[2]) > 150 for r in rows), '->', sum(float(r[3]) > 150 for r in rows), ' over 100,000 triangles:', sum(float(r[4]) > 1e5 for r in rows), '->', sum(float(r[5]) > 1e5 for r in rows))
print('most drawings now:', sorted(((int(r[3]), r[0]) for r in rows), reverse=True)[:12])
print('more than before:', sorted(((int(r[3]) - int(r[2]), r[0], r[2], r[3]) for r in rows), reverse=True)[:8])
print('triangles now:', sorted(((int(r[5]), r[0]) for r in rows), reverse=True)[:8])
