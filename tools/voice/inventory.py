"""Every line somebody says in the game: who, where, Bangla, English, is there a recording -> art_source/batch08_*/voice (CSV, XLSX, a script for every speaker).
py -3 -X utf8 tools/voice/inventory.py <folder>      (reads docs/voice-lines-bn.md, tools/i18n/*.json, assets/Audio; needs ffprobe for the lengths)"""
import re, os, sys, csv, json, glob, zipfile, subprocess, collections, concurrent.futures as cf
from xml.sax.saxutils import escape
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
en = json.load(open('tools/i18n/en.json', encoding='utf-8')); keys = json.load(open('tools/i18n/keys.json', encoding='utf-8'))
rows = [m.groups() for m in re.finditer(r'^\| \d+ \| `([^`]+)` \| (.*?) \| (.*?) \|$', open('docs/voice-lines-bn.md', encoding='utf-8').read(), re.M)]
src = {f.replace('\\', '/'): open(f, encoding='utf-8').read() for f in glob.glob('scripts/**/*.gd', recursive=True)}
used = collections.Counter(); where = collections.defaultdict(list)
for f, s in src.items():
    if f.endswith('voice_lines.gd'): continue
    for m in re.findall(r'"([a-z][a-z0-9_]+)"', s): used[m] += 1; where[m].append(os.path.basename(f)[:-3])
is_name = lambda i: bool(re.match(r'letter_\d\d_|letter_hamza', i))        # "This is ..."; letter_1, letter_learn are lines of a story
# --- who says it
WHO = {}
for f, s in src.items():
    consts = dict(re.findall(r'^const ([A-Z_]+) := "([^"]*)"', s, re.M))
    for m in re.finditer(r'"who": ("[^"]*"|[A-Z_]+)[^{}\n]*?"says": "([^"]+)"', s): WHO[m[2]] = m[1].strip('"') if m[1][0] == '"' else consts.get(m[1], m[1])
    for m in re.finditer(r'(?:_tell|_caption|_say_low)\("([^"]+)", "([^"]+)"', s): WHO[m[2]] = m[1]
for f, s in src.items():
    for m in re.finditer(r'^\ttale = (\[.*\])$', s, re.M):
        for t in re.finditer(r'\["(\w+)"([^\[\]]*)\]', m[1]): WHO.setdefault(t[1], (re.findall(r'"([\u0980-\u09ff ]+)"', t[2]) or ['ইমাম'])[0])      # (a tale is told by the imam where nobody else is named)
WHO.update({'council_1': 'ইমাম', 'council_2': 'ইমাম', 'c32_i_can': 'ছোট বন্ধু', 'c2_once': 'হাকিম চাচা', 'c2_storm': 'হাকিম চাচা', 'c2_parts': 'হাকিম চাচা', 'c4_part': 'হাকিম চাচা', 'letter_1': 'ইমাম', 'letter_2': 'ইমাম'})
for i, *_ in rows:
    if i.startswith('sage_'): WHO[i] = 'বই চাচা'
EN = {'ইমাম': ('imam', 'Imam', 'an old, kind imam of a village mosque; clear, calm, never theatrical'), 'বই চাচা': ('book_uncle', 'Book Uncle', 'the old bookseller of the City of Knowledge; warm, a smile in the voice'),
      'হাকিম চাচা': ('uncle_hakim', 'Uncle Hakim', 'an old maker of machines; slow, wise, friendly'), 'রায়হান': ('rayhan', 'Rayhan', 'a boy of about ten who lives in the trees; lively'),
      'ছোট বন্ধু': ('small_friend', 'Small friend', 'a child of five or six'), 'ছোট বন্ধুরা': ('small_friends', 'Small friends', 'two small children together'), 'যাত্রী': ('traveller', 'Traveller', 'a traveller who lost the way; tired, then thankful'),
      'মাঝি চাচা': ('boatman', 'Boatman Uncle', 'a boatman; broad, cheerful'), 'লেখক চাচা': ('scribe', 'Writer Uncle', 'a careful writer of books'), 'কাঠমিস্ত্রি চাচা': ('carpenter', 'Carpenter Uncle', 'a carpenter; plain and friendly'),
      'কুমোর চাচা': ('potter', 'Potter Uncle', 'a potter; soft, laughs easily'), 'সিলমোহর চাচা': ('seal_maker', 'Seal Uncle', 'a seal maker; precise, proud of his work'), 'আবিষ্কারক চাচা': ('inventor', 'Inventor Uncle', 'an inventor; excited, quick'),
      'তারা চাচা': ('star_uncle', 'Star Uncle', 'an astronomer; quiet, full of wonder'), 'ডাকপিয়ন': ('postman', 'Postman', 'a postman in a hurry'), 'দোয়েল': ('doyel', 'Doyel', 'a small magpie robin, the friend of the child; young, bright, playful, never loud')}
GROUP = {'doyel': 'doyel', 'imam': 'imam', 'book_uncle': 'bookkeeper', 'small_friend': 'child', 'small_friends': 'child', 'rayhan': 'child'}
HOLY = re.compile('তায়ালা|তাআলা|কুরআন|নবী|রাসুল|রাসূল|সুলাইমান|সূরা|হাদিস|জান্নাত|আল্লাহ তা|আলাইহি|আল-জাযারি|জাযারি|খাওয়ারিজমি|মসজিদ|নামাজ|সালাত')
dig = str.maketrans('০১২৩৪৫৬৭৮৯', '0123456789')
SHOWN = {('1', 19): 16, ('1', 18): 17, ('1', 20): 18, ('1', 21): 19, ('1', 16): 20, ('1', 17): 21}      # (the number a player sees is not that of the id)
def place(i, note):
    n = note.translate(dig)
    m = re.match(r's(\d)_l(\d\d)_', i)
    if m: return m[1], f'{m[1]}.{SHOWN.get((m[1], int(m[2])), int(m[2]))}'
    m = re.search(r'\b([123])\.(\d{1,2})\b', n)
    if m: return m[1], f'{m[1]}.{m[2]}'
    m = re.match(r'([tc])(\d\d?)_', i)
    if m: return ('2', f'2.{int(m[2])}') if m[1] == 't' else ('3', f'3.{int(m[2])}')
    if re.match(r'w([2-9]|1\d)_', i) or re.match(r'mark_|act_(factory|mq|selfread|compare|missingh|wrongmark|pair|road|door|path|stars)|intro_(mq|word)|selfread', i): return 'later', 'a later stage (not open yet)'
    if re.match(r'w1_', i): return 'old', 'an old mission of World 1 (not used now)'
    if i.startswith(('sh_', 'town_', 'fw_', 'sage_')): return '2', 'stage 2, several'
    if i.startswith('mk_'): return '3', 'stage 3, several'
    if i.startswith(('journey_', 'goodbye', 'time_', 'daily_', 'reward_', 'village_', 'coach_', 'tour_', 'home_')): return 'all', 'Home, maps, daily'
    if any(f in ' '.join(where[i]) for f in ('town', 'shape')): return '2', 'stage 2, several'
    return ('1', 'stage 1, several') if used[i] else ('all', 'everywhere')
def kind(i, note, who):
    if re.match(r's[23]_l\d\d_intro', i): return 'spare'
    if who != 'doyel' : return 'story'
    if i.startswith(('right_', 'try_again', 'teacher_', 'hint_', 'check_', 'practice_', 'weak_')): return 'feedback'
    if is_name(i) or i.startswith(('intro_', 'form_', 'mark_', 'word_is')): return 'lesson'
    if re.search('প্রশ্ন|শুরু|বলার|খেলা|সাহায্য|ইঙ্গিত', note) and not re.match(r'[tc]\d\d?_', i) and not re.search('_done$', i): return 'instruction'
    if re.match(r'[tcs]\d\d?_|story|gift|throne|invite|council|town_|fw_|tale', i): return 'story'
    return 'feedback' if i.endswith('_done') else 'instruction'
MOOD = {'story': 'as the scene asks: listen to the line before it', 'feedback': 'glad and warm; after a mistake gentle, never sorry or scolding', 'lesson': 'calm and clear', 'instruction': 'inviting, clear, with a small smile', 'spare': 'inviting'}
PACE = {'story': 'natural, with small pauses', 'feedback': 'light and short', 'lesson': 'slow, every word clear', 'instruction': 'a little slower than speech', 'spare': 'natural'}
NAMES = [(k, v) for k, v in en.items() if re.search(r'[a-z]', v) and k in ('আলিফ',)]
def find(d, i):
    for e in ('ogg', 'wav', 'mp3'):
        p = f'assets/Audio/{d}/{i}.{e}'
        if os.path.exists(p): return p
def length(p):
    try: return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout)
    except ValueError: return 0.0
files = {i: find('voice_bn', 'letter_this' if is_name(i) else i) for i, *_ in rows}
with cf.ThreadPoolExecutor(8) as ex: secs = dict(zip(sorted({p for p in files.values() if p}), ex.map(length, sorted({p for p in files.values() if p}))))
say = lambda t: t.replace('{name}', 'বন্ধু').replace('{letter}', 'এই হরফটা')
rate = sum(len(say(b)) for i, b, _ in rows if files[i] and not is_name(i)) / sum(secs[files[i]] for i, b, _ in rows if files[i] and not is_name(i))
HEAD = ['Voice ID', 'Localization key', 'Stage', 'Level', 'Activity or scene', 'Speaker', 'Character identity', 'Bengali script', 'English script', 'Emotional direction', 'Speaking pace', 'Pronunciation notes', 'Bengali duration s (E = estimated, M = measured)', 'Estimated English duration s',
        'Bengali recording', 'Bengali audio file', 'English recording', 'Required Bengali filename', 'Required English filename', 'Reusable locations', 'Number of uses', 'Recording priority', 'Dynamic placeholders', 'Religious review', 'Human review', 'Kind']
inv = []
for i, b, note in rows:
    who = EN.get(WHO.get(i, 'দোয়েল'), EN['দোয়েল']); k = kind(i, note, who[0]); st, lv = place(i, note)
    if is_name(i):
        name = re.sub('^এটা হলো |।$', '', b); eng = 'This is'; raw = 'এটা হলো %s।'; b2 = 'এটা হলো'
    else: raw = b; eng = en.get(b, ''); b2 = say(b)
    eng = re.sub(r'\{name\}', 'my friend', eng).replace('{letter}', 'this letter'); eng = re.sub(r'(^|[.!?] )my friend', lambda m: m[1] + 'My friend', eng).replace('My friend, my friend', 'My friend')
    p = files[i]; e = find('voice_en', i); notes = []
    if re.search('ইনশাআল্লাহ|মাশাআল্লাহ|আলহামদু|আসসালামু|আল্লাহ', b): notes.append('Arabic words of faith: said properly, not hurried')
    if re.search('|'.join(['আলিফ', 'জিম', 'দাল', 'যাল', 'হামযা', 'লাম', 'মিম', 'নুন', 'ওয়াও', 'সোয়াদ', 'দোয়াদ', 'তোয়া', 'জোয়া', 'আইন', 'গাইন', 'ক্বাফ', 'কাফ', 'ফা', 'পেট কাটা হা', 'গোল হা']), b) and not is_name(i): notes.append('letter name inside the sentence: the teacher checks it')
    if is_name(i): notes.append('only "This is": the name of the letter follows in the owner\'s own Arabic recording')
    if 'মুরাক্কাব' in b: notes.append('Murakkab: mu-RAK-kab')
    pr = 4 if k == 'spare' or st in ('later', 'old') else (1 if k in ('instruction', 'lesson', 'feedback') else 2)
    ph = ' '.join(re.findall(r'\{\w+\}', b)) or ('letter name' if is_name(i) else '')
    inv.append([i, keys.get(raw, 'voice.' + i), st, lv, note, who[1], who[2], b2, eng, MOOD[k], PACE[k], '; '.join(notes), ('M %.1f' % secs[p]) if p else 'E %.1f' % (len(b2) / rate), '%.1f' % (0.4 + len(eng) / 13.5), 'recorded' if p else ('not needed now' if k == 'spare' else 'missing'),
                p or '', 'recorded' if e else 'missing', ('letter_this' if is_name(i) else i) + '.ogg', ('letter_this' if is_name(i) else i) + '.ogg', ' '.join(sorted(set(where[i]))[:6]), max(1, used[i]), pr, ph, 'yes' if HOLY.search(b) or i.startswith(('sage_', 'c2_jazari')) else 'no', 'not yet', k])
def save(name, rows_, head=HEAD):
    with open(f'{OUT}/{name}.csv', 'w', encoding='utf-8-sig', newline='') as f: w = csv.writer(f); w.writerow(head); w.writerows(rows_)
def xlsx(name, sheets):
    def cell(v): return f'<c t="inlineStr"><is><t xml:space="preserve">{escape(re.sub("[\x00-\x08]", "", str(v)))}</t></is></c>'
    z = zipfile.ZipFile(f'{OUT}/{name}.xlsx', 'w', zipfile.ZIP_DEFLATED); n = len(sheets)
    z.writestr('[Content_Types].xml', '<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>' + ''.join(f'<Override PartName="/xl/worksheets/sheet{k+1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>' for k in range(n)) + '</Types>')
    z.writestr('_rels/.rels', '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>')
    z.writestr('xl/workbook.xml', '<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>' + ''.join(f'<sheet name="{escape(s[0][:31])}" sheetId="{k+1}" r:id="rId{k+1}"/>' for k, s in enumerate(sheets)) + '</sheets></workbook>')
    z.writestr('xl/_rels/workbook.xml.rels', '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' + ''.join(f'<Relationship Id="rId{k+1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{k+1}.xml"/>' for k in range(n)) + '</Relationships>')
    for k, (_, rs) in enumerate(sheets): z.writestr(f'xl/worksheets/sheet{k+1}.xml', '<?xml version="1.0" encoding="UTF-8"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews><cols><col min="1" max="7" width="18"/><col min="8" max="9" width="60"/><col min="10" max="26" width="18"/></cols><sheetData>' + ''.join('<row>' + ''.join(cell(v) for v in r) + '</row>' for r in rs) + '</sheetData></worksheet>')
    z.close()
once = {}                                                        # one file for many (letter_this)
for r in inv: once.setdefault(r[18], r)
uniq = list(once.values())
have = [r for r in uniq if r[14] == 'recorded']; miss = [r for r in uniq if r[14] == 'missing']; need_en = [r for r in uniq if r[16] == 'missing' and r[21] < 4]; later = [r for r in uniq if r[21] == 4]
same = collections.defaultdict(list)
for r in need_en: same[(r[5], r[8].strip().lower())].append(r)
twins = [[v[0][5], v[0][8], v[0][7], len(v), ' '.join(r[0] for r in v)] for v in same.values() if len(v) > 1]
save('MASTER-VOICE-INVENTORY', inv); save('BENGALI-EXISTING-RECORDINGS', have); save('BENGALI-MISSING-RECORDINGS', miss); save('ENGLISH-MISSING-RECORDINGS', need_en + later)
save('REUSABLE-DIALOGUE', sorted(twins, key=lambda t: -t[3]), ['Speaker', 'English', 'Bengali', 'Lines with the same words', 'Voice IDs (one recording can serve all, copied under each name)'])
save('DYNAMIC-DIALOGUE', [[r[0], r[5], r[22], next(b for i, b, _ in rows if i == r[0]), r[7], r[8], 'one recording for every child: the place is said as "my friend" / "this letter"' if r[22] != 'letter name' else 'says only "This is"; the name follows in the Arabic recording'] for r in uniq if r[22]], ['Voice ID', 'Speaker', 'Place', 'As written in the game', 'Say in Bengali', 'Say in English', 'How it is solved'])
arab = [[os.path.basename(f), d, 'approved, the owner\'s own voice', '%.1f' % length(f)] for d in ('letters', 'qaida', 'words') for f in sorted(glob.glob(f'assets/Audio/{d}/**/*.*', recursive=True)) if f.endswith(('.ogg', '.wav', '.mp3'))]
save('ARABIC-APPROVED-INVENTORY', arab, ['File', 'Folder', 'State', 'Length s'])
E_ = lambda r: float(r[13]); B_ = lambda r: float(r[12][2:])
who_rows = []
for w in sorted({r[5] for r in uniq}, key=lambda w: -sum(r[5] == w for r in uniq)):
    g = [r for r in uniq if r[5] == w and r[21] < 4]; m = [r for r in g if r[14] == 'missing']
    who_rows.append([w, len(g), len(g) - len(m), len(m), '%.1f' % (sum(map(B_, m)) / 60), len(g), '%.1f' % (sum(map(E_, g)) / 60)])
save('VOICE-DURATION-ESTIMATES', who_rows + [['Together', sum(r[1] for r in who_rows), sum(r[2] for r in who_rows), sum(r[3] for r in who_rows), '%.1f' % sum(float(r[4]) for r in who_rows), sum(r[5] for r in who_rows), '%.1f' % sum(float(r[6]) for r in who_rows)]], ['Speaker', 'Bengali lines (stages 1 to 3)', 'recorded', 'missing', 'missing, minutes (estimated)', 'English lines to record', 'English minutes (estimated)'])
pr = collections.OrderedDict()
for r in sorted(need_en, key=lambda r: (r[21], r[5] != 'Doyel', r[2], r[25])): pr.setdefault((r[21], r[5], r[2], r[25]), []).append(r)
save('RECORDING-PRIORITIES', [[n + 1, k[0], k[1], k[2], k[3], len(v), '%.1f' % (sum(map(E_, v)) / 60), sum(r[14] == 'missing' for r in v)] for n, (k, v) in enumerate(pr.items())], ['Session', 'Priority (1 = one cannot play without it, 2 = story)', 'Speaker', 'Stage', 'Kind', 'English lines', 'English minutes (estimated)', 'of these also missing in Bengali'])
SH = ['Voice ID', 'Localization key', 'Level', 'Activity or scene', 'Say this', 'Meaning (other language)', 'Emotional direction', 'Speaking pace', 'Pronunciation notes', 'File name', 'Religious review', 'Done']
sheets = [('All', [HEAD] + inv)]
for lang, rs in (('bn', miss), ('en', need_en)):
    for w in sorted({r[5] for r in rs}):
        who = next(v for v in EN.values() if v[1] == w); d = f'{OUT}/voice_recording/{lang}/{GROUP.get(who[0], "characters")}'; os.makedirs(d, exist_ok=True)
        g = [r for r in rs if r[5] == w]; g.sort(key=lambda r: (r[21], r[2], r[3]))
        body = [[r[0], r[1], r[3], r[4], r[7 if lang == 'bn' else 8], r[8 if lang == 'bn' else 7], r[9], r[10], r[11], r[17 if lang == 'bn' else 18], r[23], ''] for r in g]
        with open(f'{d}/{who[0]}.csv', 'w', encoding='utf-8-sig', newline='') as f: x = csv.writer(f); x.writerow(SH); x.writerows(body)
        with open(f'{d}/{who[0]}.md', 'w', encoding='utf-8') as f: f.write(f'# {w} ({"Bengali" if lang == "bn" else "English"}), {len(g)} lines\n\n{who[2]}.\n\n' + '\n'.join(f'{n+1}. **{r[4]}**  \n   `{r[9]}` · {r[2]} · {r[3]}' for n, r in enumerate(body)) + '\n')
        sheets.append((f'{lang} {w}', [SH] + body))
    for kd, d in (('feedback', 'feedback'), ('story', 'narration')):
        g = [r for r in rs if r[25] == kd]; os.makedirs(f'{OUT}/voice_recording/{lang}/{d}', exist_ok=True)
        with open(f'{OUT}/voice_recording/{lang}/{d}/{kd}_all_speakers.csv', 'w', encoding='utf-8-sig', newline='') as f: x = csv.writer(f); x.writerow(['Speaker'] + SH[:-1]); x.writerows([[r[5], r[0], r[1], r[3], r[4], r[7 if lang == 'bn' else 8], r[8 if lang == 'bn' else 7], r[9], r[10], r[11], r[17 if lang == 'bn' else 18], r[23]] for r in g])
os.makedirs(f'{OUT}/voice_recording/ar/approved_inventory_only', exist_ok=True)
with open(f'{OUT}/voice_recording/ar/approved_inventory_only/README.md', 'w', encoding='utf-8') as f: f.write('The Arabic recordings are the owner\'s own and approved. Nothing here is to be recorded or made by a machine. The list: `ARABIC-APPROVED-INVENTORY.csv`.\n')
xlsx('MASTER-VOICE-INVENTORY', sheets)
S = dict(lines=len(inv), unique_files=len(uniq), bn_recorded=len(have), bn_missing=len(miss), en_to_record=len(need_en), later_or_unused=len(later), en_empty=sum(not r[8] for r in inv), saved_by_twins=sum(t[3] - 1 for t in twins), arabic=len(arab), letters_per_s=round(rate, 1), bn_missing_min=round(sum(map(B_, miss)) / 60, 1), en_min=round(sum(map(E_, need_en)) / 60, 1), bn_recorded_min=round(sum(map(B_, have)) / 60, 1), religious=sum(r[23] == 'yes' for r in uniq))
json.dump(S, open(f'{OUT}/sums.json', 'w'), indent=1); print(S)
for r in who_rows: print(r)
