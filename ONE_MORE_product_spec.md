# ONE MORE: Product and Build Specification v1.2

*A manga-style push-up and pull-up Progressive Multi-Platform App (iOS, Android, Web PWA, and Desktop) where small, repeated effort becomes a superpower. Source-available, free for noncommercial use, self-hostable.*

**Status:** Draft for build (v1.2). Single source of truth.  
**Platform Architecture:** Dart & Flutter Multi-Platform (Riverpod + Drift + Firebase Spark).

---

### At a Glance
- **Core Loop:** Log push-ups and pull-ups in 3 taps by picture tile.
- **Universal Multi-Platform:** 95%+ shared codebase across iOS, Android, Web PWA, and Desktop powered by Dart & Flutter.
- **Zero-Friction Access:** Operates 100% offline with no account (local device storage via Drift/SQLite). Optional Google sign-in for multi-device cloud synchronization.
- **$0 Serverless Operation:** Hosted version runs strictly on Google Firebase's free Spark plan with a hard 1,000 cloud seat ceiling.
- **Architecture:** Strict Hexagonal (Ports & Adapters) design with Riverpod 2.x state management, pure Dart domain core, and isolated storage adapters.
- **Future Wearables:** Clean domain separation with a dedicated WatchConnectivity / MethodChannel bridge ready for an Apple Watch (SwiftUI) companion.

---

## 0. Assistant Instructions & Architectural Constraints

1. **Read-First Invariant:** Ingest this entire document before writing or modifying code.
2. **Incremental Delivery Gate:** Build one milestone at a time (Section 13). Stop, execute the automated proof commands, and confirm green status before proceeding.
3. **Hexagonal Boundary:** All persistence MUST flow strictly through the abstract `TrainingStore` port interface. Domain logic in `lib/domain/` MUST remain 100% pure Dart: zero imports from Flutter UI (`package:flutter`), DOM, Drift, or Firebase.
4. **Zero Paid Infrastructure:** Zero Cloud Functions, zero Cloud Run, zero Cloud Storage, zero phone authentication, and zero paid third-party APIs.
5. **Offline-First Invariant:** Rep logging, set undo, habit flame calculation, and chart rendering must function with zero network connectivity.
6. **Safe Integer Arithmetic:** All XP calculations, rep counts ($1 \le \text{reps} \le 200$), and day indices operate strictly in safe integers to prevent IEEE-754 binary floating-point drift.
7. **Progress Rule & Undo Invariant:** Time and missed days never decrease earned levels, stars, chapters, or lifetime totals. XP, level, stars, and lifetime totals are pure projections over active sets (partitioned by civil day index for daily XP caps), so user-initiated undo or deletion recalculates them cleanly. Story chapters and monster cards latch permanently once committed (after the 6-second undo grace window expires or upon explicit viewing), preventing accidental single-set typos from spoiling story unlocks.
8. **Visual-First UX:** No screen or card requires a paragraph of text to be understood.
9. **Asset Licensing Separation:** Creative assets (manga artwork, story panels, character sprites, audio foley) licensed under CC BY-NC-SA 4.0 must be loaded as external assets from `assets/` or JSON data packs and never inlined as compiled Dart code, keeping the PolyForm Noncommercial 1.0.0 codebase cleanly separated.

---

## 1. Product Vision Board

| Dimension | Specification |
|---|---|
| **Vision** | Anyone can become physically strong through small daily discipline. |
| **Target Group** | Beginners and casual bodyweight trainees who repeatedly start and quit traditional fitness apps. |
| **Needs** | Log in seconds. See visible visual progress. Feel rewarded for showing up without guilt or shame. Restart freely after a gap. |
| **Product** | Multi-platform app (iOS, Android, Web PWA, Desktop) featuring visual picture logging, progress charts, a habit flame, and an unfolding original manga story. |
| **Goals** | A lasting daily habit. A true $0/month hosted version for 1,000 users. A public repository that anyone can run and self-host. |

* **North-Star Metric:** Training days per active user per week (Target: $\ge 3$ days/week).
* **Supporting Targets:** First rep logged within 90 seconds of first launch; returning user logs a set in $\le 3$ taps; 25% day-30 retention.
* **Explicit Non-Goals (v1):** Social activity feed, global competitive leaderboards, video/photo uploads, AI camera rep counting, algorithmic coach chatbots, push notification servers, and in-app monetization/paywalls.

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
| **2. Unique Attributes** | What ONE MORE has that alternatives cannot match:<br>• **Two-Minute Rule:** Exactly 1 rep preserves the habit and counts as showing up.<br>• **Never Miss Twice:** 1 miss dims the flame; zero shaming copy; earned progress never drops.<br>• **Mirror Manga Story:** An original 12-chapter manga story where Ren's training directly mirrors your training.<br>• **3-Tap Picture Logging:** Visual tiles, zero typing, set logged in $<3$ seconds. |
| **3. Value Themes** | The tangible outcomes enabled by our unique attributes:<br>1. *Zero-Guilt Consistency:* Permanently breaks the install-and-quit cycle.<br>2. *Visceral Shōnen Dopamine:* Emotional satisfaction of leveling up an anime protagonist through your own physical reps.<br>3. *Effortless Activation:* Eliminates startup friction so showing up is always easier than quitting. |
| **4. Target Market Profile** | **Persona Sam ("The Restarter")**: Casual trainees and manga/anime fans who want functional physical strength, have quit sterile gym trackers, and crave micro-habit discipline without guilt. |
| **5. Market Category (Style 2)** | **Big Fish, Small Pond (Subsegment Category Creation):**<br>*"A Shōnen Manga Habit Engine for Bodyweight Restarters."*<br>We do not compete head-to-head with generic gym loggers; we dominate the intersection of anime discipline and daily calisthenics habits. |
| **+1. Relevant Trends** | 1. Global cultural explosion of shōnen self-improvement anime (*Solo Leveling*, *One Punch Man*).<br>2. The mainstream *Atomic Habits* micro-consistency movement. |

---

## 2. Personas

### Sam (29) — "The Restarter"
- **Context:** Has installed and quit three different fitness apps over two years. Currently capable of 8 push-ups and 0 pull-ups.
- **Pain Points:** Paralyzed by 45-minute workout routines; feels demoralized when apps display broken streaks or shaming notifications.
- **App Solution:** Two-Minute Rule: **1 single rep counts as showing up**. A missed day dims the habit flame but never erases earned progress or resets levels.

### Lina (22) — "The Collector"
- **Context:** Loves leveling mechanics, unlocks, and visual achievements. Currently does 30 push-ups and 5 strict pull-ups.
- **Pain Points:** Bored by sterile spreadsheet-style fitness logs; craves variety, badges, and tangible milestones.
- **App Solution:** Unlocking original manga story chapters, defeating weekly excuse beasts, and mastering 26 distinct push-up and pull-up variations.

---

## 3. Habit Architecture & Behavioral Psychology

| Principle (*Atomic Habits*) | Application in ONE MORE |
|---|---|
| **Identity** | "You are someone who shows up." Days trained is prominently displayed above raw rep volume. |
| **Make it Obvious** | Habit stacking in onboarding: select a daily anchor (After waking, Lunch break, After work, Custom). |
| **Make it Attractive** | The next manga story panel is always visible one step away. |
| **Make it Easy** | Two-minute rule: **1 rep preserves the habit**. The activation barrier is zero. |
| **Make it Satisfying** | Dynamic manga impact panels, sound words (`DOON!`), animated XP bar, and collectible star ranks. |
| **Never Miss Twice** | One missed day dims the flame. Two consecutive missed non-rest days reset the chain, but lifetime totals never drop. |

### Ethical Design Guardrails (Mandatory)
1. **Monotonic Progression:** Levels, earned stars, unlocked story chapters, and lifetime rep totals **never decrease** due to elapsed time or missed days.
2. **Zero Shaming Copy:** No crying mascots, guilt-inducing notifications, or negative reinforcement.
3. **Daily Anti-Overtraining Cap:** Daily rep XP is capped at $2 \times \text{goalXP}$ to prevent self-destructive overtraining.
4. **Rest Days are Sacred:** Planned rest days preserve active chains and prevent overtraining burnout.
5. **Medical Safety Disclaimer:** Onboarding explicitly displays: *"Stop if you feel pain. Ask a doctor if unsure."* (One icon, one line).

---

## 4. Cultural Heritage & Originality Guardrails

In *One Punch Man*, Saitama achieves incomprehensible strength through a plain daily routine repeated for three years: 100 push-ups, 100 sit-ups, 100 squats, and a 10 km run. The core philosophy is that **there is no secret—the superpower is showing up every single day.**

| Saitama's Premise | Habit Principle | In ONE MORE | Ren's Parallel |
|---|---|---|---|
| Decides to change | Identity first | "I am someone who trains" card | The first night, one rep on a dark roof |
| Boring, fixed routine | Easy and obvious | Daily anchor and 3-tap logging | Same park bar, same hour |
| Every single day | Never miss twice | Habit flame chain rules | "Once is rain. Get up." |
| Years, no shortcuts | Compounding gains | Year view and lifetime counters | Three epic story seasons |
| Strongest of all | Repetition creates identity | Star rank and celestial auras | From Greyhollow to the stars |
| Strength alone is empty | Purpose matters | Kudos, sharing, mentoring | Ren mentors a tired stranger |

### Compounding Mathematics
Improving by 1% every day compounds to approximately 37.8 times over one year:
$$1.01^{365} \approx 37.78$$
In the application, this mathematical truth is presented purely as a motivational graphic, **not** as a physiological training promise (human muscular adaptation requires biological recovery).

### Legend Path (Late Game, Optional)
A progressive ladder toward 100 push-ups in a day, unlocked only after 60 verified training days. Progresses in conservative increments, preserves rest days, and can be paused at any time without penalty.

### Originality & Legal Firewall
- **Originality Rule:** All characters (Ren, Auntie Mo), monster designs, narrative chapters, visual artwork, dialogue, and audio foley are 100% original creations.
- **Attribution Notice:** Must appear once in README and app credits:  
  *"Unofficial. Not affiliated with, endorsed by, or authorized by the creators or publishers of One Punch Man."*  
  Zero copyrighted names, artwork, costumes, logos, or quotes appear anywhere in the product.

---

## 5. UI/UX Interaction Specification & Adaptive Layouts

### 5.1 Adaptive Multi-Screen Layout Architecture
Using Flutter's `LayoutBuilder` and adaptive primitives, the interface automatically shifts across screen classes:
- **Mobile & Narrow PWA ($<600\text{dp}$):** Persistent bottom navigation bar with 4 tabs: **Home**, **Stats**, **Story**, **Me**.
- **Tablet & Desktop ($\ge 600\text{dp}$):** Collapsible side `NavigationRail` with persistent workout shortcuts and expanded dual-pane stats/story layout.

```
+-------------------------------------------------------------------+
|  MOBILE BOTTOM BAR (<600dp)      |  DESKTOP SIDE RAIL (>=600dp)   |
|  +-----------------------------+ |  +----+----------------------+ |
|  |           CONTENT           | |  | [H]|       CONTENT        | |
|  +-----------------------------+ |  | [S]|   (Dual-pane manga / | |
|  | [Home] [Stats] [Story] [Me] | |  | [R]|    analytics deck)   | |
|  +-----------------------------+ |  | [M]|                      | |
|                                  |  +----+----------------------+ |
+-------------------------------------------------------------------+
```

### 5.2 Onboarding Flow (6 Cards, $<90$ Seconds)
1. **Card 1 (Hook):** Inked manga panel of Ren on a dusk rooftop: *"Start with one."*
2. **Card 2 (Account Choice):**  
   `[Train on this device]` (Guest mode via local Drift/SQLite, zero cloud seats).  
   `[Sign in with Google / Apple]` (Cross-device sync via Firebase, reserves 1 of 1,000 public seats).
3. **Card 3 (Push Baseline):** Visual picture selector: `0-5`, `6-15`, `16-30`, `30+`.
4. **Card 4 (Pull Baseline):** Visual picture selector: `None yet`, `1-3`, `4-10`, `10+`.
5. **Card 5 (Anchor Habit & Rest):** Selects daily reminder anchor and weekly rest days (default: 2, maximum: 3).
6. **Card 6 (The First Rep):** Giant button: `[ DO 1 NOW ]`. Tapping triggers the first manga impact cutscene (`DOON!`) and unlocks Chapter 1.

#### Starting Daily Goals
| Push Baseline | Daily Push Goal | Pull Baseline | Daily Pull Goal |
|---|:---:|---|:---:|
| 0–5 reps | 5 | None yet | 3 (Incline rows or dead hangs) |
| 6–15 reps | 15 | 1–3 reps | 3 |
| 16–30 reps | 30 | 4–10 reps | 10 |
| 30+ reps | 50 | 10+ reps | 20 |

*Pull goal can be set to 0 (if no bar is available). Push goal is always at least 1.*

### 5.3 Home View (The Training Deck)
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
- **Status Bar:** Current rank name, Level, XP progress bar, and active flame indicator (`LIT`, `LIT_PENDING`, `DIMMED`, `UNLIT`).
- **Goal Rings:** Custom canvas-rendered concentric ink rings tracking daily Push and Pull targets.
- **Set History Rail:** Compact chips showing sets logged today with one-tap inspection.

### 5.4 3-Tap Logging Flow
1. **Tap 1:** Tap **PUSH** or **PULL**.
2. **Tap 2:** Tap a picture tile (last used variant is automatically highlighted first).
3. **Tap 3:** Adjust rep count with `+1`, `+5`, `+10` stepper or quick dial (prefilled with last reps) and tap **GO**.

**Immediate Visual Feedback:** Manga speedlines, dual impact panel, XP progress animation, and native tactile haptic pulse (`HapticFeedback.heavyImpact()`).  
**Undo Toast:** An ephemeral 6-second `[ UNDO ]` banner allows instant mistake reversal. Any set can also be deleted later from the detailed Day view.

### 5.5 Stats View (D / W / M / Y)
- **Day View:** 24-hour vertical timeline showing exact sets and timestamps (tap any past day to view details).
- **Week View:** 7 dual-column bars (Push in Vermilion `#FF7A45`, Pull in Cyan `#2EC4B6`) against dashed goal lines.
- **Month View:** Ink calendar grid awarding 0 to 3 gold stars per day.
- **Year View:** 12 monthly volume bars, cumulative lifetime reps, and total days shown up.
- **Visual Breakdown:** Exercise variant donut chart and personal best day callouts.

### 5.6 Story & Me Views
- **Story Tab:** Interactive chapter map (locked chapters show countdown: *"3 days to go"*), full-screen vertical panel reader, and unlocked monster bestiary album.
- **Me Tab:** Goal tuning, rest day scheduler, anchor settings, motion/audio toggles, cloud sync status, 1-tap JSON export/import, and account deletion.

---

## 6. Exercise Progression Catalogue

All exercises use integer XP weights ($W \in \mathbb{Z}^+$).

### Push Variations
| Push ID | Name | Weight ($W$) | Visual Cue & Form Standard |
|---|---|:---:|---|
| `push_wall` | Wall Push-Up | 1 | Standing, hands on wall, body at 45 degrees. |
| `push_knee` | Knee Push-Up | 1 | Knees on ground, straight line from knee to shoulder. |
| `push_incline` | Incline Push-Up | 1 | Hands elevated on bench/step. |
| `push_std` | Standard Push-Up | 2 | Hands under shoulders, chest touches floor, elbows 45°. |
| `push_wide` | Wide Push-Up | 2 | Hands placed 1.5x shoulder width apart. |
| `push_close` | Close Push-Up | 2 | Hands shoulder-width, elbows brushing ribs. |
| `push_diamond` | Diamond Push-Up | 3 | Thumbs and index fingers touching under sternum. |
| `push_decline` | Decline Push-Up | 3 | Feet elevated on bench or chair. |
| `push_pike` | Pike Push-Up | 3 | Hips elevated in V-shape, head dips forward of hands. |
| `push_clap` | Clap Push-Up | 3 | Explosive upward push, hands clap before landing. |
| `push_archer` | Archer Push-Up | 4 | One arm extends fully straight out during descent. |
| `push_one_arm` | One-Arm Push-Up | 5 | Single arm push, feet spread, minimal hip rotation. |

### Pull Variations
| Pull ID | Name | Weight ($W$) | Visual Cue & Form Standard |
|---|---|:---:|---|
| `pull_hang` | Dead Hang (3s = 1 rep) | 1 | Active grip hang from bar, shoulders depressed. |
| `pull_row` | Australian Row | 2 | Body angled under low horizontal bar or rings. |
| `pull_band` | Band-Assisted Pull-Up | 2 | Elastic resistance band looped under knee or foot. |
| `pull_negative` | Negative Pull-Up | 3 | Jump to top, 3–5 second controlled eccentric descent. |
| `pull_over` | Standard Pull-Up | 4 | Overhand grip (palms away), chin clears bar. |
| `pull_under` | Chin-Up | 4 | Underhand grip (palms facing you), biceps emphasized. |
| `pull_neutral` | Neutral Grip Pull-Up | 4 | Palms facing each other on parallel bars. |
| `pull_close` | Close-Grip Pull-Up | 4 | Hands spaced 4–6 inches apart on bar. |
| `pull_wide` | Wide-Grip Pull-Up | 5 | Hands placed 1.5x shoulder width apart. |
| `pull_commando` | Commando Pull-Up | 5 | Hands staggered along a single parallel bar. |
| `pull_chest` | Chest-to-Bar Pull-Up | 6 | Explosive pull until clavicle or chest touches bar. |
| `pull_lsit` | L-Sit Pull-Up | 6 | Legs held horizontal at 90 degrees during pull. |
| `pull_archer` | Archer Pull-Up | 7 | Body pulls upward toward one hand, other arm straight. |
| `pull_muscle_up` | Bar Muscle-Up | 8 | Explosive pull-up transitioning over bar into tricep dip. |

---

## 7. Pure Mathematical Logic & Progression Engine

All domain math operates in pure Dart functions with zero dependencies.

### 7.1 DST-Immune Civil Calendar Indexing
Dates are represented as civil strings (`YYYY-MM-DD`). The day index is computed using UTC calendar math:
$$\text{dayIndex} = \left\lfloor \frac{\text{Date.UTC}(Y, M - 1, D)}{86{,}400{,}000} \right\rfloor \in \mathbb{Z}$$
Consecutive local calendar days differ by strictly $+1$, completely immune to 23h/25h Daylight Saving Time transitions and timezone travel. Workout sets with timestamps in the future relative to the device's current local date are excluded from streak evaluation.

### 7.2 XP Calculations and Daily Anti-Overtraining Cap
$$\text{repXP} = \sum (\text{count} \times W)$$
$$\text{goalXP} = \text{goalPush} \times 2 + \text{goalPull} \times 4$$
$$\text{dayXP} = \min(\text{repXP}, 2 \times \text{goalXP}) + (\text{trained} \mathbin{?} 20 : 0)$$
$$\text{level} = \left\lfloor \sqrt{\frac{\text{totalXP}}{50}} \right\rfloor + 1$$

*Example:* 20 standard push-ups ($W=2$) on a 20-rep push goal ($0$ pull goal) yields $\text{repXP} = 40$, $\text{goalXP} = 40$, $\text{dayXP} = \min(40, 80) + 20 = 60\text{ XP}$. This awards Level 2 on Day 1, ~Level 7 after one month, and ~Level 21 after one year.

**Dynamic Projection Rule:** Total XP is always calculated dynamically from active day summaries. XP is **never** stored as an immutable field or static delta on individual sets. Deleting or undoing a set recalculates the day's total cleanly.

### 7.3 Daily Stars
- $\mathbf{1\text{ Star}}$: Trained (completed at least 1 valid rep).
- $\mathbf{2\text{ Stars}}$: Met both daily Push and Pull goals (a goal of 0 counts as met).
- $\mathbf{3\text{ Stars}}$: Met both goals AND completed sets across $\ge 2$ different exercise variants.

### 7.4 Ranks & Auras
| Level Range | Rank Title | Inked Manga Aura |
|:---:|---|---|
| 1–4 | **Spark** | Single glowing white spark above headband |
| 5–9 | **Ember** | Inked orange flame lines radiating from shoulders |
| 10–14 | **Flame** | Dual rising flame wisps enveloping arms |
| 15–19 | **Blaze** | Raging electric blue fire and speedlines |
| 20–29 | **Comet** | Trailing starlight streak following motion |
| 30+ | **Star** | Radiant gold celestial field |

### 7.5 Habit Chain: "Never Miss Twice" Four-State Automaton
```
        [ Trained Today ] --------------------> LIT (Chain = C + 1)
        [ Trained Yesterday, Today Open ] ----> LIT_PENDING (Chain = C)
        [ Missed Yesterday (Miss = 1) ] ------> DIMMED (Chain = C)
        [ Missed 2+ Consecutive Days ] -------> UNLIT (Chain = 0)
```
- **Trained Day:** $\ge 1$ rep logged increments active chain and sets flame to `LIT`.
- **Planned Rest:** Preserves active chain and preserves existing `consecutiveMisses` count (preventing alternating `MISSED` $\to$ `REST` $\to$ `MISSED` streak exploits).
- **First Miss:** Flame dims (`DIMMED`), active chain is held. One rep today restores the chain.
- **Second Miss:** Active chain resets to 0 (`UNLIT`). Lifetime stats, levels, and stars **never decrease**.

### 7.6 Weekly Excuse Beast Boss Fight (Monday to Sunday)
$$\text{dayDamage} = \left\lfloor 100 \times \frac{\min(\text{push}, \text{goalPush}) + \min(\text{pull}, \text{goalPull})}{\text{goalPush} + \text{goalPull}} \right\rfloor$$
$$\text{monsterHP} = 400$$
Meeting daily targets on 4 days during the week deals $4 \times 100 = 400$ damage, defeating the beast at any fitness level. Victory adds the illustrated beast card to the bestiary. An undefeated monster escapes on Sunday midnight with zero penalty.

### 7.7 Adaptive Goal Coach
- Met goals on $\ge 5$ of the last 7 training days: Coach proposes $+10\%$ increase (minimum $+1$).
- Missed goals on $\ge 5$ of the last 7 training days: Coach proposes a smaller goal framed as *"Make it easy."*
- *Goals never change without an explicit tap from the user.*

### 7.8 Permanent Kudos & Recaps
- **Lifetime Milestone Badges:** 100, 500, 1,000, 2,500, 5,000, 10,000 total reps.
- **Variant Mastery Badges:** 50 reps (Bronze), 250 reps (Silver), 1,000 reps (Gold) per variation.
- **Sharable Manga Recaps:** Inked summary cards rendered on-device via Flutter `PictureRecorder` (e.g., *"In March you showed up 18 times and moved 612 reps"*).

---

## 8. Narrative Bible: Ren's Journey

**Setting:** *Greyhollow*, a decaying industrial city where human excuses and self-doubt manifest as shadowy physical beasts.

**Protagonist:** *Ren*, an exhausted 24-year-old night-shift warehouse parcel sorter. Messy black hair, faded hoodie, teal headband. No superhuman bloodline, no magical destiny. One rainy midnight, pushed to the edge of despair, Ren drops to the rooftop and does one push-up.

**Mentor:** *Auntie Mo*, an elderly, taciturn city park groundskeeper who guards a weathered iron pull-up bar.

**The Golden Rule:** *Every day you train, Ren trains. Your days are Ren's days.*

### Season 1: The City (Chapters 1 to 12)
Chapters unlock strictly by **total cumulative days trained** (not streak length):

| Ch | Day | Title | Beast | Inked Panel Captions & Dialogue |
|:---:|:---:|---|---|---|
| 1 | 1 | *The First One* | Snooze Slime | *"Too tired to change."* / Ren drops down: *"Just one."* / *DOON!* / *"...That counted."* |
| 2 | 3 | *Again* | Tomorrow Imp | Imp whispers: *"Do it tomorrow!"* / Ren: *"I am. And today."* |
| 3 | 7 | *The Rusty Bar* | Couch Golem | *"I can't even do one pull-up."* / Mo points: *"Hang anyway."* |
| 4 | 14 | *Cold Rain* | Rain Wraith | *"Nobody would know if I skipped."* / Ren: *"I would."* |
| 5 | 21 | *The Feed* | Scroll Serpent | Glowing phone screen: *"One more video."* / Ren sets phone down: *"One more rep."* |
| 6 | 30 | *One Month* | Doubt Twin | *"Nothing looks different in the mirror."* / Mo silently reveals the marked calendar. |
| 7 | 45 | *The Miss* | Guilt Hound | Ren sitting in rain: *"I missed yesterday. It's ruined."* / Mo: *"Once is rain. Get up."* |
| 8 | 66 | *Automatic* | Friction Knight | Ren reaches the park bar without thinking. *"When did my feet start walking here?"* |
| 9 | 90 | *The Stronger Ones* | Comparison Peacock | Looking at gifted athletes: *"They're stronger."* / Ren: *"Than yesterday's me?"* |
| 10 | 150 | *The Plateau* | The Flat King | Rep numbers stall for two weeks. Auntie Mo nods: *"Change the grip."* |
| 11 | 250 | *Quiet Power* | Ego Titan | A delivery vehicle stalls on a steep hill. Ren calmly steps in and pushes it up. No applause. |
| 12 | 365 | *One More* | The Great Someday | Ren meets an exhausted, hesitant stranger at the park entrance. Ren smiles: *"Start with one."* |

### The Three Seasons Epic Arc
| Season | Days Trained | Narrative Arc | Ren's Transformation | Final Boss |
|---|:---:|---|---|---|
| **1. The City** | 1–365 | Conquering your own internal excuses | Reliable | The Great Someday |
| **2. The World** | 366–730 | Battling external storms, mountains, deserts | Unshakeable | The Endless Winter |
| **3. The Stars** | 731–1095 | Celestial training, gravity wells, cosmic void | Strongest | The Empty Throne |

**The Season 3 Climax:** Ren achieves the capability to move a moon and feels empty, until the stranger from Chapter 12 sends a simple message: *"I did one today."* Strength was never the destination—showing up was.

---

## 9. Manga Visual Design System

```
+-------------------------------------------------------------+
|  PALETTE TOKENS                                             |
|  Background:   #12131A (Deep Charcoal Manga Ink)            |
|  Surface:      #1E2030 (Dark Slate Panel Card)              |
|  Text High:    #F5F3EE (Newsprint Off-White)                |
|  Push Accent:  #FF7A45 (Fiery Manga Vermilion)              |
|  Pull Accent:  #2EC4B6 (Electric Cyan)                      |
|  Gold Accent:  #FFC93C (Mastery Star Gold)                  |
+-------------------------------------------------------------+
```

- **Manga Aesthetics:** Black ink borders (2px/3px), halftone screentone dot shaders, high-contrast gutters.
- **Sound Words:** Inked Katakana/English foley text (`DOON!` for push, `HUP!` for pull, `RANK UP!` with screen-clearing ink slash under 2 seconds).
- **Responsive Layout:** Adaptive Navigation Bar ($<600\text{dp}$) $\leftrightarrow$ Side Navigation Rail ($\ge 600\text{dp}$).
- **Accessibility & Touch Targets:** All interactive touch targets $\ge 56\text{dp} \times 56\text{dp}$. Single-thumb reachable bottom interaction zone. Full `prefers-reduced-motion` compliance. Sound disabled by default.

---

## 10. Multi-Platform Architecture & Engineering Patterns

```
                                  +------------------------------+
                                  |     Flutter UI (Riverpod)    |
                                  +--------------+---------------+
                                                 |
                                                 v
+------------------------------------------------------------------------------------------------+
|                                    PORTS INTERFACE LAYER                                       |
|                                abstract class TrainingStore                                    |
+--------------------------------+-------------------------------+-------------------------------+
                                 |                               |
                                 v                               v
             +---------------------------------------+  +--------------------------------+
             |   LocalStore (Drift / SQLite WAL)     |  |   FirebaseStore (Cloud Sync)   |
             |   - Native: Direct C-bindings         |  |   - cloud_firestore (Spark $0) |
             |   - Web: Wasm Virtual File System     |  |   - firebase_auth (Google Sign)|
             |   - Multi-tab BroadcastChannel        |  |   - 1 doc/day + 1 doc/year     |
             +---------------------------------------+  +--------------------------------+
```

### 10.1 Abstract `TrainingStore` Port Interface
```dart
abstract class TrainingStore {
  String get mode; // 'local' or 'firebase'
  Future<UserProfile?> getProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> logSet(String civilDate, SetEntry set);
  Future<void> deleteSet(String civilDate, String setId);
  Stream<DayDocument?> watchDay(String civilDate);
  Stream<YearDocument?> watchYear(String year);
  Future<String> exportBackupJson();
  Future<void> importBackupJson(String jsonString);
  Future<void> resetAllData();
}
```

### 10.2 Local Persistence: Drift (SQLite WAL Native & Wasm Web)
- **Native Platforms (iOS, Android, Desktop):** Direct C-bindings to SQLite in Write-Ahead Logging (WAL) mode via `drift` and `sqlite3_flutter_libs`. Provides true ACID multi-threaded transactions and 100% immunity to iOS WebKit 7-day storage evictions.
- **Web PWA Platform:** Drift compiles to WebAssembly with an IndexedDB-backed Virtual File System (VFS) and synchronizes across tabs using `web.BroadcastChannel('one_more_bus')`.

### 10.3 Cloud Sync: Firebase Spark Tier ($0 Cost)
- **1 Doc/Day + 1 Doc/Year Pattern:**
  - `users/{uid}/days/{YYYY-MM-DD}` stores detailed sets keyed by ID (`sets: { [id]: { ex, reps, at, tz } }`).
  - `users/{uid}/years/{YYYY}` stores summary counts (`d: { [MMDD]: { e: { [ex]: reps }, gp, gu } }`).
- **Atomic Batch Commit:** Sets are committed via non-blocking `WriteBatch` updating day and year documents simultaneously.

### 10.4 Firestore Security Rules (Seat & Data Protection)
```protobuf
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

### 10.5 Platform-Aware Polish
- **iOS Platform:** Native back-swipe navigation, Cupertino-style picker modals, Apple Sign-In support, and `UIImpactFeedbackGenerator` haptics.
- **Android Platform:** Material 3 color accents, Predictive Back gestures, Google Sign-In, and `HapticFeedbackConstants`.
- **Web PWA:** Out-of-the-box `manifest.json`, WebAssembly CanvasKit rendering optimization, and persistent Service Worker precaching.

### 10.6 Future watchOS Strategy (Apple Watch Bridge)
The clean separation of domain logic from UI widgets via Riverpod enables an eventual native **SwiftUI watchOS companion app** to communicate via Apple's `WatchConnectivity` framework:
```
[ Apple Watch (SwiftUI) ]
         |
    WCSession (User Info Transfer / Interactive Messaging)
         v
[ iOS Host Runner (AppDelegate.swift) ]
         |
   Flutter MethodChannel('one_more_watch_channel')
         v
[ Riverpod WorkoutNotifier -> TrainingStore.logSet() ]
```
The watchOS app functions as a 1-tap rapid wrist logger (`[ +10 Push ]`), passing raw sets directly to the phone's `TrainingStore`.

### 10.7 Flutter Web Engine Optimization & Instant Manga Splash Loader
To eliminate the perceived wait of Flutter Web's ~2 MB CanvasKit/Wasm engine cold-load:
- **Instant HTML5/CSS3 Inked Loader:** `web/index.html` renders an ultra-lightweight ($<10\text{ KB}$, $<50\text{ms}$ first paint) pure CSS manga splash screen featuring Ren's inked rooftop silhouette and an animated screentone progress bar (*"Forging the bar..."*). The user receives immediate visual feedback while the WebAssembly canvas compiles.
- **Wasm & SkWasm Compilation:** Built via `flutter build web --wasm --release`, taking advantage of direct garbage collection and optimized canvas draw calls.
- **Aggressive Service Worker Precaching:** The service worker permanently caches `canvaskit.wasm` and compiled Dart bytecode, reducing all subsequent launches (warm loads & installed PWA) to **0 bytes transferred** and sub-second boot times.

### 10.8 Zero-Rewrite Native Ad Readiness (Google AdMob)
To prepare for future App Store and Google Play monetization without altering core application logic:
- **Abstract Ad Interface:** `lib/adapters/ads/ad_service.dart` defines a clean contract (`showInterstitialOnBeastDefeat()`, `showBanner()`).
- **Platform Guard:**
  - On Web (`kIsWeb == true`): Bound to `NullAdService` (zero ads, zero external script overhead on mobile web).
  - On Native Mobile (`kIsWeb == false`): Bound to `AdMobService` using the official `google_mobile_ads` package when compiled for iOS/Android stores.
- **Monetization Invariant:** Core habit tracking and 3-tap set logging are never interrupted by ads. Optional rewarded/interstitial ads trigger exclusively upon weekly monster boss defeats or chapter unlock screens.

---

## 11. Hosted Operations & Spark Free-Tier Economics

Running on Firebase Spark without a billing account guarantees $0 cost:

| Resource | Free Daily Quota | ONE MORE Usage at 1,000 Seats |
|---|:---:|:---:|
| **Firestore Reads** | 50,000 / day | ~5,000 to 10,000 reads/day (1 read per open via year summary) |
| **Firestore Writes** | 20,000 / day | ~10,000 writes/day (2 writes per set, ~10 sets/day) |
| **Firestore Storage** | 1 GiB total | ~200 MB for 1,000 active users over 1 year |
| **Authentication** | 50,000 MAU | 1,000 MAU |

- **Capacity Guard:** Initial deployment sets `maxSeats: 300` on `/meta/capacity`. After two weeks of read/write telemetry, increase toward `1,000`.
- **Seats Full Handling:** If seats are exhausted, Ren holds an inked *"Dojo Full"* sign with direct buttons for `[ Train on this Device ]` and `[ Self-Host Guide ]`.

---

## 12. Repository Governance, Packaging & Self-Hosting

### 12.1 Licensing
- **Codebase:** [PolyForm Noncommercial License 1.0.0](LICENSE).
- **Creative Media (Art, Panels, Audio):** [CC BY-NC-SA 4.0](LICENSE-ASSETS).
- **Name & Trademark:** "ONE MORE" and associated logos are reserved.

### 12.2 Hardened Multi-Stage Dockerfile
```dockerfile
# Stage 1: Build Flutter Web assets
FROM ghcr.io/cirruslabs/flutter:stable AS builder
WORKDIR /app
COPY pubspec*.yaml ./
RUN flutter pub get
COPY . .
RUN flutter build web --wasm --release

# Stage 2: Unprivileged Distroless/Alpine Nginx
FROM nginxinc/nginx-unprivileged:alpine
COPY security-headers.conf /etc/nginx/security-headers.conf
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/build/web /usr/share/nginx/html
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
```

`security-headers.conf`:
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

---

## 13. Incremental Build Milestones & TDD Verification Gates

```
lib/
  domain/       # Pure Dart: calendar, progression, streak, stars, monsters, coach
  ports/        # training_store.dart
  adapters/     # local_drift_store.dart, firebase_store.dart
  content/      # exercises.dart, chapters.json, monsters.json
  ui/           # adaptive screens, manga widgets, inked canvas art
test/           # 100% unit and property tests
```

| Milestone | Deliverables | Verification Gate |
|---|---|---|
| **M1: Pure Domain & LocalStore** | Dart project setup, domain rules, Drift SQLite local store | `flutter test` passes all domain invariants |
| **M2: Adaptive 3-Tap Logger** | Adaptive Navigation, Onboarding, 3-tap logger, undo toast | 3 taps to log; functions offline in Airplane Mode |
| **M3: Manga Charts & Ranks** | Inked canvas D/W/M/Y charts, star ranks, kudos badges | Totals match logged sets exactly |
| **M4: Ren's Story & Bestiary** | Season 1 chapters 1–12, weekly monsters, impact cutscenes | Chapter 1 unlocks on Rep 1 |
| **M5: Firebase Cloud & Sync** | Firestore store adapter, `/meta/capacity` seat rule, sync merge | Emulator tests pass; seat 1,001 rejected cleanly |
| **M6: Multi-Platform Release** | Docker container, PWA manifest, self-hosting runbooks | Stranger runs app from README in 2 commands |

### M1 Verification Test Cases
| Input Case | Expected Result |
|---|---|
| Goals 20/0, 20 `push_std` ($W=2$) | 60 XP, Level 2, 2 Stars, Monster Damage 100 |
| Goals 20/0, 500 `push_std` | 100 XP (Daily cap clamped at $2 \times \text{goalXP} + 20$) |
| 1 `push_wall` ($W=1$) | 21 XP |
| Goals 50/20, 50 `push_std` + 20 `pull_over` ($W=4$) | 200 XP, Monster Damage 100 |
| Train Mar 1–2, view Mar 4 | Chain 2, Flame `DIMMED` |
| Train Mar 1–2, view Mar 5 | Chain 0, Flame `UNLIT` |
| Train Mar 1, Miss 2, Rest 3, Miss 4, view 5 | Chain 0 (Rest day prevents exploit) |
| Goals met on 4 days in one week | Weekly Beast Defeated |
| Future-dated workout set | Excluded from active chain calculation |

---

## 14. Product Backlog

| # | User Story | Definition of Done |
|:---:|---|---|
| **US-01** | As a guest, I log workouts without an account. | Local Drift store initializes offline; zero cloud network calls. |
| **US-02** | As Sam, I want 1 rep to preserve my daily habit. | Logging $\ge 1$ rep sets flame to `LIT` and increments active chain. |
| **US-03** | As Sam, I want to miss a day without shame. | 1 missed day dims flame; 2 missed days resets chain; lifetime XP and levels never decrease. |
| **US-04** | As a user, I want to log a set in 3 taps. | Large picture tiles and rep stepper allow logging within 3 seconds. |
| **US-05** | As a user, I want to log workouts without internet. | Fully operational in Airplane Mode; persists reliably across app restarts. |
| **US-06** | As a user, I want to undo an accidental entry. | 6-second undo button atomically reverses logged reps and day summaries. |
| **US-07** | As Lina, I want XP to reflect difficulty without burnout. | Exercise weights apply correctly; daily rep XP is capped at $2 \times \text{goalXP}$. |
| **US-08** | As a user, I want to unlock manga story chapters. | Chapters 1–12 unlock by total days trained; panels read with inked manga aesthetics. |
| **US-09** | As a user, I want to battle weekly excuse beasts. | Weekly rep volume damages beast HP; victory awards card to bestiary album. |
| **US-10** | As a desktop user, I want an adaptive interface. | Layout shifts cleanly from phone bottom navigation to desktop side navigation rail. |
| **US-11** | As a user, I own my data completely. | 1-tap JSON export and import restores complete workout history. |
| **US-12** | As a self-hoster, I want to run the app in 2 commands. | Docker and static hosting guides run cleanly on a fresh machine. |

---

## 15. Release Checklist
- [ ] No billing account attached to Firebase project (guaranteed $0 cost).
- [ ] Firestore security rules deployed; `/meta/capacity` initialized with `{ count: 0, maxSeats: 300 }`.
- [ ] Zero Firebase SDK code executed when running in `local` mode.
- [ ] Offline logging verified on physical iOS and Android devices in Airplane Mode.
- [ ] Account deletion removes day documents, year summaries, profile, and auth user.
- [ ] All manga artwork, dialogue, and character lore verified original; `CREDITS.md` complete.
- [ ] Zero API keys or secrets in git commit history.
- [ ] 5 real beginner users complete onboarding and log first rep without verbal instruction.

---

## 16. Failure-Mode & Edge-Case Defense Matrix

| ID | Failure Mode | Root Cause | Systemic Defense in v1.2 |
|:---:|---|---|---|
| **FM-01** | **iOS WebKit Storage Eviction** | Safari clears non-installed browser data after 7 days of inactivity. | Drift/SQLite native storage on iOS app; PWA prompt for Home Screen installation and 1-tap JSON backups. |
| **FM-02** | **Spark Read Quota Exhaustion** | Querying all past workout documents on app open. | Strict 1-doc/day + 1-doc/year architecture; app opens read only the single year summary document. |
| **FM-03** | **Undo-Unlock Typos** | User enters 1,000 reps by typo, unlocking all chapters before undoing. | Reps clamped to $1 \le \text{reps} \le 200$; chapter unlocks latch only after 6-second undo window expires. |
| **FM-04** | **DST 23h/25h Streak Corruption** | Dividing local epoch milliseconds by $8.64 \times 10^7$. | Pure UTC civil calendar indexing: $\lfloor \text{Date.UTC}(Y, M-1, D) / 86{,}400{,}000 \rfloor$. |
| **FM-05** | **Seat Limit Bypass** | Unauthenticated or malicious users creating profiles without seats. | Firestore rule requires atomic single-batch profile creation and `/meta/capacity` increment. |
| **FM-06** | **Static per-Set XP Under Deletes** | Storing XP statically on set records and subtracting on delete. | XP is never stored on sets; total XP is projected dynamically from active sets and daily caps. |
