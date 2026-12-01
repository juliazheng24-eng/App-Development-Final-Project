# Cookly – Manual Test Plan

Run before each release (or after big changes), in a desktop browser **and** at phone width
(browser dev tools → 390 × 844). Use a test account, not a real one.
Live site: https://cookly-app-9564.web.app · App: https://cookly-app-9564.web.app/app/

Mark each step ✅ / ❌ and note the date and browser.

## 1. Landing page (SEO, HTML/JS)
| # | Steps | Expected |
|---|---|---|
| 1.1 | Open `/` | Hero, 7 feature cards, How it works, Private by design, FAQ, footer |
| 1.2 | Click the sun/moon button, reload | Theme switches and is remembered |
| 1.3 | Press <kbd>Tab</kbd> from the top | "Skip to content" appears first; every link/button shows a visible focus ring |
| 1.4 | Phone width | Nav links hide, buttons go full width, no sideways scrolling |
| 1.5 | View page source | `<title>`, meta description, canonical, Open Graph, JSON-LD present |
| 1.6 | Open `/robots.txt`, `/sitemap.xml`, `/nope` | Files load; unknown path shows the 404 page |
| 1.7 | Click **Open app** | Goes to `/app/` |

## 2. Authentication (email / password)
| # | Steps | Expected |
|---|---|---|
| 2.1 | Sign in with empty fields | "Enter your email" / "Enter your password" |
| 2.2 | Wrong password | "Incorrect email or password." |
| 2.3 | Create account (name, email, password ×2) | Lands on "<Name>'s Recipes" |
| 2.4 | Mismatched confirm password | "Passwords do not match" |
| 2.5 | Forgot password with email filled | "Password reset email sent…" |
| 2.6 | Profile → Sign out, reload | Back on sign-in screen |

## 3. Recipes (features 1–6)
| # | Steps | Expected |
|---|---|---|
| 3.1 | New recipe → Save with no title | Title turns red, "Add a title to save your recipe.", cursor in title |
| 3.2 | Save with only a title | Saved; no category/difficulty pills; unrated |
| 3.3 | Full recipe: title, 2 ingredients, 2 steps, 2 photos, category, difficulty, rating, favorite | All shown on the detail page; photo gallery arrows + swipe work |
| 3.4 | Keyboard: type title → Enter → ingredient → Enter | Moves to next field; Enter on last filled ingredient adds a new row |
| 3.5 | Add photos, then tap a star | Page doesn't jump; rating set |
| 3.6 | Edit: change title, remove a photo, change rating → Save | "Recipe updated"; detail page updates |
| 3.7 | Back out of edit with changes | "Discard changes?" dialog |
| 3.8 | Delete → Cancel, then Delete → Delete | Cancel keeps it; Delete removes it everywhere |
| 3.9 | List order | Highest rating first, ties A–Z, unrated last; hearting doesn't move a recipe |
| 3.10 | Category chips, Favorites chip | Filter correctly; "Nothing matches" when empty |
| 3.11 | Search "MATCHA" | Case-insensitive title match |
| 3.12 | Open 2 recipes, go to Recent | Most recently opened first, "Viewed just now"; Clear empties it |

## 3b. Little Chef Badges 🏅
| # | Steps | Expected |
|---|---|---|
| 3b.1 | Profile → Little Chef Badges | 12 badges; locked ones greyed out with a progress bar ("3 / 10") |
| 3b.2 | Open a Drinks recipe → **I cooked this!** | "Yum! Marked as cooked"; "Cooked 1 time"; logo + confetti pop up: "Sip Sip Hooray"; disappears after ~3 s (or tap) |
| 3b.3 | Tap **I cooked this!** again | Count goes up; no second popup for the same badge |
| 3b.4 | Profile | Badge shows in color with "Earned <date>"; count "1 of 12" |
| 3b.5 | Save a 10th recipe | "Recipe Collector" pops up once |
| 3b.6 | Turn on "Reduce motion" (macOS: Accessibility → Display) | Popup appears without confetti or bounce |

## 4. Real-time sync
| # | Steps | Expected |
|---|---|---|
| 4.1 | Sign in to the same account in two browser windows | Both show the same list |
| 4.2 | Add / edit / favorite / delete in window A | Window B updates within a second, no reload |
| 4.3 | Change theme in window A | Window B switches theme too |

## 5. Themes, responsive, accessibility
| # | Steps | Expected |
|---|---|---|
| 5.1 | Profile → Light / Dark / System | Whole app switches; readable contrast in both |
| 5.2 | Phone (390 px), tablet (820 px), desktop (1440 px) | Phone: bottom bar, 1 column. Tablet+: side rail. Desktop/TV: multi-column grid and two-column pages filling the screen; nothing cut off |
| 5.3 | Screen reader (VoiceOver: <kbd>⌘ F5</kbd>) on the recipe form | Fields read as "Recipe title", "Ingredient 1", stars as "Rate 3 stars" |
| 5.4 | Browser zoom 200 % | Still usable, no overlapping text |

## 6. Security (data access)
| # | Steps | Expected |
|---|---|---|
| 6.1 | Sign in as user A, note a recipe; sign in as user B | B never sees A's recipes |
| 6.2 | Signed out, open `/app/` | Only sign-in screen; no data |

Automated coverage for these lives in `apps/cookly/test/` (unit + widget) and
`packages/firestore-rules/tests/` (security rules) and runs in CI on every push.
