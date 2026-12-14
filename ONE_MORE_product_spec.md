# ONE MORE: Product and Build Specification v1.3

*A manga-style push-up and pull-up app, built with Flutter, where small, repeated effort becomes a superpower. Source-available, free for noncommercial use, self-hostable.*

**Status:** GO for M1. Nothing is verified until the tests in section 13 pass.  
**This file is the single source of truth** and replaces v1.1 and the v1.2 blueprint. Earlier specs, summaries and audits are history. Do not copy their code or version pins without checking it against this file.

### At a glance
- Log push-ups and pull-ups in 3 taps, by picture.
- Runs with no account (data on the device). Optional Google sign-in for cloud sync.
- One Flutter codebase: iOS, Android and web with cloud sync; desktop in local mode only.
- Hosted version: Firebase free (Spark) plan, up to 1,000 cloud seats.
- Pure Dart game logic behind one storage interface.
- Build order: logic, local app, charts and story, cloud, packaging.

---

## 0. Instructions for the AI coding assistant

1. Read the whole file before writing code.
2. Build one milestone at a time (section 13). Stop, run the proof commands and show the result.
3. All storage goes through `TrainingStore`. `packages/domain/` is a pure Dart package: its `pubspec.yaml` has no Flutter, Drift or Firebase dependency.
4. No Cloud Functions, Cloud Run, Cloud Storage, phone auth or paid APIs.
5. Offline first: logging, undo and viewing work with no network.
6. All XP, reps and day indices are integers.
7. **Progress rule & Undo Invariant:** Time and missed days never lower level, stars, chapters, or lifetime totals. XP, level, stars, and lifetime totals are pure projections over active sets (partitioned by civil day index for daily XP caps), so user-initiated undo or deletion recalculates them cleanly. Story chapters and monster cards latch permanently (as grow-only sets / G-Set CRDTs) once committed after the 6-second undo grace window expires or upon explicit viewing, preventing accidental single-set typos from spoiling story unlocks.
8. Visual first: no screen needs a paragraph to be understood.
9. Use current stable Flutter and packages (Riverpod included). Pin the Flutter version and commit `pubspec.lock`.

---

## 1. Product Vision Board

| Block | Content |
|---|---|
| Vision | Anyone can become strong through small daily discipline. |
| Target group | Beginners and casual bodyweight trainees who start and then quit. |
| Needs | Log in seconds. See progress. Be rewarded for showing up. Restart without shame. |
| Product | Offline-first Flutter app with visual logging, charts, a habit flame and an original manga story. |
| Goals | A lasting habit. A $0 hosted version. A repo anyone can self-host. |

**North star:** training days per active user per week (target 3 or more).  
**Targets to test:** first rep within 90 seconds; a set logged in 3 taps; 25% day-30 retention.  
**Not in v1:** social feed, leaderboard, video upload, camera counting, AI coach, payments, push notifications, Apple Watch.

---

## 1A. Strategic Positioning (April Dunford's *Obviously Awesome* Framework)

Positioning is deliberately defining how ONE MORE is the best at something a specific market cares deeply about. Traditional fitness positioning ("a calisthenics workout tracker") fails because prospects evaluate it against entrenched gym utilities (Strong, Freeletics, Hevy) and abandon it when they miss a workout.

### The 5+1 Core Positioning Components

```
Alternatives -> Unique Attributes -> Value Themes -> Target Market -> Market Category -> Trends
```

| Component | Strategic Definition for ONE MORE |
|---|---|
| **1. Competitive Alternatives** | What customers would use without ONE MORE:<br>1. Heavy calisthenics apps with 45-minute daily expectations (user quits after 4 days from overwhelm).<br>2. Apple Notes / paper spreadsheets (friction too high, abandoned in 1 week).<br>3. Doing nothing / doom-scrolling excuses. |
| **2. Unique Attributes** | What ONE MORE has that alternatives cannot match:<br>• **Two-Minute Rule:** Exactly 1 rep preserves the habit and counts as showing up.<br>• **Never Miss Twice:** 1 miss dims the flame; zero shaming copy; earned progress never drops.<br>• **Mirror Manga Story:** An original 12-chapter manga story where Ren's training directly mirrors your real-world reps.<br>• **Zero-Friction Access:** Fully functional with no account; zero forced sign-up gates. |
| **3. Value Themes & Proof** | Benefits enabled by unique attributes:<br>• **Effortless Restartability:** Missed days never trigger punitive streaks or guilt.<br>• **Immediate Micro-Progress:** Instant screentone impact panel and XP on every set.<br>• **Extreme Low Cognitive Friction:** 3 taps from launch to logged set. |
| **4. Target Market** | **Restarters and Calisthenics Beginners:** Trainees who want upper-body strength (push-ups & pull-ups) but get overwhelmed by complex 60-minute gym routines. |
| **5. Market Category** | **"A Shōnen Manga Habit Engine for Bodyweight Restarters"** (Positioning against habit builders like Habitica/Duolingo and calisthenics apps like Caliverse, but focused strictly on push/pull compounding). |
| **6. Relevant Trends** | • Mainstream explosion of shōnen anime / manga aesthetics (One Punch Man, Solo Leveling).<br>• Behavioral psychology shift from intense burst workouts to atomic daily compounding.<br>• Growing fatigue with ad-bloated fitness subscriptions and mandatory cloud accounts. |

---

## 2. Personas

**Sam, 29, the restarter.** Has quit three fitness apps. 8 push-ups, 0 pull-ups. Needs tiny goals and no guilt.

**Lina, 22, the collector.** Loves levels and unlocks. 30 push-ups, 5 pull-ups. Needs variety and visible mastery.

---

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

---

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

$1.01^{365} \approx 37.8$. Show it as motivation only; bodies do not improve exponentially.

**Legend Path (late game, optional):** a slow ladder toward 100 push-ups in a day, offered after 60 training days, with rest days kept and pause at any time.

**Originality:** all characters, monsters, art and words are original. No name, costume, logo, art or quote from *One Punch Man* appears in the app, its name or its marketing. The README and credits may mention the inspiration once, with: "Unofficial. Not affiliated with, endorsed by, or authorized by the creators or publishers of One Punch Man."

---

## 5. Screens and flows

Four destinations: **Home, Stats, Story, Me.** Bottom bar on phones, side rail on wide screens. One manga theme on every platform, with native back gestures and safe areas.

### 5.1 Onboarding (6 cards, under 90 seconds)

1. Ren, tired, on a dusk rooftop: "Start with one."
2. `Train on this device` (guest, no seat) or sign in (sync, takes a seat): Google, plus Apple on iOS. Desktop shows guest only.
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

The pull goal can be set to 0 (no bar). The push goal is at least 1. On web, after the first set, show how to add the app to the home screen.

### 5.1A Instant HTML5/CSS3 Inked Splash Loader (Web PWA Cold-Start Mitigation)

To prevent the dreaded blank white/black screen while Flutter Web downloads its initial 2 MB Wasm/CanvasKit engine bundle, `web/index.html` embeds a pure CSS-animated manga stencil that displays instantly:

```html
<div id="manga-splash" class="ink-bg">
  <div class="brush-ring"></div>
  <h1 class="screentone-title">ONE MORE</h1>
  <p class="ink-subtitle">Start with one.</p>
</div>
```
When Flutter completes its first frame (`FlutterView.render()`), this DOM splash node is removed smoothly with a 300ms fade-out CSS transition.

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

Feedback: impact panel, rings fill, `+XP`, vibration where supported. **Undo** stays 6 seconds. Any set can be deleted later from the day view. Time is recorded automatically.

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

## 7. Game rules (pure Dart functions)

Input is a list of day summaries: `{ date, reps: { exerciseId: count }, goalPush, goalPull }`, plus rest-day history and today's date. Unknown exercise IDs and negative or non-integer counts are ignored. A day is **trained** if any count is above 0.

### 7.1 Dates
A day is the device's local calendar date `YYYY-MM-DD` at log time. Index it with `DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ 86400000`. Dates after today are ignored for chain, weekly monster and unlocks.

### 7.2 XP and level

```
repXP  = sum(count x W)
goalXP = goalPush x 2 + goalPull x 4
dayXP  = min(repXP, 2 x goalXP) + (trained ? 20 : 0)
level  = floor(sqrt(totalXP / 50)) + 1
```

20 standard push-ups on a 20-rep goal gives 60 XP: level 2 on day one, about 7 after a month, about 21 after a year.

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

A chapter cutscene plays after the 6-second undo window closes. Once shown, its ID is saved in `seenChapters`. Rep milestones are recalculated after any correction.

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
- Original layered SVG or PNG art; charts drawn with `CustomPainter`. Record every asset's source and tool in `CREDITS.md`.
- Bundle all fonts. Touch targets at least 56 logical px, one-thumb use, labelled icons, colour never the only signal.
- Respect the system reduce-motion setting (`MediaQuery.disableAnimations`). Sound off by default.

---

## 10. Architecture

```
Flutter UI (Riverpod) -> TrainingStore -> DriftStore      guest, all platforms (SQLite)
                                       -> FirestoreStore  signed in: iOS, Android, web
UI and stores pass plain day data to packages/domain. No server code.
```

### 10.0 Platforms

| Platform | Guest (Drift) | Cloud sync | Order |
|---|---|---|---|
| Web (PWA) | Yes | Yes | Release first |
| Android | Yes | Yes | Second |
| iOS | Yes | Yes | Third |
| macOS, Windows, Linux | Yes | No in v1 | Build from source |

Desktop stays local because FlutterFire has no Linux plugins and desktop sync adds work with little value for v1.

### 10.1 Interface

```dart
abstract interface class TrainingStore {
  Future<Profile?> getProfile();
  Future<void> saveProfile(Profile profile);
  Future<void> logSet(CivilDate date, SetEntry set);
  Future<void> deleteSet(CivilDate date, SetEntry set);
  Stream<List<SetEntry>> watchDay(CivilDate date);
  Stream<List<DaySummary>> watchYear(int year);
  Future<String> exportBackup();
  Future<void> importBackup(String json);
  Future<void> resetAll();
}
```

**One active store at a time.** Guests use Drift. Signed-in users use Firestore and its own offline cache. There is no two-way sync between them.

### 10.2 Cloud data model

```
users/{uid}                        nickname, createdAt, startDate, anchor,
                                   goals{push,pull}, restHistory[], seenChapters[]
users/{uid}/days/{YYYY-MM-DD}      sets{ <setId>: {ex,reps,at,tz} }, last, updatedAt
users/{uid}/years/{YYYY}           d{ "MMDD": { e{ <ex>: reps }, gp, gu } }, updatedAt
meta/capacity                      count, maxSeats
```

- Drift does not copy this layout: it keeps a `sets` table (`id, date, ex, reps, at, tz`), a `dayGoals` table and a profile, and computes summaries with queries.
- The **day** document is the detail; the **year** document is the summary that drives charts and game rules.
- Never store XP, level, stars or chain: calculate them.
- Sets are keyed by ID, so repeating a set write does not duplicate it. Summary increments are not repeat-safe: import and merge must **rebuild** year documents from day documents.
- App limits: 1-200 reps per set, 100 sets per day.

### 10.3 Writing a set (Firestore)

```dart
final batch = db.batch();
batch.set(dayRef, {
  'sets': {s.id: {'ex': s.ex, 'reps': s.reps, 'at': s.at, 'tz': s.tz}},
  'last': s.id,
  'updatedAt': FieldValue.serverTimestamp(),
}, SetOptions(merge: true));
batch.set(yearRef, {
  'd': {mmdd: {'e': {s.ex: FieldValue.increment(s.reps)}, 'gp': gp, 'gu': gu}},
  'updatedAt': FieldValue.serverTimestamp(),
}, SetOptions(merge: true));
unawaited(batch.commit().catchError(reportError)); // offline, it completes only after sync
```

Delete uses `FieldValue.delete()`, sets `last` to the deleted ID and applies a negative increment. Disable the button after one tap. Two offline devices deleting the same set can double-subtract, so offer "rebuild my stats" in Me.

### 10.4 DriftStore
- Native: SQLite file in WAL mode. Version the schema and test migrations.
- Web: ship `sqlite3.wasm` and `drift_worker.js`. Accept the IndexedDB-backed mode. Do **not** add COOP/COEP headers without testing Google popup sign-in.
- Test two open tabs. Request persistent browser storage and keep export easy.

### 10.5 FirestoreStore
- Initialize Firebase only when `BACKEND=firebase`. A local build needs no Firebase config and makes no Firebase requests.
- Enable the persistent cache (on web it must be switched on, with multi-tab support).
- Listen to single documents: profile, the open day, the needed years. **Never query all days on app start.**

**Guest to cloud, once:** create the profile; create each missing day document in one write; add sets one by one to existing days; rebuild year documents; wait for server confirmation before marking local data as migrated. Before sign-out, wait for pending writes, then clear the cloud cache.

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

### 10.7 Future Seam Ports (Watch & Store Monetization Abstraction)

To ensure future platform expansions never contaminate `packages/domain/` or force UI rewrites:

1. **Apple Watch Wrist Logger Bridge:**
   The Riverpod state layer connects to an eventual native watchOS companion via Flutter's `MethodChannel('one_more_watch_channel')`:
   ```dart
   abstract interface class WatchBridgePort {
     Stream<RawWristSet> watchWristLogs();
     Future<void> syncComplicationData({required int dayPush, required int dayPull});
   }
   ```
2. **Mobile Store Ad Abstraction:**
   An abstract `AdProvider` interface resides in `lib/ports/ad_provider.dart` with a `NoOpAdProvider` used for Web, Desktop, and v1 builds, leaving clean drop-in seams for Google Mobile Ads if mobile store distribution occurs later.

---

## 11. Hosted version, cost and limits

Spark plan with **no billing account**: it cannot send a bill. Services pause when a quota runs out.

| Free limit (checked December 2026) | Amount |
|---|---|
| Firestore reads / writes / deletes per day | 50,000 / 20,000 / 20,000 |
| Firestore storage | 1 GiB |
| Hosting transfer per day | 360 MB |
| Auth monthly active users | 50,000 |

- A set is 2 writes: about 10,000 sets a day, or 1,000 people logging 10 sets. Profile and deletion writes also count.
- Seats limit **registrations**, not load. Start with `maxSeats: 300`, watch for two weeks, then raise toward 1,000.
- **Web weight:** Flutter web is a few MB on first load. At about 2 MB compressed, 360 MB covers roughly 180 new web visitors a day. Android and iOS installs do not use Hosting.
- **Releases:** every web release is downloaded again by returning users. Release rarely and watch the transfer graph.
- Seats full: Ren holds a "Dojo full" sign with "Train on this device" and a self-host link.
- Quota used up: show "will sync later". Test this behaviour.
- Deleting an account does not free a seat; recount by hand.
- Account deletion removes days, years, profile, then the sign-in (may need a fresh login).
- Target: first web load under 3 MB compressed. Measure it in M1.
- Store fees are extra: Apple $99 a year, Google Play $25 once.

---

## 12. Repository and self-hosting

### 12.1 Licence and files
- Code: PolyForm Noncommercial 1.0.0. Art and story: CC BY-NC-SA 4.0. Name and logo reserved.
- Call it **source-available**, not "open source". PolyForm also permits charities, schools and government bodies. Contributions need terms if you ever want to license them commercially.
- Never commit `env.json`, `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, keystores or `key.properties`.
- Files: `README`, `LICENSE`, `LICENSE-ASSETS`, `CREDITS`, `CONTRIBUTING`, `SECURITY`, `CODE_OF_CONDUCT`, `env.example.json`, `.gitignore`, `.dockerignore`, CI workflow.
- The README says "in development" until the commands it lists work.
- Never commit service account keys.

`env.example.json`:

```json
{
  "BACKEND": "local",
  "FIREBASE_API_KEY": "",
  "FIREBASE_AUTH_DOMAIN": "",
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_SENDER_ID": ""
}
```

Build `FirebaseOptions` from these values with `String.fromEnvironment`. Android and iOS need their own app IDs.

### 12.2 Local

```bash
flutter pub get
flutter run -d chrome          # or an Android, iOS or desktop device
flutter build web --release --no-web-resources-cdn --dart-define-from-file=env.json
npx workbox-cli generateSW workbox-config.js
```

### 12.3 Service worker (required)
Flutter no longer generates one, so without this the web app does not work offline.

```js
// workbox-config.js
module.exports = {
  globDirectory: 'build/web',
  globPatterns: ['**/*.{html,js,mjs,json,wasm,bin,frag,png,svg,ttf,otf}'],
  globIgnores: ['canvaskit/**'],
  maximumFileSizeToCacheInBytes: 10 * 1024 * 1024,
  swDest: 'build/web/sw.js',
  navigateFallback: '/index.html',
  clientsClaim: true,
  runtimeCaching: [
    { urlPattern: /\/canvaskit\//, handler: 'CacheFirst',
      options: { cacheName: 'engine-FLUTTER_VERSION' } },
    { urlPattern: /^https:\/\/www\.gstatic\.com\/firebasejs\//, handler: 'CacheFirst',
      options: { cacheName: 'firebase-sdk' } },
  ],
};
```

Register `sw.js` in `web/index.html`. Replace `FLUTTER_VERSION` at build time. The engine has several variants, so cache the one the browser uses, not all. Because it can load before the worker is active, the page must fetch it again once the worker is ready. **Proof:** install, go offline at once, reopen. Show a "new version" prompt on updates.

### 12.4 Docker

```dockerfile
FROM debian:stable-slim AS build
RUN apt-get update && apt-get install -y curl git unzip xz-utils ca-certificates nodejs npm
ARG FLUTTER_VERSION=stable
RUN git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:$PATH"
WORKDIR /app
COPY . .
RUN test -f env.json || cp env.example.json env.json
RUN flutter pub get \
 && flutter build web --release --no-web-resources-cdn --dart-define-from-file=env.json \
 && sed -i "s/FLUTTER_VERSION/$FLUTTER_VERSION/" workbox-config.js \
 && npx --yes workbox-cli generateSW workbox-config.js

FROM nginxinc/nginx-unprivileged:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
```

Flutter web file names are not content-hashed, so **never mark them immutable**:

```nginx
server {
  listen 8080;
  root /usr/share/nginx/html;
  location / {
    add_header Cache-Control "no-cache" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    try_files $uri /index.html;
  }
}
```

`.dockerignore`: `.git`, `build`, `.dart_tool`, `*.jks`, `key.properties`, `service-account*.json`, `.firebase`. A PWA needs HTTPS (except on localhost).

### 12.5 Cloud hosts
Build as above, locally or in CI, and upload `build/web`. A host's own builder needs Flutter installed in its build step.

| Host | Deep-link fallback |
|---|---|
| Firebase Hosting (Google) | `rewrites` to `/index.html` |
| Vercel (Hobby is for noncommercial use) | `vercel.json` rewrite |
| Cloudflare Pages | Automatic when there is no `404.html` |
| AWS Amplify Hosting | 200 rewrite to `/index.html` |
| Azure Static Web Apps | `navigationFallback` |

Use `Cache-Control: no-cache` on app files. Changing host does not move the database: cloud mode still uses Firebase.

### 12.6 Own Firebase project
Create the project and Firestore (region cannot be changed later), stay on Spark, enable sign-in providers, add your web domain to authorized domains, register each platform app, deploy rules and indexes, create `meta/capacity { count: 0, maxSeats: <yours> }`, fill `env.json`, build.

### 12.7 Store rules
- iOS: offer Sign in with Apple beside Google, and account deletion inside the app.
- Android: a new personal Play account needs 12 testers for 14 days before public release. Start recruiting at M3.
- Both: privacy policy, data declarations, and a guest mode reviewers can use.
- Reminders: a daily calendar event at the anchor time.

---

## 13. Milestones, roadmap and proof

```
packages/domain/   calendar, progression, streak, stars, monsters, coach + test/
lib/ports/         training_store.dart
lib/adapters/      drift_store.dart, firestore_store.dart, store_factory.dart
lib/content/       exercises.dart, chapters.json, monsters.json
lib/ui/            screens, widgets, theme
assets/            art, fonts, sounds
web/  android/  ios/  macos/  windows/  linux/
```

| Milestone | Build | Proof |
|---|---|---|
| M1 Core and risk check | Domain package, DriftStore, empty web PWA | `dart test` passes; web load size measured; opens offline on a real iPhone |
| M2 Logging | Onboarding, Home, 3-tap log, undo, export | 3 taps; airplane mode survives restart on Android, iPhone, web |
| M3 Progress | D/W/M/Y charts, ranks, coach, kudos | Totals match logged sets |
| M4 Story | Chapters 1-6, then 7-12, weekly monsters | Chapter 1 unlocks on the first rep |
| M5 Cloud | FirestoreStore, rules, seats, sign-in, migration | Emulator tests below; reads per open measured |
| M6 Release | Web, then Android, then iOS; Docker; docs | A stranger runs it from the README |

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

**Releases:** R1 = M1-M2 (private web and Android testing). R2 = M3-M4 (training is fun). R3 = M5-M6 (public).

---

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
| 13 | Use it on my phone or in a browser | Same results on iOS, Android and web |

---

## 15. Release checklist

- [ ] No billing account linked
- [ ] Rules tested and deployed; `meta/capacity` created
- [ ] Local build makes no Firebase requests
- [ ] Offline logging tested on a real iPhone and Android
- [ ] Privacy notice and account deletion
- [ ] All art and text original; `CREDITS.md` complete
- [ ] No secrets or signing keys in git history
- [ ] Web app opens offline right after install
- [ ] Store items in 12.7 done
- [ ] 5 real people finish onboarding without help
