# Project Guidelines & Agent Rules

Welcome! This file provides instructions, conventions, and strict operational guidelines for AI agents working on this project.

---

## 🚨 STRICT AGENT WORKSPACE BOUNDARIES & SCOPING RULES

1. **Work ONLY Inside This Folder:**
   - AI agents must work **ONLY** inside this project folder:
     `/Users/juliazheng/Desktop/App Development/App Development Final Project - Julia Zheng`
   - Do **NOT** create, modify, move, or delete any files outside this folder under any circumstances.
   - This includes the parent `App Development` folder and everything else in it (such as `f26`, `flutter_sdk`, and `Projects`).
   - **Exception — shared tools:** Agents **may use** the tools in `/Users/juliazheng/Desktop/App Development/Tools` (Flutter/Dart in `Tools/flutter`, Node/npm and the Firebase CLI in `Tools/node`, and Python in `Tools/venv`). These tools are already on the PATH.
     - Use them only to run commands for this project (e.g., `flutter create`, `flutter run`, `flutter pub get`, `firebase deploy`).
     - Do **NOT** upgrade, reinstall, delete, or edit files in `Tools/` (no `flutter upgrade`, no `npm install -g`, no `pip install` into `Tools/venv`). Ask the user first if a tool needs to change.
     - Do **NOT** use the duplicate SDK in `flutter_sdk/`; use `Tools/flutter` only.

2. **Everything Created or Downloaded Goes in This Folder:**
   - **Everything** that needs to be created, generated, installed, or downloaded **MUST happen inside this folder**, with no exceptions.
   - This includes code, configuration files, assets, scratch scripts, caches, SDKs, packages, `node_modules`, virtual environments, build output, and temporary files.
   - Use the shared tools in `Tools/` first. If a tool or SDK is needed that isn't there, download or install it inside this folder (for example, in a `tools/` subfolder).
   - Do **NOT** write anything to the home directory (`~`), system root (`/`), `/tmp`, the Desktop, or the parent `App Development` folder.
   - If a task cannot be completed without writing outside this folder, **stop and ask the user first**.

---

## 1. Project Overview
- **Project Name:** App Development Final Project - Julia Zheng
- **Author:** Julia Zheng
- **App:** Cookly — a cooking app where each user saves, organizes, favorites, rates and searches their own recipes, earns Little Chef Badges, with real-time sync, light/dark mode and a matcha/beige theme.
- **Firebase project:** `cookly-app-9564` (Spark/free plan). Recipe photos are compressed and stored inside Firestore documents (no Firebase Storage).
- **Live site:** https://cookly-app-9564.web.app (landing page) and https://cookly-app-9564.web.app/app/ (the app).
- **GitHub:** `juliazheng24-eng/App-Development-Final-Project` (private).

---

## 2. Monorepo Map
This is a monorepo. Each part has its own `AGENTS.md` with details — read the one nearest to the files you change.

| Path | What it is | Stack |
|---|---|---|
| `apps/cookly/` | The Cookly app (web, iOS, Android) | Flutter / Dart, Provider, Firebase Auth + Firestore |
| `apps/landing/` | SEO landing page served at `/` | Plain HTML, CSS, JS (ESLint + html-validate) |
| `packages/firestore-rules/` | Firestore security rules + emulator tests | Firestore rules, Node `node:test`, `@firebase/rules-unit-testing` |
| `scripts/build-site.sh` | Builds `dist/` = landing page + app under `/app/` | Bash |
| `.github/workflows/ci-cd.yml` | CI/CD: verify → build → publish | GitHub Actions |
| `.claude/skills/` | Agent skills (verify, publish, security rules) | Markdown |
| `firebase.json`, `.firebaserc` | Hosting, rules and emulator config | Firebase |
| `docs/` | Manual test plan, security notes | Markdown |
| `tools/` | Local-only SDKs and caches (git-ignored) | — |

Root `package.json` defines the npm workspaces (`apps/landing`, `packages/firestore-rules`). The Flutter app is managed with `pub` in `apps/cookly/`.

---

## 3. Running Commands
Always load the project environment first. It keeps every cache and download inside `tools/` (pub cache, npm cache, Firebase emulators, Java, gcloud):

```bash
. tools/env.sh
```

| Task | Command (from repo root) |
|---|---|
| Install JS deps | `npm install` |
| Verify everything | see the **verify** skill (`.claude/skills/verify/SKILL.md`) |
| Flutter lint / format / test | `cd apps/cookly && flutter analyze --fatal-infos && dart format --output=none --set-exit-if-changed lib test && flutter test` |
| Landing page lint | `npm run lint --workspace apps/landing` |
| Security rules tests | `npm run test:rules` (starts the Firestore emulator) |
| Build the website | `npm run build:site` → `dist/` |
| Deploy | Push to `main`; GitHub Actions publishes. Manual fallback: **publish** skill |
| Regenerate app icons | `"../Tools/venv/bin/python" apps/cookly/scripts/generate_icons.py` |

Git pushes authenticate through the project-local GitHub CLI in `tools/gh` (configured in this repo's `.git/config`).

---

## 4. CI/CD
`.github/workflows/ci-cd.yml` runs on every push and pull request:
1. **Verify** (parallel): Flutter format + `analyze --fatal-infos` + tests · landing ESLint + html-validate · Firestore rules emulator tests.
2. **Build**: `scripts/build-site.sh` → `dist/` artifact.
3. **Publish** (pushes to `main` only): deploys Hosting + Firestore rules. Auth is keyless (GitHub OIDC → Workload Identity Federation → `github-deployer` service account with Hosting + Rules roles only). Never add service-account key files or secrets to the repo.

A change is only "done" when every verify step passes locally (or in CI).

---

## 5. Security Rules (Data Access)
- Every user's data lives under `users/{uid}`; only that signed-in user may read or write it. Everything else is denied.
- Rules live in `packages/firestore-rules/firestore.rules`. **Any rule change must come with a test** in `packages/firestore-rules/tests/` and pass `npm run test:rules`. See the **firestore-rules** skill.
- `apps/cookly/lib/firebase_options.dart` contains public Firebase identifiers, not secrets. Never commit `.env` files, service-account JSON, keystores or tokens (`.gitignore` blocks the common ones).

---

## 6. Code Style & Conventions
- **Formatting:** Write clean, readable, and maintainable code.
- **Naming Conventions:** Use clear and descriptive names for variables, functions, and files.
- **Modularity:** Keep functions small and component responsibilities decoupled.
- **Documentation:** Maintain relevant inline documentation and update docs when APIs change.

---

## 7. Development Workflow & Guidelines
- **Verification:** Always verify code changes with appropriate test or build commands before declaring tasks complete.
- **Dependencies:** Prefer lightweight, well-maintained libraries when adding dependencies. Ensure all package installations remain within this project folder.
- **Error Handling:** Handle edge cases and potential runtime errors explicitly without silencing exceptions.

---

## 8. Testing & Quality Assurance
- **Tests:** Add or update unit/integration tests for critical logic within this project.
- **Linting:** Ensure code passes existing linter and formatter rules.
- **Manual tests:** Before a release, walk through `docs/MANUAL_TESTS.md` in a browser.

---

## 9. Skills
Reusable agent workflows live in `.claude/skills/<name>/SKILL.md`:
- **verify** — run every lint, format and test check in the monorepo (same as CI).
- **publish** — build the site and deploy it (normally done by CI on `main`).
- **firestore-rules** — change the security rules safely, with tests.
