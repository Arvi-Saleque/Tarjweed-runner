"""Once (2026-12-30): puts Lang.f / Lang.t where a Bangla text is put together or measured.   py -3 -X utf8 tools/i18n/refactor.py [write]"""
import re, glob, sys
BN = re.compile('[\u0980-\u09ff]'); LIT = re.compile(r'"((?:[^"\\]|\\.)*)"'); write = 'write' in sys.argv
def operand(s, i):
    """end of the operand that begins at i: [..] / (..) / name.call(..)[..] / number / "..." """
    n = len(s)
    def close(i):
        o = s[i]; c = {'(': ')', '[': ']', '{': '}'}[o]; d = 0; q = False
        while i < n:
            ch = s[i]
            if ch == '\\' and q: i += 2; continue
            if ch == '"': q = not q
            elif not q:
                if ch in '([{': d += 1
                elif ch in ')]}':
                    d -= 1
                    if d == 0: return i + 1
            i += 1
        return -1
    if s[i] in '([': i = close(i)
    elif s[i] == '"':
        m = LIT.match(s, i); i = m.end()
    else:
        m = re.compile(r'-?[\w]+').match(s, i)
        if not m: return -1
        i = m.end()
    while 0 <= i < n:
        if s[i] in '([': i = close(i)
        elif s[i] == '.' and re.match(r'\.\w', s[i:]): i = re.compile(r'\.\w+').match(s, i).end()
        else: break
    return i
tot = 0; odd = []
for f in sorted(glob.glob('scripts/**/*.gd', recursive=True)):
    f = f.replace('\\', '/')
    if f.endswith(('voice_lines.gd', 'lang.gd')): continue
    src = open(f, encoding='utf-8', newline='').read(); nl = '\r\n' if '\r\n' in src else '\n'; out = []; n = 0
    for k, l in enumerate(src.split(nl), 1):
        if l.strip().startswith('#'): out.append(l); continue
        pos = 0
        while True:
            hit = None
            for m in LIT.finditer(l, pos):
                if BN.search(m.group(1)) and re.search(r'%[sd]', m.group(1)) and re.match(r'\s*% ?(?=[\w\[("-])', l[m.end():]) and not l[:m.start()].endswith(('Lang.f(', 'Lang.t(')): hit = m; break
            if not hit: break
            j = hit.end() + re.match(r'\s*% ?', l[hit.end():]).end(); e = operand(l, j)
            if e < 0: odd.append((f, k, l.strip()[:150])); pos = hit.end(); continue
            l = l[:hit.start()] + 'Lang.f(' + hit.group(0) + ', ' + l[j:e] + ')' + l[e:]; n += 1; pos = hit.start() + 7 + len(hit.group(0))
        l2 = re.sub(r'(get_(?:multiline_)?string_size\()((?:(?!, HORIZONTAL).)+)(, HORIZONTAL)', lambda m: m.group(1) + ('Lang.t(' + m.group(2) + ')' if not m.group(2).startswith('Lang.') else m.group(2)) + m.group(3), l)
        n += l2 != l; out.append(l2)
    if n:
        tot += n
        if write: open(f, 'w', encoding='utf-8', newline='').write(nl.join(out))
        else: [print(f, a.strip()[:200]) for a, b in zip(out, src.split(nl)) if a != b][:0]
print(tot, 'places;', len(odd), 'by hand:'); [print('  ', *o) for o in odd]
