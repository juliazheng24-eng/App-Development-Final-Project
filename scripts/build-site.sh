#!/usr/bin/env bash
# Builds the full website into dist/ for Firebase Hosting:
#   dist/        <- landing page (apps/landing/public)
#   dist/app/    <- Cookly Flutter web app (apps/cookly)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

rm -rf dist
cp -R apps/landing/public dist

(
  cd apps/cookly
  flutter pub get
  flutter build web --release --base-href /app/
)
cp -R apps/cookly/build/web dist/app

echo "Built site in $ROOT/dist"
