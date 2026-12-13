# ONE MORE: Product and Build Specification v1.1

*A manga-style push-up and pull-up PWA where small, repeated effort becomes a superpower. Source-available, free for noncommercial use, self-hostable.*

**Status:** draft for build. Nothing here is verified until the tests in section 13 pass.
**This file is the single source of truth.** Earlier specs, summaries and audits are history. Do not copy their code or version pins without checking it against this file.

### At a glance
- Log push-ups and pull-ups in 3 taps, by picture.
- Runs with no account (data on the device). Optional Google sign-in for cloud sync.
- Hosted version: Firebase free (Spark) plan, 1,000 cloud seats.
- Pure TypeScript game logic behind one storage interface.
- Build order: logic, local app, charts and story, cloud, packaging.

---

## 0. Instructions for the AI coding assistant

1. Read the whole file before writing code.
2. Build one milestone at a time (section 13). Stop, run the proof commands and show the result.
3. All storage goes through `TrainingStore`. `src/domain/` is pure TypeScript: no React, DOM, IndexedDB or Firebase.
4. No Cloud Functions, Cloud Run, Cloud Storage, phone auth or paid APIs.
5. Offline first: logging, undo and viewing work with no network.
6. All XP, reps (1 to 200 per set) and day indices are integers.
7. **Progress rule:** time and missed days never lower level, stars, chapters or lifetime totals. XP, level, stars and lifetime totals are pure projections over active sets (partitioned by civil day index for daily XP caps), so undo or delete recalculates them cleanly. Story chapters and monster cards latch permanently once committed (after the 6-second undo grace window expires or when opened), preventing accidental single-set typos from spoiling all story unlocks.
8. Visual first: no screen needs a paragraph to be understood.
9. Use current stable versions of dependencies and pin them in the lockfile.
10. **Asset separation:** Creative assets (art, panels, audio) under CC BY-NC-SA 4.0 must be loaded as external media (in `public/assets/` or JSON data packs), never inlined as compiled `.ts` or `.tsx` source constants, preserving clean separation from the PolyForm Noncommercial code.

---

## 1. Product Vision Board

| Block | Content |
|---|---|
| Vision | Anyone can become strong through small daily discipline. |
| Target group | Beginners and casual bodyweight trainees who start and then quit. |
| Needs | Log in seconds. See progress. Be rewarded for showing up. Restart without shame. |
| Product | Offline-first PWA with visual logging, charts, a habit flame and an original manga story. |
| Goals | A lasting habit. A $0 hosted version. A repo anyone can self-host. |

**North star:** training days per active user per week (target 3 or more).
**Targets to test:** first rep within 90 seconds; a set logged in 3 taps; 25% day-30 retention.
**Not in v1:** social feed, leaderboard, video upload, camera counting, AI coach, payments, push notifications.

## 2. Personas

**Sam, 29, the restarter.** Has quit three fitness apps. 8 push-ups, 0 pull-ups. Needs tiny goals and no guilt.

**Lina, 22, the collector.** Loves levels and unlocks. 30 push-ups, 5 pull-ups. Needs variety and visible mastery.

## 3. Habit design and ethics

| Principle | In the app |
|---|---|
| Identity | "You are someone who shows up." Days trained is shown above reps. |
| Obvious | Pick an anchor: after waking, lunch, after work, custom. |
| Attractive | The next story panel is always close. |
| Easy | 1 rep counts as showing up. |
| Satisfying | Impact panel, XP bar, stars. |
| Never miss twice | One miss dims the flame. Two in a row reset the chain. |

Rules: no shaming copy or sad mascot; XP is capped daily; rest days are part of the plan; onboarding shows "Stop if you feel pain. Ask a doctor if unsure."

## 4. The legend that inspires us

In *One Punch Man*, Saitama becomes absurdly strong through a plain routine repeated for three years: 100 push-ups, 100 sit-ups, 100 squats and a 10 km run. There is no secret. **The superpower is showing up.**

| Saitama's premise | Habit idea | In the app | Ren's parallel |
|---|---|---|---|
| He decides to change | Identity first | "I am someone who trains" | The first night, one rep |
| A boring, fixed routine | Easy and obvious | Anchor and 3-tap log | Same bar, same hour |
| Every day | Never miss twice | Chain rules | "Once is rain." |
| Years, no shortcuts | Small gains add up | Year view, lifetime totals | Three seasons |
| Strongest of all | You become what you repeat | Star rank and beyond | From one city to the stars |
| Strength alone feels empty | The reason matters | Kudos, sharing | Ren mentors a stranger |

1.01^365 is about 37.8. Show it as motivation only; bodies do not improve exponentially.

**Legend Path (late game, optional):** a slow ladder toward 100 push-ups in a day, offered after 60 training days, with rest days kept and pause at any time.

**Originality:** all characters, monsters, art and words are original. No name, costume, logo, art or quote from *One Punch Man* appears in the app, its name or its marketing. The README and credits may mention the inspiration once, with: "Unofficial. Not affiliated with, endorsed by, or authorized by the creators or publishers of One Punch Man."

---

## 5. Screens and flows

Four tabs: **Home, Stats, Story, Me.**

### 5.1 Onboarding (6 cards, under 90 seconds)

1. Ren, tired, on a dusk rooftop: "Start with one."
2. `Train on this device` (guest, no seat) or `Sign in with Google` (sync, takes a seat).
3. Push level, by picture: 0-5, 6-15, 16-30, 30+.
4. Pull level, by picture: none yet, 1-3, 4-10, 10+.
5. Anchor and rest days (default 2, maximum 3).
6. Giant button "Do 1 now". Pick a variant if the default is too hard. Unlocks Chapter 1.

**Starting daily goals**

| Push answer | Goal | Pull answer | Goal |
|---|---|---|---|
| 0-5 | 5 | none yet | 3 (rows or negatives) |
| 6-15 | 15 | 1-3 | 3 |
| 16-30 | 30 | 4-10 | 10 |
| 30+ | 50 | 10+ | 20 |

The pull goal can be set to 0 (no bar). The push goal is at least 1. After the first set, show how to add the app to the home screen (iOS and Android pictures).

### 5.2 Home

```
+---------------------------------+
| Lv 7 [######----]    flame 12   |
|          ( Ren avatar )         |
|   outer ring: push 18/30        |
|   inner ring: pull  4/10        |
|    [ PUSH ]        [ PULL ]     |
|  today: (o)10  (^)4  (o)8       |
+---------------------------------+
```

### 5.3 Log a set (3 taps)

1. Tap **PUSH** or **PULL**.
2. Tap a picture tile (last used is first and highlighted).
3. Adjust reps with `+1 +5 +10` or the dial (prefilled with last reps) and tap **GO**.

Feedback: impact panel, rings fill, `+XP`, vibration where supported. **Undo** stays 6 seconds. Any set can be deleted later from the day view. Time is recorded automatically. Reps are bounded to 1-200 per set. Chapter and card unlocks latch permanently once the 6-second undo window passes or when the user opens them.

### 5.4 Stats (D / W / M / Y)

| View | Shows |
|---|---|
| Day | Sets on a 24-hour timeline and totals (tap a past day to open it) |
| Week | 7 bars, push and pull, with goal line |
| Month | Calendar with 0-3 stars per day |
| Year | 12 monthly bars, lifetime totals, days shown up |

Also variant donut, best day, and comparison with your own previous period. Push is orange, pull is teal, each with its own icon.

### 5.5 Story and Me

**Story:** chapter path (locked ones show "3 days to go"), panel reader, monster card album.
**Me:** goals, rest days, anchor, sound and motion, sync status, sign in, export, import, delete account, credits and licences.

---

## 6. Exercise catalogue (static file)

**Grips:** overhand = pull-up (palms away). Underhand = chin-up (palms toward you). Neutral = palms facing each other.

`W` is the whole-number XP weight per rep.

| Push ID | Name | W | Visual cue |
|---|---|---|---|
| `push_wall` | Wall | 1 | Standing, hands on wall |
| `push_knee` | Knee | 1 | Knees down |
| `push_incline` | Incline | 1 | Hands on bench |
| `push_std` | Standard | 2 | Hands under shoulders |
| `push_wide` | Wide | 2 | Hands far apart |
| `push_close` | Close | 2 | Elbows in |
| `push_diamond` | Diamond | 3 | Fingers form a diamond |
| `push_decline` | Decline | 3 | Feet on bench |
| `push_pike` | Pike | 3 | Hips high |
| `push_clap` | Clap | 3 | Hands leave floor |
| `push_archer` | Archer | 4 | One arm straight out |
| `push_one_arm` | One arm | 5 | Single hand |

| Pull ID | Name | W | Visual cue |
|---|---|---|---|
| `pull_hang` | Dead hang (3 s = 1 rep) | 1 | Hanging, clock |
| `pull_row` | Australian row | 2 | Body angled under low bar |
| `pull_band` | Band assisted | 2 | Band under knee |
| `pull_negative` | Negative | 3 | Down arrow |
| `pull_over` | Pull-up | 4 | Palms away |
| `pull_under` | Chin-up | 4 | Palms toward |
| `pull_neutral` | Neutral grip | 4 | Palms facing each other |
| `pull_close` | Close grip | 4 | Hands together |
| `pull_wide` | Wide grip | 5 | Hands far apart |
| `pull_commando` | Commando | 5 | Body sideways to bar |
| `pull_chest` | Chest to bar | 6 | Chest touches bar |
| `pull_lsit` | L-sit | 6 | Legs forward |
| `pull_archer` | Archer | 7 | Pull toward one hand |
| `pull_muscle_up` | Muscle-up | 8 | Body above bar |

Each tile has an original side-view pose and a top-view hand diagram. Advanced moves show a small "master the basics first" badge.

---

## 7. Game rules (pure functions)

Input is a list of day summaries: `{ date, reps: { exerciseId: count }, goalPush, goalPull }`, plus rest-day history and today's date. Unknown exercise IDs and negative or non-integer counts are ignored. A day is **trained** if any count is above 0.

### 7.1 Dates
A day is the device's local calendar date `YYYY-MM-DD` at log time. Index it with `Date.UTC(y, m - 1, d) / 86_400_000`. Consecutive local days differ by strictly +1, immune to Daylight Saving Time (23h/25h shifts) and future timezone travel. Dates after today are ignored for chain, weekly monster and unlocks.

### 7.2 XP and level

```
repXP  = sum(count x W)
goalXP = goalPush x 2 + goalPull x 4
dayXP  = min(repXP, 2 x goalXP) + (trained ? 20 : 0)
level  = floor(sqrt(totalXP / 50)) + 1
```

20 standard push-ups on a 20-rep goal gives 60 XP: level 2 on day one, about 7 after a month, about 21 after a year. Total XP is always calculated dynamically from active day summaries; XP is never stored as an immutable field on individual sets. If a set is deleted or undone, the remaining sets for that day are re-summed and capped dynamically.

### 7.3 Stars
1 star: trained. 2 stars: both goals met (a goal of 0 counts as met). 3 stars: goals met with 2 or more variants. Goals count reps of any variant.

### 7.4 Ranks

| Level | Rank | Aura |
|---|---|---|
| 1-4 | Spark | White dot |
| 5-9 | Ember | Orange glow |
| 10-14 | Flame | Flames |
| 15-19 | Blaze | Blue fire |
| 20-29 | Comet | Light trail |
| 30+ | Star | Gold field |

### 7.5 Chain: never miss twice
State is `(chain, miss)`, evaluated day by day from the first trained day.

| Day | Result |
|---|---|
| Trained (including on a rest day) | `chain + 1`, `miss = 0`, flame LIT |
| Planned rest, not trained | No change |
| Missed, `miss = 0` and `chain > 0` | `miss = 1`, flame DIMMED |
| Missed otherwise | `chain = 0`, `miss = 0`, flame UNLIT |
| Today, not yet trained | No change |

Rest days are stored with a start date, so changing them does not rewrite the past.

**Live flame state relative to today:**
- Trained today: `LIT`, active chain continues.
- Trained yesterday, today not yet trained: `LIT`, today is still open.
- Missed yesterday (`miss = 1`): `DIMMED`, 1 rep today saves and reignites the chain.
- Missed 2 or more consecutive non-rest days: `UNLIT`, chain resets to 0.

### 7.6 Weekly monster (Monday to Sunday)

```
dayDamage = floor(100 x (min(push, goalPush) + min(pull, goalPull)) / (goalPush + goalPull))
monsterHP = 400
```

Meeting your goals on 4 days wins, at any level and with any variant. Use each day's own goals. A win adds the card; otherwise the monster escapes and returns later, with no penalty.

### 7.7 Goal coach
Goals met on 5 of the last 7 training days: offer about +10% (at least +1). Missed on 5 of 7: offer a smaller goal. Never change without a tap.

### 7.8 Kudos
- Lifetime reps: 100, 500, 1,000, 2,500, 5,000, 10,000.
- Mastery per variant: 50 bronze, 250 silver, 1,000 gold.
- Month and year recap cards ("In March you moved your body 612 times"), drawn on the device and shareable.

---

## 8. Story bible

**World:** Greyhollow, a city where excuses grow into monsters.
**Hero:** Ren, a tired night-shift parcel sorter. Messy black hair, grey hoodie, teal headband, no special destiny. One rainy night Ren does one push-up.
**Mentor:** Auntie Mo, the quiet park keeper who guards a rusty pull-up bar.
**Link to the user:** every day you train, Ren trains.

Chapters unlock by **total days trained**.

| Ch | Day | Title | Monster | Captions |
|---|---|---|---|---|
| 1 | 1 | The First One | Snooze Slime | "Too tired." / "Just one." / "...That counted." |
| 2 | 3 | Again | Tomorrow Imp | "Do it tomorrow!" / "I am. And today." |
| 3 | 7 | The Rusty Bar | Couch Golem | "Can't even hang." / "Hang anyway." |
| 4 | 14 | Cold Rain | Rain Wraith | "Nobody would know." / "I would." |
| 5 | 21 | The Feed | Scroll Serpent | "One more video." / "One more rep." |
| 6 | 30 | One Month | Doubt Twin | "Nothing changed." / Mo shows the calendar. |
| 7 | 45 | The Miss | Guilt Hound | "I skipped. It's ruined." / "Once is rain. Get up." |
| 8 | 66 | Automatic | Friction Knight | "When did my feet start walking here?" |
| 9 | 90 | The Stronger Ones | Comparison Peacock | "They're stronger." / "Than yesterday's me?" |
| 10 | 150 | The Plateau | The Flat King | "Same number. Again." / "Change the grip." |
| 11 | 250 | Quiet Power | Ego Titan | A truck stalls. Ren pushes it. No applause. |
| 12 | 365 | One More | The Great Someday | A hesitant stranger. "Start with one." |

### The road to the strongest

| Season | Days trained | Arc | Final boss |
|---|---|---|---|
| 1. The City | 1-365 | Beat your own excuses | The Great Someday |
| 2. The World | 366-730 | Storms, mountains, deserts | The Endless Winter |
| 3. The Stars | 731-1095 | Meteors, moons, the void | The Empty Throne |

In Season 3 Ren can move a moon and feels nothing, until the stranger from chapter 12 writes: "I did one today." v1 ships Season 1.

### Rhythm
After each set, one impact panel. Daily goal: "Ren got stronger too." Monster arrival and defeat: splash pages. Chapter: title card, 3-4 panels, "To be continued". Season end: a volume cover with the user's numbers. Everything is skippable.

---

## 9. Manga design system

| Token | Value |
|---|---|
| Background | `#12131A` |
| Surface | `#1E2030` |
| Text | `#F5F3EE` |
| Push | `#FF7A45` |
| Pull | `#2EC4B6` |
| Gold | `#FFC93C` |

- Black ink lines, screentone dots, hard panel borders and gutters.
- Panels read left to right; at most 12 words per bubble.
- Speed lines and own sound words: `DOON!` (push), `HUP!` (pull), `RANK UP!` with a white slash under 2 seconds.
- Ren's posture, headband and aura evolve with rank.
- Original layered SVG. Record every asset's source and tool in `CREDITS.md`.
- Touch targets at least 56 px, one-thumb use, labelled icons, colour never the only signal.
- Respect `prefers-reduced-motion`. Sound off by default.

---

## 10. Architecture

```
React UI -> TrainingStore -> LocalStore (IndexedDB)        default
                          -> FirebaseStore (Auth + Firestore)
UI and stores feed plain day data to the pure domain core. No server code.
```

### 10.1 Interface

```ts
export interface SetEntry { id: string; ex: string; reps: number; at: number; tz: number }

export interface TrainingStore {
  readonly mode: 'local' | 'firebase';
  getProfile(): Promise<Profile | null>;
  saveProfile(p: Profile): Promise<void>;
  logSet(date: CivilDate, set: SetEntry): Promise<void>;
  deleteSet(date: CivilDate, setId: string): Promise<void>;
  watchDay(date: CivilDate, cb: (d: DayDoc | null) => void): () => void;
  watchYear(year: string, cb: (y: YearDoc | null) => void): () => void;
  exportBackup(): Promise<string>;
  importBackup(json: string): Promise<void>;
  resetAll(): Promise<void>;
}
```

### 10.2 Data model (same shape in both stores)

```
users/{uid}                        nickname, createdAt, startDate, anchor,
                                   goals{push,pull}, restHistory[], seenChapters[]
users/{uid}/days/{YYYY-MM-DD}      sets{ <setId>: {ex,reps,at,tz} }, last, updatedAt
users/{uid}/years/{YYYY}           d{ "MMDD": { e{ <ex>: reps }, gp, gu } }, updatedAt
meta/capacity                      count, maxSeats
```

- The **day** document is the detail; the **year** document is the summary that drives charts and game rules.
- Never store XP, level, stars or chain: calculate them dynamically from day and year documents. This ensures undo and deletion never leave corrupted or out-of-order XP state.
- Sets are keyed by ID, so repeating a set write does not duplicate it. Summary increments are not repeat-safe: import and merge must **rebuild** year documents from day documents.
- App limits: 1-200 reps per set, 100 sets per day.

### 10.3 Writing a set

```ts
const batch = writeBatch(db);
batch.set(dayRef, {
  sets: { [set.id]: { ex: set.ex, reps: set.reps, at: set.at, tz: set.tz } },
  last: set.id,
  updatedAt: serverTimestamp(),
}, { merge: true });
batch.set(yearRef, {
  d: { [mmdd]: { e: { [set.ex]: increment(set.reps) }, gp, gu } },
  updatedAt: serverTimestamp(),
}, { merge: true });
void batch.commit().catch(reportError); // do not await: offline it resolves only after sync
```

Delete uses `deleteField()`, sets `last` to the deleted ID and applies a negative increment. Guard the button so a set cannot be deleted twice. Deleting the same set on two offline devices can double-subtract, so offer "rebuild my stats" in Me.

### 10.4 LocalStore
IndexedDB with the same day and year documents, both updated in **one transaction**. Notify other tabs with `BroadcastChannel`. Call `navigator.storage?.persist()` on the first set; the browser may refuse, so suggest export and home-screen install.

### 10.5 FirebaseStore
- Load it only inside `if (import.meta.env.VITE_BACKEND === 'firebase') await import(...)`. A local build must contain no Firebase code.
- Persistent local cache with the multi-tab manager.
- Listen to single documents only: profile, the open day, the needed years. **Never query all days on app start.**

**Guest to cloud:** create the profile; create each missing day document in one write; add sets one by one to days that already exist; then rebuild year documents.

### 10.6 Security Rules (draft, must be tested)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function cap() { return /databases/$(database)/documents/meta/capacity; }
    function profile(uid) { return /databases/$(database)/documents/users/$(uid); }
    function owner(uid) { return request.auth != null && request.auth.uid == uid; }
    function validSet(s) {
      return s.keys().hasOnly(['ex','reps','at','tz'])
        && s.ex is string && s.ex.matches('^(push|pull)_[a-z_]{1,20}$')
        && s.reps is int && s.reps >= 1 && s.reps <= 200;
    }

    match /meta/capacity {
      allow get: if request.auth != null;
      allow update: if request.auth != null
        && !exists(profile(request.auth.uid))
        && existsAfter(profile(request.auth.uid))
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['count'])
        && request.resource.data.count == resource.data.count + 1
        && request.resource.data.count <= resource.data.maxSeats;
    }

    match /users/{uid} {
      allow read, update, delete: if owner(uid);
      allow create: if owner(uid)
        && getAfter(cap()).data.count == get(cap()).data.count + 1;

      match /days/{day} {
        allow read, delete: if owner(uid);
        allow create: if owner(uid) && existsAfter(profile(uid))
          && day.matches('^[0-9]{4}-[0-9]{2}-[0-9]{2}$')
          && request.resource.data.keys().hasOnly(['sets','last','updatedAt'])
          && request.resource.data.sets.size() <= 100;
        allow update: if owner(uid) && existsAfter(profile(uid))
          && request.resource.data.keys().hasOnly(['sets','last','updatedAt'])
          && request.resource.data.sets.size() <= 100
          && request.resource.data.sets.diff(resource.data.sets)
             .affectedKeys().hasOnly([request.resource.data.last])
          && (!(request.resource.data.last in request.resource.data.sets)
              || validSet(request.resource.data.sets[request.resource.data.last]));
      }

      match /years/{year} {
        allow read, delete: if owner(uid);
        allow create, update: if owner(uid) && existsAfter(profile(uid))
          && year.matches('^[0-9]{4}$')
          && request.resource.data.keys().hasOnly(['d','updatedAt'])
          && request.resource.data.d.size() <= 366;
      }
    }
  }
}
```

**Known limits:** rules check each set added to an existing day, but not the contents of a newly created day document or of year summaries. The domain core ignores invalid values. A user can only falsify their own data. Redesign validation before adding any leaderboard. Consider App Check to reduce quota abuse.

`firestore.indexes.json`:

```json
{
  "indexes": [],
  "fieldOverrides": [
    { "collectionGroup": "days", "fieldPath": "sets", "indexes": [] },
    { "collectionGroup": "years", "fieldPath": "d", "indexes": [] }
  ]
}
```

---

## 11. Hosted version, cost and limits

Spark plan with **no billing account**: it cannot send a bill. Services pause when a quota runs out.

| Free limit (checked December 2026) | Amount |
|---|---|
| Firestore reads / writes / deletes per day | 50,000 / 20,000 / 20,000 |
| Firestore storage | 1 GiB |
| Hosting transfer per day | 360 MB |
| Auth monthly active users | 50,000 |

- A set is 2 writes: about 10,000 sets a day, or 1,000 people logging 10 sets. Profile and deletion writes also count, so watch real usage.
- Seats limit **registrations**, not load. Start with `maxSeats: 300`, watch for two weeks, then raise toward 1,000.
- Seats full: Ren holds a "Dojo full" sign with "Train on this device" and a self-host link.
- Quota used up: show "will sync later". Test this behaviour.
- Deleting an account does not free a seat; recount by hand.
- Account deletion removes days, years, profile, then the sign-in (may need a fresh login).
- Initial JavaScript under 350 KB gzipped.

---

## 12. Repository and self-hosting

### 12.1 Licence and files
- Code: PolyForm Noncommercial 1.0.0. Art and story: CC BY-NC-SA 4.0. Name and logo reserved.
- Call it **source-available**, not "open source". PolyForm also permits charities, schools and government bodies. Contributions need terms if you ever want to license them commercially.
- Creative assets under CC BY-NC-SA 4.0 live in `public/assets/` or JSON data packs and must not be compiled inline into TypeScript code, preserving clean legal separation from the PolyForm Noncommercial codebase.
- Files: `README`, `LICENSE`, `LICENSE-ASSETS`, `CREDITS`, `CONTRIBUTING`, `SECURITY`, `CODE_OF_CONDUCT`, `.env.example`, `.gitignore`, `.dockerignore`, CI workflow.
- The README says "in development" until the commands it lists work.
- Never commit `.env` files or service account keys.

`.env.example`:

```
VITE_BACKEND=local
VITE_FIREBASE_API_KEY=
VITE_FIREBASE_AUTH_DOMAIN=
VITE_FIREBASE_PROJECT_ID=
VITE_FIREBASE_APP_ID=
```

### 12.2 Local
```bash
npm ci && npm run dev
npm run build && npm run preview
```
Cloud development: `npx firebase emulators:start`.

### 12.3 Docker

```dockerfile
# Pin exact current image versions before release
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
ARG VITE_BACKEND=local
ARG VITE_FIREBASE_API_KEY
ARG VITE_FIREBASE_AUTH_DOMAIN
ARG VITE_FIREBASE_PROJECT_ID
ARG VITE_FIREBASE_APP_ID
RUN npm run build

FROM nginxinc/nginx-unprivileged:alpine
COPY security-headers.conf /etc/nginx/security-headers.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
```

`security-headers.conf` (included in every location, because a location with its own `add_header` drops the server's):

```nginx
add_header X-Content-Type-Options "nosniff" always;
add_header X-Frame-Options "DENY" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;
```

`nginx.conf`:

```nginx
server {
  listen 8080;
  root /usr/share/nginx/html;

  location /assets/ {
    include /etc/nginx/security-headers.conf;
    add_header Cache-Control "public, max-age=31536000, immutable";
    try_files $uri =404;
  }
  location / {
    include /etc/nginx/security-headers.conf;
    add_header Cache-Control "no-cache";
    try_files $uri /index.html;
  }
}
```

`.dockerignore` (essential to prevent baking `.env` credentials or local caches into image layers):

```
.git
.github
node_modules
dist
coverage
.firebase
*.log
.env*
!.env.example
*.pem
service-account*.json
```

Installing as a PWA needs HTTPS (except on localhost), so put a TLS proxy in front.

### 12.4 Cloud hosts
Build: `npm ci && npm run build`. Output: `dist`.

| Host | Deep-link fallback |
|---|---|
| Firebase Hosting (Google) | `rewrites: [{ "source": "**", "destination": "/index.html" }]` |
| Vercel (Hobby is for noncommercial use) | `vercel.json` rewrite to `/index.html` |
| Cloudflare Pages | Automatic when there is no `404.html` |
| AWS Amplify Hosting | 200 rewrite to `/index.html` |
| Azure Static Web Apps | `navigationFallback` in `staticwebapp.config.json` |

Cache `/assets/**` for a year; serve `index.html`, `sw.js` and the manifest with `no-cache`. Check each provider's current free terms. Changing host does not move the database: cloud mode still uses Firebase.

### 12.5 Own Firebase project
Create the project and Firestore (region cannot be changed later), stay on Spark, enable Google sign-in, add your domain to authorized domains, deploy rules and indexes, create `meta/capacity { count: 0, maxSeats: <yours> }`, fill `.env`, build, deploy. Test sign-in inside an installed iPhone PWA early; non-Firebase hosts need extra setup for redirect sign-in.

### 12.6 PWA
Standalone portrait manifest with 192, 512 and maskable icons. Show a "new version" prompt instead of forcing a reload. Reminders: offer a daily `.ics` calendar event at the anchor time.

---

## 13. Milestones, roadmap and proof

```
src/domain/     calendar, progression, streak, stars, monsters, coach + __tests__
src/ports/      TrainingStore.ts
src/adapters/   idbStore.ts, firebaseStore.ts, storeFactory.ts
src/content/    exercises.ts, chapters.json, monsters.json
src/ui/         components, screens, art
```

| Milestone | Build | Proof |
|---|---|---|
| M1 Core | Project setup, domain rules, LocalStore | `npm test` passes the cases below |
| M2 Logging | Onboarding, Home, 3-tap log, undo, export | 3 taps; works in airplane mode after restart |
| M3 Progress | D/W/M/Y charts, ranks, coach, kudos | Totals match logged sets |
| M4 Story | Chapters 1-6, then 7-12, weekly monsters | Chapter 1 unlocks on the first rep |
| M5 Cloud | FirebaseStore, rules, seats, migration | Emulator tests below; reads per open measured |
| M6 Release | Docker, host configs, README, licences | A stranger runs it from the README |

**M1 test cases**

| Case | Expected |
|---|---|
| Goals 20/0, 20 `push_std` | 60 XP, level 2, 2 stars, damage 100 |
| Goals 20/0, 500 `push_std` | 100 XP |
| 1 `push_wall` | 21 XP |
| Goals 50/20, 50 `push_std` + 20 `pull_over` | 200 XP, damage 100 |
| Train Mar 1-2, view Mar 4 | chain 2, DIMMED |
| Same, view Mar 5 | chain 0, UNLIT |
| Train Mar 1, miss 2, rest 3, miss 4, view 5 | chain 0 |
| Goals met 4 days in one week | monster defeated |
| Future-dated day | no effect on chain |

**M5 emulator tests:** cannot read another user; seat over the limit refused; set write without a profile refused; 101st set refused; 201 reps refused on an existing day.

**Releases:** R1 = M1-M2 (logging is easy). R2 = M3-M4 (training is fun). R3 = M5-M6 (public).

## 14. Backlog

| # | Story | Done when |
|---|---|---|
| 1 | Try with no account | No network or credentials needed |
| 2 | Get reachable goals | Set from the 5.1 table |
| 3 | Log by picture | 3 taps |
| 4 | Log offline | Survives restart and syncs |
| 5 | Fix mistakes | Day and year data both corrected |
| 6 | See day, week, month, year | Totals are exact |
| 7 | Miss a day without losing all | Chain tests pass |
| 8 | Earn XP, stars, ranks, kudos | Section 7 tests pass |
| 9 | Unlock story and monsters | Plays once, can replay |
| 10 | Own my data | Export, import, delete work |
| 11 | Sync after being a guest | No set lost or doubled |
| 12 | Self-host | Guides checked on a clean machine |

## 15. Release checklist
- [ ] No billing account linked
- [ ] Rules tested and deployed; `meta/capacity` created
- [ ] No Firebase code in the local build
- [ ] Offline logging tested on a real iPhone and Android
- [ ] Privacy notice and account deletion
- [ ] All art and text original; `CREDITS.md` complete
- [ ] No secrets in git history
- [ ] 5 real people finish onboarding without help
