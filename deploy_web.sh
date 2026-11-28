#!/bin/bash
# ──────────────────────────────────────────────────────────────────────
#  ./deploy_web.sh — Build the web app and deploy it, with the Kabyle data
#  and the Warsh recitations, to Firebase Hosting.
#
#  The large data is NEVER bundled in the iOS / Android / web apps: it is
#  hosted here and streamed by every app from
#    https://holy-quran-tamazight.web.app/assets/assets/data/<folder>/...
#  (ApiConstants.berberTranslateUrlAssets + 'assets/data/...').
#
#  1. flutter build web
#  2. link each data folder into build/web/assets/assets/data
#     (symbolic links: the Firebase CLI follows them, nothing is copied)
#  3. firebase deploy --only hosting  (only new/changed files are uploaded)
#
#  Options:
#    --no-build   reuse the existing build/web (only refresh the data links)
#    --dry-run    build and link, show what would be deployed, don't deploy
#  Environment:
#    DATA_DIR     where the data folders are (default: assets/data)
# ──────────────────────────────────────────────────────────────────────

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

DATA_DIR="${DATA_DIR:-assets/data}"
BUILD_ASSETS="build/web/assets/assets/data"

# Folder name on the hosting = folder name in DATA_DIR.
DATA_FOLDERS=(
  translate_kabyle_image_hafs     # Kabyle translation images (Hafs)
  translate_kabyle_image_warsh    # Kabyle translation images (Warsh)
  translate_kabyle_voix_hafs      # Kabyle voice (Hafs)
  translate_kabyle_voix_warsh     # Kabyle voice (Warsh)
  warsh_yassine_el_jazaery        # Warsh recitation, Yassine El-Jazaery
  warsh_ibrahim_al_dossari        # Warsh recitation, Ibrahim Al-Dossari
)

BUILD=1
DEPLOY=1
for arg in "$@"; do
  case "$arg" in
    --no-build) BUILD=0 ;;
    --dry-run) DEPLOY=0 ;;
    *) echo "Unknown option: $arg"; exit 1 ;;
  esac
done

# ── Check the data before anything else ──
echo "🔎 Checking data in $DATA_DIR ..."
missing=0
for folder in "${DATA_FOLDERS[@]}"; do
  if [ -d "$DATA_DIR/$folder" ]; then
    count=$(find "$DATA_DIR/$folder" -type f ! -name '._*' ! -name '.DS_Store' | wc -l | tr -d ' ')
    echo "  ✅ $folder ($count files)"
  else
    echo "  ❌ $folder not found"
    missing=1
  fi
done
if [ "$missing" = 1 ]; then
  echo ""
  echo "⚠️  Some data folders are missing. Deploying now would REMOVE them from"
  echo "   the hosting (Firebase replaces the whole site) and the apps would"
  echo "   lose them. Put them in $DATA_DIR (or set DATA_DIR) and run again."
  exit 1
fi

# ── Step 1: build ──
if [ "$BUILD" = 1 ]; then
  echo ""
  echo "🔨 Building Flutter Web (release)..."
  flutter build web --release --tree-shake-icons --pwa-strategy=offline-first
fi
if [ ! -f build/web/index.html ]; then
  echo "❌ build/web is missing: run without --no-build."
  exit 1
fi

# ── Step 2: link the data into the build output ──
echo ""
echo "🔗 Linking data folders into $BUILD_ASSETS ..."
mkdir -p "$BUILD_ASSETS"
ABS_DATA="$(cd "$DATA_DIR" && pwd)"
for folder in "${DATA_FOLDERS[@]}"; do
  rm -rf "${BUILD_ASSETS:?}/$folder"
  ln -s "$ABS_DATA/$folder" "$BUILD_ASSETS/$folder"
  echo "  🔗 $folder"
done

# macOS metadata files must not be uploaded.
if find -L "$BUILD_ASSETS" -name '._*' -print -quit | grep -q .; then
  echo "  ℹ️  '._*' files found in the data: they are skipped by firebase.json (\"**/.*\")."
fi

# ── Step 3: deploy ──
echo ""
if [ "$DEPLOY" = 0 ]; then
  echo "🧪 Dry run: not deploying. Size of what would be served:"
  du -shL build/web
  exit 0
fi
echo "🚀 Deploying to Firebase Hosting (only new or changed files are uploaded)..."
firebase deploy --only hosting

echo ""
echo "✅ Deployment complete!"
echo "   Check: https://holy-quran-tamazight.web.app/assets/assets/data/warsh_yassine_el_jazaery/001/001.mp3"
