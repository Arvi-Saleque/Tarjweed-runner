"""number|English lines from a file -> tools/i18n/en.json {bangla: english}.   py -3 -X utf8 tools/i18n/put.py <file>"""
import json, sys, os, re
order = json.load(open('art_source/i18n/order.json', encoding='utf-8'))
P = 'tools/i18n/en.json'; en = json.load(open(P, encoding='utf-8')) if os.path.exists(P) else {}
n = 0
for l in open(sys.argv[1], encoding='utf-8'):
    l = l.rstrip('\n')
    if '|' not in l: continue
    i, t = l.split('|', 1); s = order[int(i)]; t = t.replace('\\n', '\n')
    for p in ('%s', '%d', '{name}', '{letter}', '{n}'):
        if s.count(p) != t.count(p): print('PLACES', i, s, '->', t)
    if re.search('[\u0980-\u09ff]', t): print('BANGLA LEFT', i, t)
    en[s] = t; n += 1
json.dump(en, open(P, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(n, 'put,', len(en), 'of', len(order))
