"""tools/i18n/en.json + the catalog -> assets/lang/en.po (what the game reads) and docs/localization/catalog.csv (every text with its lasting key).
py -3 -X utf8 tools/i18n/extract.py && py -3 -X utf8 tools/i18n/build.py"""
import json, csv, os, re, datetime
cat = json.load(open('art_source/i18n/catalog.json', encoding='utf-8')); en = json.load(open('tools/i18n/en.json', encoding='utf-8'))
K = 'tools/i18n/keys.json'; keys = json.load(open(K, encoding='utf-8')) if os.path.exists(K) else {}      # bangla -> key, once given it stays
used = set(keys.values()); NOT = ('রেকর্ডিংয়ের তালিকা', 'রেকর্ড করুন', 'assets/Audio', 'tools/generate', '| # | id', 'মোট %d টা', 'মিশন শুরু: %s', 'মিশন শেষ: %s', 'পরিচয়ে %s দেখালে')
def is_doc(s): return any(n in s for n in NOT)
def slug(t): return re.sub('_+', '_', re.sub('[^a-z0-9]+', '_', t.lower())).strip('_')[:38].strip('_') or 'text'
AREA = [('curriculum', 'level'), ('rewards', 'reward'), ('game_frame', 'task'), ('parent', 'parents'), ('grown_up', 'parents'), ('settings', 'settings'), ('isles/', 'stage3'), ('town/', 'stage2'), ('stages/', 'stage1'), ('activities/', 'game'), ('garage', 'garage'), ('vehicle', 'garage'), ('home', 'menu'), ('pause', 'menu'), ('goodbye', 'timer'), ('play_time', 'timer'), ('certificate', 'certificate'), ('mini_game', 'feedback'), ('listen_manager', 'letter'), ('festival', 'festival')]
for s, e in cat.items():
    if s in keys or is_doc(s): continue
    if e['voice']:
        v = e['voice'][0]; m = re.match(r's(\d)_l(\d\d)_(intro|done)$', v); k = f'stage{m[1]}.level{m[2]}.{m[3]}' if m else 'voice.' + v
    else:
        area = next((a for p, a in AREA if p in e['files'][0]), os.path.basename(e['files'][0])[:-3]); k = area + '.' + slug(en.get(s, 'text'))
    n = k; i = 2
    while n in used: n = f'{k}_{i}'; i += 1
    used.add(n); keys[s] = n
json.dump(keys, open(K, 'w', encoding='utf-8'), ensure_ascii=False, indent=0, sort_keys=False)
q = lambda t: '"' + t.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\t', '\\t') + '"'
os.makedirs('assets/lang', exist_ok=True); os.makedirs('docs/localization', exist_ok=True); n = 0; gone = []
with open('assets/lang/en.po', 'w', encoding='utf-8', newline='\n') as f:
    f.write('msgid ""\nmsgstr ""\n"Language: en\\n"\n"Content-Type: text/plain; charset=UTF-8\\n"\n"Content-Transfer-Encoding: 8bit\\n"\n')
    for s, e in cat.items():
        if is_doc(s): continue
        if s not in en: gone.append(s); continue
        f.write(f'\n#. {keys[s]}\n#: {e["files"][0]}\nmsgid {q(s)}\nmsgstr {q(en[s])}\n'); n += 1
with open('docs/localization/catalog.csv', 'w', encoding='utf-8-sig', newline='') as f:
    w = csv.writer(f); w.writerow(['key', 'bangla', 'english', 'spoken_line', 'places_for_words', 'where'])
    for s, e in cat.items():
        if not is_doc(s): w.writerow([keys[s], s, en.get(s, ''), ' '.join(e['voice']), 'yes' if e['fmt'] or '{' in s else '', ' '.join(e['files'][:4])])
print(n, 'texts in English;', len(gone), 'without:'); [print('  ', g[:100]) for g in gone[:20]]
