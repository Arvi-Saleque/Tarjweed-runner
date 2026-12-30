"""One command for words and voices, for every stage that is there and every one that comes (Batch 08.5). Runs the smaller tools and holds their numbers against tools/language_counts.json.
py -3 -X utf8 tools/check_language.py             a minute or two; exit code 1 when something is wrong
py -3 -X utf8 tools/check_language.py --accept    writes the numbers of today down as the known ones (after a stage was added on purpose)
py -3 -X utf8 tools/check_language.py --arabic    only: are the approved Arabic recordings still the very same files? (never --accept a change there without the owner)
ERROR: put it right. NOTE: known and waiting (a voice nobody has recorded). PEOPLE: no tool can decide it.
What needs the running game (nothing Bangla is heard in English, both languages ask the same): tests/lang_check.tscn, tests/parity_check.tscn, tests/stage_validator.tscn."""
import subprocess, sys, json, os, re, glob, hashlib, tempfile, csv
PY = [sys.executable, '-X', 'utf8']; KNOWN = 'tools/language_counts.json'; SEAL = 'tools/voice/arabic_approved.md5'
errors, notes = [], []
def run(*a):
    p = subprocess.run(PY + list(a), capture_output=True, text=True, encoding='utf-8', errors='replace'); return p.returncode, p.stdout + p.stderr
def arabic():
    """The approved recordings: a seal over every file. Nothing may change them without the owner."""
    now = {f.replace('\\', '/'): hashlib.md5(open(f, 'rb').read()).hexdigest() for d in FOLDERS for f in glob.glob(d + '/**/*', recursive=True) if f.lower().endswith(('.ogg', '.wav', '.mp3'))}
    was = dict(reversed(l.split('  ', 1)) for l in open(SEAL, encoding='utf-8').read().splitlines() if l) if os.path.exists(SEAL) else {}
    for f in was:
        if f not in now: errors.append(f'an approved Arabic recording is gone: {f}')
        elif now[f] != was[f]: errors.append(f'an approved Arabic recording was changed: {f} (git checkout it; only the owner may record it anew)')
    new = [f for f in now if f not in was]
    if new and was: errors.append(f'{len(new)} Arabic recordings have no seal ({new[0]}): if the owner approved them, --accept')
    return now
FOLDERS = json.load(open(KNOWN, encoding='utf-8'))['arabic_folders'] if os.path.exists(KNOWN) else sys.exit('no ' + KNOWN)
known = json.load(open(KNOWN, encoding='utf-8')); accept = '--accept' in sys.argv
sealed = arabic()
if '--arabic' not in sys.argv:
    code, out = run('tools/i18n/extract.py')
    if code: errors.append('extract.py: ' + out[-300:])
    code, out = run('tools/i18n/audit.py'); m = re.search(r'(\d+) texts, (\d+) wrong', out)
    if code or not m or m[2] != '0': errors += [l.strip() for l in out.splitlines() if 'WRONG' in l] or ['audit.py: ' + out[-300:]]
    with tempfile.TemporaryDirectory() as d:
        code, out = run('tools/voice/inventory.py', d)
        if code: errors.append('inventory.py: ' + out[-300:]); sums = {}
        else: sums = json.load(open(d + '/SUMS.json', encoding='utf-8'))
    code, out = run('tools/voice/check_recordings.py', 'bn')
    wrong = [l.strip() for l in out.splitlines()[1:] if re.search(r': [1-9]', l) and 'missing' not in l]
    twins = [l for l in wrong if 'same sound' in l]; wrong = [l for l in wrong if l not in twins]
    if wrong or not out.strip(): errors.append('recordings of Bangla: ' + ' / '.join(wrong) + out[-200:] * (not wrong))
    if twins: notes.append('recordings of Bangla: ' + twins[0] + ' (s121_end and s1_l22_intro are said alike on purpose)')
    en = [f for f in glob.glob('assets/Audio/voice_en/**/*', recursive=True) if f.lower().endswith(('.ogg', '.wav', '.mp3'))]
    if en:
        code, out = run('tools/voice/check_recordings.py', 'en')
        if code: errors.append('recordings of English: ' + out[-400:])
        bn = {hashlib.md5(open(f, 'rb').read()).hexdigest(): f for f in glob.glob('assets/Audio/voice_bn/**/*.ogg', recursive=True)}
        errors += [f'a Bangla recording lies among the English ones: {f}' for f in en if hashlib.md5(open(f, 'rb').read()).hexdigest() in bn]
    say = open('scripts/i18n/lang.gd', encoding='utf-8').read() + open('scripts/learning/voice_lines.gd', encoding='utf-8').read()
    now = {'texts_translated': int(m[1]) if m else 0, 'texts_on_purpose_bangla': 5, 'voice_ids': sums.get('lines'), 'english_needed': sums.get('en_to_record'), 'deferred': sums.get('later_or_unused'),
           'bangla_missing': sums.get('bn_missing'), 'bangla_there': sums.get('bn_recorded'), 'english_there': len(en), 'arabic_approved': len(sealed), 'lines_that_speak_of_religion': sums.get('religious')}
    for k, v in now.items():
        w = known['counts'].get(k); print(f'  {k:32}{v!s:>7}' + ('' if v == w else f'   was {w}'))
        if v != w and not accept: notes.append(f'{k}: {w} -> {v} (if that was meant: --accept)')
    if now['bangla_missing']: notes.append(f"{now['bangla_missing']} Bangla lines have no voice: the words are shown")
    if now['english_needed']: notes.append(f"{now['english_needed']} English lines have no voice: the words are shown, never the Bangla voice")
    if accept: known['counts'] = now
if accept and not [e for e in errors if 'changed' in e or 'gone' in e]:
    json.dump(known, open(KNOWN, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=1)
    open(SEAL, 'w', encoding='utf-8', newline='\n').write(''.join(f'{h}  {f}\n' for f, h in sorted(sealed.items()))); errors = [e for e in errors if 'no seal' not in e]
for what, l in (('ERROR', errors), ('NOTE', notes), ('PEOPLE', ['English texts are drafts until somebody who teaches children has read them', 'texts that speak of religion wait for an alim (art_source/batch08_*/RELIGIOUS-REVIEW-CHECKLIST.csv)'] if '--arabic' not in sys.argv else [])):
    for x in l: print(what, x)
print(f'check_language: {len(errors)} errors, {len(notes)} notes'); sys.exit(int(bool(errors)))
