# Berber Quran — Redesign Plan

Goal: make the app clearly distinct (App Store guideline 4.3) by editing this Flutter project in place:
remove upstream-only code/assets, add the original Android features, and redesign the UI.

Branch base: `chore/quran-library-4.3.0` · one branch / commit per step · each step is analyzed and run on the simulator before moving on.

## Overview

| Step | Title | What will be done | Status |
|---|---|---|---|
| 0 | quran_library upgrade | 2.3.5 → 4.3.0 (pinned, no AI/microphone features), fix blank pages (`setFontsSelected = 0`) | ✅ Done |
| 1 | Clean-up | Remove upstream modules, unused fonts/assets/packages, junk files, "Al Heekmah" traces | ✅ Done |
| 2 | Own visual assets | Your logo everywhere, Lucide icons, own ornaments, library fonts for surah names & Basmala, no Lottie | ✅ Done |
| 3 | New app shell | Opens full screen on the Mushaf (last page); ☰ side menu: Read · Listen · Saved · Settings · About (Translation added in step 4); theme names + follow device; Kabyle interface | ✅ Done |
| 4 | Warsh + Hafs | Riwaya choice (first launch + Settings); Warsh reader from your Android data; Kabyle translation & tafsir per riwaya; Saved per riwaya; Translation screen | ✅ Done (Warsh audio waits for your upload) |
| 5 | Audio "learn mode" | Arabic → Kabyle verse by verse, repeat each verse ×N, all reciters, lock-screen controls | ⏳ |
| 6 | Features | Android-style index (surah/juz/hizb eighths), Flutter saved verses, search per riwaya, library tafsir, share-verse image (Quran style), onboarding | ⏳ |
| 7 | Devices & web | Wide screens (iPad landscape, desktop web): Mushaf + Kabyle translation of the open page side by side; Night status bar fixed; follow-device theme (step 3) | ✅ to test (battery-saver theme dropped: follow-device covers it) |
| 7b | Book spread | Tablet/desktop landscape: two facing pages (odd page right) for Warsh and Hafs, one swipe = one spread; translation panel can be hidden (✕) and shown again (ⵣ tab on the edge), choice saved; with the panel open the reader shows one page | ✅ to test |
| 8 | Store submission | Texts ready in [APP_STORE_SUBMISSION.md](APP_STORE_SUBMISSION.md) (descriptions en/fr/ar, keywords, App Review notes, screenshot list, checklist); screenshots after testing | 🔄 texts ready |
| 8a | Store cleanup | Privacy manifest, permissions, ATS, background fetch removed (audio only), unused packages removed, Contact-us fallback ([section 8](APP_STORE_SUBMISSION.md)) | ✅ (add PrivacyInfo.xcprivacy to the Xcode target) |
| Later | After approval | Push notifications (FCM) | ⏳ |

## Step 1 — Clean-up (detail)

| # | Task | Details | Status |
|---|---|---|---|
| 1.1 | Remove upstream modules | adhkar, books (tafsir books from upstream GitHub), calendar, waqf rules, "our apps", "what's new", home-screen Hijri widget | ✅ |
| 1.2 | Fix code that used them | service locator, home screen, splash (now opens app directly), settings, notifications, daily ayah (uses normal date), screen selector | ✅ |
| 1.3 | Android native widget | Remove `HijriCalendarWidget.kt`, its manifest receiver, layouts, drawables, strings | ✅ |
| 1.4 | Bookmark database | Drop the Adhkar table (schema 9 → 10 migration); Quran bookmarks kept | ✅ |
| 1.5 | Unused packages | hijri_date, home_widget, smooth_page_indicator, group_button, info_popup, html, … (11 packages) | ✅ |
| 1.6 | Unused Quran fonts | 604 `pageN` font families + `assets/fonts/qcf4_ttf` (249 MB) + `assets/fonts/quran_fonts` (119 MB) + unused `uthmanic` font | ✅ |
| 1.7 | Unused assets | 78 files (19 MB): Hijri/waqf/adhkar SVGs, Eid/Ramadan/adhkar Lottie, all `assets/json` files, unused reciter photos; 58 dead constants | ✅ |
| 1.8 | Upstream docs | All `feature.md` files | ✅ |
| 1.9 | "Al Heekmah" traces | App name in en/fr, `alheekmahlib` + `stop_title` keys, upstream tafsir-books URL | ✅ |
| 1.10 | Interface languages | Keep ar, fr, en; 9 locale files removed; unsupported saved language falls back to device/Arabic (Kabyle added later) | ✅ |
| 1.11 | macOS junk files | 48,765 `._*` / `.DS_Store` deleted (all verified as metadata); Kabyle data unchanged: 48,638 images, 6,236 voice files | ✅ |
| 1.12 | Verify | `flutter analyze`: 0 errors · simulator: splash → home → Quran reader → audio OK | ✅ |

## Step 2 — Own visual assets (detail)

| # | Task | Details | Status |
|---|---|---|---|
| 2a | Your logo everywhere | `AppLogo` widget (`assets/images/logo_mark.png`) on splash, about, settings, home cards, share images; share-app image = your logo; Android themed (monochrome) + notification icons from your logo; sharper web favicon | ✅ |
| 2b | Surah names | 114 upstream SVGs deleted → `SurahNameText` using quran_library's `surah-name-v4` font (MIT) | ✅ |
| 2c | UI icons | 23 icons rebuilt from Lucide (ISC) by `tool/build_icons.py`; license shown on the licenses page | ✅ |
| 2d | Ornaments | Number frame, surah banners, bookmark ribbons, ayah marker, slider, decorations — own 8-pointed-star designs by `tool/build_ornaments.py`; Basmala from library font | ✅ |
| 2e | Animations | 6 Lottie animations + `lottie` package removed → native loading/search/empty icons | ✅ |
| 2f | Leftovers | Screen thumbnails, theme thumbnails and the audio calligraphy icon — all removed in step 2/3 | ✅ |

## Step 3 — New app shell (detail)

| # | Task | Details | Status |
|---|---|---|---|
| 3a | App shell + side menu | `MainShell`: the current screen full screen, ☰ button in each top bar opens a side menu (Read · Listen · Saved · Settings · About). No bottom tab bar (your choice). Android back → Read → exit; app opens on Read at the last page | ✅ |
| 3a | One navigation path | Every page jump (index, juz, search, bookmarks, khatmah) goes through the shell — never a second reader. **Fixed:** jumps landed one page too far | ✅ |
| 3b | Remove old home | Home screen, start-screen selector, daily-ayah card and the old screen thumbnails deleted; Settings screen = language, theme, about, share, licenses | ✅ |
| 3c | Theme | Names Emerald / Amber / Sand / Night; previews drawn in code (no upstream thumbnails); **Follow the device** switch (Night when the phone is dark) | ✅ |
| 3d | Kabyle interface | `kab.json` (Latin script) as 4th language; 154 unused upstream strings removed from all languages; About text rewritten for this app. Review: [KABYLE_TRANSLATION_REVIEW.md](KABYLE_TRANSLATION_REVIEW.md) | ✅ (draft, needs your review) |
| — | Translation tab | Added in step 4 (depends on Warsh/Hafs choice) | ⏳ |

## Step 4 — Warsh + Hafs (detail)

| # | Task | Details | Status |
|---|---|---|---|
| 4a | Riwaya choice | First-launch sheet + Settings section; Read, Saved and Translation follow the riwaya | ✅ |
| 4a | Warsh data | From the Android app, unchanged: `warshData_v3.db` → `assets/warsh/quran_warsh.json` (6214 ayahs, 604 pages), Tafsir al-Muyassar (Warsh numbering), fonts `uthmanic_qaloun_v21` / `uthmanic_warsh_v21`; Kabyle Warsh images hosted like Hafs (streamed) | ✅ |
| 4a | Warsh reader | Pages fill the screen like a printed Mushaf (opening pages centred like Hafs); surah banner + Basmala; index (surahs/juz), search, font/size/reciter settings | ✅ |
| 4a | Ayah menu | Long-press → floating menu above the ayah (ⵣ Kabyle, tafsir, listen, bookmark, share), same as Hafs | ✅ |
| 4a | Ayah sheet | Kabyle images + Kabyle voice, Tafsir al-Muyassar, recitation, copy, previous/next | ✅ |
| 4b | Saved per riwaya | Warsh ayah bookmarks (separate from Hafs); Saved shows the right list | ✅ |
| 4c | Translation screen | Verse by verse: Arabic + Kabyle images + voice, surah picker, both riwayas | ✅ |
| 4c | Image manifests | `tool/build_kabyle_manifest.py`: exact image count per ayah for both sets (no more 80 probes per ayah) | ✅ |
| — | Warsh audio | `translate_kabyle_voix_warsh/` (complete, from your disk), `warsh_yassine_el_jazaery/`, `warsh_ibrahim_al_dossari/` (6214 ayahs each) in `assets/data/` | ✅ ready — online after `./deploy_web.sh` |
| 8b | Streaming data | No Kabyle/recitation data bundled in any app: hosted on Firebase by `./deploy_web.sh` (links the 6 folders into the web build), streamed and cached by the apps; pubspec data lines removed; `run_android.sh`/`run_web.sh` no longer move folders | ✅ (deploy needed) |

## Step 5 & 6 (detail)

| # | Task | Details | Status |
|---|---|---|---|
| 5 | Listen & learn | Translation screen bar: Arabic → Kabyle / Arabic only / Kabyle only, repeat ×1/2/3/5, play from a verse, highlight + auto-scroll; lock screen shows "سورة … · آية N" (plays on quran_library's player) | ✅ to test |
| 6a | Index | Surah / juz / hizb (eighths for Warsh from your Android data, quarters for Hafs) in both readers | ✅ to test |
| 6b | Share verse | Own image design (logo, banner, verse, optional Kabyle translation) + text; both menus | ✅ to test |
| 6c | Sources | About page: Kabyle translation by Professor Si Hadj Mohand Tayeb (رحمه الله), King Fahd Complex; Tafsir al-Muyassar; Mushaf | ✅ to test |
| 6d | Onboarding | First launch: welcome, language, riwaya, how to use (skip available) | ✅ to test |

## Kept as-is (not touched)

| Item | Reason |
|---|---|
| Kabyle images & voice (`translate_kabyle_image_*`, `translate_kabyle_voix_*`) | Your data, unchanged; kept in `assets/data/` (git-ignored) and published to Firebase by `deploy_web.sh` |
| `berber_translate_sheet.dart` and hosting URLs | Your Berber code |
| Kabyle translation as images | No text version exists (special characters) |
| Khatmah, surah audio, quran page | Re-designed in later steps |

## Decisions taken

| Topic | Decision |
|---|---|
| Project | Edit this project, no new project |
| Riwaya | Both Warsh and Hafs, each with its own correct Kabyle data; Warsh recommended in onboarding |
| Headline feature | Arabic → Kabyle playback |
| Reciters | All (Warsh: El Jazaery, Al-Dossari, Kabyle voice; Hafs: current list) |
| Tafsir | quran_library tafsir |
| Index | Android style |
| Saved verses | Flutter version |
| Audio UI | Flutter version |
| Theme | Both (Android modes + Flutter themes) |
| Languages | ar, fr, en + Kabyle (Latin script, normal language switch) |
| Lock screen controls | Yes |
| Onboarding | Yes · no force update · push notifications later |
| Share verse | Yes, professional Quran style |
| Web | Keep, responsive |
| Adhkar | Dropped |

## Open questions

| # | Question |
|---|---|
| 1 | ~~Warsh Kabyle voice missing ayahs~~ — resolved: the copy on your disk is complete (all 6214 ayahs + Basmala) |
| 2 | ~~Warsh audio to Firebase~~ — done: copied from your disk, deployed by `deploy_web.sh` |
| 3 | Tafsir in Warsh mode: build a Warsh→Hafs ayah mapping, or show your Android Tafsir al-Muyassar? |
