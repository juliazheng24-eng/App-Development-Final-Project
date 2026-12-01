---
name: verify
description: Run every check in the Cookly monorepo (Flutter format, analyze and tests; landing page ESLint and html-validate; Firestore security-rules emulator tests; site build) exactly like CI. Use before committing, before saying a change is done, or when asked to "verify", "lint", "run the tests" or "check CI".
---

# Verify the Cookly monorepo

Runs the same checks as the `verify` and `build` jobs in `.github/workflows/ci-cd.yml`.
Run from the repo root. Stop at the first failure, fix it, and re-run that step.

## 1. Load the environment
```bash
. tools/env.sh
```
This keeps caches in `tools/` (see AGENTS.md workspace rules). If `node_modules/` is missing, run `npm install` first.

## 2. Flutter app (`apps/cookly`)
```bash
cd apps/cookly
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
cd ../..
```
- Formatting failure: run `dart format lib test` and re-check.
- Never silence an analyzer warning with `// ignore:` unless the reason is written next to it.

## 3. Landing page (`apps/landing`)
```bash
npm run lint --workspace apps/landing
```

## 4. Security rules (`packages/firestore-rules`)
```bash
npm run test:rules
```
Needs Java (bundled in `tools/jre`, set by `tools/env.sh`). Starts and stops the Firestore emulator automatically.

## 5. Build the website
```bash
npm run build:site
```
Produces `dist/` (landing page at `/`, app at `/app/`).

## Report
Summarize which steps ran and their result (e.g. "Flutter: 40 tests passed; landing lint clean; rules: 14 passed; build OK"). If something failed, quote the failing output.
