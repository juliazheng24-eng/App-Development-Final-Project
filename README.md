# Cookly 🌿

A calm, matcha-themed cooking app for saving and organizing your favorite recipes.
Built with Flutter and Firebase for the App Development final project by Julia Zheng.

## Features

1. **Save recipes** — a template of title → ingredients → cooking instructions → pictures (up to 4 photos), plus optional category, difficulty, rating and servings. Only the title is required.
2. **Categories** — breakfast, lunch, dinner, snack and drinks, with filter chips.
3. **Favorites** — heart any recipe and show only favorites with the Favorites filter. Recipes are listed by rating (highest first), then alphabetically.
4. **Search** — find recipes by title (case-insensitive).
5. **Recently viewed** — a tab listing the recipes you opened most recently.
6. **Difficulty and ratings** — Easy / Medium / Hard and a 1–5 star rating.
7. **Light and dark mode** — Light, Dark or System, saved to your account.

Also: email/password sign up, sign in and password reset; each user only sees their own recipes; all data syncs in real time across devices.

## Tech

- Flutter (Material 3) with `provider`
- Firebase Authentication (email/password) and Cloud Firestore (`cookly-app-9564`)
- Photos are compressed (~900px JPEG) and stored in the recipe document, so the app runs on Firebase's free plan.

## Project layout

```
lib/
  main.dart                 App entry, providers, theme
  firebase_options.dart     Firebase project config (public identifiers, not secrets)
  models/recipe.dart        Recipe, categories, difficulty, nutrition
  services/                 Auth, recipe repository (Firestore), theme controller
  screens/                  Sign in/up, recipes, recent, profile, detail, add/edit form
  widgets/                  Logo, recipe card, rating stars, photos, pills
  utils/                    Search/filter helpers, validators, auth error messages
test/                       Unit and widget tests (fake Firestore + mock auth)
firestore.rules             Security rules: users can only access their own data
scripts/generate_icons.py   Generates the logo and all app icon sizes
```

## Running it

```bash
flutter pub get
flutter run -d chrome   # or: flutter build web
flutter test
```

Deploy Firestore rules with `firebase deploy --only firestore`.

On the original dev machine, run `. tools/env.sh` first; it keeps the package cache inside the project folder (the `tools/` folder is local-only and not committed).
