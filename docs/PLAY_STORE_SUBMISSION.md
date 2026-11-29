# Google Play submission — texts, audit and checklist

Android counterpart of `docs/APP_STORE_SUBMISSION.md`. Copy the texts into
Play Console. Review every line before submitting; adjust anything that does
not match the final build.

**Static audit, nothing was built.** All findings come from reading
`android/`, `pubspec.yaml`/`pubspec.lock`, the plugin manifests in the pub
cache (and the AwnCore AAR that awesome_notifications pulls from JitPack),
the Flutter 3.44 Gradle plugin and `lib/` (grepped). Date: 2026-11-28.
Section 7 lists how to verify on the real AAB.

---

## 1. Store listing

| Field | Value |
|---|---|
| App name (30 max) | EN `Holy Quran Tamazight` (20) · FR `Saint Coran Tamazight` (21) · AR `القرآن الكريم بالأمازيغية` (25) |
| Category | Books & Reference (tags: Religion / Education if offered) |
| Price | Free, no in-app purchases, no ads |
| Contact e-mail | the support address (the same one as "Contact us" in the app) |
| Website | https://holy-quran-tamazight.web.app |
| Privacy policy | https://holy-quran-tamazight.web.app/privacy.html — **must be rewritten first, see 4.4** |

Listing languages: English (en-US, default), French (fr-FR), Arabic (ar).
Kabyle is not one of Play's listing languages, so there is no Kabyle listing.
The interface itself is in Kabyle as well.

Rules followed below: plain text (no Markdown, no emoji), no "free",
"best" or "#1" in the title, no "iPad" wording (tablets instead). Lengths
were counted with Python `len()`.

### 1.1 Short description (80 max)

| Lang | Text | Length |
|---|---|---|
| EN | The Quran (Warsh or Hafs) with its Tamazight translation, written and spoken. | 77 |
| FR | Le Coran (Warsh ou Hafs) en tamazight, écrit et lu à voix haute. | 64 |
| AR | المصحف بروايتي ورش وحفص مع ترجمة معانيه إلى الأمازيغية، مكتوبةً ومسموعة. | 72 |

### 1.2 Full description — English (1,639 / 4,000)

```
Holy Quran Tamazight brings the Noble Quran closer to Amazigh (Kabyle) speakers.

Read the Mushaf in the riwaya you use — Warsh (as read across North Africa) or Hafs — and understand every verse through its Tamazight translation, written and read aloud.

TAMAZIGHT TRANSLATION
• The translation of the meanings of the Quran into Tamazight (Kabyle), in Arabic script, by Professor Si Hadj Mohand Tayeb (may Allah have mercy on him), published by the King Fahd Glorious Quran Printing Complex.
• Each verse with its translation, verse by verse, for both Warsh and Hafs.
• Listen to the Tamazight translation of each verse.

LISTEN & LEARN
• Each verse in Arabic, then its Tamazight translation.
• Arabic only, Tamazight only, or both — repeat each verse 1, 2, 3 or 5 times.
• Follow along: the current verse is highlighted.
• Keeps playing with the screen off, with controls on the lock screen and in the notification.

READ
• Warsh and Hafs Mushaf, page by page.
• Long-press a verse: translation, Tafsir al-Muyassar, recitation, bookmark, share.
• Index by surah, juz and hizb (eighths for Warsh, quarters for Hafs).
• Search the verses.
• On tablets in landscape: a two-page Mushaf spread, with the translation in a side panel you can hide.

ALSO
• Listen to the whole Quran with many reciters.
• Save verses and plan a khatmah, with optional reading reminders.
• Share a verse as text or as an image, with its Tamazight translation.
• Themes, including Night, and an option to follow the device.
• Interface in Arabic, French, English and Kabyle.

No account, no ads, no data collected. An internet connection is needed for recitations and the spoken translation.
```

### 1.3 Full description — Français (1,744 / 4,000)

```
Saint Coran Tamazight rapproche le Noble Coran des locuteurs amazighs (kabyles).

Lisez le Mushaf dans votre riwaya — Warsh (lue au Maghreb) ou Hafs — et comprenez chaque verset grâce à sa traduction en tamazight, écrite et lue à voix haute.

TRADUCTION EN TAMAZIGHT
• Traduction des sens du Coran en tamazight (kabyle), en caractères arabes, par le Professeur Si Hadj Mohand Tayeb (qu'Allah lui fasse miséricorde), publiée par le Complexe du Roi Fahd pour l'impression du Saint Coran.
• Chaque verset avec sa traduction, verset par verset, pour Warsh et Hafs.
• Écoutez la traduction en tamazight de chaque verset.

ÉCOUTER ET APPRENDRE
• Chaque verset en arabe, puis sa traduction en tamazight.
• Arabe seul, tamazight seul, ou les deux — répétez chaque verset 1, 2, 3 ou 5 fois.
• Suivez la lecture : le verset en cours est mis en évidence.
• La lecture continue écran éteint, avec les commandes sur l'écran de verrouillage et dans la notification.

LIRE
• Mushaf Warsh et Hafs, page par page.
• Appui long sur un verset : traduction, tafsir al-Muyassar, récitation, favori, partage.
• Index par sourate, juz et hizb (huitièmes pour Warsh, quarts pour Hafs).
• Recherche dans les versets.
• Sur tablette en paysage : le Mushaf en double page, avec la traduction dans un panneau latéral que vous pouvez masquer.

AUSSI
• Écoutez tout le Coran avec de nombreux récitateurs.
• Enregistrez des versets et planifiez une khatma, avec des rappels de lecture facultatifs.
• Partagez un verset en texte ou en image, avec sa traduction en tamazight.
• Thèmes, dont Nuit, et option pour suivre l'appareil.
• Interface en arabe, français, anglais et kabyle.

Sans compte, sans publicité, aucune donnée collectée. Une connexion Internet est nécessaire pour les récitations et la traduction audio.
```

### 1.4 Full description — العربية (1,405 / 4,000)

```
تطبيق القرآن الكريم بالأمازيغية يقرّب كتاب الله من الناطقين بالأمازيغية (القبائلية).

اقرأ المصحف بالرواية التي تقرأ بها — ورش (رواية أهل المغرب) أو حفص — وافهم كل آية من خلال ترجمتها الأمازيغية مكتوبةً ومسموعة.

الترجمة الأمازيغية
• ترجمة معاني القرآن الكريم إلى الأمازيغية (القبائلية) بالحرف العربي، للأستاذ سي حاج محند الطيب رحمه الله، من إصدار مجمع الملك فهد لطباعة المصحف الشريف.
• كل آية مع ترجمتها، آيةً آية، لروايتي ورش وحفص.
• استمع إلى الترجمة الأمازيغية لكل آية.

استماع وتعلّم
• الآية بالعربية، ثم ترجمتها الأمازيغية.
• العربية فقط، أو الأمازيغية فقط، أو كلتاهما — مع تكرار كل آية 1 أو 2 أو 3 أو 5 مرات.
• تابع القراءة: الآية الحالية مظلّلة.
• يستمر التشغيل والشاشة مطفأة، مع أزرار التحكم على شاشة القفل وفي الإشعار.

القراءة
• مصحف ورش ومصحف حفص، صفحةً صفحة.
• اضغط مطوّلًا على آية: الترجمة، التفسير الميسر، التلاوة، الحفظ، المشاركة.
• فهرس السور والأجزاء والأحزاب (الأثمان لورش، والأرباع لحفص).
• البحث في الآيات.
• على الأجهزة اللوحية بالوضع الأفقي: المصحف على صفحتين متقابلتين، مع الترجمة في لوحة جانبية يمكن إخفاؤها.

وأيضًا
• الاستماع إلى القرآن كاملًا بأصوات قرّاء كثيرين.
• حفظ الآيات وتنظيم الختمة، مع تذكيرات اختيارية بالقراءة.
• مشاركة الآية نصًّا أو صورةً مع ترجمتها الأمازيغية.
• سمات متعددة منها الوضع الليلي، وخيار اتباع إعدادات الجهاز.
• واجهة بالعربية والفرنسية والإنجليزية والقبائلية.

بدون حساب، وبدون إعلانات، ولا يجمع أي بيانات. يلزم الاتصال بالإنترنت للتلاوات والترجمة الصوتية.
```

### 1.5 Graphics

| Asset | Requirement |
|---|---|
| App icon | 512×512 PNG, 32-bit, ≤ 1 MB (export from the adaptive icon source, no transparency cut-outs) |
| Feature graphic | **1024×500** PNG/JPEG, no alpha. Logo + "Holy Quran Tamazight" + a Mushaf page with a Tamazight translation strip; keep text away from the edges |
| Phone screenshots | 2–8, 16:9 or 9:16, 1080×1920 or larger recommended (Play wants ≥ 4 at 1080 px+ to be eligible for promotion) |
| 7" tablet screenshots | up to 8 (e.g. 1200×1920 portrait / 1920×1200 landscape) |
| 10" tablet screenshots | up to 8 (e.g. 1600×2560 / 2560×1600). Needed for the "Designed for tablets" signal — the two-page spread is a strong point |

Screens to capture (same list as iOS section 6): Translation screen (Warsh)
with Kabyle images · Listen & learn playing (verse highlighted) · Warsh
Mushaf page · long-press menu + ayah sheet · Index (hizb eighths) ·
**tablet landscape two-page spread with the translation panel** · share image
· onboarding or Settings in Kabyle. Add the lock-screen / notification media
controls on a phone if possible (also useful for the FGS video, 4.6).

---

## 2. App access

**All functionality is available without special access.** No login, no
account, no paywall. (Optional instruction for reviewers: "First launch:
choose the language and the riwaya. ☰ → Translation → Listen & learn.")

---

## 3. Ads, content rating, target audience

### 3.1 Ads
**No, my app does not contain ads.** No ad SDK in `pubspec.lock`.

### 3.2 Advertising ID (required for apps targeting API 33+)
**No, the app does not use advertising ID.** No ads-identifier, analytics,
Firebase or ads library is in the dependency tree (rate_my_app only pulls
Play's in-app review library), so `com.google.android.gms.permission.AD_ID`
is not expected in the merged manifest. (Check it in the
merged manifest, section 7.)

### 3.3 Content rating (IARC questionnaire)
- Category: **Reference, News, or Educational**.
- Violence, fear, sexuality, profanity, drugs/alcohol/tobacco, crude humour,
  gambling (real or simulated): **No** to all.
- Users can interact or exchange content with other users: **No** (share
  only hands a text/image to the system share sheet; there is no in-app
  communication).
- Shares the user's location: **No**. Digital purchases: **No**.
- Unrestricted internet access (web browser): **No** (links open the
  external browser).

Expected result: Everyone / PEGI 3 / USK 0 / IARC 3+. Religious text is
not a questionnaire item; the rating is driven by the answers above.

### 3.4 Target audience and content
Recommended: **13–15, 16–17, 18+** (leave all under-13 groups unticked), and
"Could your store listing unintentionally appeal to children?" → **No**.

Why: ticking any under-13 group puts the app under the **Families policy**
— extra review, the listing/graphics must be appropriate for children, every
SDK must meet Families requirements, and the Data safety/privacy policy is
read more strictly. The app would pass on substance (no ads, no data), but it
is not designed for children (Arabic Mushaf, translation images, tafsir) and
the opt-in buys nothing except extra review. If you later want a children's
audience (Quran learning for kids), opt in deliberately and re-read the
Families policy first.

### 3.5 Other App content declarations
News app: No · Government app: No · Financial features: none · Health: none
· COVID-19: not a contact-tracing/status app · Data safety: section 4 ·
Foreground service: section 4.6 · Photo/video permissions: not applicable
(no `READ_MEDIA_*`) · Exact alarms: not applicable (no
`SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` anywhere, see 5.1).

---

## 4. Data safety form

### 4.1 Answers
| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Only shown if you answered Yes above. If the form shows it: **Yes** (every host is HTTPS, cleartext disabled — 5.2) |
| Do you provide a way for users to request that their data is deleted? | Only shown if data is collected. If shown: not applicable — no account, nothing stored off the device |
| Account creation | The app does not let users create an account (no account-deletion URL needed) |

Result on the listing: "No data collected" / "No data shared with third
parties".

### 4.2 Justification (same facts as iOS section 8.2)
- No account, no login. Bookmarks, khatmah, reminders and settings stay on
  the device (drift/SQLite, get_storage, shared_preferences).
- Every network request is a download (`GET`) of audio, images or Quran data
  from CDNs or GitHub/GitLab/Firebase Hosting. Nothing about the user is
  sent; there are no `POST` requests in `lib/`.
- No analytics, crash-reporting, ads, Firebase SDK or Play services library
  in `pubspec.lock`. ("Firebase" is only static Hosting for the website and
  the Kabyle files.)
- Downloaded recitations are saved in the app's private documents folder
  (`getApplicationDocumentsDirectory`), not shared storage.
- "Contact us" opens the user's own e-mail app; the user decides to send it,
  the app transmits nothing itself.
- Rating prompt = Google Play In-App Review API (rate_my_app), handled by
  Google.
- Local notifications (awesome_notifications) are scheduled on the device;
  no push token, no server.

### 4.3 Re-check when
Adding Firebase Analytics/Crashlytics/Messaging, any ad SDK, an account, or
the posts feed (`ApiConstants.notificationsUrl`) if it ever sends anything.

### 4.4 Privacy policy — must be updated before submitting

> **Done (after this audit):** `web/privacy.html` rewritten in Arabic, English and French to match the answers above (no data collected, no analytics/ads/tracking, local data only, HTTPS content hosts, local reminders, write-only photo saving). It goes live with the next `./deploy_web.sh`.
`web/privacy.html` (live at `/privacy.html`, last updated 16 March 2026)
**contradicts the Data safety answers**: it says the app may use Firebase
Analytics, Firebase Crashlytics, Firebase Cloud Messaging and Google Play
Services, and that it asks for storage permission. None of this is true any
more. Play checks the policy against the Data safety form; a mismatch is a
User Data policy rejection reason (and it is wrong for the App Store too).
Rewrite it to say: no personal data collected or shared, no analytics/ads,
no account, data stays on the device, network use = downloading Quran
audio/images over HTTPS, local reminders only, contact address. Add French
and English versions (the page is Arabic only). Not changed here (`web/` is
outside this task's scope).

### 4.5 (reference) What the merged manifest will contain
See 5.1. None of these permissions is a "data type" for the form.

### 4.6 Foreground service declaration (App content → Foreground service permissions)
The merged manifest has `FOREGROUND_SERVICE_MEDIA_PLAYBACK` and
`com.ryanheise.audioservice.AudioService` with
`foregroundServiceType="mediaPlayback"`. Declare **Media playback**:
- Feature: "Plays Quran recitation and the spoken Tamazight translation
  (Listen & learn) when the user starts playback; playback continues with
  the screen off or the app in the background, controlled from the media
  notification and the lock screen."
- Impact if deferred/interrupted: audio stops as soon as the user leaves the
  app or locks the phone.
- Video: a short screen recording (unlisted YouTube link): start a
  recitation → press Home → show the media notification → lock the screen →
  lock-screen controls → pause.

The phoneCall-type service that awesome_notifications declares is removed
from the merged manifest (5.1), so only Media playback must be declared.

---

## 5. Manifest and build audit

### 5.1 Permissions and components

Sources: app = `android/app/src/main/AndroidManifest.xml`; plugin =
merged from the plugin's own manifest (removing the line from the app
manifest changes nothing for those).

| Item | Declared by | Used? (evidence) | Play-sensitive? | Action |
|---|---|---|---|---|
| `INTERNET` | app (+ debug/profile manifests, + media libs) | Yes — all audio, images, Quran data | No | Kept |
| `ACCESS_NETWORK_STATE` | app + connectivity_plus | Yes — connectivity_plus (dependency of quran_library) | No | Kept |
| `WAKE_LOCK` | app + quran_library | Yes — background playback (just_audio/audio_service) | No | Kept |
| `FOREGROUND_SERVICE` | quran_library (the app line was already commented out) | Yes — audio_service | Needs FGS declaration (4.6) | Kept (comment updated to say where it comes from) |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | app + quran_library | Yes — `AudioService` declares `foregroundServiceType="mediaPlayback"` ✔ | Needs FGS declaration (4.6) | Kept |
| `POST_NOTIFICATIONS` (Android 13+) | AwnCore AAR (awesome_notifications) | Yes — reading reminders; asked after onboarding (`myApp.dart` → `requistPermissions`) | Runtime prompt only | Kept (plugin) |
| `RECEIVE_BOOT_COMPLETED` | app only | Yes — awesome_notifications' `DartRefreshSchedulesReceiver` reschedules reminders on `BOOT_COMPLETED`, but neither awesome_notifications nor AwnCore declares the permission | No | **Kept**, comment added |
| `VIBRATE` | app | Notification vibration on Android 7.x (API 24–25 need it for default vibration). `HapticFeedback` does not need it | No (normal permission) | Kept |
| `BROADCAST_CLOSE_SYSTEM_DIALOGS` | awesome_notifications | Plugin-internal; no effect on Android 12+ | No | Left (plugin) |
| `BIND_NOTIFICATION_LISTENER_SERVICE` (maxSdk 22) | AwnCore | Never applies (minSdk 24) | No | Left (plugin) |
| `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE` | app | **No** — no external-storage API in `lib/` (only `getApplicationDocumentsDirectory`; the `getExternalStorageDirectory` mention in `playList_controller.dart` is a comment). share_plus uses its own FileProvider/cache | Yes (storage access review, dead permission) | **Removed** |
| `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` | nobody (checked app, awesome_notifications, AwnCore AAR; the old `USE_EXACT_ALARM` comment went with background_fetch) | Reminders use `NotificationCalendar`/`NotificationInterval` without `preciseAlarm` → inexact alarms | Would be | None needed |
| `READ_MEDIA_*`, `REQUEST_INSTALL_PACKAGES`, `QUERY_ALL_PACKAGES`, `MANAGE_EXTERNAL_STORAGE`, `AD_ID`, location, camera, microphone | nobody | — | — | None |
| `<queries>` | app | `mailto` (Contact us) and **https**: `user_options.dart` calls `canLaunchUrl` for Facebook, LinkedIn and WhatsApp (`wa.me`) https links; only `www.facebook.com` was declared, so the LinkedIn and WhatsApp buttons silently did nothing on Android 11+ | No (this is not `QUERY_ALL_PACKAGES`) | **Changed** the Facebook-only entry to a generic `VIEW` + `https` intent (what url_launcher documents) |
| `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver` (`com.dexterous.flutterlocalnotifications`) | app | **No** — flutter_local_notifications is no longer in pubspec/lock; the classes no longer exist. The boot receiver would make the system start the app on every reboot and crash with `ClassNotFoundException` (Android vitals) | Crash | **Removed** |
| background_fetch `HeadlessBroadcastReceiver` | — | Already removed by the earlier cleanup | — | — |
| awesome_notifications `ForegroundService` (`foregroundServiceType="phoneCall"`) | awesome_notifications + AwnCore | **No** — `grep ForegroundService lib/` → 0; the app never starts an awesome foreground service | Yes — a phoneCall FGS type in a Quran app invites an FGS declaration question/rejection | **Removed from the merged manifest** with `tools:node="remove"` |
| AwnCore `StatusBarManager` (NotificationListenerService, exported) | AwnCore | Only active if the user grants notification access in system settings (the app never asks) | No | Left (plugin) |
| awesome receivers (`DartNotificationActionReceiver`, …) | awesome_notifications | Yes — reminders | No | Left (plugin) |
| `AudioServiceActivity` (launcher), `AudioService`, `MediaButtonReceiver` | app (duplicated in quran_library) | Yes — required by audio_service | No | Kept |
| `android:showWhenLocked="true"`, `android:turnScreenOn="true"` on the launcher activity | app | Leftover from the upstream prayer/adhan app. Effect: if the app is in the foreground when the phone is locked, it is shown **over the lock screen** without unlocking; the screen turns on when the activity is brought up | Not a policy item, but odd UX/privacy | **Not changed — developer decision** (recommend removing both; nothing in `lib/` needs them) |
| `android:label="القرآن الكريم بالأمازيغية"` (launcher name, hard-coded, `tools:replace`) | app | Home-screen name is Arabic on every device while the EN/FR store titles are Latin (same situation as `CFBundleDisplayName`, iOS 8.1) | Low | **Developer decision**: keep, or move to `@string/app_name` with `values-ar` / `values-fr` / default overrides |
| `MainActivity.kt` | app | Not referenced (the launcher is `AudioServiceActivity`) | No | Left (harmless) |
| `res/raw/notification.wav`, `res/drawable-*/ic_notification.png` | app | Yes — referenced only from Dart strings (`resource://raw/notification`, `resource://drawable/ic_notification`). Flutter enables `shrinkResources` for release, which cannot see these references | Would silently lose the custom sound/icon in release | **Added** `res/raw/berber_keep.xml` (`tools:keep`) |

### 5.2 Cleartext traffic
No `android:usesCleartextTraffic` and no `networkSecurityConfig`. With
targetSdk 36 the default is **cleartext disabled**, which matches iOS after
the ATS exception was removed (iOS section 8.1): no `http://` URL in `lib/`,
`assets/` (JSON) or quran_library, and every host is HTTPS. **No change.**
Risk to keep in mind: any future `http://` audio/image URL would fail on
Android (and iOS). If just_audio's local proxy is ever needed (request
headers, `LockCachingAudioSource`, `StreamAudioSource`), add a
`network_security_config.xml` that allows cleartext for `127.0.0.1` only.

### 5.3 Gradle / SDK

| Item | Value | Status |
|---|---|---|
| `compileSdkVersion` | 36 (hard-coded) | OK |
| `targetSdkVersion` | 36 (hard-coded; Flutter 3.44's default `flutter.targetSdkVersion` is also 36) | **Meets Play's current rule**: new apps and updates must target API 36 since 31 Aug 2026 (extension deadline 1 Nov 2026 also passed) |
| `minSdkVersion` | 24 (= Flutter 3.44 default) | OK |
| `ndkVersion` | `flutter.ndkVersion` = 28.2.13676358 | OK (r28 links 16 KB-aligned by default) |
| AGP / Gradle / Kotlin | 8.12.3 / 8.13 / 2.2.0 | Build works; Flutter 3.44 warns below Gradle 8.14 and KGP 2.2.20 (warnings only). Bump later, test on its own |
| Java | 17 (toolchain + `org.gradle.java.home` pinned to the Homebrew JDK path in `gradle.properties`) | Machine-specific path: breaks on another machine/CI. Remove the two `org.gradle.java.*` lines if you build elsewhere |
| R8 / shrinking | Not set in `build.gradle`, but the Flutter Gradle plugin sets `minifyEnabled true` + `shrinkResources true` for release by default (`FlutterPlugin.kt`) | OK. No `proguard-rules.pro` needed: awesome_notifications, AwnCore, jni and jni_flutter ship consumer rules; just_audio (media3) and audio_service (androidx.media) need none. Resource keep added (5.1) |
| `multiDexEnabled`, desugaring | set | Redundant at minSdk 24 / harmless |
| `com.google.android.material:material:1.6.1` | app dependency | Probably unneeded (styles use plain themes); harmless, leave |
| `android.enableJetifier=true` | gradle.properties | Slower builds; can be removed once confirmed no support-library deps |
| Root `build.gradle` repositories | had `maven { url "${project(':background_fetch').projectDir}/libs" }` | **Build breaker**: background_fetch is gone (`.flutter-plugins-dependencies` and `pubspec.lock` no longer list it), so `project(':background_fetch')` fails at Gradle configuration. **Removed**, plus the transistorsoft Maven repo and the commented `include` in `settings.gradle`. (awesome_notifications adds the JitPack repo it needs itself) |
| applicationId / namespace | `com.quran.berber` | Not touched |
| versionCode / versionName | from pubspec `5.0.0+105` (via `local.properties`) | Not touched — see checklist |
| Signing | `release` signingConfig from `android/key.properties` → `app/berber-keystore.jks` (both git-ignored). **No debug fallback**: without `key.properties` the release AAB is unsigned | Not touched |

### 5.4 16 KB page size (required for targetSdk 35+ updates since Nov 2025)
Likely compliant, verify on the AAB:
- Flutter engine 3.44 (`libflutter.so`, `libapp.so`): 16 KB-ready.
- AGP 8.12.3 (≥ 8.5.1) stores native libs uncompressed and 16 KB-aligned.
- NDK r28.2 for plugin native code; `jni` explicitly links with
  `-Wl,-z,max-page-size=16384`.
- **Not verifiable here:** `libsqlite3.so` from the `sqlite3` 3.5.2 package
  (drift), a prebuilt binary downloaded by its build hook. Check it.
- just_audio uses media3 without native decoder extensions (no `.so`).

How: Play Console → App bundle explorer shows "16 KB supported", or
`unzip` the universal APK from bundletool and run
`zipalign -c -P 16 -v 4 app.apk` plus
`llvm-objdump -p lib/arm64-v8a/*.so | grep LOAD` (alignment `2**14`).

---

## 6. App size

> **Update (after this audit):** the developer chose full streaming. All `assets/data/` lines were removed from pubspec: no Kabyle image/voice or recitation is bundled on Android, iOS or web. They are hosted on Firebase by `./deploy_web.sh` and streamed/cached by the app. The analysis below describes the situation before that change; the size problem is solved (the AAB is now well under the limits).

### 6.1 What is bundled today (pubspec, measured)

| Content | Files | Raw | Zip-compressed (measured / estimated) | Read by the app from the bundle? |
|---|---|---|---|---|
| `assets/data/translate_kabyle_voix_hafs` | 6,236 mp3 | 1,053 MB | ≈ 1,050 MB (mp3 does not compress) | **Never.** All Kabyle voice is streamed: `learn_player.dart`, `warsh_audio.dart`, `berber_translate_sheet.dart` call `setUrl(https://holy-quran-tamazight.web.app/assets/assets/data/…)`; no `setAsset` / `AudioSource.asset` anywhere |
| `assets/data/translate_kabyle_image_warsh` | 48,617 jpg | 101.5 MB | 95.7 MB (measured) | Yes. **Not hosted** on Firebase (HEAD returns the HTML fallback; 0 entries in the deploy cache), so the network fallback does not work for Warsh |
| `assets/data/translate_kabyle_image_hafs` | 48,638 jpg | 100.8 MB | ≈ 95 MB | Yes, with network fallback (`kabyle_translation_images.dart` → `CachedNetworkImage`); **hosted** (verified) |
| quran_library assets (fonts, JSON) | 640 | 73.4 MB | 72.3 MB (measured) | Yes |
| Other app assets (fonts, Warsh JSON, icons…) | ~100 | ~12 MB | ~8 MB | Yes |
| Code (`libflutter.so`, `libapp.so`, dex), one ABI | — | — | ~20 MB | — |

Note: `du` shows the image folders as 190 MB each because of block size on
97k small files; the real byte size is ~101 MB each.

Hosted on Firebase (`https://holy-quran-tamazight.web.app/assets/assets/data/…`):
Hafs images ✔, Hafs voice ✔, **Warsh images ✗, Warsh voice ✗**
(`deploy_web.sh` copies only the two Hafs folders).

### 6.2 Play limits (compressed download size)
From the Play Console help ("Optimize your app's size and stay within Google
Play app size limits"):
- Base module: **500 MB**; each feature module: 500 MB.
- Each asset pack: 1.5 GB; all modules + install-time asset packs: 4 GB;
  fast-follow + on-demand asset packs: 30 GB.
- Above **200 MB**, users on mobile data see a non-blocking warning dialog
  before downloading (it is not an upload limit).

### 6.3 Can the current setup be uploaded?
**No.** Everything under `flutter.assets` goes into the base module:
≈ 1,050 + 96 + 95 + 72 + 8 + 20 ≈ **1.34 GB** per device, far above the
500 MB base-module limit. Play Console rejects the AAB.

Second, unverified risk: the two image sets are ~97,300 files, plus the rest
≈ 98,000 ZIP entries in the base APK. That is above the classic ZIP limit of
65,535 entries; it needs Zip64, and older Android versions' APK parser
(libziparchive) only gained Zip64 support later. Do not ship more than
~65k bundled files unless you have installed the bundle from Play (internal
testing) on an Android 7–11 device.

### 6.4 How it was shipped before
Until commit `74e5094f` (24 Nov 2026) all 228 Kabyle asset lines in pubspec
were commented out, and `run_android.sh` moves the Hafs folders out of
`assets/` before building. So previous Flutter Android builds bundled **no**
Kabyle data and streamed it all from Firebase. Do **not** use
`run_android.sh` now: it rewrites pubspec and moves folders (while another
build may be running) and ignores the Warsh folders.

### 6.5 Options

| Option | Base download (est.) | ZIP entries | Offline translation | Work |
|---|---|---|---|---|
| A. Remove the voice folders from pubspec, keep both image sets | ≈ 290 MB | ≈ 98k (Zip64 risk) | Warsh + Hafs | pubspec only |
| **B. Remove voice + Hafs images, keep Warsh images** | **≈ 195–215 MB** | **≈ 49k** | Warsh offline; Hafs from Firebase, then cached | pubspec only |
| C. Upload Warsh images to Firebase, bundle no Kabyle data (the old setup) | ≈ 100 MB | < 1k | None until viewed (cached afterwards) | pubspec + extend `deploy_web.sh` + deploy |
| D. Play Asset Delivery / Flutter deferred components | base ≈ 100 MB | split | Yes | Large: Flutter cannot read PAD asset packs through `rootBundle` without native code; deferred components (`deferred-components:` in pubspec) need Dart `loadLibrary()` calls, `PlayStoreDeferredComponentManager`, and only work when installed from Play (cannot test with `flutter run`). Android only |

**Recommendation: B for this release.** It needs no Dart change (the image
widget already falls back to the hosted Hafs files, and voice is already
streamed), lands at about 200 MB (at or just over the mobile-data warning
threshold; the code size is an estimate, confirm with
`bundletool get-size total`), stays under 65k entries, and
keeps the riwaya recommended at first launch (Warsh) fully offline. Then
upload the Warsh images (and the Warsh voice when ready) to Firebase by adding
them to `deploy_web.sh`, so Warsh also has a network fallback.

How (developer, in `pubspec.yaml` — not changed here):
- Delete the 114 `translate_kabyle_voix_hafs/` lines (voice is never read
  from the bundle on any platform; iOS benefits too, see iOS checklist).
  Hosting is unaffected: `deploy_web.sh` copies the voice folder into
  `build/web` itself.
- For the Hafs images, either delete the 114 lines too (iOS then also
  streams Hafs images), or keep them on iOS only with Flutter 3.44's
  per-asset `platforms` key:
  ```yaml
      - path: assets/data/translate_kabyle_image_hafs/translate_001/
        platforms: [ios, web]
  ```
  (repeat per folder; supported by `flutter_tools` 3.44 —
  `AssetsEntry.platforms` in `flutter_manifest.dart`. Test that the Android
  build really drops them: check the AAB size.)
- After the change, build the AAB and read the download size in Play
  Console (App bundle explorer) or with `bundletool get-size total`.

---

## 7. Release checklist

- [ ] **Privacy policy rewritten** (4.4) and live before submitting.
- [ ] **Bundle size fixed** (6.5) — otherwise the upload is rejected.
- [ ] Confirm the Play listing being updated is `com.quran.berber`. An
      earlier native Android version exists: if that listing is the native
      app, this AAB must use its package name, a versionCode above its last
      one, and its upload key — and native users' bookmarks will not migrate
      (a `lib/` concern).
- [ ] Version: bump pubspec `version:`. The build number must be higher than
      the highest versionCode already on Play for `com.quran.berber`
      (check Console → App bundle explorer; pubspec is at +105, iOS used 107).
      Using the same number on both stores keeps things simple, e.g.
      `5.1.0+108`.
- [ ] `android/key.properties` present and pointing to the **same upload
      key** as the existing Play app (Play App Signing → Upload key
      certificate SHA-1 must match `keytool -list -v -keystore
      android/app/berber-keystore.jks`). Keep the keystore and passwords
      backed up outside the repo.
- [ ] Build: `flutter build appbundle --release`
      → `build/app/outputs/bundle/release/app-release.aab`.
      Optional: `--obfuscate --split-debug-info=build/symbols` (keep the
      symbols folder for crash stack traces).
- [ ] Verify the merged manifest:
      `bundletool dump manifest --bundle=app-release.aab` → permissions
      must be exactly those in 5.1 (no storage, no exact alarm, no AD_ID,
      no phoneCall service, no `flutterlocalnotifications` receivers).
- [ ] 16 KB check (5.4) in App bundle explorer.
- [ ] Release build on a device (R8 + resource shrinking on): Warsh +
      Hafs reading, Translation screen, Listen & learn with screen off and
      lock-screen controls, reciters, downloads, share image, notification
      prompt after onboarding, a reminder notification with its custom
      sound and icon, About → Facebook/LinkedIn/WhatsApp buttons open,
      Contact us opens mail, tablet landscape two-page spread.
- [ ] Reboot the device with a reminder scheduled → it still fires, no
      crash in logcat.
- [ ] Testing track: upload to **Internal testing** first and install from
      Play (this is the only real test of the bundle split and size).
      (The 12-tester / 14-day closed-test rule for personal accounts created
      after 13 Nov 2023 applies only to a new app, not to an update of an
      app already in production.)
- [ ] App content: privacy policy URL, ads = No, app access = no
      restrictions, content rating, target audience 13+, Data safety,
      Advertising ID = No, Foreground service = Media playback + video
      (4.6), government/financial/health = No.
- [ ] Store listing EN/FR/AR (section 1), feature graphic 1024×500, phone +
      7" + 10" tablet screenshots.
- [ ] Release notes (500 max per language), e.g. EN "New design. Warsh and
      Hafs with the Kabyle translation verse by verse, Listen & learn
      (Arabic then Kabyle), surah/juz/hizb index, tablet two-page view,
      Kabyle interface."
- [ ] After rollout: Android vitals (crashes/ANRs) and the pre-launch
      report.

---

## 8. Changes applied in `android/` (2026-11-28)

| File | Change |
|---|---|
| `android/build.gradle` | Removed the `project(':background_fetch')` Maven repo (Gradle configuration failure after the plugin removal) |
| `android/settings.gradle` | Removed the transistorsoft Maven repo and the commented `:background_fetch` include |
| `android/app/src/main/AndroidManifest.xml` | Removed the flutter_local_notifications receivers; removed `READ/WRITE_EXTERNAL_STORAGE`; removed awesome_notifications' phoneCall `ForegroundService` with `tools:node="remove"`; `<queries>`: generic `https` VIEW instead of facebook.com only; comments on `RECEIVE_BOOT_COMPLETED` and `FOREGROUND_SERVICE` |
| `android/app/src/main/res/raw/berber_keep.xml` | New: keeps `@raw/notification` and `@drawable/ic_notification` from the release resource shrinker |

Not changed (decisions): `showWhenLocked`/`turnScreenOn` and the launcher
label (5.1), Gradle/KGP
bumps and `org.gradle.java.home` (5.3), pubspec assets (6.5), privacy policy
(4.4), versionCode and signing (7).

Sources: Play Console Help — app size limits
(https://support.google.com/googleplay/android-developer/answer/9859372),
target API level requirements
(https://support.google.com/googleplay/android-developer/answer/11926878).
