#!/bin/bash
# ──────────────────────────────────────────────────────────────────────
#  ./run_web.sh — Run the web app locally in Chrome.
#
#  The Kabyle images/voice and the Warsh recitations are loaded from
#  Firebase Hosting (deployed by deploy_web.sh), like in the mobile apps.
# ──────────────────────────────────────────────────────────────────────

set -e
cd "$(cd "$(dirname "$0")" && pwd)"

echo "🌐 Running Flutter on Chrome..."
flutter run -d chrome "$@"
