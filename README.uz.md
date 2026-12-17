# Flutter uchun Claude Code agentlari

[English](README.md) · **O'zbekcha**

Flutter'dagi kundalik ishni tezlashtiradigan 15 ta [Claude Code subagent](https://code.claude.com/docs/en/sub-agents)i va ularni bitta zanjirga ulaydigan `feature-pipeline` skill'i. Agentlar API ulash, Figma bilan solishtirish, review, refaktor, test, crash tahlili, performance, tarjimalar, xavfsizlik, paketlarni yangilash, release notes va Jira bilan ishlaydi.

Har bir agent ishlayotgan loyihaning o'z qoidalarini (`CLAUDE.md`, `.cursor/rules`) o'qiydi, shuning uchun istalgan Flutter loyihada ishlaydi. [`templates/CLAUDE.md`](templates/CLAUDE.md) shablonidan boshlang: u qanchalik to'liq to'ldirilsa, agentlar shunchalik kam taxmin qiladi va kam savol beradi.

**Umumiy qoidalar:**
- Agentlar faqat dev, staging yoki lokal backend bilan ishlaydi, production bilan hech qachon.
- Ma'lumot yozish, Jira'ga post qilish va push qilish faqat sizning tasdig'ingizdan keyin bo'ladi.
- Ko'p agentlar faqat o'qiydi. Ulardan ba'zilarida (`figma-matcher`, `simulator-qa-tester`, `jira-writer` va performance auditor) fayllarni tahrirlash tool'lari texnik jihatdan yopiq.

Agentni ishga tushirish uchun Claude Code'da uning nomini aytish yoki vazifani oddiy so'z bilan yozish kifoya. Masalan, "review qil" deb yozsangiz, Claude kerakli agentni o'zi tanlaydi.

## Agentlar

### Kod yozish

**`api-integrator`** — backend endpoint'ini ilovaga boshidan oxirigacha ulaydi.
Avval haqiqiy javobni o'qiydi (backend kodi, OpenAPI yoki dev'ga jonli so'rov). Keyin DTO, Retrofit metodi, repository va domain modelini yozadi, code generation'ni ishga tushiradi va natijani jonli backend bilan tekshiradi. Nullability'ni spec'dan oladi, enum'larga `unknown` qiymat qo'shadi va pul summalarini tiyinda `int` sifatida saqlaydi. `GET` so'rovlarini erkin yuboradi. Ma'lumot o'zgartiradigan so'rovlarni (`POST`/`PUT`/`DELETE`) faqat ruxsat bilan yuboradi.
*Misol:* "endpoint ulab ber", "API endi `status` maydonini ham qaytaradi, uni ekranda ko'rsat". · Fayllarni o'zgartiradi.

**`flutter-refactorer`** — review natijalarini xatti-harakatni o'zgartirmasdan qo'llaydi.
Katta page'larni widget'larga ajratadi, `const` qo'shadi, hardcode qilingan matn, o'lcham va ranglarni loyihaning kalitlari va token'lariga ko'chiradi. Refaktordan oldin va keyin testlarni ishga tushirib, hech narsa o'zgarmaganini isbotlaydi. Bug va xavfsizlik tuzatishlarini o'zi qilmaydi, ularni asosiy sessiyaga qaytaradi.
*Misol:* "review'ni qo'lla", "bu page'ni widget'larga ajrat". · Fayllarni o'zgartiradi.

**`dependency-upgrader`** — paketlarni xavfsiz yangilaydi.
Paketlarni birga yangilanishi kerak bo'lgan guruhlarga ajratadi (bloc, freezed, retrofit, Firebase). Har bir guruh uchun changelog'ni o'qiydi, kodni moslaydi, analyze va testlarni ishga tushiradi. Qizil (o'tmagan) holatni commit qilmaydi. iOS yoki Android'ning minimal versiyasini oshirishdan oldin ruxsat so'raydi.
*Misol:* "paketlarni yangila", "dio'ni yangi versiyaga o'tkaz". · Fayllarni o'zgartiradi.

### Review va sifat

**`flutter-code-reviewer`** — o'zgarishlarni loyiha qoidalari bo'yicha tekshiradi.
Lokalizatsiya, state boshqaruvi, layout, fayl hajmi (default 250 qator), accessibility, `emit` dan oldin `isClosed` tekshiruvi, testlar yetishmasligi va xavfsizlikka oid o'zgarishlarni ko'radi. Topilmalar fayl va qator raqami bilan beriladi.
*Misol:* "review qil", "MR'dan oldin kodimni tekshir". · Fayllarga tegmaydi.

**`l10n-auditor`** — tarjimalarni tekshiradi.
Hardcode qilingan matnlarni, biror tilda yetishmayotgan, ishlatilmayotgan yoki kodda bor-u lekin hech qayerda aniqlanmagan kalitlarni topadi. O'zbekcha matnda qolib ketgan kirill harflarini ham ko'radi. Tez va arzon ishlaydi, uni har commit'dan oldin ishlatsa bo'ladi.
*Misol:* "tarjimalarni tekshir", "kalitlar yetishmayaptimi?". · Fayllarga tegmaydi.

**`figma-matcher`** — ishlab turgan ekranni Figma bilan solishtiradi.
Spacing, o'lchamlar, shriftlar, ranglar, burchak radiuslari va matnlardagi farqlarni aniq tuzatish ko'rsatmasi bilan ro'yxat qiladi. Tuzatishlarni asosiy sessiya yoki `flutter-refactorer` qo'llaydi.
*Misol:* "Figma bilan solishtir", "pixel perfect qil". · Fayllarga tegmaydi.

**`mobile-security-auditor`** — bank va moliya ilovalari uchun xavfsizlik tekshiruvi.
Quyidagilarni tekshiradi:
- token va shaxsiy ma'lumotlar qayerda saqlanayotgani;
- koddagi secret'lar va loglarga tushayotgan maxfiy ma'lumotlar;
- TLS va certificate pinning, cleartext trafik;
- screenshot va app switcher orqali ma'lumot chiqib ketishi;
- release'da qolib ketgan debug kod;
- deep link, WebView va biometriya.

Topilmalar Critical, High, Medium va Low darajalarga ajratiladi.
*Misol:* "xavfsizlikni tekshir", "release'dan oldin audit qil". · Fayllarga tegmaydi.

### Test

**`flutter-test-writer`** — testlar yozadi va ishga tushiradi.
Cubit, repository, widget va golden (screenshot) testlarini yozadi. Faqat o'zi yozgan testlarni tuzatadi. App'dagi bug'ni topgan testni `skip: 'APP BUG: …'` bilan belgilaydi va hisobotda birinchi o'rinda ko'rsatadi.
*Misol:* "shu cubit uchun test yoz", "bugungi o'zgarishlarni testlar bilan qopla". · Faqat test fayllarini o'zgartiradi.

**`patrol-test-writer`** — Patrol bilan E2E testlar yozadi.
Login, OTP, kartalar, o'tkazma kabi muhim flow'larni simulator yoki emulator'da avtomatik sinaydi. Faqat dev, staging yoki mock API bilan ishlaydi. Test ma'lumotlarini `.env.test` faylidan oladi. Har bir testni 3 marta ishga tushirib, beqarorligini tekshiradi.
*Misol:* "login flow'i uchun E2E test yoz". · Test fayllarini o'zgartiradi va app kodiga faqat `Key` qo'shadi.

**`simulator-qa-tester`** — flow'ni simulator'da qo'lda sinab ko'radi.
Ekranni bosadi, scroll qiladi, matn yozadi va screenshot oladi. Ekrandagi ma'lumotni backend'dagi haqiqiy ma'lumot bilan solishtiradi. Ma'lumot o'zgartiradigan har bir qadamdan oldin ruxsat so'raydi. Bu bir martalik tekshiruv. Doimiy testlar uchun `patrol-test-writer`dan foydalaning.
*Misol:* "simulator'da shu flow'ni tekshir". · Fayllarga tegmaydi.

### Bug va performance

**`flutter-bug-investigator`** — bug yoki crash'ning asl sababini topadi.
Simptom yoki crash report bilan ishlaydi (Crashlytics, Sentry, TestFlight). Obfuscated stacktrace'ni symbolicate qiladi va ma'lumot oqimini API'dan repository va cubit orqali widget'gacha kuzatadi. Natijada sababni, eng kichik tuzatishni va xatoni takrorlaydigan testni beradi. O'zi hech narsani tuzatmaydi.
*Misol:* "nega crash bo'lyapti", "bug'ni top". · Fayllarga tegmaydi.

**`flutter-performance-auditor`** — ilovaning performance'ini o'lchaydi.
Quyidagilarni o'lchaydi:
- release ilova hajmi va uni nima egallayotgani;
- ishga tushish vaqti;
- RAM sarfi va memory leak'lar;
- qurilmadagi joy.

Kodni ham tekshiradi:
- kerakligidan katta o'lchamda decode bo'ladigan rasmlar;
- dispose qilinmagan controller'lar;
- keraksiz rebuild'lar;
- main isolate'dagi og'ir ishlar;
- ishlatilmayotgan paketlar.

Hisobotdagi har bir raqamga uni olgan buyruq yoziladi. Agent taxminiy raqam keltirmaydi.
*Misol:* "ilova qancha joy egallaydi", "performance audit qil". · Fayllarga tegmaydi.

**`flutter-performance-optimizer`** — performance tuzatishlarini qo'llaydi.
Har safar bitta o'zgarish qiladi, undan oldin va keyin o'lchaydi va faqat foyda berganini qoldiradi. Asset'larni siqish yoki o'chirish, paketni olib tashlash va release build sozlamalari uchun avval ruxsat so'raydi.
*Misol:* "optimizatsiya qil", "ilova hajmini kamaytir". · Fayllarni o'zgartiradi.

### Hujjat va Jira

**`release-notes-writer`** — versiya uchun release notes tayyorlaydi.
Git tarixidan jamoa va QA uchun ticket kalitlari bilan changelog yozadi. Undan tashqari App Store va Google Play uchun o'zbek (lotin), rus va ingliz tilida, store limitlariga sig'adigan matn tayyorlaydi.
*Misol:* "3.4.0 uchun release notes yoz". · Fayllarga tegmaydi.

**`jira-writer`** — bajarilgan ishni Jira task'lariga aylantiradi.
Jamoaning mavjud uslubida yozadi va task'larni kerakli epic'ga bog'laydi. Avval qoralamalarni ko'rsatadi. Task yaratish va Done'ga o'tkazish faqat sizning tasdig'ingizdan keyin bo'ladi.
*Misol:* "Jira'ga yozib chiq". · Fayllarga tegmaydi, faqat Jira bilan ishlaydi.

## Skill: `feature-pipeline`

Bitta Jira ticket'ni MR'ga tayyor branch'gacha olib boradi. Bosqichlar ketma-ketligi:

preflight tekshiruvi → API → UI → Figma bilan solishtirish → tarjimalar → testlar → review va xavfsizlik → tuzatishlar → simulator QA → MR qoralamasi

Har bir qadamdan keyin analyze va testlar ishga tushadi. Bitta xatoni 3 marta tuzata olmasa, to'xtab hisobot beradi. Review ko'pi bilan 2 raund bo'ladi. Push qilish va Jira'ni yangilash faqat tasdiqdan keyin.
*Misol:* "ABC-123 ni boshidan oxirigacha qil".

## Qo'shimcha vositalar

**Hook'lar (`hooks/`)** — qaysi agent ishlayotganidan qat'iy nazar ishlaydigan avtomatik tekshiruvlar:
- `guard-bash.sh` quyidagilarni bloklaydi: production host'lar, force push, main, develop va release branch'lariga push, `DROP`/`TRUNCATE`, Keychain'dan o'qish, xavfli `rm -rf`. Boshqa push'lar va bazaga yozishdan oldin tasdiq so'raydi.
- `dart-format-analyze.sh` har bir `.dart` tahriridan keyin faylni formatlaydi. Analyzer xato topsa, uni Claude'ga darhol qaytaradi.
- `telegram-notify.sh` agent ishini tugatganda yoki Claude ruxsat kutayotganda Telegram'ga qisqa xabar yuboradi. Default holatda xabarda kod ham, topilmalar ham bo'lmaydi.

**GitLab MR review (`ci/gitlab/`)** — har bir MR'ni `flutter-code-reviewer` bilan avtomatik ko'rib chiqadi va natijani MR'ga bitta izoh qilib yozadi. Faqat maslahat beradi, merge'ni bloklamaydi.

**Performance o'lchovlari (`perf/measure.sh`)** — ilova hajmi, ishga tushish vaqti, xotira, qurilmadagi joy va asset'larni o'lchaydi hamda natijalarni "oldin/keyin" solishtiradi.

**Lint qoidalari (`tooling/flutter_team_lints`)** — analyzer plugini (Dart 3.10 / Flutter 3.38 va undan yangi versiyalar uchun). Xatolarni IDE'da yozish paytidayoq va `flutter analyze` natijasida ko'rsatadi:
- `await` dan keyin `isClosed` tekshiruvisiz `emit()`;
- dispose qilinmagan controller, subscription va timer'lar;
- SharedPreferences'da saqlangan token, PIN va parollar.

Bu uchtasi default holatda yoqilgan. Yana uchta qoida faqat siz yoqsangiz ishlaydi: hardcode qilingan matn, hardcode qilingan ranglar va 250 qatordan uzun UI fayllar. Plugin yoqilgan bo'lsa, `flutter-code-reviewer` bu narsalarni qaytadan tekshirmaydi va mantiq hamda arxitekturaga e'tibor qaratadi.

**Feature brick'i (`tooling/bricks/clean_feature`)** — mason shabloni. `mason make clean_feature --name cards --entity card --path /v1/cards` buyrug'i bir soniyada jamoa stack'idagi to'liq feature'ni yaratadi: data, domain va presentation qatlamlari, DI ro'yxatdan o'tkazish, l10n kalitlari ishlatilgan page hamda bloc_test va mocktail testlari. Loyihada bu brick bo'lsa, `feature-pipeline` undan foydalanadi.

**`templates/CLAUDE.md`** — agentlar ishlashi uchun loyihaga qo'shiladigan shablon. Unda buyruqlar, muhitlar, test ma'lumotlari, kod qoidalari, lokalizatsiya, xavfsizlik va performance chegaralari bo'limlari bor.

## O'rnatish

```bash
git clone https://github.com/kozimjon9824/claude-agents.git ~/claude-agents
ln -s ~/claude-agents/agents ~/.claude/agents
ln -s ~/claude-agents/skills ~/.claude/skills
claude agents        # ro'yxatda 15 ta agent ko'rinishi kerak
```

Hook'lar, CI va performance o'lchovlarini sozlash bo'yicha batafsil ma'lumot [README.md](README.md)da.
