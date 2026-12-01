# packages/firestore-rules — Security rules

Read the root `AGENTS.md` first, then use the **firestore-rules** skill (`.claude/skills/firestore-rules/SKILL.md`).

- `firestore.rules` – owner-only access under `users/{uid}`, deny everything else, validate recipe writes.
- `firestore.indexes.json` – composite indexes (none needed yet).
- `tests/rules.test.mjs` – emulator tests (`node:test` + `@firebase/rules-unit-testing`).

Run: `. tools/env.sh && npm run test:rules` from the repo root (needs Java from `tools/jre`; CI installs Temurin 21).

Every rule change needs a passing test for the owner **and** a failing test for another user and for signed-out access.
