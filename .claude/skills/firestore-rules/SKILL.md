---
name: firestore-rules
description: Safely change Cookly's Firestore security rules (who can read or write which data) together with emulator tests. Use when adding a new collection or field, changing data validation, or reviewing data-access security.
---

# Change Firestore security rules safely

Rules: `packages/firestore-rules/firestore.rules`
Tests: `packages/firestore-rules/tests/rules.test.mjs`

## Principles
1. **Deny by default.** The final `match /{document=**}` denies everything; only add narrow `allow` rules above it.
2. **Owner only.** All user data lives under `users/{uid}`; check `request.auth.uid == uid` (`isOwner(uid)`).
3. **Validate writes.** New fields get type and size checks in `validRecipe` (or a new validator). Only `title` is required on recipes; every other field is optional.
4. **Keep the app and rules in sync.** If `apps/cookly/lib/models/recipe.dart` changes what it writes, update the validator and tests in the same change.

## Workflow
1. Write the test first in `tests/rules.test.mjs`:
   - one `assertSucceeds` for the allowed case (owner),
   - `assertFails` for another user (`bob`), signed-out (`guest`), and invalid data.
2. Edit `firestore.rules`.
3. Run:
   ```bash
   . tools/env.sh
   npm run test:rules
   ```
4. Run the **verify** skill for the rest of the repo.
5. Rules deploy automatically with the next push to `main` (see the **publish** skill). Don't deploy rules by hand unless the user asks.

## Never
- Never use `allow read, write: if true;` or rules based on `request.auth != null` alone for user data.
- Never weaken a rule just to make a test pass; fix the test or the app instead.
