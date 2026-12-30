"""Are the recordings of a language all there, and can the game play them? (Whether they are said rightly only people can hear.)
py -3 -X utf8 tools/voice/check_recordings.py en            looks at assets/Audio/voice_en (bn: voice_bn)
py -3 -X utf8 tools/voice/check_recordings.py en D:/new     looks at a folder of new recordings before they go into the game"""
import os, re, sys, glob, hashlib, collections, subprocess, concurrent.futures as cf
lang = sys.argv[1]; folder = sys.argv[2] if len(sys.argv) > 2 else f'assets/Audio/voice_{lang}'
ids = re.findall(r'^\| \d+ \| `([^`]+)` \|', open('docs/voice-lines-bn.md', encoding='utf-8').read(), re.M)
want = {'letter_this' if re.match(r'letter_\d\d_|letter_hamza', i) else i for i in ids if not re.match(r's[23]_l\d\d_intro$', i)}
files = [f for f in glob.glob(folder + '/**/*', recursive=True) if os.path.isfile(f) and not f.endswith(('.import', '.md', '.txt', '.csv'))]
by = collections.defaultdict(list); same = collections.defaultdict(list); bad = []; odd = []
probe = lambda f: subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration:stream=codec_name,sample_rate,channels:format_tags=language', '-of', 'default=nw=1', f], capture_output=True, text=True).stdout
with cf.ThreadPoolExecutor(8) as ex: told = dict(zip(files, ex.map(probe, files)))
for f in files:
    name, ext = os.path.splitext(os.path.basename(f)); by[name].append(f)
    if ext.lower() not in ('.ogg', '.wav', '.mp3'): odd.append(f); continue
    data = open(f, 'rb').read(); same[hashlib.md5(data).hexdigest()].append(f)
    t = told[f]
    d = re.search(r'duration=([\d.]+)', t); l = re.search(r'TAG:language=(\w+)', t)
    if not data or not d or float(d[1]) < 0.15: bad.append((f, 'empty or broken'))
    elif float(d[1]) > 30: bad.append((f, 'longer than 30 s: more than one line in it?'))
    if l and not l[1].lower().startswith({'en': 'en', 'bn': 'b'}[lang]): bad.append((f, f'its label says another language ({l[1]})'))
out = [('missing', sorted(want - set(by))), ('not a line of the game', sorted(n for n in by if n not in want)), ('two files for one line', [v for v in by.values() if len(v) > 1]), ('format the game does not play', odd), ('broken', bad), ('the same sound under two names', [v for v in same.values() if len(v) > 1])]
print(f'{folder}: {len(files)} files, {len(want & set(by))} of {len(want)} lines have one')
for what, l in out:
    print(f'  {what}: {len(l)}'); [print('     ', x) for x in l[:12]]
sys.exit(int(any(l for w, l in out[1:])))
