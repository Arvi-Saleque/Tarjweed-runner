# দোয়েলের বাংলা কণ্ঠ

দোয়েলের লাইনগুলো তুমি নিজে রেকর্ড করবে; ফাইল রাখবে `assets/Audio/voice_bn/`-এ, নাম = লাইনের id।
(যন্ত্রে বানানো খোলা-লাইসেন্সের কণ্ঠ শুনে ভালো লাগেনি বলে সরিয়ে দেওয়া হয়েছে।)
দোয়েল কথা বলার সময় হরফের শব্দ অপেক্ষা করে, শেষ হলে বাজে।

নিচের ধাপ শুধু ঐচ্ছিক, যদি কখনো Gemini বা Cartesia দিয়ে বানাতে চাও।

**এখন যেভাবে হয় (২১ ডিসেম্বর থেকে):** Cartesia sonic-3.6, বাংলা কণ্ঠ "Pooja", ৩ semitone উঁচু, −১৬ LUFS; গল্পের শুরু আর শেষের লাইনের আগে পাখির ডাক। Script মালিকের PC-তে।

## Gemini বা Cartesia দিয়ে (নিজের PC-তে, ঐচ্ছিক)

দোয়েলের ১২৪টা বাংলা লাইন (`docs/voice-lines-bn.tsv`) text-to-speech দিয়ে বানানো যায়।
স্ক্রিপ্ট: `tools/generate_voice_lines.ps1`। ফাইলগুলো যায় `assets/Audio/voice_bn/<id>.wav`-এ, গেম নিজেই বাজায়।

- আরবি ২৮টা হরফের উচ্চারণ কখনো এখানে বানানো হয় না; সেগুলো আগের অনুমোদিত রেকর্ডিং।
- API key কোনো ফাইলে, repo-তে বা চ্যাটে থাকে না: শুধু ওই PowerShell জানালার মেমরিতে।
- `{name}` লাইনে কণ্ঠ বলে "বন্ধু", `{letter}` লাইনে "এই হরফটা" (এক ফাইল সব বাচ্চার জন্য)।

## কোনটা ভালো

দুটোতেই বাংলা আছে (Cartesia Sonic 3.6: `bn`; Gemini 3.8 Flash TTS: Bangla)।
- **Gemini (Google AI Studio):** কেমন সুরে বলবে তা লিখে বলা যায় (হাসিখুশি, ধীরে, ৫ বছরের শিশুর সাথে), তাই বাচ্চাদের জন্য সুর মেলানো সহজ। কণ্ঠ: Leda (তরুণ), Achird (বন্ধুসুলভ), Puck (উচ্ছল)।
- **Cartesia:** বাংলার নিজস্ব কণ্ঠের তালিকা আছে (`-ListVoices`), উচ্চারণ স্বাভাবিক হতে পারে; সুর বদলানো যায় কম (গতি আর emotion)।
- Gemini-তে বাংলায় মাঝে মাঝে "No audio generated" সমস্যার খবর আছে; তাই আগে দুটো থেকেই ৫টা নমুনা শুনে ঠিক করুন।

## ধাপ (PowerShell, প্রজেক্ট ফোল্ডারে)

```powershell
cd "D:\3 - 2\Tarjweed-runner"
Set-ExecutionPolicy -Scope Process Bypass
$env:GEMINI_API_KEY = Read-Host 'Paste the key'
.\tools\generate_voice_lines.ps1 -Provider gemini -Sample -Voice Leda
.\tools\generate_voice_lines.ps1 -Provider gemini -Sample -Voice Achird
```

Cartesia-র জন্য:

```powershell
$env:CARTESIA_API_KEY = Read-Host 'Paste the key'
.\tools\generate_voice_lines.ps1 -Provider cartesia -ListVoices
.\tools\generate_voice_lines.ps1 -Provider cartesia -Sample -Voice <voice-id>
```

নমুনা থাকে `voice_samples\` ফোল্ডারে (git আর Godot দুটোই এড়িয়ে যায়)। পছন্দ হলে সব লাইন:

```powershell
.\tools\generate_voice_lines.ps1 -Provider gemini -Voice Leda -Force
```

`-Force` দিলে নতুন ফাইল আগের একই নামের ফাইলের জায়গা নেয়। তারপর Godot একবার খুললে নতুন শব্দগুলো import হবে। কোনো লাইন আবার বানাতে: `-Only celebrate,journey_hello -Force`।

লাইন যোগ বা বদল করলে তালিকা নতুন করে লিখতে: `godot --headless --path . res://tools/godot/voice_list.tscn`
