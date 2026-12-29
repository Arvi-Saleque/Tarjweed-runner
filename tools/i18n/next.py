import json, sys
cat=json.load(open('art_source/i18n/catalog.json',encoding='utf-8')); order=json.load(open('art_source/i18n/order.json',encoding='utf-8')); en=json.load(open('tools/i18n/en.json',encoding='utf-8'))
w=[(i,s) for i,s in enumerate(order) if s in cat and s not in en]
print(len(w)); last=''
for i,s in w[int(sys.argv[1]):int(sys.argv[2])]:
    f=cat[s]['files'][0].split('/')[-1]
    if f!=last: print('#',f); last=f
    print(i,s.replace('\n','\\n'),sep='|')
