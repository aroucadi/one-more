# ONE MORE: Product and Build Spec (v1)

*A manga-style push-up and pull-up PWA where small, repeated effort becomes a superpower. Public source, free for noncommercial use, self-hostable.*

Written from a product owner's view, using Roman Pichler's tools (Product Vision Board, personas, goal-oriented roadmap, ready backlog). "ONE MORE" is a working name.

**Originality rule:** the app takes the *theme* of an anime hero forged by discipline (see section 3A). The hero, monsters, art and words are all original. Do not use characters, names, costumes, logos or quotes from One Punch Man or any other series.

---

## 0. Instructions for the AI coding assistant

1. Read this whole file before writing code.
2. Build one milestone at a time (section 13). Stop after each and show it working.
3. **Hard constraint:** the app must run fully in `local` mode with no cloud account, and in `firebase` mode on the free Spark plan. No Cloud Functions, Cloud Run, Cloud Storage, phone auth or paid APIs. All data access goes through the store interface in 9.0.
4. Offline first. Logging a set must work with no network.
5. Visual first. No screen needs a paragraph to be understood.
6. Put game logic in pure TypeScript functions with unit tests. No Firebase imports there.

---

## 1. Product Vision Board

| Block | Content |
|---|---|
| **Vision** | Anyone can become strong through small daily discipline. |
| **Target group** | Beginners and casual bodyweight trainees who start and then quit. |
| **Needs** | Log in seconds. See progress. Feel rewarded for showing up. Restart without shame. |
| **Product** | Installable PWA: visual logging, automatic timestamps, charts, a story that advances as you train. |
| **Goals** | A lasting habit for users. A $0 hosted version with a fixed seat limit. A public repo anyone can self-host. |

**North-star metric:** training days per active user per week (target: 3 or more).

**Supporting targets:** first set within 90 seconds of opening; a returning user logs a set in 3 taps or fewer; 25% of new users still active after 30 days. These are starting hypotheses.

**Not in v1:** social feed, leaderboard, video or photo upload, camera rep counting, AI coach, payments.

---

## 2. Personas

**Sam, 29, the restarter.** Has quit three fitness apps. Can do 8 push-ups and 0 pull-ups. Needs tiny goals and no guilt.

**Lina, 22, the collector.** Loves levels and unlocks. Does 30 push-ups and 5 pull-ups. Needs variety and visible mastery.

---

## 3. Habit design (inspired by *Atomic Habits*)

| Principle | In the app |
|---|---|
| Identity | "You are someone who shows up." Days trained is the biggest number. |
| Make it obvious | Habit stacking in onboarding: pick an anchor (after waking, after coffee, after work). |
| Make it attractive | A story panel is always one step away. |
| Make it easy | Two-minute rule: **1 rep counts as showing up.** |
| Make it satisfying | Impact animation, XP bar, stars. |
| Never miss twice | One missed day dims the flame. Two in a row resets the chain. |

**Ethics rules (mandatory)**
- Level, stars, story and lifetime totals **never go down**.
- No shaming text, no sad mascot.
- XP from reps is capped per day, so the game never rewards overtraining.
- Rest days are part of the plan and keep the chain alive.
- Onboarding shows: "Stop if you feel pain. Ask a doctor if unsure." One icon, one line.

---

## 3A. The legend that inspires us

In the manga and anime *One Punch Man*, **Saitama** becomes absurdly strong after three years of a plain daily routine: 100 push-ups, 100 sit-ups, 100 squats and a 10 km run. The joke is that there is no secret. That is our core value: **the secret is showing up.**

| Saitama's premise | Habit idea | In the app | Ren's parallel |
|---|---|---|---|
| He decides to change | Identity comes first | "I am someone who trains" card | The first night, one rep |
| A boring, fixed routine | Make it easy and obvious | Anchor time, 3-tap log | Same bar, same hour |
| Every single day | Never miss twice | Chain rules | "Once is rain. Come." |
| Three years, no shortcuts | Small gains add up | Year view, lifetime counter | Seasons 1 to 3 |
| Strongest of all | You become what you repeat | Star rank and beyond | From Greyhollow to the stars |
| Strength alone feels empty | The reason matters | Kudos, sharing, mentoring | Ren trains the next stranger |

**The compounding idea:** 1% better every day multiplies to about 37 times over a year (1.01^365). Show it as a picture of motivation, **not** as a training promise: bodies do not improve exponentially.

**Legend Path (optional, late game).** A long ladder toward 100 push-ups in a day. Offered only after 60 training days, rises in small steps, keeps rest days and can be paused at any time. A beginner never starts at 100.

**Publishing rule:** this inspiration may be mentioned once in the README with the line "Unofficial. Not affiliated with or endorsed by the creators or publishers of One Punch Man." No character, name, art or logo from it appears in the app, its name, icons or marketing.

---

## 4. Screens and flows

Bottom navigation with 4 icons: **Home, Stats, Story, Me.**

### 4.1 Onboarding (6 swipe cards, under 90 seconds)

| # | Visual | User action |
|---|---|---|
| 1 | Ren, tired, on a dark rooftop. "Start with one." | Tap |
| 2 | Google button and "Play on this phone" button | Cloud account (takes a seat) or local guest |
| 3 | Push-up poses | Pick level: 0-5, 6-15, 16-30, 30+ |
| 4 | Pull-up poses | Pick level: none yet, 1-3, 4-10, 10+ |
| 5 | Sun, coffee, briefcase, moon icons; week strip | Pick anchor and rest days (default 2, max 3) |
| 6 | "Do 1 now" with a giant button | Log the first set, unlock Chapter 1 |

**Starting daily goals**

| Push answer | Goal | Pull answer | Goal |
|---|---|---|---|
| 0-5 | 5 | none yet | 3 (rows or negatives) |
| 6-15 | 15 | 1-3 | 3 |
| 16-30 | 30 | 4-10 | 10 |
| 30+ | 50 | 10+ | 20 |

The user can change goals in **Me**, including setting pull to 0 (no bar). Show the "Add to Home Screen" hint **after** the first set, with separate iOS and Android pictures.

### 4.2 Home

```
+-------------------------------+
|  Lv 7  [#######---]   flame12 |
|                               |
|        ( Ren avatar )         |
|   outer ring = push 18/30     |
|   inner ring = pull  4/10     |
|                               |
|  [ PUSH ]          [ PULL ]   |
|   huge              huge      |
|                               |
|  today: (o)10  (^)4  (o)8     |
+-------------------------------+
```

### 4.3 Log a set (3 taps)

1. Tap **PUSH** or **PULL**.
2. Tap a picture tile. The last used variant is first and highlighted.
3. Set reps with a big dial or the `+1 +5 +10` chips (prefilled with last reps), then hit **GO**.

Then: impact burst, rings fill, `+XP` floats up, vibration where supported. An **Undo** bar stays for 6 seconds. Time is recorded automatically. Any set can be deleted later from today's strip.

### 4.4 Stats

Toggle: **D / W / M / Y**. Push is orange, pull is teal, and each has its own icon.

| View | Chart |
|---|---|
| Day | Sets on a 24-hour timeline, plus total |
| Week | 7 stacked bars with goal line |
| Month | Calendar heatmap with 0-3 stars per day |
| Year | 12 monthly bars, lifetime counters, days shown up |

Also: variant donut, best day, comparison with your own previous period.

### 4.5 Story

A vertical path of chapters. Locked ones are silhouettes with "3 days to go". Unlocked ones replay as comic panels. A monster card album sits below.

### 4.6 Me

Goals, rest days, anchor, sound and motion toggles, link Google account, export my data (JSON), delete account.

---

## 5. Exercise catalogue (static file in the app, not in the database)

**Grips:** overhand = pull-up (palms away). Underhand = chin-up (palms toward you). **Neutral** = palms facing each other (this is the third type).

Tier sets XP: push XP per rep = tier. Pull XP per rep = tier x 2.

| ID | Name | Tier | Visual cue |
|---|---|---|---|
| `push_incline` | Incline | 1 | Hands on a bench |
| `push_knee` | Knee | 1 | Knees on floor |
| `push_std` | Normal | 2 | Hands under shoulders |
| `push_wide` | Wide | 2 | Hands far apart |
| `push_close` | Close | 2 | Hands near, elbows in |
| `push_diamond` | Diamond | 3 | Thumbs and index fingers form a diamond |
| `push_decline` | Decline | 3 | Feet on a bench |
| `push_pike` | Pike | 3 | Hips high, inverted V |
| `push_archer` | Archer | 3 | One arm straight out |
| `push_clap` | Clap | 3 | Hands leave floor |
| `pull_row` | Australian row | 1 | Body angled under a low bar |
| `pull_band` | Band assisted | 1 | Band under knee |
| `pull_negative` | Negative (slow lower) | 1 | Down arrow |
| `pull_over` | Pull-up | 2 | Palms away |
| `pull_under` | Chin-up | 2 | Palms toward |
| `pull_neutral` | Neutral | 2 | Palms face each other |
| `pull_close` | Close grip | 2 | Hands together |
| `pull_wide` | Wide | 3 | Hands far apart |
| `pull_commando` | Commando | 3 | Body sideways to bar |
| `pull_lsit` | L-sit | 3 | Legs forward |
| `pull_archer` | Archer | 3 | Pull toward one hand |

**Art direction:** original SVG only. Each tile has a side-view pose plus a small top-view **hand placement** diagram. Hand position is what tells variants apart.

---

## 6. Gamification

### 6.1 XP and levels

```
repXP(day)  = sum(reps x weight)
goalXP(day) = goalPush x 2 + goalPull x 4
dayXP       = min(repXP, 2 x goalXP) + (any rep ? 20 : 0)
totalXP     = sum of dayXP
level       = floor( sqrt(totalXP / 50) ) + 1
```

Example: 20 normal push-ups a day gives 60 XP. That is level 2 on day one, about level 7 after a month, and about level 21 after a year.

### 6.2 Daily stars

| Stars | Condition |
|---|---|
| 1 | Showed up (at least 1 rep) |
| 2 | Hit both daily goals |
| 3 | Hit goals **and** used 2 or more variants |

### 6.3 Ranks

| Level | Rank | Aura |
|---|---|---|
| 1-4 | Spark | Small white dot |
| 5-9 | Ember | Orange glow |
| 10-14 | Flame | Flames |
| 15-19 | Blaze | Blue fire |
| 20-29 | Comet | Trailing light |
| 30+ | Star | Gold field |

### 6.4 Chain

- A day with at least 1 rep adds 1.
- A planned rest day neither adds nor breaks.
- One missed training day: flame dims, chain kept.
- Two missed training days in a row (rest days skipped over): chain restarts at 0.
- Today is never counted as missed until it is over.

### 6.5 Goal coach

- Hit goal on 5 of the last 7 training days: offer +10% (at least +1).
- Missed goal on 5 of the last 7 training days: offer a smaller goal, framed as "make it easy".
- Never change goals without a tap from the user.

### 6.6 Weekly monster

- HP = 4 x current goalXP. Damage = the week's capped repXP.
- Win: collect the monster card. Lose: it "escapes" and returns later. No penalty.
- Weeks run Monday to Sunday. HP is fixed at the goal in force at the week's first set.

### 6.7 Kudos

- Lifetime reps: 100, 500, 1,000, 2,500, 5,000, 10,000.
- Variant mastery per variant: 50 bronze, 250 silver, 1,000 gold. (Computed from the year documents.)
- Month recap and year recap: full-screen cards ("In March you moved your body 612 times"), drawn on a canvas on the device and shareable.

---

## 7. Story bible

**World:** Greyhollow, a city where excuses grow into monsters.

**Hero:** Ren, an exhausted night-shift parcel sorter. Messy black hair, grey hoodie, teal headband. No gift, no destiny. One night Ren does a single push-up, then decides to do it again tomorrow.

**Mentor:** Auntie Mo, the old park keeper with the rusty pull-up bar. Speaks very little.

**The twist:** the power is never given. Every time you train, Ren trains. Your days are Ren's days.

Chapters unlock by **total days shown up** (not the chain), so progress is never lost.

| Ch | Day | Title | Monster | Panels (short captions) |
|---|---|---|---|---|
| 1 | 1 | The First One | Snooze Slime | "Too tired." / "Just one." / "...That counted." |
| 2 | 3 | Again | Tomorrow Imp | "Do it tomorrow!" / "I am. And today." |
| 3 | 7 | The Rusty Bar | Couch Golem | "Can't even hang." / Mo: "Hang anyway." |
| 4 | 14 | Cold Morning | Rain Wraith | "Nobody would know." / "I would." |
| 5 | 21 | Scroll | Scroll Serpent | "One more video." / "One more rep." |
| 6 | 30 | One Month | Doubt Twin | "Nothing changed." / Mo points at the calendar. |
| 7 | 45 | The Miss | Guilt Hound | "I skipped. It's over." / Mo: "Once is rain. Come." |
| 8 | 66 | Automatic | Friction Knight | Ren is at the bar before thinking. "When did that happen?" |
| 9 | 90 | The Others | Comparison Peacock | "They're stronger." / "Than yesterday's me?" |
| 10 | 150 | Plateau | The Flat King | "Same number. Again." / "Change the grip." |
| 11 | 250 | The Quiet Power | Ego Titan | A truck stalls. Ren pushes it. No speech. |
| 12 | 365 | One More | The Great Someday | Ren meets a tired stranger. "Start with one." |

### 7.1 The road to the strongest

| Season | Unlock (days shown up) | Arc | Ren becomes | Final boss |
|---|---|---|---|---|
| 1. The City | 1-365 | Beat your own excuses | Reliable | The Great Someday |
| 2. The World | 366-730 | Storms, mountains, deserts | Unshakeable | The Endless Winter |
| 3. The Stars | 731-1095 | Meteors, moons, the void | Strongest | The Empty Throne |

**The Season 3 lesson:** Ren can move a moon and feels nothing, until the tired stranger from chapter 12 sends a message: "I did one today." Strength was never the point. Showing up was.

v1 ships Season 1. Seasons 2 and 3 are content files that the community can help write.

### 7.2 Storytelling rhythm

- **After each set:** one impact panel.
- **Daily goal hit:** a one-panel "Ren got stronger too".
- **Weekly monster:** splash page on arrival, finishing-blow page on defeat.
- **Chapter unlock:** title card, 3-4 panels, then "To be continued" with a silhouette of the next monster.
- **Season end:** a collected volume cover showing the user's own numbers.

All story screens can be skipped with one tap.

Each chapter is a JSON object: `{ id, unlockDay, title, monsterId, panels: [{ art, caption }] }`.

---

## 8. Visual design system

| Token | Value |
|---|---|
| Background | `#12131A` |
| Surface | `#1E2030` |
| Text | `#F5F3EE` |
| Push | `#FF7A45` |
| Pull | `#2EC4B6` |
| Reward gold | `#FFC93C` |

- **Manga first:** black ink lines, screentone shading, bold panel borders with white gutters, colour used only for push, pull and rewards.
- **Panels read left to right.** Speech bubbles hold at most 12 words.
- **Impact language:** speed lines, focus lines, a 2-frame screen shake and our own sound words (`DOON!` for push, `HUP!` for pull, `RANK UP!`).
- **Rank-up cutscene:** black screen, one white ink slash, new aura reveals. Under 2 seconds.
- **Ren evolves visibly:** posture, headband, arms and aura change at each rank.
- **Character sheet before code:** Ren (6 ranks, 4 expressions), Auntie Mo, 12 monsters. Draw as original layered SVG.
- **Art rights:** commit only art you drew or have written permission to license. Record the source of every file in `CREDITS.md`, including any AI-generated art and its tool.
- One self-hosted display font (open licence) for numbers and titles; system font for the rest.
- Touch targets at least 56 px. One-thumb use.
- Colour is never the only signal. Every icon button has an accessible label.
- Respect `prefers-reduced-motion`. Sound is off by default.

---

## 9. Architecture

```
PWA (React + service worker), static files on ANY host
   |
   store interface
   |-- LocalStore      IndexedDB on the device (default, no account)
   |-- FirebaseStore   Firebase Auth (Google) + Cloud Firestore + Security Rules
No server code.
```

### 9.0 One app, two backends

```ts
interface Store {
  getProfile(): Promise<Profile | null>;
  saveProfile(p: Profile): Promise<void>;
  logSet(date: string, set: SetEntry): Promise<void>;
  deleteSet(date: string, setId: string): Promise<void>;
  watchDay(date: string, cb: (d: DayDoc | null) => void): () => void;
  watchYear(year: string, cb: (y: YearDoc | null) => void): () => void;
  exportAll(): Promise<Backup>;
  importAll(b: Backup): Promise<void>;
  deleteAll(): Promise<void>;
}
```

- `VITE_BACKEND=local` (default): `npm install && npm run dev` works with zero setup.
- `VITE_BACKEND=firebase`: cloud sync, with guest mode still available through LocalStore.
- When a guest signs in, merge by set ID and rebuild year summaries, so nothing is counted twice.
- Load the Firebase SDK only when needed, to keep the local build small.
- In local mode, call `navigator.storage.persist()` and remind users to export a backup, since browsers can clear stored data.
- Other backends (Supabase, a REST API) can be community adapters.

**Stack:** Vite, React, TypeScript, `vite-plugin-pwa` (Workbox), Firebase modular SDK, hand-made SVG charts, CSS animations, Vitest.

### 9.1 Why this stays free

Free limits as published when checked (December 2026). Check the [Firebase pricing page](https://firebase.google.com/pricing) before launch.

| Resource | Free limit |
|---|---|
| Firestore reads | 50,000 per day |
| Firestore writes | 20,000 per day |
| Firestore deletes | 20,000 per day |
| Firestore storage | 1 GiB total |
| Firestore outbound | 10 GiB per month |
| Hosting storage | 10 GB |
| Hosting transfer | 360 MB per day |
| Auth (Google, email, anonymous) | 50,000 monthly active users |

Daily Firestore quotas reset around midnight Pacific time. Only **one database per project** gets the free quota.

**Capacity estimate** (assumes 10 sets per user per day)

- Writes: 2 per set, so about 10,000 sets, or **about 1,000 daily users**.
- Reads: about 3 to 10 per app open, so writes run out first.
- Storage: roughly 0.5 MB per very active user per year, so about 2,000 user-years.
- Hosting: with a 350 KB first load, about 1,000 new installs per day. Repeat visits come from the cache.

**On Spark you cannot be billed.** A product stops when its quota is used up. The app keeps a local queue and shows a small "will sync later" cloud icon. Test this behaviour before launch.

**If you outgrow it:** move to Blaze (same free quotas, then pay per use). In the Iowa region, extra reads are about $0.03 and extra writes about $0.09 per 100,000. Example: 5,000 daily users x 20 writes = 100,000 writes, 80,000 over free, about $0.07 per day or roughly $2 per month. Set budget alerts; an alert warns you but does not stop spending.

### 9.2 Data model

```
users/{uid}                  profile (rarely written)
  nickname, createdAt, startDate, anchor, lastVariant{push,pull}
  goals: { push, pull }
  restDaysHistory: [{ from: "2026-12-12", days: [0,3] }]
  seenChapters[]

users/{uid}/days/{YYYY-MM-DD}     detail, one document per training day
  push: 38, pull: 6, updatedAt
  sets: { <setId>: { ex:"push_diamond", reps:8, at:Timestamp, tz:60 } }

users/{uid}/years/{YYYY}          summary, one document per year
  updatedAt
  d: { "1212": { p:38, u:6, x:112, gp:30, gu:10,
                 e: { push_diamond:8, push_std:30, pull_over:6 } } }
```

**Key idea:** every chart from week to year, plus XP, level, chain, stars, variant mastery and monsters, comes from **one year document** (two at a year boundary). Lifetime totals need one read per year of history. Do not store derived values that can be recalculated.

The date key is the **device's local date**. Store the timezone offset in minutes with each set.

### 9.3 Logging a set

```ts
const batch = writeBatch(db);

batch.set(doc(db, "users", uid, "days", date), {
  sets: { [setId]: { ex, reps, at: Timestamp.now(), tz } },
  push: increment(pushReps),
  pull: increment(pullReps),
  updatedAt: serverTimestamp(),
}, { merge: true });

batch.set(doc(db, "users", uid, "years", year), {
  d: { [mmdd]: {
    p: increment(pushReps), u: increment(pullReps),
    x: increment(reps * weight), gp, gu,
    e: { [ex]: increment(reps) },
  } },
  updatedAt: serverTimestamp(),
}, { merge: true });

// Do NOT await: offline, this resolves only after the server replies.
void batch.commit().catch(reportError);
```

Undo uses the same batch with `deleteField()` on the set and negative increments. Disable the button after one tap so a set cannot be undone twice.

Enable offline storage with `initializeFirestore(app, { localCache: persistentLocalCache({ tabManager: persistentMultipleTabManager() }) })`.

### 9.4 Security Rules (includes the seat limit)

Create the document `meta/capacity` by hand: `{ count: 0, max: 1000 }`.

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function cap() {
      return /databases/$(database)/documents/meta/capacity;
    }
    function profile(uid) {
      return /databases/$(database)/documents/users/$(uid);
    }

    match /meta/capacity {
      allow get: if request.auth != null;
      allow update: if request.auth != null
        && request.resource.data.keys().hasOnly(['count','max'])
        && request.resource.data.max == resource.data.max
        && request.resource.data.count == resource.data.count + 1
        && request.resource.data.count <= resource.data.max
        && !exists(profile(request.auth.uid))
        && existsAfter(profile(request.auth.uid));
    }

    match /users/{uid} {
      function owner() {
        return request.auth != null && request.auth.uid == uid;
      }
      allow read, update, delete: if owner();
      allow create: if owner()
        && getAfter(cap()).data.count == get(cap()).data.count + 1;

      match /days/{day} {
        allow read, delete: if owner();
        allow create, update: if owner()
          && existsAfter(profile(uid))
          && request.resource.data.keys()
             .hasOnly(['push','pull','sets','updatedAt'])
          && request.resource.data.sets.size() <= 100;
      }
      match /years/{year} {
        allow read, delete: if owner();
        allow create, update: if owner()
          && existsAfter(profile(uid))
          && request.resource.data.keys().hasOnly(['d','updatedAt'])
          && request.resource.data.d.size() <= 366;
      }
    }
  }
}
```

Registration is one batch: create the profile **and** increment `count`. Test the full and not-full cases in the emulator.

Reps are limited to 1-200 per set in the app. A user can only cheat their own data, which is acceptable with no leaderboard. Before adding any leaderboard, redesign validation.

Turn on **App Check** to reduce abuse of your quota. Check the current free limits of its web provider first.

### 9.5 Index exemptions (saves storage)

`firestore.indexes.json`:

```json
{
  "indexes": [],
  "fieldOverrides": [
    { "collectionGroup": "days",  "fieldPath": "sets", "indexes": [] },
    { "collectionGroup": "years", "fieldPath": "d",    "indexes": [] }
  ]
}
```

### 9.6 Hosting

`firebase.json`:

```json
{
  "firestore": { "rules": "firestore.rules", "indexes": "firestore.indexes.json" },
  "hosting": {
    "public": "dist",
    "rewrites": [{ "source": "**", "destination": "/index.html" }],
    "headers": [
      { "source": "/assets/**",
        "headers": [{ "key": "Cache-Control", "value": "public,max-age=31536000,immutable" }] },
      { "source": "/@(index.html|sw.js|manifest.webmanifest)",
        "headers": [{ "key": "Cache-Control", "value": "no-cache" }] }
    ]
  }
}
```

### 9.7 PWA

- Manifest: `display: standalone`, portrait, icons 192 and 512 plus maskable.
- Precache the app shell, catalogue icons and Chapter 1. Cache other chapter art when first seen.
- "New version" toast instead of a forced reload.
- **Reminders:** a server is needed to schedule push messages, so v1 has none. Offer an "Add to my calendar" button that creates a daily `.ics` event at the anchor time.

### 9.8 Known traps

- Google sign-in on iOS and Safari: test inside the installed app early. Follow Firebase's redirect best practices and keep the auth domain on your hosting domain.
- Guest data is lost if browser storage is cleared. After day 3, suggest a cloud account or an export.
- Account deletion must remove `days`, `years`, then the profile, then the auth user. It may require a fresh sign-in.
- Pick the Firestore region near your users. It cannot be changed later.
- Charts must treat missing days as zero.

---

## 10. Code structure

```
src/
  app/          routes, layout, theme
  features/     onboarding, home, log, stats, story, me
  game/         xp.ts, chain.ts, stars.ts, monsters.ts, coach.ts  (pure + tests)
  data/         store.ts, localStore.ts, firebaseStore.ts  (only place that touches storage)
  content/      exercises.ts, chapters.json, monsters.json
  art/          SVG components
```

---

## 11. Goal-oriented roadmap

| Release | Goal | Main features | Success measure |
|---|---|---|---|
| R1 (weeks 1-2) | Logging is effortless | Local store, cloud sync, seat limit, onboarding, log, today view | 3 taps; 10 testers log on 3+ days |
| R2 (week 3) | Progress is visible | D/W/M/Y charts, chain, stars | Testers check Stats weekly |
| R3 (week 4) | Training is fun | XP, ranks, 6 chapters, monsters | 3+ training days per week |
| R4 (month 2) | People stay | Chapters 7-12, recaps, goal coach | 25% day-30 retention |
| R5 (month 2) | Others can run and improve it | Public repo, licences, self-host guides, Docker | A stranger runs it from the README |

---

## 12. Product backlog (in priority order)

| # | User story | Done when |
|---|---|---|
| 1 | As Sam, I try the app without an account. | Local mode works and can later move to the cloud with no data loss. |
| 2 | As Sam, I get goals I can reach. | Onboarding sets goals from the table in 4.1. |
| 3 | As a user, I log a set by pictures. | 3 taps; timestamp saved; rings update instantly. |
| 4 | As a user, I log with no network. | Airplane mode works, survives restart, syncs once. |
| 5 | As a user, I fix mistakes. | Undo and delete correct both documents. |
| 6 | As a user, I see today, week, month, year. | Totals match the logged sets exactly. |
| 7 | As Sam, I miss a day without losing everything. | Chain rules in 6.4 pass unit tests. |
| 8 | As Lina, I earn XP, levels, stars. | Formulas in section 6 pass unit tests. |
| 9 | As a user, I unlock story chapters. | Each unlock plays once and can be replayed. |
| 10 | As a user, I fight a weekly monster. | HP bar updates on each set. |
| 11 | As a user, I install the app. | Installs on Android and iOS; opens offline. |
| 12 | As a user, I own my data. | Export and delete both work. |
| 13 | As the owner, I cap my cost. | Seat 1,001 is refused and offered local mode. |
| 14 | As a developer, I run it in 2 commands. | Fresh clone starts with no config. |
| 15 | As a self-hoster, I deploy where I like. | Guides in section 17 verified on each host. |
| 16 | As the owner, I publish safely. | Licences present; no secrets in git history. |

---

## 13. Build milestones and prompts

**M1. Skeleton**
> Create a Vite + React + TypeScript PWA using the structure in section 10 and the manga style in section 8. Four tabs with placeholders. Implement the store interface (9.0) with LocalStore.

**M2. Auth and onboarding**
> Implement FirebaseStore, sections 4.1 and 9.4, using the emulators. Test that a user cannot read another user's data and that the seat limit holds.

**M3. Logging**
> Implement sections 4.2, 4.3, 5, 9.2 and 9.3 with offline persistence and undo.

**M4. Game engine**
> Implement section 6 as pure functions in `src/game` with Vitest tests, including year boundary, timezone change, rest days and two missed days.

**M5. Stats**
> Implement section 4.4 with custom SVG charts reading only year and day documents.

**M6. Story**
> Implement sections 4.5 and 7 with original placeholder SVG art.

**M7. Ship**
> Implement sections 9.5 to 9.8. Run Lighthouse, check initial JavaScript is under 350 KB gzipped, then `firebase deploy` on the Spark plan.

**M8. Open the repo**
> Add the files in section 16 and the hosting configs in section 17. Scan git history for secrets. Test the README on a clean machine.

---

## 14. Release checklist

- [ ] No billing account linked to the project
- [ ] Rules deployed and tested
- [ ] Offline logging tested on a real iPhone and Android phone
- [ ] Reads and writes per session measured in the Firebase console
- [ ] Short privacy notice and working account deletion
- [ ] All art, names and text are original
- [ ] `meta/capacity` created with the right `max`
- [ ] LICENSE, LICENSE-ASSETS, CREDITS and README in place
- [ ] No `.env` file or service account key in git
- [ ] 5 real people tried onboarding without any explanation from you

---

## 15. Our hosted version: free, with limits

Runs on Firebase Hosting, Auth and Firestore (Google Cloud) on the **Spark plan with no billing account**, so it cannot send you a bill.

| Limit | Value | Enforced by |
|---|---|---|
| Cloud accounts | 1,000 seats | Security Rules (9.4) |
| Sets per user per day | 100 | Rules and app |
| Reps per set | 200 | App |
| Guests (local mode) | No seat limit; only hosting traffic | Nothing needed |

- **Seats full:** show Ren holding a "Dojo full" sign, with "Play on this phone" and a self-host link.
- **Daily quota used up:** the service pauses cloud sync until the reset. Say so with a small icon.
- **Freeing seats:** deleting an account does not lower the counter. Recount by hand in the console now and then.
- **Fair limits, not guarantees:** someone determined can still waste quota. The result is a pause, not a charge.
- Raise `max` only after checking real reads and writes for two weeks.

---

## 16. Public repository and licence

**Wording matters.** A licence that bans commercial use is **not "open source"** under the Open Source Initiative's definition. Call the project **"source-available, free for noncommercial use"**.

| Part | Licence |
|---|---|
| Code | [PolyForm Noncommercial 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0) |
| Art, story, sounds | CC BY-NC-SA 4.0 |
| Fonts and libraries | Their own licences |
| Name and logo | Reserved. Forks use their own name. |

- PolyForm lets people use, change and share the code for noncommercial purposes. It also treats use by charities, schools, public bodies and government institutions as permitted, however they are funded. If that is too open, ask a lawyer for other terms.
- As the copyright holder of your own code you can still license it commercially. For **other people's contributions** you need a contributor agreement that grants you that right.
- Check that every dependency's licence is compatible. This is not legal advice.

**Repo files**

```
README.md            what it is, screenshots, quick start, licence summary
LICENSE              PolyForm Noncommercial, with a "Required Notice:" copyright line
LICENSE-ASSETS       CC BY-NC-SA 4.0
CREDITS.md           source of every art, sound and font file
CONTRIBUTING.md      setup, style, contributor terms
SECURITY.md          how to report a problem privately
CODE_OF_CONDUCT.md
.env.example         variable names only, no values
.github/workflows/   test and build on every pull request
```

The Firebase web config is visible in any built app and is not a password; Security Rules protect the data. Still keep your own values out of the repo, and **never** commit service account keys.

---

## 17. Self-hosting guide (goes into the README)

### 17.1 Choose a mode

| Mode | Needs | Sync across devices |
|---|---|---|
| `local` | Any static host | No (export/import) |
| `firebase` | Any static host + your own Firebase project | Yes |

Moving the files to AWS or Azure does **not** move the database: in `firebase` mode, data still lives in Google's Firebase.

`.env`:

```
VITE_BACKEND=local
VITE_FIREBASE_API_KEY=
VITE_FIREBASE_AUTH_DOMAIN=
VITE_FIREBASE_PROJECT_ID=
VITE_FIREBASE_APP_ID=
```

Values are baked in at build time, so rebuild after any change.

### 17.2 On your own computer

```bash
git clone <repo-url> && cd one-more
npm ci
npm run dev                          # local mode
npm run build && npm run preview     # production check
```

To develop cloud features offline: `npx firebase emulators:start`. Emulators are for development, not production.

### 17.3 Docker (any server or VPS)

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
```

`nginx.conf`:

```
server {
  listen 80;
  root /usr/share/nginx/html;
  location /assets/ { add_header Cache-Control "public,max-age=31536000,immutable"; }
  location / { add_header Cache-Control "no-cache"; try_files $uri /index.html; }
}
```

A PWA needs **HTTPS** to install and work offline (`localhost` is the exception). Put a TLS proxy such as Caddy or Traefik in front.

### 17.4 Cloud hosts

All use build command `npm ci && npm run build` and output folder `dist`.

| Host | Deep-link fallback | Note |
|---|---|---|
| Google (Firebase Hosting) | `rewrites` in `firebase.json` (9.6) | `firebase deploy` |
| Vercel | `vercel.json` rewrite to `/index.html` | [Hobby plan is for noncommercial, personal use](https://vercel.com/docs/limits/fair-use-guidelines) |
| Cloudflare Pages | Automatic when there is no `404.html` | Cache rules in `public/_headers` |
| AWS Amplify Hosting | 200 rewrite to `/index.html` | S3 + CloudFront also works. Check current pricing. |
| Azure Static Web Apps | `navigationFallback` in `staticwebapp.config.json` | Has a free plan |

Free plans change, so check each provider's current terms.

### 17.5 Your own Firebase project (for cloud mode)

1. Create a project and a Firestore database. Stay on Spark.
2. Enable Google sign-in.
3. Add your site's domain under Authentication > Settings > Authorized domains.
4. `firebase deploy --only firestore` to publish rules and indexes.
5. Create `meta/capacity` with your own `max`.
6. Fill `.env`, build, deploy.

On hosts other than Firebase, test Google sign-in on iPhone. Popup sign-in is the simplest start; redirect sign-in needs the extra setup in Firebase's redirect best practices.
