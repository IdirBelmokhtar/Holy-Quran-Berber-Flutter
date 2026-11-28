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
#  Made for slow / unstable connections:
#   • few uploads at a time (UPLOAD_CONCURRENCY, default 6; the Firebase
#     CLI default of 200 makes every upload time out on a weak network);
#   • data folders that are not online yet are added ONE PER DEPLOY, so each
#     successful stage stays online even if a later one fails;
#   • each deploy is retried automatically (RETRIES, default 5);
#   • just run the script again after a failure: folders already online are
#     detected and kept, only what is missing is uploaded.
#
#  Options:
#    --no-build   reuse the existing build/web (skip flutter build)
#    --dry-run    build and link, show the plan, don't deploy
#  Environment:
#    DATA_DIR            where the data folders are (default: assets/data)
#    UPLOAD_CONCURRENCY  parallel uploads (default: 6; try 3 on a very bad
#                        network, 20+ on a good one)
#    RETRIES             attempts per deploy (default: 5)
# ──────────────────────────────────────────────────────────────────────

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

DATA_DIR="${DATA_DIR:-assets/data}"
BUILD_ASSETS="build/web/assets/assets/data"
SITE_URL="https://holy-quran-tamazight.web.app"
export FIREBASE_HOSTING_UPLOAD_CONCURRENCY="${UPLOAD_CONCURRENCY:-6}"
RETRIES="${RETRIES:-5}"

# Folder name on the hosting = folder name in DATA_DIR, with one sample file
# used to check whether the folder is already online.
DATA_FOLDERS=(
  translate_kabyle_image_hafs     # Kabyle translation images (Hafs)
  translate_kabyle_voix_hafs      # Kabyle voice (Hafs)
  translate_kabyle_image_warsh    # Kabyle translation images (Warsh)
  translate_kabyle_voix_warsh     # Kabyle voice (Warsh)
  warsh_yassine_el_jazaery        # Warsh recitation, Yassine El-Jazaery
  warsh_ibrahim_al_dossari        # Warsh recitation, Ibrahim Al-Dossari
)
sample_of() {
  case "$1" in
    translate_kabyle_image_*) echo "translate_001/001_0.jpg" ;;
    *) echo "001/001.mp3" ;;
  esac
}

BUILD=1
DEPLOY=1
for arg in "$@"; do
  case "$arg" in
    --no-build) BUILD=0 ;;
    --dry-run) DEPLOY=0 ;;
    *) echo "Unknown option: $arg"; exit 1 ;;
  esac
done

# ── Check the local data ──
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

# ── What is already online? (a missing file returns the HTML app page) ──
echo ""
echo "🌐 Checking what is already online ..."
ONLINE=()
OFFLINE=()
for folder in "${DATA_FOLDERS[@]}"; do
  type=$(curl -sI --max-time 20 "$SITE_URL/assets/assets/data/$folder/$(sample_of "$folder")" \
    | tr -d '\r' | awk -F': ' 'tolower($1)=="content-type"{print $2}' | tail -1)
  if [[ "$type" == audio/* || "$type" == image/* ]]; then
    ONLINE+=("$folder"); echo "  ✅ online   $folder"
  else
    OFFLINE+=("$folder"); echo "  ⬆️  to send $folder"
  fi
done

# ── Build ──
if [ "$BUILD" = 1 ]; then
  echo ""
  echo "🔨 Building Flutter Web (release)..."
  flutter build web --release --tree-shake-icons --pwa-strategy=offline-first
fi
if [ ! -f build/web/index.html ]; then
  echo "❌ build/web is missing: run without --no-build."
  exit 1
fi

ABS_DATA="$(cd "$DATA_DIR" && pwd)"
link_folders() {
  # Links exactly the given folders into the build (symbolic links: the
  # Firebase CLI follows them, nothing is copied).
  mkdir -p "$BUILD_ASSETS"
  for folder in "${DATA_FOLDERS[@]}"; do rm -rf "${BUILD_ASSETS:?}/$folder"; done
  for folder in "$@"; do ln -s "$ABS_DATA/$folder" "$BUILD_ASSETS/$folder"; done
}

deploy_with_retries() {
  local attempt=1
  while true; do
    echo "🚀 firebase deploy (attempt $attempt/$RETRIES, $FIREBASE_HOSTING_UPLOAD_CONCURRENCY uploads at a time)..."
    if firebase deploy --only hosting; then
      return 0
    fi
    if [ "$attempt" -ge "$RETRIES" ]; then
      return 1
    fi
    attempt=$((attempt + 1))
    echo "⏳ Failed (network?). Retrying in 30 s — files already uploaded are not sent again."
    sleep 30
  done
}

# Stages: the online folders + the web app first, then one new folder each.
STAGES=("")
for folder in "${OFFLINE[@]}"; do STAGES+=("$folder"); done
if [ "${#OFFLINE[@]}" -gt 0 ]; then STAGES=("${STAGES[@]:1}"); fi

echo ""
echo "📋 Plan (${#STAGES[@]} deploy(s)):"
included=("${ONLINE[@]}")
n=1
for stage in "${STAGES[@]}"; do
  if [ -n "$stage" ]; then
    echo "  $n. add $stage"
  else
    echo "  $n. web app + data already online"
  fi
  n=$((n + 1))
done

if [ "$DEPLOY" = 0 ]; then
  link_folders "${DATA_FOLDERS[@]}"
  echo ""
  echo "🧪 Dry run: not deploying. Size of the full site:"
  du -shL build/web
  exit 0
fi

n=1
for stage in "${STAGES[@]}"; do
  [ -n "$stage" ] && included+=("$stage")
  echo ""
  echo "━━━ Deploy $n/${#STAGES[@]}${stage:+: adding $stage} ━━━"
  link_folders "${included[@]}"
  if ! deploy_with_retries; then
    echo ""
    echo "❌ Deploy $n failed after $RETRIES attempts."
    echo "   Everything deployed before this step is online and kept."
    echo "   Run ./deploy_web.sh --no-build again later (or with UPLOAD_CONCURRENCY=3)."
    link_folders "${DATA_FOLDERS[@]}"
    exit 1
  fi
  echo "✅ Deploy $n/${#STAGES[@]} done${stage:+: $stage is online}."
  n=$((n + 1))
done

link_folders "${DATA_FOLDERS[@]}"
echo ""
echo "✅ All done! Check: $SITE_URL/assets/assets/data/warsh_yassine_el_jazaery/001/001.mp3"
