# Deep Architectural & Engineering Audit: aroucadi/one-more

> **Repository:** `aroucadi/one-more`  
> **Audit Scope:** Milestone 1 Pure Dart Domain Core (`packages/domain/`) & Monorepo Workspace / Container Infrastructure  
> **Target Specification:** `ONE_MORE_product_spec.md` (v1.3, §0–§8) & Repository Architecture Manifests  
> **Composite Audit Score:** **`66.7 / 100` — NO-GO FOR MILESTONE 1 FREEZE** *(Block M1 Tag Pending P0 Streak Automaton, Dart 3.6 Workspace SDK & Container Build Remediations)*

---

## 1. Executive Score Table & Strict Evidence Boundary

| Audit Pillar | Weight | Score (0–100) | Weighted | Severity Ceiling | Executive Assessment |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Code Craft & Dart Architecture** | 25% | **`68 / 100`** | `17.00` | **P0 (Critical)** | Zero runtime dependencies in `packages/domain/pubspec.yaml:1-12` and zero Flutter/Drift/Firebase imports in inspected `.dart` files. Blocked by invalid `sdk: '>=3.5.0 <4.0.0'` workspace constraint (`pubspec.yaml:5`), missing `analysis_options.yaml` strict modes, missing §7.5–§7.8 domain projections (`domain.dart:4-19`), and `DESIGN.md` / `REUSE.toml` drift. |
| **Mathematical Rigor** | 30% | **`72 / 100`** | `21.60` | **P0 (Critical)** | Pure-integer Heron `isqrt`, `calculateLevel`, `calculateRank`, `goalXP` clamping, `dayXP` `2x` ceiling, and `DayLog.stars` are formally exact across 64-bit VM and 53-bit `dart2js`. Blocked by an **unsound `daysBetween >= 7` fast-forward** in `streak.dart:67,74`, unbounded multi-set `repXP` accumulation (`progression.dart:126-137`), and missing `asOfDate` cutoff on weekly monster damage (`domain_test.dart:176-179`). |
| **Systems Safety & Determinism** | 25% | **`74 / 100`** | `18.50` | **P1 (High)** | Deterministic date injection (`asOfDate`) with zero `DateTime.now()` or platform I/O leakage. Exposed to a synchronous **`2.93M`-iteration UI isolate / JS event-loop DoS** (`streak.dart:85-106`), mutable `List<WorkoutSet>` aliasing + missing structural equality (`progression.dart:16-24,63-74`), and missing VM+Chrome CI parity (`dart_test.yaml`). |
| **Infrastructure & Repo Hygiene** | 20% | **`48 / 100`** | `9.60` | **P0 (Critical)** | Good `nginx-unprivileged` runtime base, `.gitignore:9` (`!pubspec.lock`), `nginx.conf:17-50` security headers, and `firestore.indexes.json` exemptions. Blocked by deterministic `docker build` failure against a virtual workspace root (`Dockerfile:12,17`), dropped `FIREBASE_SENDER_ID`, omitted `--no-web-resources-cdn`, layer-cache busting (`Dockerfile:6-14`), and `.dockerignore` traps. |
| **Composite M1 Readiness** | **100%** | — | **`66.7 / 100`** | **NO-GO (P0)** | Core XP/level arithmetic is high-craft, but M1 freeze is blocked until P0 defects `[DOM-MATH-01]`, `[ARCH-01]`, and `[INFRA-01]` are resolved. |

### Forensic Evidence Boundary (Reconciled Multi-Slice Inspection)

To ensure strict non-fabrication across the mathematical/domain and workspace/infrastructure audit vectors, every finding is anchored to its exact verification status:

| Repository Artifact | Inspection Coverage | Verification Verdict |
| :--- | :--- | :--- |
| `packages/domain/lib/domain.dart` | **100% Inspected** (20 lines) | **VERIFIED** — Pure Dart barrel; exposes omission of §7.5 `RestDaySchedule` & §7.6–§7.8 projections. |
| `packages/domain/lib/src/streak.dart` | **100% Inspected** (109 lines) | **FAILED (P0 + P1)** — Unsound `>= 7` gap shortcut (`67, 74`) + linear-span DoS (`85-106`). |
| `packages/domain/lib/src/progression.dart` | **100% Inspected** (166 lines) | **CONDITIONAL PASS (P1 + P2)** — `isqrt`/XP/stars verified; `repXP` overflow + mutable `sets` aliasing. |
| `packages/domain/test/domain_test.dart` | **Inspected** (lines 1–~395) | **PARTIAL PASS** — Spec Cases 1–9, 28 catalogue variants, `CivilDate` bounds & `isqrt` verified; DST & streak schedule-transition tests missing. |
| `pubspec.yaml` & `packages/domain/pubspec.yaml` | **100% Inspected** (8 & 12 lines) | **FAILED (P0)** — Zero runtime deps confirmed, but `sdk: '>=3.5.0 <4.0.0'` is invalid for Dart 3.6+ `workspace` resolution. |
| `Dockerfile`, `.dockerignore`, `nginx.conf`, `.gitignore`, `REUSE.toml`, `firestore.indexes.json`, `env.example.json` | **100% Inspected** | **FAILED (P0 + P1)** — Container build fails against virtual root; `FIREBASE_SENDER_ID` & `--no-web-resources-cdn` omitted; `REUSE.toml` incomplete. |
| `README.md`, `CREDITS.md`, `LICENSE-ASSETS`, `docs/DESIGN.md`, `docs/art_direction/README.md`, `docs/audits/README.md` | **100% Inspected** | **DRIFT DETECTED (P2)** — YAML vs. prose color split-brain, `DAILY BOSS` vs. Weekly Monster, `RUN 10K` vs. Push/Pull scope, Saitama IP contradiction, dangling spec/license links. |
| `packages/domain/lib/src/{calendar,catalogue,monsters}.dart` | **Behaviorally Inferred via Exports & Tests** (`domain_test.dart:176-373`) | **CALL-SITE VERIFIED / AST UNINSPECTED** — 28 variants, Gregorian bounds, and `calculateWeekDamage` tested; internal Hinnant math, `const` map immutability, and `asOfDate`/`denom <= 0` guards require direct AST verification. |

---

## 2. Consolidated Findings Across Vectors 1–5

### Vector 1: Mathematical Rigor, Safe Arithmetic & Domain Invariants

#### 1.1 Formally Proven Domain Invariants (`packages/domain/lib/src/progression.dart`)
1. **Exact Integer Square Root `isqrt(int n)` (`progression.dart:30-43`):**
   Heron's integer recurrence $x_{k+1} = \lfloor (x_k + \lfloor n / x_k \rfloor) / 2 \rfloor$ initialized at $x_0 = \lfloor n / 2 \rfloor$ for $n \ge 4$ satisfies:
   - **Lower-Bound Invariant ($x_k \ge r := \lfloor \sqrt{n} \rfloor$):** Writing $x_k = r + d$ ($d \ge 0$) with $n \ge r^2$:
     $$x_k + \left\lfloor \frac{n}{x_k} \right\rfloor \ge r + d + \left\lfloor \frac{r^2}{r + d} \right\rfloor = 2r + \left\lfloor \frac{d^2}{r + d} \right\rfloor \ge 2r \implies x_{k+1} \ge r$$
   - **Exactness Upon Termination:** Loop exit $x_1 \ge x_0 \iff \lfloor n / x_0 \rfloor \ge x_0 \iff x_0^2 \le n \iff x_0 \le r$. Combined with $x_0 \ge r$, termination yields $x_0 = \lfloor \sqrt{n} \rfloor$ identically.
   - **Cross-Runtime Safe-Integer Immunity:** Because $f(x) = x + n/x$ is strictly increasing on $[\sqrt{n}, n/2]$, every intermediate numerator obeys $x_k + \lfloor n / x_k \rfloor \le \lfloor n / 2 \rfloor + 2$ with zero bitwise operators (`<<`, `>>`, `&`, `|`, which truncate to 32 bits under `dart2js`). Thus `isqrt` is exact across $[0, 2^{63}-1]$ on 64-bit Dart VM/`dart2wasm` and across $[0, 2^{53}-1]$ (`9,007,199,254,740,991`) on Flutter Web (`dart2js`).
2. **Level Curve, Rank Partition & Goal Clamping (`progression.dart:47-165`):**
   - Since $\lfloor \sqrt{x / 50} \rfloor = \operatorname{isqrt}(\lfloor x / 50 \rfloor)$ for all $x \in \mathbb{Z}_{\ge 0}$, `calculateLevel(totalXP)` matches Spec §7.2 across all quadratic boundaries $50(L - 1)^2$, and `calculateRank(level)` forms a total, gap-free partition (`Spark [..4]`, `Ember [5..9]`, `Flame [10..14]`, `Blaze [15..19]`, `Comet [20..29]`, `Star [30+]`).
   - `effectiveGoalPush = goalPush.clamp(1, 10000)` and `effectiveGoalPull = goalPull.clamp(0, 10000)` guarantee strictly positive `goalXP` ($\ge 2$) and bounded `2 * goalXP` (`<= 120,000`).
   - Decay-free monotonicity (`README.md:25`) is preserved structurally: XP, level, and stars are pure folds over active sets (missed days never subtract earned XP, while user undo/delete cleanly recomputes without locking in accidental `99,999`-rep typos).

---

#### 1.2 `[DOM-MATH-01]` (P0 Critical): Unsound `daysBetween >= 7` Shortcut Corrupts Streak Automaton Across Rest-Day Schedule Changes
- **Location:** `packages/domain/lib/src/streak.dart:65-76`
  ```dart
  for (var i = 1; i < trainedDates.length; i++) {
    if (trainedDates[i - 1].daysBetween(trainedDates[i]) >= 7) {
      startIndex = i;
    }
  }
  final lastTrained = trainedDates.last;
  if (lastTrained.daysBetween(asOfDate) >= 7) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }
  ```
- **Mathematical Disproof:** `streak.dart:63-64` assumes at most 3 planned rest days can exist in *any* sliding 7-day window. Under Spec §7.5 (*"Up to 3 weekdays may be marked as planned rest days... stored with a start date, so changing them does not rewrite the past"*), two consecutive ISO weeks can each legally have $\le 3$ rest days clustered across the Sunday $\to$ Monday boundary (`{Fri, Sat, Sun}` in Week 1 followed by `{Mon, Tue, Wed}` effective Monday of Week 2 = **6 consecutive planned rest days**):
  - **Counterexample A (Interior Gap = 8 Days,Silent Chain Erasure):**
    - Train **Day 0 (Thu W1)**; Planned Rest **Days 1–6** (`Fri W1..Wed W2`); Miss **Day 7 (Thu W2)**; Train **Day 8 (Fri W2)** (`asOfDate = Day 8`).
    - **True Spec §7.5 Automaton:** Day 0 `(1, 0, lit)` $\to$ Days 1–6 `(1, 0, lit)` $\to$ Day 7 `(1, 1, dimmed)` $\to$ Day 8 **`StreakState(chain: 2, miss: 0, flame: lit)`**.
    - **Actual `streak.dart:67` Output:** `Day 0.daysBetween(Day 8) == 8 >= 7` advances `startIndex = 1`, discarding Day 0 and returning **`StreakState(chain: 1, miss: 0, flame: lit)`**.
  - **Counterexample B (Tail Gap = 7 Days, Premature Extinction):**
    - Same schedules; Train **Day 0**, Planned Rest **Days 1–6**, evaluate at **`asOfDate = Day 7`**.
    - **True Spec §7.5 Automaton:** If Day 7 is an untrained non-rest day, state is **`StreakState(chain: 1, miss: 1, flame: dimmed)`** (salvageable on Day 8!).
    - **Actual `streak.dart:74` Output:** `Day 0.daysBetween(Day 7) == 7 >= 7` returns **`StreakState(chain: 0, miss: 0, flame: unlit)`**, wrongfully extinguishing an active streak.
- **Exact Closed-Form Extinction Theorem:** Because every planned rest day acts as the identity function $\operatorname{id}(s) = s$ on `(chain, miss, flame)` and $\operatorname{id} \circ f_{\text{miss}} = f_{\text{miss}} \circ \operatorname{id}$, the interleaving order of rest days and missed days inside any training-free open interval $(d_a, d_b)$ is algebraically irrelevant. Defining missed days strictly inside $(d_a, d_b)$ as:
  $$M(d_a, d_b) = \big(d_a.\text{daysBetween}(d_b) - 1\big) - \big|\{r \in R_{\text{eff}} : d_a < r < d_b\}\big|$$
  a chain active at $d_a$ is extinguished before $d_b$ **if and only if** $M(d_a, d_b) \ge 2$. Similarly, on the half-open tail $(t_{\text{last}}, \text{asOfDate}]$, $M_{\text{tail}} = 0 \implies \text{lit}$, $M_{\text{tail}} = 1 \implies \text{dimmed}$, and $M_{\text{tail}} \ge 2 \implies \text{unlit}$.

---

#### 1.3 `[DOM-MATH-02]` (P1 High): Unbounded Multi-Set `repXP` Overflow & Daily Cap Divergence
- **Location:** `packages/domain/lib/src/progression.dart:83-108, 126-137`
- **Failure Analysis:**
  1. `totalPushReps` (`progression.dart:93`) and `totalPullReps` (`progression.dart:107`) clamp daily category totals to `maxSetReps = 10000`, whereas `repXP` (`progression.dart:126-137`) clamps only **per set** (`min(s.count, maxSetReps)`) and sums across an unbounded `List<WorkoutSet>`. Two sets of `8,000 push_std` (`W = 2`) yield `totalPushReps == 10,000` yet `repXP == 32,000` (16,000 reps). An imported JSON history with `26,844` sets of `10,000 pull_muscle_up` (`W = 8`) exceeds $2^{31} - 1$, and adversarial histories can breach `dart2js` `MAX_SAFE_INTEGER` ($2^{53} - 1$).
  2. **Why Sequential Rep-Capping Would Break CRDT Commutativity:** Naively capping reps in list order (`remainingPushReps`) makes `repXP` depend on set order when mixing exercise weights (e.g., `[8000 push_std (W=2), 8000 push_pike (W=4)]` = `24,000` vs reversed = `36,000`), breaking offline multi-device set-merge commutativity.
  3. **Commutative Monoid Solution:** Accumulate `repXP` via saturating addition `min(maxDailyRepXP, xp + clampedReps * weight)` with `maxDailyRepXP = 130000` (`> max(2 * goalXP) = 120000`). Because $(\mathbb{Z}_{\ge 0}, (a,b) \mapsto \min(M, a+b), 0)$ is a **commutative, associative monoid**, `repXP` and `dayXP` remain strictly invariant across all set permutations while bounding every intermediate sum $\le 210,000$.

---

#### 1.4 `[DOM-MATH-03]` (P1 High): Weekly Monster Future-Date Lookahead, DST Indexing Hazards & Incomplete Spec §7 Surface
- **Locations:** `packages/domain/lib/domain.dart:4-19`, `packages/domain/test/domain_test.dart:176-179, 260`
- **Defects:**
  1. **Future-Date Lookahead (§7.1):** Spec §7.1 requires *"Dates after today are ignored for chain, weekly monster and unlocks."* At `domain_test.dart:176-179`, `WeeklyMonster.calculateWeekDamage(monday: monday, logs: logs)` has no `asOfDate` parameter, allowing future-dated logs within `[monday, sunday]` to inflate monster damage.
  2. **DST-Safety Verification Gap:** `domain_test.dart:260` tests `2026-02-28 -> 2026-03-01` (ordinary February rollover) rather than actual 23-hour Spring-Forward (`2026-03-08` US / `2026-03-29` EU) or 25-hour Fall-Back (`2026-10-25` EU / `2026-11-01` US) transitions, and `calendar.dart`'s internal implementation (pure Hinnant civil-from-days / `DateTime.utc` vs local `Duration(days: 1)` / `difference().inDays`) was outside the direct AST slice.
  3. **Missing Pure Domain Projections:** `domain.dart` omits historical `RestDaySchedule` (§7.5), deterministic weekly monster selection `(weekIndex, earnedCards) -> monsterId` (§7.6), Goal Coach 5-of-7 recommendations (§7.7), Kudos / Variant Mastery milestones (§7.8), and Chapter Unlock thresholds (§8).

---

### Vector 2: Systems Safety, Determinism & Isolation

#### 2.1 `[DOM-SYS-01]` (P1 High): Synchronous `2.93M`-Iteration UI Isolate / Web Event-Loop DoS
- **Location:** `packages/domain/lib/src/streak.dart:82-106`
- **Failure Mode:** `evaluateStreak` steps day-by-day (`addDays(1)`) from `trainedDates[startIndex]` to `asOfDate`. Any log sequence spaced $\le 6$ days apart defeats the `startIndex` heuristic completely. An imported JSON file with one log every 6 days across valid `CivilDate` bounds (`1970-01-01..9999-12-31`) triggers **`2,932,896` synchronous loop iterations** (performing repeated `Map`/`Set` hash lookups and object allocations) directly on Flutter's main UI isolate or the single-threaded browser JS event loop. Even a legitimate 10-year athlete history (`3,650` days) re-scans thousands of calendar days and evaluates `logs[current]?.trained` twice per active day (`streak.dart:52, 86`) on every reactive state rebuild.
- **Resolution:** Replacing the calendar-day loop with the closed-form epoch-day gap automaton (Vector 6, Patch Set A) reduces complexity from $O(\text{asOfDate} - t_0)$ to $O(|L| + |T|\log|T| + |R|\log|R|)$, completely decoupling CPU cost from calendar span.

#### 2.2 `[DOM-SYS-02]` (P2 Medium): Mutable `List<WorkoutSet>` Aliasing & Broken Structural Equality
- **Location:** `packages/domain/lib/src/progression.dart:16-24, 63-74`
- **Failure Mode:**
  1. `DayLog` stores the caller-provided `List<WorkoutSet>` reference directly. During asynchronous UI set logging, 6-second undo timers, or cloud sync merges, mutating the caller's list silently alters `trained`, `dayXP`, and `stars` on an existing `DayLog` instance.
  2. Unlike `StreakState` (`streak.dart:20-29`), neither `WorkoutSet` nor `DayLog` overrides `==` or `hashCode`, falling back to identity comparison (`Object.==`). In Riverpod 2.x state graphs, structurally identical `DayLog` projections evaluate unequal, causing spurious widget rebuilds and sync diff churn.

#### 2.3 `[DOM-SYS-03]` (P2 Low): Unchecked Map Key/Date Invariant, 5x Set Re-Scanning & Missing Multi-Runtime Gate
- **Locations:** `packages/domain/lib/src/streak.dart:50-54`, `packages/domain/lib/src/progression.dart:83-165`, `packages/domain/`
- **Failure Mode:**
  1. `evaluateStreak` trusts `entry.key` without checking `entry.key == entry.value.date`, silently misattributing workouts if a repository caller keys a `DayLog` under the wrong `CivilDate`.
  2. `DayLog.stars` scans `sets` **5 separate times** (`trained` [2 scans via push+pull] + `totalPushReps` + `totalPullReps` + `distinctExerciseIds`).
  3. `packages/domain/` has no `dart_test.yaml` enforcing test execution on both `vm` (64-bit two's complement `int`) and `chrome` (`dart2js` IEEE-754 53-bit `double`-backed `int`).

---

### Vector 3: Code Craft, Strict Dart Isolation & Workspace Architecture

#### 3.1 `[ARCH-01]` (P0 Critical): Invalid Dart SDK Constraint Breaks Pub Workspace Resolution
- **Locations:** `pubspec.yaml:4-8`, `packages/domain/pubspec.yaml:6-9`, `README.md:59`
- **Evidence:** Both root `pubspec.yaml:5` (`workspace: - packages/domain`) and `packages/domain/pubspec.yaml:7` (`resolution: workspace`) declare `sdk: '>=3.5.0 <4.0.0'`.
- **Failure Mode:** Dart Pub Workspaces launched in **Dart 3.6.0** (Flutter 3.27.0). `dart pub get` enforces an explicit language/pubspec feature gate requiring `sdk: '^3.6.0'` (minimum `>=3.6.0-0 <4.0.0`) whenever `workspace` or `resolution: workspace` is present, causing immediate dependency resolution failure.

#### 3.2 `[ARCH-02]` (P1 High): Strict Dart Isolation Confirmed at Runtime — Missing Static Analyzer Strictness
- **Location:** `packages/domain/pubspec.yaml:1-12`
- **Assessment:** `packages/domain/pubspec.yaml` declares zero runtime `dependencies:` (only `dev_dependencies: test: ^1.25.0`), confirming pure Dart isolation at the package boundary. However, neither the workspace root nor `packages/domain/` includes `analysis_options.yaml` or `package:lints`. Without `strict-casts: true`, `strict-inference: true`, and `strict-raw-types: true`, implicit `dynamic` inference and accidental `dart:io` / `dart:html` imports are unguarded in CI.

#### 3.3 `[ARCH-03]` (P2 Medium): Design Token Split-Brain, Scope Drift, IP Contradiction & REUSE 3.2 Gaps
- **Token Split-Brain (`docs/DESIGN.md:4-49` vs `132-170`):** YAML frontmatter specifies M3 tokens (`surface-container: '#1e1f26'`, `primary: '#ffb59a'`, `secondary: '#4fdbcc'`, `tertiary: '#f4bf32'`), whereas prose mandates conflicting hex values (`#1E2030`, `#2E334D`, `#2EC4B6`, `#FFC93C`, `#F5F3EE`).
- **Domain Scope Drift (`README.md:3` vs `docs/DESIGN.md:186, 195`):** `DESIGN.md:186` renders `[ PUSH 100 ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]` (`RUN 10K` requires continuous distance units vs. integer push/pull reps), and `DESIGN.md:195` specifies `DAILY BOSS: Scroll Serpent` against the Weekly Monster domain model.
- **IP Warranty Contradiction (`README.md:120-121`, `CREDITS.md:9` vs `docs/art_direction/README.md:15-17`):** `README.md:121` and `CREDITS.md:9` warrant that all characters and art are strictly original and unaffiliated with *One Punch Man*, while `docs/art_direction/README.md:15-17` describes the canonical Home hero asset (`one_more_bald_hero_split.png`, referenced in `DESIGN.md:204`) as *"Saitama in yellow tee & red gloves"*.
- **REUSE 3.2 Non-Compliance (`REUSE.toml:4-12`):** `REUSE.toml` leaves `pubspec.yaml`, `.dockerignore`, `env.example.json`, `README.md`, `CREDITS.md`, `LICENSE-ASSETS`, `docs/**`, and `assets/one_more_bald_hero_split.png` unmatched, and omits `LICENSES/PolyForm-Noncommercial-1.0.0.txt` and `LICENSES/CC-BY-NC-SA-4.0.txt`.

---

### Vector 4: Latent Failure Modes & Test Completeness

#### 4.1 Milestone 1 Test Completeness Matrix (`packages/domain/test/domain_test.dart`)

| Domain Invariant / Spec Section | Inspected Test Status | Residual Verification Gap |
| :--- | :---: | :--- |
| M1 Core Spec Cases 1–9 (`dayXP`, `2x goalXP` cap, `stars`, `streak`, `monster=400`, future streak) | **COVERED** (`1-194`) | Case 8 (`176-179`) omits future-date exclusion (`> asOfDate`), partial-day floors, and `denom <= 0` guards. |
| `CivilDate` Bounds (`1970..9999`), Leap Years (`2000`/`2024`/`2100`), ISO-8601 Parsing | **COVERED** (`195-275`) | `domain_test.dart:260` tests `2026-02-28 -> 2026-03-01`; lacks real Spring-Forward (`2026-03-08`/`29`) & Fall-Back (`2026-10-25`/`11-01`) DST transitions. |
| 28 Exercise Variants, Weights & Isometric Two-Minute Rule (`pull_hang`, `pull_towel_hang`) | **COVERED** (`277-373`) | Direct AST check of `catalogue.dart` still needed to confirm `const` / `Map.unmodifiable` immutability. |
| Streak Automaton Edge Cases (§7.5) | **GAPS FOUND (P0)** | Missing 6-rest-day week-boundary transition (missed `[DOM-MATH-01]`), dimmed comeback recovery, training on a planned rest day, undo `0`-rep `DayLog`, and `1970..9999` DoS span. |
| `isqrt`, `calculateLevel` & `repXP` Saturation | **PARTIAL** (`375-395+`) | `isqrt` & `50*L^2 ± 1` covered; missing multi-set `repXP` overflow/commutativity tests (`> 27,000` sets). |

#### 4.2 `[BUG-01]` (P1 High): Silent Omission of `FIREBASE_SENDER_ID` in Container Builds
- **Locations:** `Dockerfile:6-10, 17-22` vs `env.example.json:7`, `README.md:91`
- **Failure Mode:** `env.example.json:7` defines `FIREBASE_SENDER_ID` (`FirebaseOptions.messagingSenderId`), but `Dockerfile` passes only 5 of the 6 `ARG`s/`--dart-define`s, silently compiling `String.fromEnvironment('FIREBASE_SENDER_ID')` as `""` in production containers while local `--dart-define-from-file=env.json` builds succeed.

#### 4.3 `[BUG-02]` (P1 High): `.dockerignore` Build-Context Stripping Traps
- **Locations:** `.dockerignore:20, 24-25, 52`
  - **Line `20` (`test/`):** Root-anchored `test/` fails to ignore `packages/domain/test/`, leaking domain test edits into Docker build context and busting layer cache.
  - **Line `25` (`LICENSE*`):** Strips first-party license files before `flutter build web`, silently omitting required PolyForm / CC BY-NC-SA 4.0 notices from Flutter's compiled `NOTICES` (`LicenseRegistry`).
  - **Line `52` (`**/firebase_options.dart`):** Standard `flutterfire configure` output compiles locally but fails inside Docker with `Target of URI doesn't exist`.

#### 4.4 `[BUG-03]` (P2 Low): Broken CLI Commands & Dangling Documentation Links
- `README.md:108` documents `npx workbox-cli generateSW workbox-config.js`, but `workbox-config.js` is absent.
- Relative links to `ONE_MORE_product_spec.md` (`README.md:5, 12, 15`), `LICENSE` (`README.md:6, 113`), `CONTRIBUTING.md` (`README.md:125`), `docs/STAMINA_EXPERIENCE_GUIDE.md` (`README.md:13`), and `docs/audits/2026-12-*.md` (`docs/audits/README.md:5-8`) are broken/missing in the repository tree.

---

### Vector 5: Infrastructure, Containerization & Deployment Hygiene

#### 5.1 `[INFRA-01]` (P0 Critical): Deterministic `docker build` Failure Against Virtual Workspace Root
- **Locations:** `Dockerfile:12, 17` vs `pubspec.yaml:1-8`, `README.md:98-99`
- **Failure Mode:** Root `pubspec.yaml:1-8` (`name: one_more_workspace`) is currently a pure virtual workspace coordinator without a `flutter:` section, `lib/main.dart`, or `web/` directory (expected prior to Milestone 2 UI scaffolding), yet `Dockerfile:17` runs `flutter build web --release` at `/app` and `README.md:98-99` documents `docker build -t one-more .` as operational today. Furthermore, until `[ARCH-01]` (`sdk: '^3.6.0'`) is applied and `dart pub get` generates `pubspec.lock`, `Dockerfile:12` (`COPY pubspec.yaml pubspec.lock ./`) aborts immediately.

#### 5.2 `[INFRA-02]` (P1 High): Missing `--no-web-resources-cdn` Breaks Offline-First & Zero-Tracking Promises
- **Locations:** `Dockerfile:17` vs `README.md:51, 107`
- **Failure Mode:** `README.md:107` includes `--no-web-resources-cdn`, whereas `Dockerfile:17` omits it. In Flutter 3.27.4, omitting `--no-web-resources-cdn` causes the web bundle to fetch CanvasKit Wasm and font fallbacks from `gstatic.com` at runtime—breaking offline cold starts and leaking user IPs to Google CDNs despite `README.md:51`'s *"100% offline... zero tracking"* guarantee.

#### 5.3 `[INFRA-03]` (P1 High): Double Docker Layer-Cache Invalidation
- **Location:** `Dockerfile:6-14`
- **Failure Mode:** Declaring `ARG BACKEND` and `ARG FIREBASE_*` (`lines 6-10`) and copying all of `packages/` (`COPY packages/ ./packages/` at `line 13`) *before* `RUN flutter pub get` (`line 14`) invalidates the dependency download cache on every single `.dart` source edit, unit test edit, or Firebase credential rotation.

#### 5.4 `[INFRA-04]` (P2 Medium): Unquoted Shell Interpolation, Writable Webroot & Healthcheck Noise
- **Locations:** `Dockerfile:18-22, 26, 30`
  - `--dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY}` lacks quotes (`"--dart-define=..."`), exposing shell metacharacters to word-splitting in `/bin/sh -c`.
  - `COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html` (`line 26`) grants the runtime `nginx` worker UID `101` **write ownership** over served static JS/HTML assets; assets should remain root-owned (`--chown=0:0 --chmod=a+rX`) with explicit `USER 101:101`.
  - `wget -qO-` (`line 30`) writes response bodies to stdout every 30s instead of `CMD ["wget", "-q", "--spider", "http://127.0.0.1:8080/healthz"]`.

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### Prioritized Execution Matrix

| ID | Priority | Target File(s) & Lines | Remediation Summary | Verification Gate |
| :--- | :---: | :--- | :--- | :--- |
| **`[DOM-MATH-01]`** | **P0** | `packages/domain/lib/src/streak.dart:34-109` | Replace unsound `>= 7` fast-forward and linear day-walk with exact $O(\|L\| + \|T\|\log\|T\| + \|R\|\log\|R\|)$ closed-form epoch-day gap automaton + §7.5 `RestDaySchedule` support + key/date validation. | Schedule-transition & `1970..9999` DoS unit tests pass on VM & Chrome. |
| **`[ARCH-01]`** | **P0** | `pubspec.yaml:5`, `packages/domain/pubspec.yaml:7` | Upgrade SDK constraint from `'>=3.5.0 <4.0.0'` to `'^3.6.0'` to satisfy Dart Pub Workspace feature gating and generate `pubspec.lock`. | `dart pub get` exits `0` at workspace root and produces `pubspec.lock`. |
| **`[INFRA-01]`** | **P0** | `Dockerfile:1-30`, `README.md:98-99` | Add `domain-verify` Docker build target that runs `dart analyze` + `dart test` in M1 today, and gate the `web` runtime target cleanly with manifest-only `pub get` caching. | `docker build --target domain-verify .` exits `0` in M1 CI. |
| **`[DOM-MATH-02]`** | **P1** | `packages/domain/lib/src/progression.dart:63-165` | Bound `repXP` via commutative saturating monoid (`maxDailyRepXP = 130000`), consolidate 5-pass set scans into 1 pass, wrap `sets` in `List.unmodifiable`, and add structural `==`/`hashCode`. | `30,000`-set overflow, permutation commutativity & immutability tests pass. |
| **`[DOM-MATH-03]`** | **P1** | `packages/domain/lib/src/monsters.dart`, `calendar.dart`, `catalogue.dart` | Inspect sibling ASTs directly: add `CivilDate? asOfDate` future-date filter & `denom <= 0` guard to `WeeklyMonster.calculateWeekDamage`; verify pure UTC/Hinnant math in `CivilDate` and `Map.unmodifiable` in catalogue. | Future-dated set inside `[monday, sunday]` contributes `0` monster damage; DST tests pass. |
| **`[ARCH-02]`** | **P1** | `packages/domain/analysis_options.yaml`, `dart_test.yaml` | Enable `strict-casts`, `strict-inference`, `strict-raw-types`, `package:lints`, and configure `vm` + `chrome` (`dart2js`) test platform parity. | `dart analyze --fatal-infos` and `dart test -p vm,chrome` exit `0`. |
| **`[INFRA-02/03]`** | **P1** | `Dockerfile:6-30`, `.dockerignore:20-52` | Add `FIREBASE_SENDER_ID`, `--no-web-resources-cdn`, `--enforce-lockfile`, move `ARG`s below `pub get`, fix `**/test/` & preserve `LICENSE*` in `.dockerignore`. | `docker build` caches `pub get` across source edits; zero external CDN requests. |
| **`[INFRA-04]` / `[ARCH-03]`** | **P2** | `Dockerfile:18-30`, `REUSE.toml:1-12`, `docs/DESIGN.md`, `docs/art_direction/README.md` | Quote `--dart-define`s, enforce `--chown=0:0 --chmod=a+rX` + `USER 101:101`, expand `REUSE.toml` globs + add `LICENSES/`, reconcile YAML/prose tokens & replace Saitama reference. | `reuse lint` exits `0`; zero IP/token contradictions in docs. |

---

#### Drop-In Remediation Patch Set A (P0 Blockers: Workspace SDK, Closed-Form Streak Automaton & M1 Docker Target)

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -2,7 +2,7 @@
 publish_to: 'none'
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '^3.6.0'
 
 workspace:
   - packages/domain
--- a/packages/domain/pubspec.yaml
+++ b/packages/domain/pubspec.yaml
@@ -4,9 +4,10 @@
 publish_to: 'none'
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '^3.6.0'
 
 resolution: workspace
 
 dev_dependencies:
+  lints: ^5.1.1
   test: ^1.25.0
--- a/packages/domain/lib/domain.dart
+++ b/packages/domain/lib/domain.dart
@@ -14,5 +14,6 @@
 export 'src/streak.dart'
     show
         FlameState,
+        RestDaySchedule,
         StreakState,
         evaluateStreak;
--- a/packages/domain/lib/src/streak.dart
+++ b/packages/domain/lib/src/streak.dart
@@ -1,5 +1,7 @@
+import 'dart:math' show max, min;
+
 import 'calendar.dart';
 import 'progression.dart';
 
 enum FlameState { unlit, lit, dimmed }
 
@@ -29,81 +31,202 @@
   int get hashCode => Object.hash(chain, miss, flame);
 }
 
+/// Historical weekday rest schedule effective from [effectiveFrom] onward (Spec §7.5).
+///
+/// Changing rest days appends a new [RestDaySchedule] with a new [effectiveFrom]
+/// date so past streak transitions are never retroactively rewritten.
+class RestDaySchedule {
+  final CivilDate effectiveFrom;
+  final Set<int> weekdays;
+
+  RestDaySchedule({
+    required this.effectiveFrom,
+    required Set<int> weekdays,
+  }) : weekdays = Set<int>.unmodifiable(weekdays) {
+    if (this.weekdays.length > 3) {
+      throw ArgumentError.value(
+        this.weekdays,
+        'weekdays',
+        'At most 3 planned rest weekdays are permitted per schedule (§7.5).',
+      );
+    }
+    for (final day in this.weekdays) {
+      if (day < 1 || day > 7) {
+        throw ArgumentError.value(
+          day,
+          'weekdays',
+          'ISO-8601 weekday must be in 1 (Monday)..7 (Sunday).',
+        );
+      }
+    }
+  }
+}
+
+final CivilDate _unixEpoch = CivilDate(1970, 1, 1);
+
+int _toEpochDay(CivilDate d) => _unixEpoch.daysBetween(d);
+
+/// Maps an epoch day (where 0 == 1970-01-01 Thursday) to ISO weekday 1 (Mon)..7 (Sun).
+int _isoWeekdayFromEpochDay(int epochDay) =>
+    (((epochDay % 7) + 7) % 7 + 3) % 7 + 1;
+
+/// Counts weekdays matching [weekdays] inside closed epoch-day interval [startDay, endDay]
+/// in O(1) pure integer arithmetic without allocating CivilDate instances.
+int _countWeekdaysInClosedRange(int startDay, int endDay, Set<int> weekdays) {
+  if (endDay < startDay || weekdays.isEmpty) return 0;
+  final totalDays = endDay - startDay + 1;
+  final fullWeeks = totalDays ~/ 7;
+  final remainder = totalDays % 7;
+  var count = fullWeeks * weekdays.length;
+  for (var offset = 0; offset < remainder; offset++) {
+    if (weekdays.contains(_isoWeekdayFromEpochDay(startDay + offset))) {
+      count++;
+    }
+  }
+  return count;
+}
+
 /// Evaluates the Never Miss Twice streak automaton up to [asOfDate].
 ///
 /// Invariants:
 /// - Any logs dated strictly after [asOfDate] are ignored (§7.1).
+/// - Validates `entry.key == entry.value.date` to prevent silent map mis-keying.
 /// - If no trained days exist on or before [asOfDate], returns chain: 0, miss: 0, flame: unlit.
-/// - Iterates day by day from the earliest trained day up to [asOfDate].
-/// - If an empty gap between consecutive active days is >= 7 calendar days, the chain
-///   must have been broken, allowing a safe fast-forward.
+/// - Uses exact closed-form interval missed-day counting in O(|L| + |T| log |T| + |R| log |R|)
+///   time with zero calendar-span loop (immune to 1970..9999 CPU DoS and week-boundary
+///   rest-day schedule transitions).
 StreakState evaluateStreak({
   required Map<CivilDate, DayLog> logs,
   required CivilDate asOfDate,
   Set<CivilDate> plannedRestDays = const {},
+  List<RestDaySchedule> restSchedules = const [],
 }) {
-  final trainedDates = <CivilDate>[];
+  final asOfEpoch = _toEpochDay(asOfDate);
+  final trainedEpochs = <int>[];
+
   for (final entry in logs.entries) {
-    if (entry.key.compareTo(asOfDate) <= 0 && entry.value.trained) {
-      trainedDates.add(entry.key);
+    if (entry.key != entry.value.date) {
+      throw ArgumentError(
+        'DayLog key (${entry.key}) does not match DayLog.date (${entry.value.date}).',
+      );
+    }
+    final dayEpoch = _toEpochDay(entry.key);
+    if (dayEpoch <= asOfEpoch && entry.value.trained) {
+      trainedEpochs.add(dayEpoch);
     }
   }
 
-  if (trainedDates.isEmpty) {
+  if (trainedEpochs.isEmpty) {
     return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
   }
 
-  trainedDates.sort();
+  trainedEpochs.sort();
+  final firstTrainedEpoch = trainedEpochs.first;
 
-  // Fast-forward optimization: at most 3 planned rest days can exist in any 7-day
-  // period, so a gap >= 7 days guarantees at least 4 missed days -> chain reset.
-  var startIndex = 0;
-  for (var i = 1; i < trainedDates.length; i++) {
-    if (trainedDates[i - 1].daysBetween(trainedDates[i]) >= 7) {
-      startIndex = i;
+  // Sort explicit rest days strictly inside (firstTrainedEpoch, asOfEpoch].
+  final explicitRestEpochs = <int>[];
+  for (final r in plannedRestDays) {
+    final rEpoch = _toEpochDay(r);
+    if (rEpoch > firstTrainedEpoch && rEpoch <= asOfEpoch) {
+      explicitRestEpochs.add(rEpoch);
     }
   }
+  explicitRestEpochs.sort();
 
-  final lastTrained = trainedDates.last;
-  if (lastTrained.daysBetween(asOfDate) >= 7) {
-    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
+  // Normalize optional historical weekday schedules by effectiveFrom ascending;
+  // if multiple schedules share effectiveFrom, the latest entry wins.
+  final normalizedSchedules = <({int startEpoch, Set<int> weekdays})>[];
+  if (restSchedules.isNotEmpty) {
+    final byEpoch = <int, Set<int>>{};
+    for (final s in restSchedules) {
+      byEpoch[_toEpochDay(s.effectiveFrom)] = s.weekdays;
+    }
+    final sortedKeys = byEpoch.keys.toList()..sort();
+    for (final k in sortedKeys) {
+      normalizedSchedules.add((startEpoch: k, weekdays: byEpoch[k]!));
+    }
   }
 
-  var chain = 0;
-  var miss = 0;
-  var flame = FlameState.unlit;
-
-  var current = trainedDates[startIndex];
-  while (current.compareTo(asOfDate) <= 0) {
-    final isTrained = logs[current]?.trained ?? false;
-    if (isTrained) {
-      chain += 1;
-      miss = 0;
-      flame = FlameState.lit;
-    } else if (plannedRestDays.contains(current)) {
-      // Planned rest day: state unchanged.
-    } else {
-      if (chain > 0) {
-        if (miss == 0) {
-          miss = 1;
-          flame = FlameState.dimmed;
-        } else {
-          chain = 0;
-          miss = 0;
-          flame = FlameState.unlit;
+  var explicitCursor = 0;
+
+  // Counts distinct planned rest days in closed range [rangeStart, rangeEnd]
+  // where rangeStart..rangeEnd contains zero trained days.
+  int countRestInUntrainedClosedRange(int rangeStart, int rangeEnd) {
+    if (rangeEnd < rangeStart) return 0;
+
+    while (explicitCursor < explicitRestEpochs.length &&
+        explicitRestEpochs[explicitCursor] < rangeStart) {
+      explicitCursor++;
+    }
+
+    if (normalizedSchedules.isEmpty) {
+      var count = 0;
+      while (explicitCursor < explicitRestEpochs.length &&
+          explicitRestEpochs[explicitCursor] <= rangeEnd) {
+        count++;
+        explicitCursor++;
+      }
+      return count;
+    }
+
+    var totalRest = 0;
+    for (var i = 0; i < normalizedSchedules.length; i++) {
+      final segStart = max(rangeStart, normalizedSchedules[i].startEpoch);
+      final segEnd = i + 1 < normalizedSchedules.length
+          ? min(rangeEnd, normalizedSchedules[i + 1].startEpoch - 1)
+          : rangeEnd;
+      if (segStart <= segEnd) {
+        totalRest += _countWeekdaysInClosedRange(
+          segStart,
+          segEnd,
+          normalizedSchedules[i].weekdays,
+        );
+      }
+    }
+
+    // Add any explicit one-off rest days not already covered by an active schedule.
+    var schedIdx = 0;
+    while (explicitCursor < explicitRestEpochs.length &&
+        explicitRestEpochs[explicitCursor] <= rangeEnd) {
+      final rEpoch = explicitRestEpochs[explicitCursor++];
+      while (schedIdx + 1 < normalizedSchedules.length &&
+          normalizedSchedules[schedIdx + 1].startEpoch <= rEpoch) {
+        schedIdx++;
+      }
+      final coveredBySchedule = normalizedSchedules[schedIdx].startEpoch <= rEpoch &&
+          normalizedSchedules[schedIdx]
+              .weekdays
+              .contains(_isoWeekdayFromEpochDay(rEpoch));
+      if (!coveredBySchedule) {
+        totalRest++;
+      }
+    }
+    return totalRest;
+  }
+
+  var chain = 1;
+  for (var i = 1; i < trainedEpochs.length; i++) {
+    final prevEpoch = trainedEpochs[i - 1];
+    final currEpoch = trainedEpochs[i];
+    final gapDays = currEpoch - prevEpoch - 1;
+    final restInGap = countRestInUntrainedClosedRange(
+      prevEpoch + 1,
+      currEpoch -