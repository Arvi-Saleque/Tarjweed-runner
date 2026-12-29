"""Is the English whole? Fails when a text of the scripts has no English, when a place for a word is lost, when an Arabic letter was changed, when the .po is older than the texts, or when Bangla is drawn past Lang.
py -3 -X utf8 tools/i18n/audit.py      (first tools/i18n/extract.py)"""
import json, re, glob, sys
cat = json.load(open('art_source/i18n/catalog.json', encoding='utf-8')); en = json.load(open('tools/i18n/en.json', encoding='utf-8')); keys = json.load(open('tools/i18n/keys.json', encoding='utf-8'))
po = open('assets/lang/en.po', encoding='utf-8').read(); bad = []; look = []
NOT = ('রেকর্ডিংয়ের তালিকা', 'রেকর্ড করুন', 'assets/Audio', 'tools/generate', '| # | id', 'মোট %d টা', 'মিশন শুরু: %s', 'মিশন শেষ: %s', 'পরিচয়ে %s দেখালে'); OWN = {'বাংলা', 'অ', 'ক খ গ', 'ভাষা · Language', 'অ A'}
ph = lambda t: sorted(re.findall(r'%(?:\d\$)?([sdf])', t)) + sorted(re.findall(r'\{\w+\}', t))
ar = lambda t: ''.join(re.findall(r'[\u0600-\u06ff\ufb50-\ufeff]', t))
q = lambda t: '"' + t.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\t', '\\t') + '"'
n = 0
for s in cat:
    if any(x in s for x in NOT) or s in OWN: continue
    n += 1; e = en.get(s, '')
    if not e.strip(): bad.append(('no English', s)); continue
    if ph(s) != ph(e): bad.append(('places differ', s + ' => ' + e))
    if ar(s) != ar(e): bad.append(('Arabic differs', s + ' => ' + e))
    if re.search(r'[\u0980-\u09ff]', e): bad.append(('Bangla in the English', e))
    if f'msgid {q(s)}\nmsgstr {q(e)}' not in po: bad.append(('not in en.po (run build.py)', s))
    if s not in keys: bad.append(('no key', s))
    if s.count('\n') != e.count('\n'): look.append(('other number of lines', s.replace('\n', '/') + ' => ' + e.replace('\n', '/')))
if len(set(keys.values())) != len(keys): bad.append(('one key for two texts', ''))
gone = [k for k in en if k not in cat]
for f in glob.glob('scripts/**/*.gd', recursive=True):      # a text with a place in it that goes past Lang.f, or is measured in Bangla
    for i, l in enumerate(open(f, encoding='utf-8'), 1):
        if re.search(r'"[^"]*[\u0980-\u09ff][^"]*%[sd][^"]*" %', l) and 'Lang.' not in l and 'print' not in l and 'voice_lines' not in f: look.append(('% without Lang.f', f'{f}:{i}'))
print(f'{n} texts, {len(bad)} wrong, {len(look)} to look at, {len(gone)} translations of texts that are no longer in the game')
for w, t in bad[:40]: print('  WRONG', w, '|', t[:200])
for w, t in look[:25]: print('  look ', w, '|', t[:200])
sys.exit(int(bool(bad)))
