"""Every error and warning in raw Godot logs, counted by what it says and where in our code it began. Nothing is left out and nothing is called harmless here.
py -3 -X utf8 tools/read_logs.py <folder or file> [...] [--csv out.csv]"""
import collections, csv, os, re, sys

args = sys.argv[1:]
out = None
if '--csv' in args:
    i = args.index('--csv'); out = args[i + 1]; del args[i:i + 2]
files = [os.path.join(d, f) for a in args for d, _, fs in (os.walk(a) if os.path.isdir(a) else [(os.path.dirname(a), [], [os.path.basename(a)])]) for f in fs if f.endswith('.txt')]
seen = collections.defaultdict(lambda: [0, set()])
ends = {}
for path in files:
    lines = open(path, encoding='utf-8', errors='replace').read().splitlines()
    for i, line in enumerate(lines):
        m = re.match(r'(SCRIPT ERROR|USER ERROR|USER WARNING|ERROR|WARNING): (.*)', line)
        if line.startswith('FAIL') or 'EXIT CODE' in line:
            m = re.match(r'(FAIL|.*EXIT CODE)(.*)', line)
        if not m:
            continue
        what = re.sub(r'\d{3,}', 'N', re.sub(r'GL ID of \d+', 'GL ID of N', re.sub(r"\b\d+ (resources|RID)", r'N \1', m.group(2))))[:150]
        ours = next((re.sub(r'^\s*\[\d+\] ', '', l) for l in lines[i + 1:i + 12] if re.match(r'\s*\[\d+\] .*res://', l)), '') if i + 1 < len(lines) else ''
        for k in range(i + 1, min(i + 12, len(lines))):          # (only the frames that belong to this message)
            if re.match(r'(SCRIPT ERROR|ERROR|WARNING|USER)', lines[k]):
                if not any(re.match(r'\s*\[\d+\] .*res://', l) for l in lines[i + 1:k]): ours = ''
                break
        key = (m.group(1).strip()[-14:], what, ours)
        seen[key][0] += 1
        seen[key][1].add(os.path.basename(path))
    done = [l for l in lines if re.search(r'\d+ passed, \d+ failed|loaded, \d+ failed', l)]
    ends[os.path.basename(path)] = done[-1].strip() if done else '(no last line: it did not come to its end)'
print(len(files), 'logs,', sum(v[0] for v in seen.values()), 'messages,', len(seen), 'kinds')
for (kind, what, where), (n, who) in sorted(seen.items(), key=lambda kv: -kv[1][0]):
    print('%6d  in %3d logs  %s: %s  <- %s   e.g. %s' % (n, len(who), kind, what, where or 'the engine', sorted(who)[0]))
for f in sorted(ends):
    if 'did not' in ends[f]:
        print('NO END', f)
if out:
    with open(out, 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(['times', 'logs', 'kind', 'message', 'where', 'example'])
        for (kind, what, where), (n, who) in sorted(seen.items(), key=lambda kv: -kv[1][0]): w.writerow([n, len(who), kind, what, where, sorted(who)[0]])
