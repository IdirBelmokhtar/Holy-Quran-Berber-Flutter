#!/bin/bash
# ──────────────────────────────────────────────────────────────────────
#  ./run_android.sh — Run the app on an Android device/emulator.
#
#  The Kabyle images/voice and the Warsh recitations are no longer bundled
#  in any app (they are streamed from Firebase Hosting, see deploy_web.sh),
#  so nothing has to be moved or commented out any more.
#  Usage: ./run_android.sh [flutter run options, e.g. -d <device> --release]
# ──────────────────────────────────────────────────────────────────────

set -e
cd "$(cd "$(dirname "$0")" && pwd)"

echo "🚀 Running Flutter..."
flutter run "$@"
