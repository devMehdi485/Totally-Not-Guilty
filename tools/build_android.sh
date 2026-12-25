#!/usr/bin/env bash
# App Android pour le Play Store (AAB) et pour essayer sur un téléphone (APK).
#   tools/build_android.sh https://adresse-du-serveur [numéro-de-build]
# La signature vient de app/android/key.properties (voir README, « Publier sur le Play Store »).
set -euo pipefail
cd "$(dirname "$0")/../app"
api="${1:?Donne l’adresse https du serveur, sans / final}"
number="${2:-}"
[[ "$api" == https://* ]] || { echo "L’adresse doit commencer par https://"; exit 1; }
[ -f android/key.properties ] || echo "Attention : pas de android/key.properties. Le Play Store refusera cette version."
flutter build appbundle --release --dart-define=API_BASE="${api%/}" ${number:+--build-number="$number"}
flutter build apk --release --dart-define=API_BASE="${api%/}" ${number:+--build-number="$number"}
echo "Play Store : app/build/app/outputs/bundle/release/app-release.aab"
echo "Téléphone  : app/build/app/outputs/flutter-apk/app-release.apk"
