# Online leaderboard: নিরাপত্তা আর চালু করার নিয়ম

এখন খেলায় শুধু অক্ষর মোড চালু (`scripts/game_features.gd` এ `LETTERS_ONLY := true`),
তাই online leaderboard (`ONLINE_LEADERBOARD`) বন্ধ। নিচের কাজগুলো করা আছে যাতে পরে
চালু করলে Firebase-এর ডেটাবেস নিরাপদ থাকে।

## আগে কী ছিল

- খেলা কোনো লগইন ছাড়াই `/leaderboard`-এ সরাসরি POST করত। যে কেউ ইন্টারনেট থেকে
  যেকোনো নাম আর যেকোনো স্কোর লিখতে, অন্যের এন্ট্রি মুছতে বা বদলাতে পারত
  (ডেটাবেসের নিয়ম খোলা থাকলে)।
- HTTPS-এর সার্টিফিকেট যাচাই বন্ধ ছিল (`TLSOptions.client_unsafe()`), ফলে মাঝপথে কেউ
  ডেটা বদলে দিতে পারত।
- Repo-তে ডেটাবেসের কোনো নিয়মের ফাইল ছিল না। এখনকার live নিয়ম কী, সেটা এখান থেকে
  দেখা যায়নি (Firebase console-এ Realtime Database > Rules-এ দেখা যাবে)।

## এখন কী হয়েছে

**খেলার দিকে** (`scripts/autoload/leaderboard_service.gd`):
- প্রতিটা ফোন Firebase-এ একজন *বেনামি* ব্যবহারকারী হিসেবে ঢোকে (Anonymous sign-in:
  নাম, ইমেইল, পাসওয়ার্ড কিছু লাগে না)। তার চাবি শুধু ফোনেই থাকে
  (`user://firebase_auth.cfg`), save backup-এ যায় না।
- প্রতিটা ফোন শুধু নিজের একটা এন্ট্রি লেখে: `/leaderboard/<uid>`, আর শুধু তখন, যখন নিজের
  আগের সেরাটা ছাড়িয়ে যায়।
- পাঠানোর আগে নাম ছোট করা (১৬ অক্ষর), অদৃশ্য চিহ্ন বাদ, সংখ্যা সীমার মধ্যে কি না দেখা।
- সময়টা সার্ভার নিজে বসায়।
- সার্টিফিকেট যাচাই চালু (`TLSOptions.client()`)।
- পড়ার সময় সার্ভার থেকেই সেরা ১০০টা আনে (নিয়ম চালুর আগে পুরোনো পদ্ধতিতে সব আনে)।

**ডেটাবেসের নিয়ম** (`firebase/database.rules.json`):
- ডেটাবেসের বাকি সব জায়গা পড়া-লেখা বন্ধ।
- `/leaderboard` সবাই পড়তে পারে (শুধু নাম, দূরত্ব, কয়েন, মোড, কঠিনতা)।
- লেখা যায় শুধু নিজের `uid`-এর জায়গায়, sign-in করা অবস্থায়।
- প্রতিটা ঘর যাচাই হয়: নাম ১-১৬ অক্ষর, দূরত্ব ০-৫০,০০০ পূর্ণসংখ্যা, কয়েন ০-১০,০০০,
  মোড/কঠিনতা/runner শুধু ছোট ইংরেজি অক্ষর-সংখ্যা, সময় = সার্ভারের সময়, বাড়তি কোনো ঘর নয়।
- স্কোর শুধু বাড়তে পারে, আর একই এন্ট্রি ১০ সেকেন্ডের আগে আবার লেখা যায় না।
- `firebase/test_rules.py` দিয়ে এগুলো local emulator-এ পরীক্ষা করা হয়েছে (২০টা ঘটনা)।

যা এই নিয়ম আটকাতে পারে না: কেউ খেলার কোড খুলে বানানো স্কোর পাঠাতে পারে (সীমার মধ্যে)।
সেটা আরও কমাতে চাইলে পরে Firebase App Check চালু করা যায়।

**বাচ্চাদের গোপনীয়তা:** leaderboard-এ যে নাম যায়, সেটা সবাই দেখে। ৫-৭ বছরের বাচ্চার
আসল পুরো নাম না দিয়ে ডাকনাম দেওয়াই ভালো। Play Store-এ "Families" নীতির জন্যও এটা
খেয়াল রাখার বিষয়।

## চালু করার ধাপ (আপনার Firebase console-এ, আপনার সিদ্ধান্তে)

এগুলো live Firebase প্রজেক্ট বদলায়, তাই আমি নিজে করিনি।

1. **Anonymous sign-in চালু করুন:** Firebase console > Authentication > Sign-in method >
   Anonymous > Enable।
2. **Web API Key বসান:** Project settings > General > "Web API Key" কপি করে
   `scripts/autoload/leaderboard_service.gd`-এর `FIREBASE_API_KEY := ""`-এর ভেতরে দিন।
   (এটা গোপন চাবি নয়; শুধু প্রজেক্টের নাম চেনায়। সুরক্ষা দেয় ডেটাবেসের নিয়ম।)
3. **নিয়ম বসান**, দুইভাবে যেকোনো একটা:
   - **Console দিয়ে:** Realtime Database > Rules, পুরোনো লেখা মুছে
     `firebase/database.rules.json`-এর পুরোটা পেস্ট করুন > Publish।
   - **Terminal দিয়ে:** একবার `npm install -g firebase-tools`, তারপর repo ফোল্ডারে
     ```
     firebase login
     firebase use --add        (তালিকা থেকে tajweed-runner বেছে নিন)
     firebase deploy --only database
     ```
4. **পুরোনো এন্ট্রি:** আগের এন্ট্রিগুলো push-ID দিয়ে রাখা, নতুন নিয়মে কেউ সেগুলো বদলাতে
   পারবে না, কিন্তু leaderboard-এ দেখাবে। পরীক্ষার ময়লা ডেটা থাকলে console-এ
   Realtime Database > Data থেকে `leaderboard` মুছে দিতে পারেন।
5. Online leaderboard চালু করতে চাইলে তখন `scripts/game_features.gd`-এর
   `ONLINE_LEADERBOARD` বদলাতে হবে (এখন অক্ষর মোডে বন্ধ)।

নিয়ম বসানোর আগে local-এ যাচাই করতে চাইলে:
```
firebase emulators:start --only database --project demo-tr
python3 firebase/test_rules.py
```
সব লাইনে PASS আসা উচিত।
