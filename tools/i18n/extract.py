"""Batch 08: every Bangla text of the game that a player can see, out of the scripts and scenes -> art_source/i18n/catalog.json {bangla: {"files": [...], "voice": id, "fmt": bool}}.
Comments, print() and the "where" column of voice_lines.gd are left out.      py -3 -X utf8 tools/i18n/extract.py"""
import re, glob, json, os
BN = re.compile('[\u0980-\u09ff]')
LIT = re.compile(r'"((?:[^"\\]|\\.)*)"')
out = {}
def add(s, f, voice=None, fmt=False):
    s = s.replace('\\n', '\n').replace('\\"', '"').replace('\\t', '\t')
    e = out.setdefault(s, {"files": [], "voice": [], "fmt": False})
    if f not in e["files"]: e["files"].append(f)
    if voice and voice not in e["voice"]: e["voice"].append(voice)
    e["fmt"] = e["fmt"] or fmt
def strip_comment(l):
    q = False; i = 0
    while i < len(l):
        c = l[i]
        if c == '\\' and q: i += 2; continue
        if c == '"': q = not q
        if c == '#' and not q: return l[:i]
        i += 1
    return l
for f in sorted(glob.glob('scripts/**/*.gd', recursive=True)):
    f = f.replace('\\', '/')
    for n, l in enumerate(open(f, encoding='utf-8'), 1):
        l = strip_comment(l)
        if not BN.search(l) or re.match(r'\s*(print|push_warning|push_error)\(', l): continue
        lits = [m for m in LIT.finditer(l)]
        if f.endswith('voice_lines.gd'):
            m = re.match(r'\s*\["([a-z0-9_]+)", "((?:[^"\\]|\\.)*)"', l)
            if m: add(m.group(2), f, m.group(1)); continue
            m = re.match(r'\s*"([a-z0-9_]+)": \["((?:[^"\\]|\\.)*)", "((?:[^"\\]|\\.)*)"', l)
            if m: add(m.group(2), f, m.group(1) + '_intro'); add(m.group(3), f, m.group(1) + '_done'); continue
        for m in lits:
            if BN.search(m.group(1)): add(m.group(1), f, None, '%s' in m.group(1) or '%d' in m.group(1))
for f in glob.glob('scenes/**/*.tscn', recursive=True):
    t = open(f, encoding='utf-8').read()
    for m in re.finditer(r'(?:text|placeholder_text|tooltip_text|title) = "((?:[^"\\]|\\.)*)"', t):
        if BN.search(m.group(1)): add(m.group(1), f.replace('\\', '/'))
os.makedirs('art_source/i18n', exist_ok=True)
json.dump(out, open('art_source/i18n/catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
if __name__ == '__main__':
    from collections import Counter
    print(len(out), 'texts', sum(len(s) for s in out), 'letters;', sum(1 for e in out.values() if e['voice']), 'are said;', sum(1 for e in out.values() if e['fmt']), 'with a place for a word')
    print(Counter(e['files'][0] for e in out.values()).most_common(70))
