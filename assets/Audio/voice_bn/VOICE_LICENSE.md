# দোয়েলের বাংলা কণ্ঠ: কোথা থেকে আর লাইসেন্স

এই ফোল্ডারের ১২৪টা `.ogg` ফাইল যন্ত্রে বানানো (text-to-speech), কোনো মানুষের রেকর্ডিং নয়।

- **মডেল:** Coqui TTS `tts_models/bn/custom/vits-female` (একক বাংলা মেয়ে কণ্ঠ, VITS, 22050 Hz),
  বানিয়েছেন @mobassir94 (github.com/mobassir94/comprehensive-bangla-tts)।
  Coqui TTS-এর মডেল তালিকায় (`TTS/.models.json`, release v0.13.3_models) এর লাইসেন্স লেখা **Apache 2.0**।
  ওই repo-র কোড MIT।
- **চালানোর টুল:** sherpa-onnx (k2-fsa, Apache-2.0)-এর ONNX রূপ `vits-coqui-bn-custom_female`।
- **পরের কাজ:** গলা ৮% উঁচু করা (গতি একই), নিচের গুঞ্জন কাটা, শুরু-শেষের নীরবতা ছাঁটা,
  সব লাইন একই জোরে (প্রায় −17 LUFS), ogg vorbis q5, মোনো 44.1 kHz।
  ধাপগুলো `tools/generate_voice_open.py`-এ। যে ১৩টা ছোট লাইন যন্ত্রে লিখিয়ে অস্পষ্ট লেগেছিল
  (hint_offer, right_1, surprise_rainbow, surprise_butterflies আর কয়েকটা হরফের নাম), সেগুলো
  `--noise 0.4 --noise-w 0.5` দিয়ে আবার বানানো।
- **একটা সতর্কতা:** মডেলটা IIT Madras-এর Indic TTS ডেটা দিয়ে শেখানো (repo-র বর্ণনা অনুযায়ী)।
  মডেলের লাইসেন্স Apache 2.0 লেখা থাকলেও ডেটার নিজের শর্ত আমরা পড়তে পারিনি।
  Play Store-এ দেওয়ার আগে নিশ্চিত হতে চাইলে নিজের রেকর্ডিং বা Gemini/Cartesia দিয়ে
  বানানো ফাইল একই নামে বসিয়ে দিলেই হবে (`docs/voice-generation.md`)।
- আরবি ২৮টা হরফের উচ্চারণ এখানে নেই, সেগুলো আগের রেকর্ডিংই থাকে।
