# Adventure modes: গাড়ি, সাইকেল, নৌকা (Phase 4B)

দৌড় এখনও আছে। হোম স্ক্রিনের নিচে পাঁচটা গোল বোতাম: দৌড়, গাড়ি, সাইকেল, নৌকা, গ্যারেজ।
শেখার অংশ (ListenManager, অডিও, স্টেজ, তারা, সেভ) সব মোডে একই। মোড শুধু দেখতে আর চালাতে আলাদা।

## জায়গা (দেশের সাথে যোগ)

| মোড | জায়গা |
|---|---|
| গাড়ি | কক্সবাজারের মেরিন ড্রাইভ, গ্রামের মেঠোপথ |
| সাইকেল | সিলেটের চা বাগান, গ্রামের মেঠোপথ |
| নৌকা | বরিশালের পেয়ারা বাগান (খাল), সুনামগঞ্জের টাঙ্গুয়ার হাওর |

পথের পাশে জায়গার নাম লেখা সাইনবোর্ড থাকে। নতুন জায়গা যোগ করতে:
`scripts/adventure/adventure_mode.gd` এর `PLACES` আর `MODE_PLACES`, তারপর
`scripts/world/water_places.gd` (জল) বা `place_scenery.gd` (রাস্তা)।

## বিমান (Learning World, ২০২৬-১২)

শেখার অংশেও এখন পঞ্চম রাইড "বিমান": ছোট বিমান মঞ্চের জায়গার ওপর দিয়ে ১.৫ মিটার উঁচুতে ওড়ে। একটাই উচ্চতা, ওপরে-নিচে যাওয়া নেই, পথে বাধা নেই; জোনাকি বিমানের উচ্চতায় ভাসে। Extreme-এর তিন উচ্চতা আর ম্যাপ আগের মতোই আলাদা। বিস্তারিত: `docs/learning-world.md`.

## কোড কোথায়

- `scripts/adventure/adventure_mode.gd`: কোন মোড, কোন জায়গা, ক্যামেরা, লাফ দেওয়া যাবে কিনা (`can_jump`)। সেভ key `adventure_mode`।
- `scripts/adventure/vehicle_catalog.gd`: গাড়ি/নৌকার তালিকা, কত তারায় খোলে, রং, স্টিকার, চাকা/পাল। সেভ key `garage_<mode>`।
- `scripts/adventure/vehicle_builder.gd`: কোডে বানানো গাড়ি আর নৌকা; Kenney ফাইল থাকলে সেটা আগে লোড করে।
- `scripts/adventure/vehicle_rig.gd`: চাকা ঘোরা, suspension, হেলে পড়া, নৌকা দোলা, ঢেউয়ের ফেনা, বৈঠা।
- `scripts/adventure/seated_pose.gd`: নায়ক/নায়িকা বসে চালায়।
- `scripts/world/listen_gate.gd`: গেটের জায়গায় ভাসমান অক্ষর-কার্ড।
- `scripts/ui/garage_screen.gd`: "আমার গ্যারেজ" (৩D preview, রং, স্টিকার, চাকা/পাল, জায়গা)।
- `scripts/ui/mode_icon.gd`: হোমের মোড-বোতামের আঁকা আইকন।

## ন্যায্যতা (fairness)

- গাড়ি/নৌকা খোলে শুধু শেখার তারা দিয়ে (ঠিক উত্তর থেকে পাওয়া)। কেনা যায় না।
- সব গাড়ি/নৌকার গতি এক। পরীক্ষা `adventure_check` এটা মেপে দেখে।
- বৈঠা বোতাম শুধু ছিটে জল আর মজা; গতি বাড়ায় না।
- নৌকায় লাফ নেই। কাঠের গুঁড়ি আর ভাসমান খালি ঝুড়ি ছুঁলে শুধু একটু ধীর হয়।
- ভুল কার্ড ভাঙে না, শুধু চুপ করে দুলে ওঠে; ঠিক কার্ড সোনালি ঝিলিক দিয়ে উঠে মিলিয়ে যায়।

## Kenney ফাইল (ক্লাউড থেকে নামানো যায়নি)

kenney.nl ক্লাউড থেকে 403 দেয়। তাই এখন সব গাড়ি/নৌকা কোডে বানানো, সরল low-poly।
নিচের ফাইলগুলো রাখলে গেম নিজে থেকেই সেগুলো ব্যবহার করবে (`.glb` বা `.gltf`, ফোল্ডারের মূলে
অথবা `Models/GLB format/` এর ভেতরে):

**Car Kit** (https://kenney.nl/assets/car-kit, CC0) → `assets/Vehicles/kenney_car_kit/`
- `suv` (জিপ), `hatchback-sports` (ছোট্ট গাড়ি), `truck` (পিকআপ), `race` (স্পোর্টস কার)

**Watercraft Kit** (https://kenney.nl/assets/watercraft-kit, CC0) → `assets/Vehicles/kenney_watercraft_kit/`
- `boat-row-small` (ডিঙি), `boat-sail-a` (পালতোলা), `boat-fishing-small` (মাছ ধরার নৌকা)

সিএনজি, রিকশা, সাইকেল, স্কুটার, মোটরবাইক আর রঙিন নৌকা Kenney-তে নেই, তাই কোডেই থাকবে।
Kenney মডেলের মুখ কোন দিকে আর বসার উচ্চতা এখনও আসল ফাইলে মিলিয়ে দেখা হয়নি; ফাইল
রাখার পর `tests/vehicle_gallery.tscn` চালিয়ে দেখে নিতে হবে। ফাইল যোগ করলে `CREDITS.md`-তে এক লাইন দিন।

## ভবিষ্যতের পাঠ (হরকত, তানভীন…)

কার্ডে যে লেখা দেখায় তা আসে ListenManager-এর প্রশ্ন থেকে (`letter_text`), তাই হরকতসহ অক্ষর
(যেমন "بَ") বা দুই অক্ষরের শব্দও কার্ডে আঁটে; বড় লেখা নিজে থেকে ছোট হয়। নতুন পাঠ মানে নতুন
প্রশ্নের তালিকা আর অডিও, মোড বা কার্ডের কোড বদলাতে হবে না।

## পরীক্ষা

```
godot --headless --path . res://tests/script_check.tscn
xvfb-run -a godot --rendering-method gl_compatibility --path . res://tests/adventure_check.tscn
ADV_MODES="boat:haor" xvfb-run -a godot ... res://tests/adventure_check.tscn   # একটা মোড
SHOTS_ONLY=garage xvfb-run -a godot ... res://tests/screenshots.tscn
SHOTS_ONLY=adventure SHOTS_MODES="car:marine_drive:jeep" xvfb-run -a godot ... res://tests/screenshots.tscn
```

`adventure_check` প্রতি মোডে দেখে: খেলা শুরু হয়, ঠিক জায়গা আর সাইনবোর্ড, ট্যাপে লেন বদল,
লাফ (নৌকায় লাফ নেই, বৈঠা আছে), বাধায় শুধু ধীর হওয়া, ভাসমান কার্ড, তিনটা আরবি উত্তর,
আরবি আওয়াজের সময় বাকি শব্দ নিচু হওয়া, গ্যারেজের সেভ, মোড বদল, আর সব মোডে গতি এক।
