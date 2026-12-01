# apps/cookly — Flutter app

Read the root `AGENTS.md` first (workspace rules, monorepo map, CI).

## Layout
- `lib/main.dart` – app entry and providers; `lib/utils/layout.dart` – breakpoints + `ResponsiveGrid` (layouts fill every screen size)
- `lib/models/` – `Recipe` (only `title` required; `timesCooked` set only by `markCooked`), `RecipeCategory` (incl. dessert), `Difficulty`
- `lib/badges/badges.dart` – Little Chef Badge definitions (pure, unit-tested); `BadgeService` saves earned badges on `users/{uid}.badges`; `screens/badge_watcher.dart` awards them and shows `widgets/badge_celebration.dart` once
- `lib/services/` – `AuthService`, `RecipeRepository` (Firestore streams = real-time sync), `ThemeController`
- `lib/screens/` – sign in/up, recipes (rating then A–Z), recent (last viewed first), profile, detail, form
- `lib/widgets/`, `lib/utils/` – shared UI and pure helpers (filters, validators, error messages)
- `test/` – unit + widget tests using `fake_cloud_firestore` and `firebase_auth_mocks`
- `scripts/generate_icons.py` – regenerates the logo and all app icons

## Commands (after `. tools/env.sh` at the repo root)
```bash
cd apps/cookly
flutter pub get
dart format lib test
flutter analyze --fatal-infos
flutter test
```

## Conventions
- Keep Firestore access inside `RecipeRepository` / `AuthService`; screens never call Firestore directly.
- Pure logic (sorting, filtering, validation) goes in `lib/utils/` with unit tests.
- Data-shape changes must be mirrored in `packages/firestore-rules` (see the firestore-rules skill).
- Accessibility: labelled fields, ≥ 48 px tap targets, `Semantics` for custom controls, keyboard "Next" flow in forms.
- Use the theme's `ColorScheme`; don't hard-code colors outside `lib/theme/app_theme.dart`.
