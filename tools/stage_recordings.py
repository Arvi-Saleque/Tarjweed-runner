"""What still has to be recorded for stage 1: reads the lines of scripts/learning/voice_lines.gd and the words of
scripts/learning/stages/word_card.gd, writes docs/stages/STAGE-01-recordings.md.   py -3 tools/stage_recordings.py"""
import os, re
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); read = lambda p: open(os.path.join(ROOT, p), encoding="utf-8").read()
v = read("scripts/learning/voice_lines.gd"); have = {os.path.splitext(f)[0] for f in os.listdir(os.path.join(ROOT, "assets/Audio/voice_bn"))}; bn = lambda n: str(n).translate(str.maketrans("0123456789", "০১২৩৪৫৬৭৮৯"))
rows = re.findall(r'\t\["(\w+)", "(.*?)", "(.*?)"\],', v[v.index("const STAGE1: Array"):v.index("static func to_record")])
for a, b, c in re.findall(r'\t"(s1_l\d\d)": \["(.*?)", "(.*?)"\]', v): n = "১." + bn(int(a[-2:])); rows += [(a + "_intro", b, "লেভেল %s: map থেকে শুরু" % n), (a + "_done", c, "লেভেল %s: উৎসবে" % n)]
rows = [r for r in rows if r[0] not in have]
who = lambda r: "ইমাম" if "ইমাম" in r[2] else "মিস্ত্রি" if "মিস্ত্রি" in r[2] else "দোয়েল"
words = [w for w in re.findall(r'"(\w+)": \["([^"]+)", "([^"]+)"\]', read("scripts/learning/stages/word_card.gd")) if not os.path.exists(os.path.join(ROOT, "assets/Audio/words/%s.ogg" % w[0]))]
NOTE = {"দোয়েল": "আগের মতো AI কণ্ঠ চলবে।", "ইমাম": "**কুরআনের ঘটনার লাইন আলেম দেখে দেওয়ার পরেই রেকর্ড।** দোয়েলের গলায় না, একজন বড় মানুষের গলায়। কোন কণ্ঠ, মালিক ঠিক করবেন (নিজে পড়লে সবচেয়ে ভালো)।", "মিস্ত্রি": "গ্রামের বাঁশের মিস্ত্রি, একজন বড় মানুষের হাসিখুশি গলা।"}
out = "# স্টেজ ১: যা রেকর্ড করতে হবে\n\nএই লাইনগুলোর এখনো কোনো আওয়াজ নেই। গেমে লেখা দেখা যায়, আওয়াজ বাজে না। হরফের আওয়াজ সব আছে (মালিকের নিজের কণ্ঠ), তাই শুনে চেনার খেলা পুরো চলে।\n\nফাইল: `assets/Audio/voice_bn/<নাম>.ogg` (`docs/voice-generation.md`)। ফাইল বসালেই বাজবে, code বদলাতে হয় না। তালিকাটা `tools/stage_recordings.py` বানায়, হাতে বদলাবেন না।\n"
for w in NOTE:
    part = [r for r in rows if who(r) == w]
    if part: out += "\n## %s (%sটা)\n\n%s\n\n| নাম | লেখা | কোথায় |\n|---|---|---|\n%s\n" % (w, bn(len(part)), NOTE[w], "\n".join("| `%s` | %s | %s |" % r for r in part))
out += "\n## আরবি শব্দ (%sটা)\n\n**শুধু মালিকের নিজের কণ্ঠ।** `assets/Audio/words/<নাম>.ogg`। শোনা আর দেখার জন্য, পরীক্ষা না।\n\n| নাম | শব্দ | মানে |\n|---|---|---|\n%s\n" % (bn(len(words)), "\n".join("| `%s` | %s | %s |" % w for w in words))
open(os.path.join(ROOT, "docs/stages/STAGE-01-recordings.md"), "w", encoding="utf-8", newline="\n").write(out); print(len(rows), "lines", len(words), "words")

# The same lines as plain lists (name <TAB> text <TAB> where), one file for each voice.
for w, f in {"দোয়েল": "doel", "মিস্ত্রি": "mistri", "ইমাম": "imam"}.items():
    open(os.path.join(ROOT, "docs/stages/STAGE-01-%s.tsv" % f), "w", encoding="utf-8", newline="\n").write("".join("%s\t%s\t%s\n" % r for r in rows if who(r) == w))
