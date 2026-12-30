"""What do the assets weigh, who uses them, what is there twice (Batch 08.5). Deletes nothing.
py -3 -X utf8 tools/asset_report.py <folder for the CSV> [<apk>]        with an APK the sizes are those inside it, else those of .godot/imported
used: its whole path (or uid) stands in a script, a scene, a resource. by name: only its name, or a path that is put together ("res://.../%s.ogg") can lead to it. nobody found: LOOK at it before anything is done,
a tool cannot prove that nobody uses it. its folder is named: a script goes into this folder with a name it puts together."""
import os, re, sys, csv, glob, hashlib, collections, zipfile
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
SKIP = ('.import', '.uid', '.md', '.txt', '.gdignore'); norm = lambda p: p.replace('\\', '/')
files = [norm(os.path.join(d, f)) for d, _, fs in os.walk('assets') for f in fs if not f.endswith(SKIP)]
text = {}
for pat in ('scripts/**/*.gd', 'scenes/**/*.tscn', 'assets/**/*.tres', 'assets/**/*.tscn', 'assets/**/*.gdshader', 'scripts/**/*.gdshader', '*.tres', 'project.godot', 'export_presets.cfg'):
    for f in glob.glob(pat, recursive=True): text[norm(f)] = open(f, encoding='utf-8', errors='replace').read()
allt = '\n'.join(text.values()); words = set(re.findall(r'[A-Za-z0-9_\-]+', allt))
made = [re.compile('^' + '.*'.join(re.escape(x) for x in re.split(r'%[sd]|%0\dd|\{[^}]*\}', m)) + ('$' if '.' in m.rsplit('/', 1)[-1] else '')) for m in set(re.findall(r'res://(assets/[^"\']*(?:%[sd]|%0\dd|\{)[^"\']*)', allt))]
dirs = set(re.findall(r'res://(assets/[^"\'%]*/)"', allt))
glbs = {f: open(f, 'rb').read() for f in files if f.endswith('.gltf')}
sizes = {}
if len(sys.argv) > 2:
    z = zipfile.ZipFile(sys.argv[2]); sizes = {i.filename.rsplit('/', 1)[-1]: i.compress_size for i in z.infolist()}
rows = []; seal = collections.defaultdict(list)
for f in files:
    name = os.path.basename(f); stem = name.rsplit('.', 1)[0]; imp = f + '.import'; uid = ''; inside = os.path.getsize(f)
    if os.path.exists(imp):
        t = open(imp, encoding='utf-8', errors='replace').read(); m = re.search(r'uid="(uid://\w+)"', t); uid = m[1] if m else ''
        got = [p for p in re.findall(r'"res://(\.godot/imported/[^"]+)"', t)]; got = [p for p in dict.fromkeys(got) if not p.endswith('.md5') and ('.s3tc.' not in p)]
        n = [sizes[os.path.basename(p)] for p in got if os.path.basename(p) in sizes]
        inside = sum(n) if n else (0 if sizes else sum(os.path.getsize(p) for p in got if os.path.exists(p)))
    elif sizes: inside = sizes.get(name, 0)
    if f in allt or uid and uid in allt: how = 'used'
    elif any(r.match(f) for r in made): how = 'by name'
    elif any(f.startswith(d) for d in dirs) and stem in words: how = 'by name'
    elif stem in words: how = 'by name'
    elif any(f.startswith(d) for d in dirs): how = 'its folder is named'
    elif any(name.encode() in b for b in glbs.values()) or re.search(re.escape(stem.split('_')[0]) + r'.*\.(glb|gltf)', ' '.join(x for x in files if os.path.dirname(x) == os.path.dirname(f))) and f.endswith(('.png', '.jpg')): how = 'by a model beside it'
    else: how = 'nobody found'
    kind = {'ogg': 'sound', 'mp3': 'sound', 'wav': 'sound', 'png': 'picture', 'jpg': 'picture', 'webp': 'picture', 'svg': 'picture', 'glb': 'model', 'gltf': 'model', 'fbx': 'model', 'obj': 'model', 'ttf': 'font', 'otf': 'font'}.get(f.rsplit('.', 1)[-1], 'other')
    top = '/'.join(f.split('/')[1:3]); rows.append([f, kind, top, os.path.getsize(f), inside, how, sum(1 for t in text.values() if f in t)])
    seal[hashlib.md5(open(f, 'rb').read()).hexdigest()].append(f)
save = lambda n, head, r: csv.writer(open(f'{OUT}/{n}.csv', 'w', encoding='utf-8-sig', newline='')).writerows([head] + r)
rows.sort(key=lambda r: -r[4]); size = {r[0]: r[4] for r in rows}
save('assets', ['file', 'kind', 'folder', 'bytes on disk', 'bytes in the game', 'who uses it', 'files that name it'], rows)
twice = sorted(([len(v), size[v[0]] * (len(v) - 1), ' | '.join(v)] for v in seal.values() if len(v) > 1), key=lambda r: -r[1])
save('assets_twice', ['copies', 'bytes saved with one', 'files'], twice)
def table(k):
    c = collections.defaultdict(lambda: [0, 0])
    for r in rows: c[r[k]][0] += r[4]; c[r[k]][1] += 1
    return sorted(([a, n, round(b / 1e6, 1)] for a, (b, n) in c.items()), key=lambda r: -r[2])
for what, k in (('kind', 1), ('who uses it', 5), ('folder', 2)):
    t = table(k); save('assets_by_' + what.replace(' ', '_'), [what, 'files', 'MB in the game'], t); print(f'-- by {what}'); [print(f'{b:8.1f} MB {n:6}  {a}') for a, n, b in t[:22]]
print('twice:', len(twice), 'groups,', round(sum(r[1] for r in twice) / 1e6, 2), 'MB'); print('nobody found, the largest:'); [print('  ', round(r[4] / 1e6, 2), r[0]) for r in rows if r[5] == 'nobody found'][:1]
for r in [r for r in rows if r[5] == 'nobody found' and r[4]][:25]: print('  ', round(r[4] / 1e6, 2), 'MB', r[0])
