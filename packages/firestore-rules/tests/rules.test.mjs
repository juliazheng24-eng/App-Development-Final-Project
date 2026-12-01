// Security tests for firestore.rules, run against the Firestore emulator.
// Goal: a user can only ever read or write their OWN data.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  increment,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';

let env;

const validRecipe = (overrides = {}) => ({
  title: 'Matcha Pancakes',
  titleLower: 'matcha pancakes',
  ingredients: ['flour', 'matcha'],
  instructions: ['Mix', 'Cook'],
  photos: [],
  category: 'breakfast',
  difficulty: 'easy',
  rating: 4,
  favorite: false,
  servings: 2,
  ...overrides,
});

const alice = () => env.authenticatedContext('alice').firestore();
const bob = () => env.authenticatedContext('bob').firestore();
const guest = () => env.unauthenticatedContext().firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-cookly',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await env.clearFirestore();
  // Seed one recipe for alice, bypassing rules.
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users/alice'), { displayName: 'Alice', themeMode: 'light' });
    await setDoc(doc(db, 'users/alice/recipes/r1'), validRecipe());
  });
});

after(async () => {
  await env?.cleanup();
});

describe('own data', () => {
  test('a user can read their own profile and recipes', async () => {
    await assertSucceeds(getDoc(doc(alice(), 'users/alice')));
    await assertSucceeds(getDoc(doc(alice(), 'users/alice/recipes/r1')));
    await assertSucceeds(getDocs(collection(alice(), 'users/alice/recipes')));
  });

  test('a user can create, update and delete their own recipe', async () => {
    const db = alice();
    await assertSucceeds(setDoc(doc(db, 'users/alice/recipes/r2'), validRecipe()));
    await assertSucceeds(updateDoc(doc(db, 'users/alice/recipes/r2'), { favorite: true }));
    await assertSucceeds(deleteDoc(doc(db, 'users/alice/recipes/r2')));
  });

  test('a title-only recipe is allowed (everything else optional)', async () => {
    await assertSucceeds(
      setDoc(doc(alice(), 'users/alice/recipes/r3'), { title: 'Toast' }),
    );
    await assertSucceeds(
      setDoc(
        doc(alice(), 'users/alice/recipes/r4'),
        validRecipe({ category: null, difficulty: null, rating: 0 }),
      ),
    );
  });

  test('a user can save their theme preference', async () => {
    await assertSucceeds(
      setDoc(doc(alice(), 'users/alice'), { themeMode: 'dark' }, { merge: true }),
    );
  });
});

describe("other people's data", () => {
  test("a user cannot read someone else's recipes or profile", async () => {
    await assertFails(getDoc(doc(bob(), 'users/alice/recipes/r1')));
    await assertFails(getDocs(collection(bob(), 'users/alice/recipes')));
    await assertFails(getDoc(doc(bob(), 'users/alice')));
  });

  test("a user cannot write, change or delete someone else's recipes", async () => {
    await assertFails(setDoc(doc(bob(), 'users/alice/recipes/evil'), validRecipe()));
    await assertFails(updateDoc(doc(bob(), 'users/alice/recipes/r1'), { title: 'Hacked' }));
    await assertFails(deleteDoc(doc(bob(), 'users/alice/recipes/r1')));
    await assertFails(setDoc(doc(bob(), 'users/alice'), { themeMode: 'dark' }));
  });

  test('signed-out visitors cannot read or write anything', async () => {
    await assertFails(getDoc(doc(guest(), 'users/alice/recipes/r1')));
    await assertFails(getDoc(doc(guest(), 'users/alice')));
    await assertFails(setDoc(doc(guest(), 'users/alice/recipes/x'), validRecipe()));
  });

  test('collections outside users/{uid} are locked', async () => {
    await assertFails(getDoc(doc(alice(), 'admin/settings')));
    await assertFails(setDoc(doc(alice(), 'public/feed'), { hello: 'world' }));
  });
});

describe('data validation', () => {
  test('a recipe needs a non-empty title', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/bad1'), validRecipe({ title: '' })));
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/bad2'), validRecipe({ title: '   ' })));
    const { title: _omit, ...noTitle } = validRecipe();
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/bad3'), noTitle));
  });

  test('titles longer than 120 characters are rejected', async () => {
    await assertFails(
      setDoc(doc(alice(), 'users/alice/recipes/long'), validRecipe({ title: 'a'.repeat(121) })),
    );
  });

  test('ratings must be whole numbers from 0 to 5', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/x1'), validRecipe({ rating: 6 })));
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/x2'), validRecipe({ rating: -1 })));
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/x3'), validRecipe({ rating: 'five' })));
  });

  test('only known categories and difficulties are allowed', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/c'), validRecipe({ category: 'brunch' })));
    await assertFails(setDoc(doc(alice(), 'users/alice/recipes/d'), validRecipe({ difficulty: 'expert' })));
  });

  test('dessert is a valid category', async () => {
    await assertSucceeds(
      setDoc(doc(alice(), 'users/alice/recipes/cake'), validRecipe({ category: 'dessert' })),
    );
  });

  test('"I cooked this!" counter: owner can increment, must be a whole number >= 0', async () => {
    await assertSucceeds(
      updateDoc(doc(alice(), 'users/alice/recipes/r1'), {
        timesCooked: increment(1),
        lastCookedAt: Timestamp.now(),
      }),
    );
    await assertFails(updateDoc(doc(alice(), 'users/alice/recipes/r1'), { timesCooked: -1 }));
    await assertFails(updateDoc(doc(alice(), 'users/alice/recipes/r1'), { timesCooked: 'lots' }));
    await assertFails(updateDoc(doc(bob(), 'users/alice/recipes/r1'), { timesCooked: increment(1) }));
  });

  test('badges are saved on your own profile only', async () => {
    await assertSucceeds(
      setDoc(doc(alice(), 'users/alice'), { badges: { saved_10: Timestamp.now() } }, { merge: true }),
    );
    await assertFails(
      setDoc(doc(bob(), 'users/alice'), { badges: { saved_100: Timestamp.now() } }, { merge: true }),
    );
  });

  test('at most 4 photos per recipe', async () => {
    await assertFails(
      setDoc(doc(alice(), 'users/alice/recipes/p'), validRecipe({ photos: ['a', 'b', 'c', 'd', 'e'] })),
    );
  });

  test('an update cannot break validation either', async () => {
    await assertFails(updateDoc(doc(alice(), 'users/alice/recipes/r1'), { title: '' }));
    await assertFails(updateDoc(doc(alice(), 'users/alice/recipes/r1'), { favorite: 'yes' }));
  });
});
