"""The round ha: Noto Naskh Arabic shows a ha that stands alone as it looks at the beginning of a word. The Qaida has it
round, and a child must learn that one. This gives the font an `isol` rule (used by every text shaper on its own for a letter
that joins nobody): U+0647 alone -> the round ha the font has already (of U+06D5). Joined shapes stay.
  py -3 tools/fix_arabic_font.py      (changes the font file in place; safe to run again)"""
import os, sys
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables import otTables as ot
P = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "fonts/Noto_Naskh_Arabic/static/NotoNaskhArabic-Bold.ttf")
f = TTFont(P); g = f["GSUB"].table
if any(r.FeatureTag == "isol" for r in g.FeatureList.FeatureRecord): sys.exit("already done")
sub = ot.SingleSubst(); sub.mapping = {"uni0647": "uni06D5"}
look = ot.Lookup(); look.LookupType, look.LookupFlag, look.SubTable, look.SubTableCount = 1, 0, [sub], 1
g.LookupList.Lookup.append(look); g.LookupList.LookupCount += 1
rec = ot.FeatureRecord(); rec.FeatureTag = "isol"; rec.Feature = ot.Feature(); rec.Feature.FeatureParams = None
rec.Feature.LookupListIndex, rec.Feature.LookupCount = [g.LookupList.LookupCount - 1], 1
old = g.FeatureList.FeatureRecord; old.append(rec); order = sorted(range(len(old)), key=lambda i: (old[i].FeatureTag, i)); new = {o: n for n, o in enumerate(order)}
g.FeatureList.FeatureRecord = [old[i] for i in order]; g.FeatureList.FeatureCount = len(old); mine = new[len(old) - 1]
for s in g.ScriptList.ScriptRecord:
    for l in [s.Script.DefaultLangSys] + [r.LangSys for r in s.Script.LangSysRecord]:
        if l is None: continue
        l.FeatureIndex = sorted([new[i] for i in l.FeatureIndex] + ([mine] if s.ScriptTag in ("arab", "DFLT") else [])); l.FeatureCount = len(l.FeatureIndex)
        if l.ReqFeatureIndex != 0xFFFF: l.ReqFeatureIndex = new[l.ReqFeatureIndex]
f.save(P); print("round ha is in")
