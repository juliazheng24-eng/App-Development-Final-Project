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
- **App:** Cookly — a cooking app where each user saves, organizes, favorites, rates and searches their own recipes, with real-time sync, light/dark mode and a matcha/beige theme.
- **Firebase project:** `cookly-app-9564` (Spark/free plan). Recipe photos are compressed and stored inside Firestore documents (no Firebase Storage).

---

## 2. Tech Stack & Architecture
- **Language / Framework:** Flutter / Dart (shared SDK at `Tools/flutter`, stable 3.47.2)
- **State Management:** Provider (`provider` package) + Firestore streams
- **Database / Backend:** Firebase Auth (email/password) + Cloud Firestore. Firebase CLI at `Tools/node`. Config lives in `lib/firebase_options.dart` (written from `firebase apps:sdkconfig`, no FlutterFire CLI).
- **Styling / UI:** Material 3, custom theme in `lib/theme/app_theme.dart`

---

## 2b. Running Commands
- Always load the project environment first so packages download into `tools/pub-cache` (not `~/.pub-cache`):
  `. tools/env.sh`
- Then: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build web`.
- Deploy database rules: `firebase deploy --only firestore`.
- Regenerate icons: `"../Tools/venv/bin/python" scripts/generate_icons.py`.
- Git pushes authenticate through the project-local GitHub CLI in `tools/gh` (configured in this repo's `.git/config`).

---

## 3. Code Style & Conventions
- **Formatting:** Write clean, readable, and maintainable code.
- **Naming Conventions:** Use clear and descriptive names for variables, functions, and files.
- **Modularity:** Keep functions small and component responsibilities decoupled.
- **Documentation:** Maintain relevant inline documentation and update docs when APIs change.

---

## 4. Development Workflow & Guidelines
- **Verification:** Always verify code changes with appropriate test or build commands before declaring tasks complete.
- **Dependencies:** Prefer lightweight, well-maintained libraries when adding dependencies. Ensure all package installations remain within this project folder.
- **Error Handling:** Handle edge cases and potential runtime errors explicitly without silencing exceptions.

---

## 5. Testing & Quality Assurance
- **Tests:** Add or update unit/integration tests for critical logic within this project.
- **Linting:** Ensure code passes existing linter and formatter rules.
