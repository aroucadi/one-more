# ONE MORE: Product and Technical Build Specification (v1.0)

> *A manga-style push-up and pull-up Progressive Web App (PWA) where small, repeated effort becomes a superpower. Source-available, free for noncommercial use, self-hostable.*

*Synthesized and hardened from Roman Pichler's Product Management Framework, James Clear's Atomic Habits, and the Gemini 4 Carbon Deep Architectural & Mathematical Audit.*

---

## 0. Assistant Instructions & Architectural Constraints

1. **Read-First Invariant:** Ingest this entire document before generating or modifying application code.
2. **Incremental Delivery Gate:** Deliver one milestone at a time (Section 13). Stop after each milestone, execute proof commands, and confirm working state before proceeding.
3. **Hexagonal Ports-and-Adapters Boundary:** All storage access MUST flow strictly through the `TrainingStore` port interface (Section 9.0). Domain logic in `src/domain/` MUST remain 100% pure TypeScript with zero imports from React, DOM, IndexedDB, or Firebase.
4. **Dual-Mode Operation:**
   - `local` (Default): Operates completely in-browser via IndexedDB, requires zero cloud accounts or API keys, and has zero bundle footprint from Firebase.
   - `firebase`: Multi-device synchronization bounded strictly by Google Firebase's free Spark plan (zero Cloud Functions, zero Cloud Run, zero paid APIs).
5. **Offline-First:** Rep logging, set undo, and streak viewing must operate seamlessly without internet connectivity.
6. **G-Set CRDT Monotonicity Invariant:** Lifetime statistics, unlocked story chapters, earned stars, and historical XP are derived from an append-only, deduplicated set fold ($S_t = f(\bigcup \{e_i\})$). They **never decrease**, even under arbitrary offline-to-online sync order.
7. **Safe Integer Arithmetic:** All XP calculations, streak day indices, and rep totals operate strictly in safe integers (`Number.isSafeInteger`) to prevent IEEE-754 binary floating-point drift.
8. **Visual-First Manga UX:** No screen or user card requires a paragraph of text to be understood.

---

## 1. Product Vision Board

| Dimension | Specification |
|---|---|
| **Vision** | Anyone can build enduring physical strength through small, repeated daily discipline. |
| **Target Group** | Beginners and casual bodyweight trainees who repeatedly start and quit traditional fitness apps. |
| **Core Needs** | Log sets in $<3$ taps within seconds. See undeniable visual progress. Feel rewarded for showing up without guilt or shame. |
| **Product** | Installable offline-first PWA: rapid visual logging, manga artwork panels, progressive habit flame, and an unfolding original graphic story. |
| **Business / Host Goals** | True $0/month operational cost with a fixed 1,000 active user cap on Firebase Spark. Public source-available repository anyone can self-host via Docker or static hosting. |

* **North-Star Metric:** Training days per active user per week (Target: $\ge 3$ days/week).
* **Supporting Targets:**
  - First rep logged within 90 seconds of first launch.
  - Returning user logs a set in $\le 3$ taps.
  - Day-30 retention $\ge 25\%$.
* **Explicit Non-Goals (v1):** Social feed, public global leaderboards, video/photo uploads, AI camera rep tracking, algorithmic coach chatbots, and in-app monetization/payments.

---

## 2. User Personas

### Sam (29) — "The Restarter"
- **Context:** Has installed and abandoned three different fitness apps over the past two years. Currently capable of 8 standard push-ups and 0 pull-ups.
- **Pain Points:** Demotivated by 45-minute structured workout routines; feels intense guilt whenever an app sends a notification showing a broken streak or sad mascot.
- **App Solution:** The Two-Minute Rule: **1 single rep counts as showing up**. A missed day dims the habit flame but never deletes earned achievements or levels.

### Lina (22) — "The Collector"
- **Context:** Enjoys gamified progression systems and leveling mechanics. Capable of 30 standard push-ups and 5 strict pull-ups.
- **Pain Points:** Bored by sterile spreadsheet-style trackers; craves variety and visible mastery.
- **App Solution:** Unlocking original manga story chapters, defeating weekly excuse beasts, and mastering advanced exercise variations (Diamond, Archer, One-Arm progressions).

---

## 3. Habit Design & Behavioral Ethics

| Behavioral Principle | Application in ONE MORE |
|---|---|
| **Identity First** | "You are someone who shows up." Total days trained is prominently displayed above raw rep counts. |
| **Make it Obvious** | Habit stacking in onboarding: pick a daily anchor cue (e.g., *After morning coffee*, *After work arrival*). |
| **Make it Attractive** | Every training day moves the manga story forward. Next story panel is always visible one step away. |
| **Make it Easy** | Two-minute rule: **1 rep preserves the day**. Starting friction is reduced to zero. |
| **Make it Satisfying** | Manga impact lines, bold sound words (`DOON!`), animated XP bar, and tactile star awards. |
| **Never Miss Twice** | One missed day dims the flame. Two consecutive missed days reset the active chain, but lifetime totals never decrease. |

### Ethical Design Guardrails (Mandatory)
1. **Monotonic Progress:** Level, earned stars, unlocked chapters, and lifetime reps **never go down**.
2. **Zero Shaming Copy:** No sad mascots, guilt-tripping push notifications, or passive-aggressive reminders.
3. **Anti-Overtraining Cap:** Daily rep XP is clamped to a ceiling ($C_{\text{day}} = 100\text{ XP}$) so the app never incentivizes injury or destructive volume.
4. **Rest Days are Sacred:** Planned rest days preserve active chains and are treated as essential physiological recovery.
5. **Medical Safety Disclaimer:** Onboarding displays: *"Stop if you feel pain. Consult a physician if unsure."* (One icon, one line).

---

## 3A. Cultural Heritage & Originality Guardrails

*ONE MORE* draws philosophical inspiration from the manga ethos of disciplined physical transformation (such as Saitama's simple daily routine in *One Punch Man*: 100 push-ups, 100 sit-ups, 100 squats, 10 km run). The core insight is that **there is no magical secret—the superpower is showing up every day.**

### Compounding Mathematics
Improving by 1% every day multiplies capability by roughly 37.8 times over one year:
$$1.01^{365} \approx 37.78$$
In the application, this mathematical truth is presented purely as a motivational graphic, **not** as a physiological promise (human muscular adaptation is non-linear and requires adequate recovery).

### Legend Path (Late Game)
An optional long-term progression toward 100 push-ups in a day, unlocked only after 60 verified training days. Progresses in conservative increments, strictly enforces rest days, and can be paused at any time without penalty.

### Legal Originality & Trademark Firewall
- **Originality Rule:** All characters (Ren, Auntie Mo), monster designs, narrative chapters, visual artwork, and dialogue are 100% original creations.
- **Attribution Notice:** Must appear once in README and app credits:  
  *"Unofficial. Not affiliated with, endorsed by, or authorized by the creators or publishers of One Punch Man."*  
  Zero copyrighted names, artwork, costumes, logos, or quotes appear in the app.

---

## 4. Screens and User Flows

The user interface uses a mobile-first, bottom-navigation structure with 4 primary tabs: **Home**, **Stats**, **Story**, and **Me**.

```
+-----------------------------------+
|            ONE MORE               |
|  [Flame: LIT]   Day 42   Lvl 7    |
+-----------------------------------+
|                                   |
|          ACTIVE WORKOUT           |
|         Push-Up: 18 / 20          |
|         Pull-Up:  3 / 5           |
|                                   |
|   [ +1 REP ]    [ +5 ]   [ +10 ]  |
|                                   |
|       "DOON!" (Impact Panel)      |
|                                   |
+-----------------------------------+
|  [Home]    [Stats]  [Story]  [Me] |
+-----------------------------------+
```

### 4.1 Onboarding Flow (6 Swipe Cards, $<90$ Seconds)
1. **Card 1 (Visual Hook):** Ren standing tired on an ink-drawn rooftop at dusk. Caption: *"Start with one."*
2. **Card 2 (Account Choice):** 
   - `[Train on this Device]` (Instant guest mode via LocalStore, takes zero server seats).
   - `[Sign in with Google]` (Cross-device sync via Firebase, allocates 1 of 1,000 public seats).
3. **Card 3 (Push Baseline):** User taps current capacity: `0-5`, `6-15`, `16-30`, or `30+`.
4. **Card 4 (Pull Baseline):** User taps current capacity: `None yet`, `1-3`, `4-10`, or `10+`.
5. **Card 5 (Anchor Habit Stacking):** Selects daily reminder anchor: *Morning Wakeup*, *Lunch Break*, *After Work*, or *Custom*.
6. **Card 6 (The First Rep):** A giant single button: `[ LOG 1 PUSH-UP NOW ]`. Tapping it triggers the first manga impact screen and completes onboarding.

### 4.2 Home View (The Training Deck)
- **Status Bar:** Daily Flame status (`LIT`, `DIMMED`, `UNLIT`), active streak count, current level, and XP progress bar.
- **Goal Rings:** Two circular manga-line rings tracking daily Push and Pull targets.
- **3-Tap Action Card:**
  - Tap 1: Select exercise variation (defaults to last used).
  - Tap 2: Select rep count preset (`+1`, `+5`, `+10`, or manual stepper).
  - Tap 3: Tap `[ LOG SET ]` (triggers instantaneous visual feedback, haptic pulse, and 5-second `[ UNDO ]` toast).

### 4.3 Stats View (Progress Proof)
- **Timeline Switcher:** Toggle between Week, Month, and Year views.
- **Custom SVG Visualizations:**
  - Day Bar Chart: Push reps (orange) vs Pull reps (teal).
  - Habit Calendar Matrix: Year view showing training consistency without blank-day shaming.
  - Variant Breakdown: Pie/radar chart showing progression into advanced variants.

### 4.4 Story View (Manga Reader)
- **Chapter List:** 12 episodic chapters for Season 1, unlocked strictly by cumulative days trained.
- **Reader Interface:** Full-screen vertical manga panel reader with ink screentones, dynamic dialogue bubbles, and skip action.

### 4.5 Me View (Profile & Settings)
- Mode indicator (`Local Storage (Guest)` or `Firebase Cloud (Synced)`).
- 1-Tap Data Export (`.json`) and 1-Tap Data Import.
- Rest Day Scheduler (select 1-3 weekly rest days).
- Medical disclaimer and open-source license credits.

---

## 5. Exercise Progressions

Exercises are categorized into Push and Pull families with standardized difficulty weights ($w_{\text{ex}}$) used for XP scaling:

### Push Progression
| Tier | Exercise ID | Exercise Name | Weight ($w$) | Standard Form Requirement |
|:---:|---|---|:---:|---|
| 1 | `push_wall_knee` | Wall / Knee Push-Up | 0.5 | Hands elevated or knees on ground; straight torso. |
| 2 | `push_standard` | Standard Push-Up | 1.0 | Chest touches floor/fist; elbows at 45 degrees. |
| 3 | `push_diamond` | Diamond Push-Up | 1.3 | Thumbs and index fingers touching beneath sternum. |
| 4 | `push_archer` | Archer Push-Up | 1.8 | One arm extends fully straight laterally during descent. |
| 5 | `push_one_arm` | One-Arm Push-Up | 2.5 | Single arm push; feet spread; no excessive hip rotation. |

### Pull Progression
| Tier | Exercise ID | Exercise Name | Weight ($w$) | Standard Form Requirement |
|:---:|---|---|:---:|---|
| 1 | `pull_dead_hang` | Dead Hang (3 sec = 1 rep) | 1.0 | Full grip hang from bar with active shoulders. |
| 2 | `pull_negative` | Negative Pull-Up | 1.5 | Jump to top; 3 to 5 second controlled descent. |
| 3 | `pull_standard` | Standard Pull-Up | 3.0 | Palms facing away; chin clears bar; full extension. |
| 4 | `pull_chest_bar` | Chest-to-Bar Pull-Up | 4.0 | Explosive pull until clavicle/chest makes contact with bar. |
| 5 | `pull_muscle_up` | Bar Muscle-Up | 6.0 | Pull-up transitioning over the bar into a tricep dip. |

---

## 6. Formal Mathematical Logic & Progression Engine

All mathematical logic in *ONE MORE* is deterministic, integer-bounded, and immune to Daylight Saving Time (DST) shifts and client clock manipulation.

### 6.1 Civil Calendar Date Invariant
To eliminate 23-hour / 25-hour DST leap errors, dates are represented as civil strings (`YYYY-MM-DD`) and mapped to UTC Day Indices:

```typescript
export type CivilDate = `${number}-${number}-${number}`;

export function toDayIndex(date: CivilDate): number {
  const [year, month, day] = date.split('-').map(Number);
  const utcMs = Date.UTC(year, month - 1, day);
  return Math.floor(utcMs / 86_400_000);
}
```

### 6.2 XP Calculations and Daily Anti-Overtraining Cap
For any given day $d$, rep XP is calculated using integer arithmetic, scaled by exercise weights, and clamped to a daily ceiling ($C_{\text{day}} = 100\text{ XP}$):

$$\text{RepXP}(d) = \min\left(C_{\text{day}}, \sum_{e \in E_d} \lfloor \text{reps}(e) \cdot w_{\text{ex}}(e) \rfloor\right)$$

$$\text{DayXP}(d) = \text{RepXP}(d) + (\text{hasAnyRep}(d) \mathbin{?} 25 : 0)$$

$$\text{TotalXP} = \sum_{d \in \text{TrainedDays}} \text{DayXP}(d)$$

$$\text{Level} = \left\lfloor \sqrt{\frac{\text{TotalXP}}{50}} \right\rfloor + 1$$

* **Safe Integer Guard:** If floating-point multipliers are used, they are multiplied by 100 as basis points and divided via `Math.floor()`.

### 6.3 "Never Miss Twice" Habit Chain State Machine
The user's habit flame has three states:
- `LIT`: Consistent training or single-day anchor active.
- `DIMMED`: Exactly 1 training day missed; chain is maintained.
- `UNLIT`: 2 or more consecutive non-rest days missed; active chain resets to 0.

#### Transition Invariants:
1. **Showing Up:** Any calendar day containing $\ge 1$ logged rep increments `activeChain` by 1 and transitions the flame to `LIT`.
2. **Planned Rest:** Any day matching a user-configured rest day maintains the current `activeChain` and preserves the existing `consecutiveMisses` count (preventing the alternating `MISSED` $\to$ `REST` $\to$ `MISSED` infinite streak exploit).
3. **First Miss:** A missed non-rest day sets `consecutiveMisses = 1` and transitions the flame to `DIMMED`. `activeChain` remains unchanged.
4. **Second Miss:** Two consecutive missed non-rest days reset `activeChain = 0` and transition flame to `UNLIT`.
5. **Today Protection:** The current civil day ($d = \text{today}$) is never evaluated as missed until the calendar day has officially concluded.
6. **Clock-Skew Defense:** Workout sets with timestamps in the future relative to the device's local civil date are excluded from the active streak calculation head while remaining safely stored in lifetime totals.

### 6.4 Monotonic Achievements & Daily Stars
Daily stars are awarded based on day performance:
- $\mathbf{1\text{ Star}}$: Showed up (at least 1 rep completed).
- $\mathbf{2\text{ Stars}}$: Met both daily Push and Pull targets.
- $\mathbf{3\text{ Stars}}$: Met both targets AND completed sets across $\ge 2$ different exercise variants.

*Total stars earned and lifetime rep counts are monotonic folds and never decrease.*

### 6.5 Weekly Monster Boss Progression
Every week (Monday 00:00 to Sunday 23:59), an excuse monster appears.
- $\text{MonsterHP} = 4 \times (\text{TargetPush} \cdot 2 + \text{TargetPull} \cdot 4)$
- $\text{DamageDealt} = \text{WeeklyRepXP}$
- If $\text{DamageDealt} \ge \text{MonsterHP}$, the monster card is unlocked in the user's bestiary.
- If undefeated by Sunday midnight, the monster escapes into the shadows without penalizing the user's stats or chain.

---

## 7. Narrative Bible: Ren's Journey

**Setting:** *Greyhollow*, an industrial metropolis where internal self-doubt and broken promises manifest physically as grotesque excuse monsters.

**Protagonist:** *Ren*, an exhausted 24-year-old night-shift warehouse parcel sorter. Wearing an oversized hoodie and faded sneakers, Ren possesses no special destiny. One rainy night, overwhelmed by exhaustion, Ren drops to the rooftop and does exactly one push-up.

**Mentor:** *Auntie Mo*, an elderly, taciturn city park groundskeeper who watches over a weathered iron pull-up bar.

### Season 1: The City (Chapters 1 to 12)
Chapters unlock strictly based on **cumulative days shown up** (independent of active streak length):

| Ch | Unlock Day | Title | Antagonist | Story Beat / Panel Dialogue |
|:---:|:---:|---|---|---|
| 1 | 1 | *The First One* | Snooze Slime | *"Too tired to change."* / Ren drops down: *"Just one."* / *DOON!* / *"...That counted."* |
| 2 | 3 | *Again* | Tomorrow Imp | Imp: *"Do it tomorrow!"* / Ren: *"I am. And today."* |
| 3 | 7 | *The Rusty Bar* | Couch Golem | *"I can't even do a pull-up."* / Mo points: *"Hang anyway."* |
| 4 | 14 | *Cold Rain* | Rain Wraith | *"Nobody would know if I skipped."* / Ren: *"I would."* |
| 5 | 21 | *The Infinite Feed* | Scroll Serpent | Glowing phone light: *"One more video."* / Ren puts phone down: *"One more rep."* |
| 6 | 30 | *One Month* | Doubt Twin | *"Nothing looks different in the mirror."* / Mo silently reveals the marked calendar. |
| 7 | 45 | *The Miss* | Guilt Hound | Ren sitting in despair: *"I missed yesterday. It's ruined."* / Mo: *"Once is rain. Get up."* |
| 8 | 66 | *Automatic* | Friction Knight | Ren reaches the park bar before realizing it. *"When did my feet start walking here?"* |
| 9 | 90 | *The Stronger Ones*| Comparison Peacock | Looking at gifted athletes: *"They're stronger."* / Ren: *"Than yesterday's me?"* |
| 10 | 150 | *The Plateau* | The Flat King | Rep counts stall for two weeks. Auntie Mo nods: *"Change the grip."* |
| 11 | 250 | *Quiet Power* | Ego Titan | A delivery vehicle stalls on a steep hill. Ren calmly steps in and pushes it up. No applause. |
| 12 | 365 | *One More* | The Great Someday | Ren meets an exhausted, hesitant stranger at the park entrance. Ren smiles: *"Start with one."* |

---

## 8. Manga Visual Design System

The visual identity embodies classic shōnen manga inked aesthetics, emphasizing dynamic motion, speed lines, and screentone dot shading.

```
+-------------------------------------------------------+
|  PALETTE TOKENS                                       |
|  Background:   #12131A (Deep Charcoal Ink)            |
|  Surface:      #1E2030 (Dark Slate Panel)             |
|  Text High:    #F5F3EE (Newsprint Off-White)          |
|  Push Accent:  #FF7A45 (Fiery Manga Vermilion)        |
|  Pull Accent:  #2EC4B6 (Electric Cyan)                |
|  Gold Accent:  #FFC93C (Mastery Star Gold)            |
+-------------------------------------------------------+
```

### Visual Directives
- **Black Ink Outlines:** High-contrast 2px and 3px borders with stark gutters.
- **Screentone Shading:** Halftone dot patterns used for backgrounds and shadows rather than soft modern CSS blurs.
- **Sound Words (Katakana/English Foley):**
  - Push completion: `DOON!` (heavy downward impact).
  - Pull completion: `HUP!` (sharp vertical ascension).
  - Rank promotion: `RANK UP!` with screen-clearing slash animation.
- **Accessibility & Touch Geometry:**
  - Primary interactive touch targets $\ge 56\text{px} \times 56\text{px}$.
  - Full single-thumb reachability across the bottom 60% of the viewport.
  - Complete respect for `prefers-reduced-motion` media queries (sound disabled by default).

---

## 9. Hexagonal Data & Synchronization Architecture

```
                  +--------------------------------+
                  |         UI Layer (React)       |
                  +---------------+----------------+
                                  |
                                  v
+------------------------------------------------------------------+
|                        PORTS INTERFACE                           |
|                    interface TrainingStore                       |
+-----------------+------------------------------+-----------------+
                  |                              |
                  v                              v
   +------------------------------+  +---------------------------+
   |   LocalStore (Adapter)       |  |   FirebaseStore (Adapter) |
   |   - IndexedDB backing        |  |   - Cloud Firestore (Spark)   |
   |   - Multi-tab BroadcastChan  |  |   - Offline local cache queue |
   |   - navigator.storage.persist|  |   - Dynamic lazy import       |
   +------------------------------+  +---------------------------+
```

### 9.0 The `TrainingStore` Port Interface
```typescript
import type { CivilDate } from '../domain/calendar';

export interface WorkoutSet {
  readonly id: string;
  readonly exercise: string;
  readonly reps: number;
  readonly civilDate: CivilDate;
  readonly createdAtMs: number;
}

export interface StoreSnapshot {
  readonly sets: readonly WorkoutSet[];
  readonly plannedRestDates: readonly CivilDate[];
}

export interface TrainingStore {
  readonly mode: 'local' | 'firebase';
  appendSet(set: WorkoutSet): Promise<void>;
  undoSet(setId: string): Promise<void>;
  togglePlannedRest(date: CivilDate): Promise<void>;
  getSnapshot(): Promise<StoreSnapshot>;
  subscribe(listener: (snapshot: StoreSnapshot) => void): () => void;
  exportBackup(): Promise<string>;
  importBackup(jsonString: string): Promise<void>;
  resetAll(): Promise<void>;
}
```

### 9.1 LocalStore Adapter (`local` Mode)
- **Primary Engine:** In-browser IndexedDB storing an append-only object store of `WorkoutSet` records.
- **Multi-Tab Sync:** Synchronizes mutations across open browser tabs using a lightweight `BroadcastChannel('one_more_sync')`.
- **Safari Storage Defense:** Automatically requests `navigator.storage?.persist()` upon logging the first set to protect against WebKit's 7-day script storage eviction policy.

### 9.2 FirebaseStore Adapter (`firebase` Mode)
- **Tree-Shaking Guard:** The Firebase Web SDK is imported dynamically strictly via `import('./adapters/firebaseStore')` when `VITE_BACKEND === 'firebase'`. In `local` builds, zero bytes of Firebase code are bundled.
- **Spark $0 Protection & Seat Ceiling:**
  - Bounded by a strict public capacity document: `/meta/capacity { count: 0, maxSeats: 1000 }`.
  - Atomic reservation enforced via `firestore.rules`. Once seat 1,000 is occupied, further registrations are blocked at the database level and prompted to continue in local guest mode.
- **Document Schemas:**
  ```text
  users/{uid}                      # User profile document
    nickname: string
    createdAt: timestamp
    goals: { push: number, pull: number }
    restDays: number[]

  users/{uid}/sets/{setId}         # Append-only workout log
    id: string
    exercise: string
    reps: number
    civilDate: string (YYYY-MM-DD)
    createdAtMs: number
  ```

### 9.3 Firestore Security Rules
```protobuf
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() {
      return request.auth != null;
    }

    match /meta/capacity {
      allow get: if isSignedIn();
      allow update: if isSignedIn()
        && !exists(/databases/$(database)/documents/users/$(request.auth.uid))
        && existsAfter(/databases/$(database)/documents/users/$(request.auth.uid))
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['count'])
        && request.resource.data.count == resource.data.count + 1
        && request.resource.data.count <= resource.data.maxSeats;
    }

    match /users/{uid} {
      allow read, update: if isSignedIn() && request.auth.uid == uid;
      allow create: if isSignedIn()
        && request.auth.uid == uid
        && getAfter(/databases/$(database)/documents/meta/capacity).data.count
           == get(/databases/$(database)/documents/meta/capacity).data.count + 1;
      allow delete: if isSignedIn() && request.auth.uid == uid;

      match /sets/{setId} {
        allow read, delete: if isSignedIn() && request.auth.uid == uid;
        allow create: if isSignedIn()
          && request.auth.uid == uid
          && request.resource.data.keys().hasOnly(['id', 'exercise', 'reps', 'civilDate', 'createdAtMs'])
          && request.resource.data.id == setId
          && request.resource.data.reps is int
          && request.resource.data.reps >= 1
          && request.resource.data.reps <= 1000;
        allow update: if false; // Append-only audit trail
      }
    }
  }
}
```

---

## 10. Code & Directory Architecture

Strict separation of concerns enforced by ESLint module-boundary rules:

```text
one-more/
├── .github/workflows/          # Continuous Integration pipelines
├── docs/                       # Architecture decisions and audits
│   └── audits/                 # Gemini 4 Carbon deep scan records
├── public/                     # Static assets, PWA manifest, and app icons
├── src/
│   ├── domain/                 # PURE DOMAIN CORE (Zero React, DOM, or Firebase)
│   │   ├── calendar.ts         # Civil date math & DST-safe indexing
│   │   ├── progression.ts      # XP formulas, daily caps, level math
│   │   ├── streak.ts           # Never Miss Twice habit state machine
│   │   ├── monsters.ts         # Weekly boss damage & scaling formulas
│   │   └── __tests__/          # 100% branch-covered Vitest TDD suites
│   ├── ports/
│   │   └── TrainingStore.ts    # Abstract storage interface
│   ├── adapters/
│   │   ├── idbStore.ts         # IndexedDB + BroadcastChannel (Local mode)
│   │   ├── firebaseStore.ts    # Cloud Firestore + Offline Cache (Firebase mode)
│   │   └── storeFactory.ts     # Dynamic runtime adapter resolver
│   ├── content/
│   │   ├── exercises.ts        # Exercise catalogue & form cues
│   │   ├── chapters.json       # Season 1 manga narrative scripts
│   │   └── monsters.json       # Bestiary configurations
│   ├── ui/
│   │   ├── components/         # Manga-styled atomic UI elements
│   │   ├── screens/            # Home, Stats, Story, Me, and Onboarding
│   │   └── art/                # Scalable Vector Graphics (Ren, Auntie Mo, Monsters)
│   ├── App.tsx                 # Root layout and bottom tab navigation
│   └── main.tsx                # Application bootstrap
├── firestore.rules             # Spark-tier security and seat-cap enforcement
├── firestore.indexes.json      # Storage-minimized index definitions
├── nginx.conf                  # Hardened, cache-safe SPA reverse proxy configuration
├── Dockerfile                  # Multi-stage unprivileged container build
└── package.json                # Project dependencies and test scripts
```

---

## 11. Goal-Oriented Roadmap

| Release | Focus | Core Deliverables | Target Gate |
|---|---|---|---|
| **R1 (Milestones 1–2)** | Effortless Habit Logging | LocalStore, 3-tap logger, onboarding, and flame indicator | First rep in $<90\text{s}$; set logged in $\le 3\text{ taps}$ |
| **R2 (Milestone 3)** | Visible Progression | Pure progression engine, habit calendar, SVG charts | 100% TDD test pass; zero float-drift |
| **R3 (Milestones 4–5)** | Manga Narrative Loop | Season 1 chapters 1–6, weekly monsters, impact panels | User completes Chapter 1 on Day 1 |
| **R4 (Milestone 6)** | Cloud Sync & Spark Safety | FirebaseStore adapter, seat ceiling, export/import | Seat 1,001 rejected cleanly; 0 KB bloat in local mode |
| **R5 (Milestones 7–8)** | Hardened Self-Hosting | Docker image, cache-safe Nginx, PWA offline audit | Lighthouse PWA score 100; stranger runs from README |

---

## 12. Product Backlog

| # | Story | Acceptance Criteria |
|:---:|---|---|
| **US-01** | As a guest, I want to use the app immediately with no account. | Local mode initializes IndexedDB; requires zero network calls or credentials. |
| **US-02** | As Sam, I want 1 rep to maintain my daily momentum. | Logging $\ge 1$ rep sets flame to `LIT` and increments active chain. |
| **US-03** | As Sam, I want to miss a day without losing everything. | 1 missed day dims flame; 2 missed days resets chain; lifetime XP and levels never drop. |
| **US-04** | As a user, I want to log a set in 3 taps or fewer. | Preset buttons allow set entry within 3 seconds of opening the app. |
| **US-05** | As a user, I want to log workouts while offline. | Logging functions in Airplane Mode; changes persist across restarts. |
| **US-06** | As a user, I want to undo an accidental set entry. | 5-second undo button reverses rep counts and updates day documents atomically. |
| **US-07** | As Lina, I want my XP to reflect difficulty without overtraining. | Exercise weights apply; daily XP is capped at 100 rep XP; level thresholds hold. |
| **US-08** | As a user, I want to unlock manga story chapters. | Chapters 1–12 unlock by total days trained; panels read smoothly with ink aesthetic. |
| **US-09** | As a user, I want to defeat weekly excuse monsters. | Weekly rep volume damages boss HP; victory awards monster card to bestiary. |
| **US-10** | As a user, I want to install the app on my phone. | PWA manifest allows Add to Home Screen; opens full-screen offline. |
| **US-11** | As a user, I want full ownership of my data. | 1-tap JSON export downloads complete history; 1-tap import restores it cleanly. |
| **US-12** | As the maintainer, I want to guarantee zero Firebase hosting bills. | Firebase seat limit stops registrations at 1,000; directs new users to local mode. |

---

## 13. Incremental Build Milestones & TDD Verification Gates

### Milestone 1: Pure Core Domain & LocalStore Port (TDD Gate)
- Establish Vite + React + TypeScript + Vitest infrastructure.
- Implement pure domain modules (`calendar.ts`, `progression.ts`, `streak.ts`) with 100% test coverage.
- Implement `LocalStore` with IndexedDB and `BroadcastChannel` multi-tab sync.
- **Proof Command:** `npm test` passes all domain invariants (DST shifts, float precision, monotonicity, cap clamping).

### Milestone 2: 3-Tap Manga Logger & Onboarding
- Build 6-card onboarding flow with baseline goal selection.
- Build Home view with 3-tap preset buttons and 5-second undo toast.
- Request `navigator.storage.persist()` on first rep logged.
- **Proof Command:** Manual click-through verification of cold-start to logged set in $<90\text{s}$.

### Milestone 3: Progression Visualizations & Ren's Manga Reader
- Build custom SVG Day/Week/Year charts without external charting bloat.
- Implement full-screen vertical manga panel reader for Chapter 1–6.
- Wire sound words (`DOON!`, `HUP!`) with reduced-motion toggles.
- **Proof Command:** Lighthouse performance test verifies JS bundle $< 350\text{ KB}$ gzipped.

### Milestone 4: Optional FirebaseStore & Hardened Cloud Packaging
- Implement dynamic `firebaseStore.ts` and `firestore.rules` seat limiter.
- Build hardened multi-stage `Dockerfile` and cache-safe `nginx.conf`.
- Verify `.dockerignore` prevents `.env` credential leaks into container layers.
- **Proof Command:** `docker build -t one-more .` runs unprivileged as `nginx:nginx` on port 8080.

---

## 14. Hardened Infrastructure & Self-Hosting Guide

### Unprivileged Multi-Stage Docker Build
```dockerfile
# Stage 1: Build static assets
FROM node:22.14-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
ARG VITE_BACKEND=local
ENV VITE_BACKEND=${VITE_BACKEND}
RUN npm run build

# Stage 2: Serve via unprivileged Nginx
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --chown=nginx:nginx --from=build /app/dist /usr/share/nginx/html
USER nginx
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
```

### Cache-Safe `nginx.conf`
```nginx
server {
    listen 8080;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # Service Worker & Manifest: Never cache to ensure instant PWA updates
    location ~* ^/(sw\.js|workbox-.*\.js|manifest\.webmanifest|index\.html)$ {
        add_header Cache-Control "no-store, no-cache, must-revalidate, max-age=0";
        try_files $uri =404;
    }

    # Vite content-hashed assets: Cache forever
    location /assets/ {
        add_header Cache-Control "public, max-age=31536000, immutable";
        try_files $uri =404;
    }

    # SPA Fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

## 15. Repository Governance & Dual Licensing

* **Source-Available Codebase:** Licensed under the **[PolyForm Noncommercial License 1.0.0](LICENSE)**. Permitted for personal fitness, educational study, research, and non-profit community groups.
* **Creative Intellectual Property:** Manga illustrations, character lore (Ren, Auntie Mo), story panel scripts, and audio designs are licensed under **[CC BY-NC-SA 4.0](LICENSE-ASSETS)**.
* **Name & Brand:** "ONE MORE" and associated manga logos are reserved. Community forks must adopt distinct branding.

---

## 16. Security & Failure-Mode Defense Matrix

| Failure Mode | Root Cause | Systemic Architectural Defense |
|---|---|---|
| **iOS Safari 7-Day Eviction** | WebKit clears non-installed browser storage after 7 days of inactivity. | Explicit call to `navigator.storage?.persist()` on set 1; persistent banner urging Home Screen installation or JSON export. |
| **Float Multiplier Drift** | $0.1 + 0.2 \neq 0.3$ breaking level-up thresholds. | All calculations operate in integer basis points using `Math.floor()`. |
| **DST 23h/25h False Streak Loss** | Local midnight offset shifts during Spring/Fall time changes. | All date indexing uses UTC midnights via `toDayIndex(civilDate)`. |
| **Clock-Skew Tampering** | User moves phone clock forward to cheat streak length. | Sets with future civil dates are ignored during streak evaluation. |
| **Spark Quota Exhaustion** | Unchecked registrations incur billing or service outage. | Atomic seat cap in `firestore.rules` rejects registrations beyond 1,000. |
| **Firebase Bundle Bloat** | Importing Firebase SDK in offline-only local mode. | Dynamic tree-shaken import; 0 bytes of Firebase bundled in local builds. |
| **Stale PWA Service Worker** | Aggressive HTTP caching traps user on broken code. | `nginx.conf` sets `no-cache` on `sw.js` and `manifest.webmanifest`. |
