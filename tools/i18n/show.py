"""Texts that have no English yet, numbered.   py -3 -X utf8 tools/i18n/show.py <file filter> <from> <to>      (numbers stay the same: art_source/i18n/order.json)"""
import json, sys, os
cat = json.load(open('art_source/i18n/catalog.json', encoding='utf-8'))
P = 'art_source/i18n/order.json'
order = json.load(open(P, encoding='utf-8')) if os.path.exists(P) else []
have = set(order); order += [s for s in cat if s not in have]
json.dump(order, open(P, 'w', encoding='utf-8'), ensure_ascii=False)
en = json.load(open('tools/i18n/en.json', encoding='utf-8')) if os.path.exists('tools/i18n/en.json') else {}
want = [i for i, s in enumerate(order) if s in cat and s not in en and sys.argv[1] in cat[s]['files'][0]]
if len(sys.argv) < 4: print(len(want), 'left'); sys.exit()
for i in want[int(sys.argv[2]):int(sys.argv[3])]: print(i, (cat[order[i]]['voice'] or [''])[0], order[i].replace('\n', '\\n'), sep='|')
