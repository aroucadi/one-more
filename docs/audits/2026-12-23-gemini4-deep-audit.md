# Deep Architectural & Engineering Audit: aroucadi/one-more

**Repository:** `aroucadi/one-more`  
**Target Branch / PR:** PR #11 — `feat/m1-domain-core`  
**Authoritative Spec:** `ONE_MORE_product_spec.md` (v1.3)  
**Executive Verdict:** **NO-GO / HARD HOLD FOR MERGE** — While pure-Dart domain isolation (`packages/domain` has zero Flutter/Drift/Firebase dependencies) and integer `isqrt` progression math establish a solid foundation, **8 P0 defects** (a guaranteed Pub Workspace SDK `>=3.5.0` build failure, unvalidated `CivilDate` silent date rollover breaking equivalence, 5 missing canonical pull exercises, unclamped `goalPush <= 0`, absent 10,000 reps/day overflow guard, `.gitignore` wiping `pubspec.lock` and secret exclusions, and a broken `Dockerfile` targeting a pure-Dart workspace root) plus **P1 algorithmic DoS, rest-day exploit, and IP/licensing risks** block merge.

> **Execution & Evidence Boundary Disclosure**
> 1. **Read-Only Audit Environment:** No filesystem or git write tools are available in this session. All drop-in patches, hardened replacements, and diffs are provided in **Vector 6** for direct commit to `feat/m1-domain-core`.
> 2. **Consolidated Coverage (Stages 1 & 2):** Directly inspected `pubspec.yaml`, `packages/domain/pubspec.yaml`, `packages/domain/lib/domain.dart`, `packages/domain/lib/src/calendar.dart`, `packages/domain/lib/src/progression.dart`, `packages/domain/lib/src/streak.dart`, `packages/domain/test/domain_test.dart` (through line ~370), `analysis_options.yaml`, `dart_test.yaml`, `.gitignore`, `.dockerignore`, `Dockerfile`, `nginx.conf`, `firestore.indexes.json`, `env.example.json`, `REUSE.toml`, `README.md`, `CREDITS.md`, `docs/DESIGN.md`, `docs/art_direction/README.md`, and `ONE_MORE_product_spec.md` (v1.3, §0–§8 Ch. 6).
> 3. **Pending Direct Inspection:** `packages/domain/lib/src/monsters.dart`, `firestore.rules`, `pubspec.lock`, `ONE_MORE_product_spec.md` §9–§13, and `packages/domain/test/domain_test.dart` past line ~370 were absent from both audit snapshots. Zero claims are fabricated regarding unseen files.

---

## Executive Score Table

| Audit Dimension | Score (0–100) | Verdict & Primary Drivers |
| :--- | :---: | :--- |
| **1. Code Craft & API Ergonomics** | **64 / 100** | Clean pure-Dart boundary and strict analyzer modes (`strict-casts`/`inference`/`raw-types`). Degraded by unsealed `CivilDate` missing `parse`/`fromDateTime`/`fromDayIndex`, inverted `daysBetween` sign convention, redundant `Map<CivilDate, DayLog>` key API permitting illegal states, 10× redundant set scans, and design/IP contradictions in docs. |
| **2. Mathematical Rigor & Spec Fidelity** | **60 / 100** | Proven-sound `_integerSqrt` (immune to IEEE-754 drift & `dart2js` bitwise traps), exact rank partitions, and exact 5-branch streak transition table. **Blocked by 5 spec violations:** 23/28 exercises, unclamped `goalPush <= 0`, missing 10,000 reps/day cap, unbounded rest days (>3/wk), and non-canonical `CivilDate` rollover. |
| **3. Systems Safety & Concurrency** | **56 / 100** | Referentially transparent (`asOfDate` injected, zero `DateTime.now()`), immutable collections. **Blocked by:** Pub Workspace SDK `>=3.5.0` build-breaker, $O(d_{\text{now}} - d_{\text{start}})$ UI-isolate CPU DoS in `evaluateStreak`, 64-bit signed int wraparound / `dart2js` 53-bit precision loss on unbounded reps/goals, and lazy `DateTime` `ArgumentError`/overflow in `CivilDate.addDays`. |
| **4. Infrastructure & Contract Hygiene** | **42 / 100** | `firestore.indexes.json` Spark-plan optimization and `nginx.conf` security headers are strong. **Blocked by P0s:** `.gitignore` ignores `pubspec.lock` and drops secret exclusions; `Dockerfile` runs `flutter build web` on a pure-Dart workspace root, drops `FIREBASE_SENDER_ID` & `--no-web-resources-cdn`, and busts layer caching. |
| **Unified Executive Score** | **56 / 100** | **NO-GO FOR MERGE** — Land all P0 and P1 remediations in Vector 6 prior to approval. |

---

## Verification Matrix: All 28 Spec v1.3 Invariants

| ID | Spec Clause | Invariant Summary | Status | Evidence / Defect Reference |
| :--- | :--- | :--- | :---: | :--- |
| **INV-01** | §0.3 | `packages/domain/` has zero Flutter/Drift/Firebase deps | **PASS** | Confirmed via `packages/domain/pubspec.yaml` (only `test` dev dep) |
| **INV-02** | §0.6 | All XP, reps, day indices are pure integers | **PASS** | Pure integer arithmetic & `_integerSqrt` in `progression.dart` |
| **INV-03** | §0.7 | Pure deterministic projections (`asOfDate` injected) | **PASS** | Zero `DateTime.now()` or hidden mutable state |
| **INV-04** | §0.7 | Undo/delete recalculates XP, level, stars, totals cleanly | **PASS** | Pure fold over active `logs` |
| **INV-05** | §0.7 | Story chapters & monster cards latch via G-Set CRDT | **MISSING** | Not yet modeled in inspected `packages/domain/` files |
| **INV-06** | §5.1, §7 | Effective push goal clamped `goalPush >= 1` | **FAIL (P0)** | `calculateGoalXP` clamps `>= 0`; `evaluateStars` unclamped (`[MATH-02]`) |
| **INV-07** | §5.1, §7 | Effective pull goal clamped `goalPull >= 0` | **PARTIAL** | Clamped in `calculateGoalXP`, unclamped in `evaluateStars` & `dayDamage` (`[MATH-02]`) |
| **INV-08** | §5.1, §7.5 | Maximum 3 planned rest days per week | **FAIL (P1)** | `streak.dart:39` accepts unbounded `Set<CivilDate>` (`[MATH-04]`) |
| **INV-09** | §6 | All 12 push variants with exact weights `W ∈ [1, 5]` | **PASS** | `progression.dart:65-142` verified 12/12 |
| **INV-10** | §6 | All 16 pull variants with exact weights `W ∈ [1, 8]` | **FAIL (P0)** | Only 11/16 present; 5 advanced variants missing (`[MATH-01]`) |
| **INV-11** | §7 | Unknown exercise IDs silently ignored (map lookup only) | **PASS** | Strict `catalogue[s.exerciseId]` lookup; no `.startsWith()` |
| **INV-12** | §7 | Negative and zero rep counts ignored | **PASS** | `if (s.count <= 0) continue;` guarded across calculations |
| **INV-13** | §7 | Maximum 10,000 reps/day ceiling against overflow | **FAIL (P0)** | Completely absent (`[MATH-03]`) |
| **INV-14** | §7 | Day is `trained` iff valid rep sum `> 0` (Two-Minute Rule) | **CONDITIONAL** | Valid for normal inputs; breaks under 64-bit wraparound (`[MATH-03]`) |
| **INV-15** | §7.1 | DST-safe UTC calendar indexing (`~/ 86400000`) | **FAIL (P0)** | Unvalidated `CivilDate` silent rollover breaks `==`/`compareTo`/`dayIndex` (`[BUG-02]`) |
| **INV-16** | §7.1 | Dates `> today` ignored for streak, monster, unlocks, XP | **PARTIAL** | Guarded, but vulnerable to `entry.key != log.date` desync (`[MATH-05]`) |
| **INV-17** | §7.2 | `repXP = sum(count * W)`, `goalXP = gp*2 + gl*4` | **FAIL (P0)** | `goalPush <= 0` gives `goalXP = 0`; unbounded `goalPush` overflows (`[MATH-02]`) |
| **INV-18** | §7.2 | `dayXP = min(repXP, 2 * goalXP) + (trained ? 20 : 0)` | **CONDITIONAL** | Exact for valid goals; wrong when `goalPush <= 0` or `goalXP` overflows |
| **INV-19** | §7.2 | `level = floor(sqrt(totalXP / 50)) + 1` | **PASS** | `_integerSqrt` proven exact for all `n >= 0` (`[MATH-06]`) |
| **INV-20** | §7.3 | Stars: `0` untrained, `1` trained, `2` goals met, `3` `>=2` variants | **FAIL (P0)** | `goalPush <= 0` awards 2 stars for 0 push-ups (`[MATH-02]`) |
| **INV-21** | §7.4 | Ranks partition levels cleanly (Spark..Star) | **PASS** | Exact thresholds `[1-4, 5-9, 10-14, 15-19, 20-29, 30+]` |
| **INV-22** | §7.5 | "Never Miss Twice" 5-branch automaton | **PARTIAL** | Transition table exact; fails $O(\Delta\text{days})$ DoS & missing `catalogue` param (`[SYS-01]`) |
| **INV-23** | §7.5 | Rest days stored with start date (non-retroactive history) | **FAIL (P1)** | No `RestSchedule` model/resolver (`[MATH-04]`) |
| **INV-24** | §7.6 | Weekly monster Mon–Sun, `dayDamage` floor, `HP = 400` | **UNVERIFIED** | `monsters.dart` absent; `DayLog.dayDamage` forwards unclamped goals |
| **INV-25** | §7.7 | Goal Coach (5/7 days met -> `+10%` min `+1`, missed -> lower) | **MISSING** | Not yet implemented in inspected files |
| **INV-26** | §7.8 | Kudos (100..10k reps) & variant mastery (50/250/1k) | **MISSING** | Not yet implemented in inspected files |
| **INV-27** | §8 | Story chapter unlock thresholds by `trainedDays` | **MISSING** | Not yet implemented in inspected files |
| **INV-28** | §0.9 | `pubspec.lock` committed, strict lints, Docker/secret hygiene | **FAIL (P0)** | `.gitignore:4` ignores `pubspec.lock` & drops secret exclusions (`[INFRA-01]`) |

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### `[MATH-01]` Silent Data Loss: 5 of 16 Canonical Pull Exercises Missing — **P0**
- **Location:** `packages/domain/lib/src/progression.dart:63-216`, `packages/domain/test/domain_test.dart:257-288`
- **Defect:** `exerciseCatalogue` contains 23 exercises instead of the 28 canonical variants defined in Spec v1.3 §6 (12 push + 16 pull), omitting: `pull_towel` (`W=5`), `pull_chest` (`W=6`), `pull_lsit` (`W=6`), `pull_archer` (`W=7`), and `pull_muscle_up` (`W=8`). Display names also drift (`"Inverted Row"` vs `"Australian row"`, `"Band Pull-down"` vs `"Band assisted"`).
- **Impact:** Because unknown IDs are silently ignored (§7), users logging these 5 variants receive `0` reps, `0` XP, `trained == false`, `0` stars, and a dimmed/broken streak.

### `[MATH-02]` Unclamped `goalPush <= 0` & Unbounded Goal Overflow — **P0**
- **Location:** `packages/domain/lib/src/progression.dart:255-260, 326-330, 347-374`
- **Defects:**
  1. `calculateGoalXP` clamps `goalPush` to `>= 0` instead of `>= 1` (§5.1, §7), producing `goalXP = 0` and capping `dayXP` at `20` instead of `24` when `goalPush == 0, goalPull == 0`.
  2. `evaluateStars` compares raw unclamped `log.goalPush`/`log.goalPull`; `goalPush = 0` awards **2 stars** for `0` push-ups.
  3. `DayLog.dayDamage` forwards unclamped goals to `calculateDayDamage`, risking division-by-zero if `monsters.dart` lacks an independent guard.
  4. Supplying `goalPush = 1 << 62` overflows `2 * goalXP` negative on 64-bit Dart VM, driving `dayXP < 0`.

### `[MATH-03]` Absent 10,000 Reps/Day Overflow Guard — **P0**
- **Location:** `packages/domain/lib/src/progression.dart:262-284, 310-323`
- **Defect:** No daily rep ceiling exists. `[WorkoutSet('pull_muscle_up', 1 << 60)]` overflows `(1 << 60) * 8` to `-9223372036854775808` on Dart VM/`dart2wasm`, and two sets of `1 << 62` wrap `totalPushReps` negative (`trained == false`). On `dart2js`, sums exceeding $2^{53} - 1$ lose integer precision.
- **CRDT-Safe Remediation:** A sequential remaining-budget cap breaks commutativity (`f([A, B]) != f([B, A])`). Use a **bounded saturating monoid** $\oplus_C(a, b) = \min(C, a + b)$ with $C = 10{,}000$ (reps) and $C_{\text{xp}} = 80{,}000$ (`10,000 * 8`), clamping each set's `count` to `[0, 10000]` before multiplication. This is strictly associative, commutative, and overflow-free across 32-bit, 53-bit, and 64-bit targets.

### `[MATH-04]` Missing Effective-Dated `RestSchedule` & Unbounded Rest-Day Exploit — **P1**
- **Location:** `packages/domain/lib/src/streak.dart:37-41, 75-76`
- **Defect:** `evaluateStreak` accepts a flat `Set<CivilDate> plannedRestDays` with no weekly cap (`<= 3` per week, §5.1) and no start-date schedule history (§7.5). Passing 7 rest days/week preserves `FlameState.lit` and `chain > 0` indefinitely with zero workouts.

### `[MATH-05]` Illegal State & Double-Counting via Redundant `Map<CivilDate, DayLog>` Key — **P1**
- **Location:** `packages/domain/lib/src/streak.dart:44-66`, `packages/domain/lib/src/progression.dart:446-462`
- **Defect:** `DayLog` already owns `date`, making `entry.key != entry.value.date` representable. `{ mar1: DayLog(date: mar2), mar2: DayLog(date: mar2) }` double-counts `mar2` in `evaluateProgression`, and `{ mar1: DayLog(date: mar2) }` falsely credits `mar1` as trained in `evaluateStreak`.

### `[MATH-06]` `_integerSqrt` Soundness — **VERIFIED PASS**
- **Location:** `packages/domain/lib/src/progression.dart:377-394`
- **Verification:** Newton's method with $x_0 = \lfloor n / 2 \rfloor$ converges monotonically from above without intermediate overflow for all $n \le 2^{63} - 1$ (VM) and $n \le 2^{53} - 1$ (`dart2js`), and uses zero bitwise shifts (immune to `dart2js` 32-bit truncation).

---

## Vector 2: Systems Safety, Concurrency & Algorithmic Resilience

### `[SYS-01]` Algorithmic CPU DoS (UI-Isolate Freeze) in `evaluateStreak` — **P1**
- **Location:** `packages/domain/lib/src/streak.dart:62-87`
- **Defect:** Iterates day-by-day from the earliest trained date to `asOfDate`, allocating a `CivilDate` (and `DateTime.utc`) per iteration. A corrupted/imported `CivilDate(1, 1, 1)` triggers **~739,680 iterations** per logged set on the Flutter UI isolate (blowing the 8.3–16.6 ms frame budget); extreme dates cause ANR / browser tab hangs.
- **Exact $O(|T| + |R|)$ Optimization (Absorbing-State Fast-Forward):** In the 5-branch automaton, `(chain: 0, miss: 0, flame: FlameState.unlit)` is an absorbing state for every non-trained day. Stepping across a gap $(t_i, t_{i+1})$ between sorted trained dates can `break` immediately upon entering `(0, 0, unlit)` and jump in $O(1)$ to $t_{i+1}$. Under a valid `RestSchedule` ($\le 3$ rest days/week), every 7-day window has $\ge 4$ non-rest days, bounding gap work to $\le 8$ steps (**$O(|T|)$ total** regardless of date span).

### `[SYS-02]` 10× Redundant Set Scanning & Hardcoded Catalogue in `evaluateStreak` — **P2**
- **Location:** `packages/domain/lib/src/progression.dart:224-284, 446-462`, `packages/domain/lib/src/streak.dart:47, 66`
- **Defect:** `evaluateProgression` scans `log.sets` 10 times per day (`calculateDayXP`: 3, `evaluateStars`: 5, `trainedWith`: 2). Consolidating into a single-pass `_DayMetrics.compute` eliminates 90% of loop work. Additionally, `evaluateStreak` hardcodes global `exerciseCatalogue` instead of accepting `catalogue = exerciseCatalogue`, diverging silently from `evaluateProgression` when custom catalogues are supplied.

---

## Vector 3: Code Architecture, API Ergonomics & Product/IP Craft

### `[ARCH-01]` Unsealed `CivilDate` & Missing Boundary Factories — **P1**
- **Location:** `packages/domain/lib/src/calendar.dart:1-58`
- **Defect:** `CivilDate` is neither `final` nor `@immutable`, checks `runtimeType == other.runtimeType`, and lacks `parse(String)`, `tryParse(String)`, `fromDateTime(DateTime)`, and `fromDayIndex(int)`. Upstream Drift/Firestore/UI layers will write ad-hoc ISO parsing and `DateTime` conversions, re-introducing local-vs-UTC timezone bugs.

### `[ARCH-02]` Inverted Sign Convention in `CivilDate.daysBetween` — **P2**
- **Location:** `packages/domain/lib/src/calendar.dart:13-14`
- **Defect:** `daysBetween(other)` returns `other.dayIndex - dayIndex` (opposite of Dart's `DateTime.difference(other)` which returns `this - other`). Without explicit sign-polarity docs, callers easily invert arguments and break streak resets.

### `[ARCH-03]` Transient `DateTime.utc` Allocations & Magic Constant — **P2**
- **Location:** `packages/domain/lib/src/calendar.dart:10-29`
- **Defect:** Uses bare `86400000` instead of `Duration.millisecondsPerDay` and allocates 1–2 `DateTime.utc` objects on every `dayIndex`, `weekday`, `daysBetween`, `startOfWeek`, and `endOfWeek` call. Howard Hinnant's pure-integer civil-day algorithm makes all operations $O(1)$ and zero-allocation.

### `[ARCH-04]` Obsolete Named Library Directive & Incomplete Lint/Test Config — **P2**
- **Location:** `packages/domain/lib/domain.dart:2`, `analysis_options.yaml:1-33`, `dart_test.yaml:1-2`
- **Defects:** `library domain;` triggers `unnecessary_library_name` in Dart 3.4+; `analysis_options.yaml` omits `package:lints/recommended.yaml`, `discarded_futures`, `avoid_equals_and_hash_code_on_mutable_classes`, `close_sinks`, and `analyzer.errors:` escalations; `dart_test.yaml` hardcodes `paths: [packages/domain/test]`, which will silently skip future app/package tests.

### `[ARCH-05]` Design Token Drift, IP/Copyright Exposure & `REUSE.toml` Gap — **P2**
- **Location:** `docs/DESIGN.md:1-60, 117-161`, `docs/art_direction/README.md:11-15`, `REUSE.toml:10`, `docs/notes/viral-campaign-launch.md:30-31`
- **Defects:**
  1. **Copyright/IP Contradiction:** `README.md` and `CREDITS.md` assert strictly original characters (Ren) and disclaim *One Punch Man* affiliation, yet `docs/art_direction/README.md:13-15` directs hero art to depict **"Chibi, deadpan Saitama"** / **"hyper-muscular inked Saitama"** and `docs/DESIGN.md:161` wireframes Saitama's `[PUSH 100][SIT 100][SQUAT 100][RUN 10K]` routine (dropping pull-ups).
  2. **Token Drift:** `docs/DESIGN.md` frontmatter (`#1e1f26`, `#ffb59a`, `#4fdbcc`) conflicts with prose (`#1E2030`, `#FF7A45`, `#2EC4B6`).
  3. **REUSE & Path Hygiene:** `REUSE.toml` covers `assets/creative/**`, missing `assets/one_more_bald_hero_split.png` and `docs/art_direction/*.png`; local Windows paths (`C:\Users\rouca\...`, `file:///d:/rouca/...`) leak in `docs/`.

---

## Vector 4: Latent Bugs & Failure Modes

### `[BUG-01]` Pub Workspace SDK Constraint Build-Breaker — **P0**
- **Location:** `pubspec.yaml:4-8`, `packages/domain/pubspec.yaml:4-7`
- **Failure:** Both files declare `sdk: '>=3.5.0 <4.0.0'` alongside `workspace:` / `resolution: workspace`. Dart Pub Workspaces require a minimum lower-bound SDK constraint of **`>=3.6.0 <4.0.0`**. `dart pub get` / `flutter pub get` fails immediately in local dev and Docker (`Flutter 3.27.4 / Dart 3.6.2`).

### `[BUG-02]` Unvalidated `CivilDate` Silent Rollover Breaks Equivalence — **P0**
- **Location:** `packages/domain/lib/src/calendar.dart:7, 10-20, 37-50`
- **Failure:** `const CivilDate(2025, 2, 29)` silently rolls over inside `DateTime.utc` to `2025-03-01`:
  - `a.dayIndex == b.dayIndex` is `true` and `a.daysBetween(b) == 0`,
  - yet `a == b` is `false`, `a.compareTo(b) == -1`, `a.addDays(0) != a`, and `a.toString()` emits `'2025-02-29'` — corrupting Firestore/Drift keys and `Map<CivilDate, DayLog>` deduplication.

### `[BUG-03]` Corrupt `CivilDate.toString()` on Negative / >4-Digit Years — **P1**
- **Location:** `packages/domain/lib/src/calendar.dart:56-57`
- **Failure:** `CivilDate(-5, 1, 1).toString()` produces `'00-5-01-01'`; `CivilDate(10000, 1, 1)` produces `'10000-01-01'` (11 chars), breaking lexicographical SQLite/Firestore range queries.

### `[BUG-04]` Lazy Unhandled `ArgumentError` & 64-Bit Wraparound in `addDays` — **P1**
- **Location:** `packages/domain/lib/src/calendar.dart:11, 18, 23`
- **Failure:** `CivilDate(300000, 1, 1)` constructs silently and throws lazily on `.dayIndex`/`.weekday`; large `days` in `day + days` silently wraps 64-bit signed int on Dart VM.

### `[BUG-05]` Root `dart test` Fails on Missing `test` Dependency — **P1**
- **Location:** `dart_test.yaml:1-2` vs `pubspec.yaml:1-9`
- **Failure:** Root `pubspec.yaml` declares no `dev_dependencies: test`, causing root `dart test` (pointed at `packages/domain/test`) to fail.

### `[BUG-06]` Dropped `FIREBASE_SENDER_ID` Breaks Firebase Web Mode — **P1**
- **Location:** `Dockerfile:5-10, 16-21` vs `env.example.json:7`
- **Failure:** `Dockerfile` omits `ARG FIREBASE_SENDER_ID=""` and `--dart-define=FIREBASE_SENDER_ID=...`, compiling an empty `messagingSenderId` in `--build-arg BACKEND=firebase` builds.

---

## Vector 5: Infrastructure, Docker, VCS & Deployment Hygiene

### `[INFRA-01]` `.gitignore` Regression Breaks Docker & Drops Secret Exclusions — **P0**
- **Location:** `.gitignore:1-4`, `Dockerfile:12`, Spec §0.9
- **Defect:** `.gitignore` was overwritten with a 4-line template that ignores `pubspec.lock` (breaking `Dockerfile`'s `COPY pubspec.yaml pubspec.lock ./` and violating Spec §0.9) and strips all `.env`, `.env.*`, `env.json`, `*.jks`, `*.keystore`, `*.p12`, `google-services.json`, and `GoogleService-Info.plist` exclusions.

### `[INFRA-02]` `Dockerfile` Targets Pure-Dart Workspace Root — **P0**
- **Location:** `Dockerfile:11-24` vs `pubspec.yaml:1-9`
- **Defect:** `RUN flutter build web --release` runs at `/app`, where `pubspec.yaml` is `one_more_workspace` (pure Dart, no `flutter` SDK dep, no `lib/main.dart`, no `web/`). Build fails immediately.

### `[INFRA-03]` Offline-First & Self-Hosting Regressions in Docker Build — **P1**
- **Location:** `Dockerfile:16-21` vs `README.md:115-116`
- **Defect:** Missing `--no-web-resources-cdn` (causes CanvasKit/Wasm to phone home to Google/unpkg CDNs, breaking air-gapped deployments and strict CSP) and missing Workbox service worker step.

### `[INFRA-04]` `nginx.conf` SPA Fallback Missing `Cache-Control` — **P1**
- **Location:** `nginx.conf:50-56`
- **Defect:** `location /` rewrites SPA routes (`/stats`, `/`) internally to `/index.html` via `try_files` without `Cache-Control: no-cache, no-store, must-revalidate` (only explicit `/index.html` hits the regex block at line 20).

### `[INFRA-05]` Docker Cache Busting, `.dockerignore` Globs & Hardening — **P2**
- **Location:** `Dockerfile:2, 12, 17-29`, `.dockerignore:17, 21`
- **Defects:** `COPY packages/ ./packages/` before `pub get` busts dependency cache on every domain edit; `test/` and `*.md` in `.dockerignore` miss nested `packages/domain/test/` and `docs/**/*.md`; `--dart-define` args are unquoted; base images are tag-only (need `@sha256` digests before production); `HEALTHCHECK` should use `wget -q --spider`. *(Positive note: `firestore.indexes.json` field exemptions for `days.sets` and `years.d` are well-crafted for Spark-plan $0 limits.)*

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### Priority 0 — Merge Blockers (Must Land Before Merging PR #11)

##### P0-1: Fix Pub Workspace SDK Constraints (`pubspec.yaml:4-8`, `packages/domain/pubspec.yaml:4-7`)
```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -2,7 +2,7 @@ name: one_more_workspace
 publish_to: none
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
 
 workspace:
   - packages/domain
```
```diff
--- a/packages/domain/pubspec.yaml
+++ b/packages/domain/pubspec.yaml
@@ -4,7 +4,7 @@ version: 1.0.0
 resolution: workspace
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
 
 dev_dependencies:
   test: ^1.25.0
```

##### P0-2: Restore `.gitignore` (`pubspec.lock` Tracking & Secret Exclusions) (`.gitignore:1-4`)
```gitignore
# Dart / Flutter tooling
.dart_tool/
.packages
build/
.flutter-plugins
.flutter-plugins-dependencies

# Note: pubspec.lock MUST be committed per Spec v1.3 §0.9 and Dockerfile

# Secrets & local environment config
.env
.env.*
env.json
*.jks
*.keystore
*.p12
*.mobileprovision
google-services.json
GoogleService-Info.plist
firebase_options.dart

# IDE & OS artifacts
.idea/
.vscode/
*.iml
.DS_Store
Thumbs.db
```

##### P0-3: Drop-In Hardened, Zero-Allocation, Validated `CivilDate` (`packages/domain/lib/src/calendar.dart`)
```dart
/// Pure Dart Gregorian civil date (`YYYY-MM-DD`) immune to local timezone and DST offsets.
///
/// Valid domain range is `0001-01-01` through `9999-12-31`, guaranteeing fixed-width
/// ISO-8601 string serialization isomorphic to [compareTo] and [dayIndex].
final class CivilDate implements Comparable<CivilDate> {
  static const int minYear = 1;
  static const int maxYear = 9999;

  /// Epoch day index for `0001-01-01` (`-719162`) and `9999-12-31` (`2932896`).
  static const int minDayIndex = -719162;
  static const int maxDayIndex = 2932896;

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// Runtime-validated constructor. Throws [RangeError] on invalid calendar dates.
  factory CivilDate(int year, int month, int day) {
    if (year < minYear || year > maxYear) {
      throw RangeError.range(year, minYear, maxYear, 'year');
    }
    if (month < 1 || month > 12) {
      throw RangeError.range(month, 1, 12, 'month');
    }
    final maxDay = daysInMonth(year, month);
    if (day < 1 || day > maxDay) {
      throw RangeError.range(day, 1, maxDay, 'day');
    }
    return CivilDate._(year, month, day);
  }

  /// Compile-time constant constructor for trusted literals (debug-asserted).
  const CivilDate.constant(this.year, this.month, this.day)
      : assert(year >= minYear && year <= maxYear, 'year must be in 1..9999'),
        assert(month >= 1 && month <= 12, 'month must be in 1..12'),
        assert(
          day >= 1 &&
              day <=
                  (month == 2
                      ? ((year % 4 == 0 &&
                              (year % 100 != 0 || year % 400 == 0))
                          ? 29
                          : 28)
                      : (month == 4 || month == 6 || month == 9 || month == 11
                          ? 30
                          : 31)),
          'day out of range for year/month',
        );

  const CivilDate._(this.year, this.month, this.day);

  /// Extracts calendar fields directly from [dateTime] without timezone conversion.
  factory CivilDate.fromDateTime(DateTime dateTime) =>
      CivilDate(dateTime.year, dateTime.month, dateTime.day);

  /// Reconstructs a [CivilDate] from a UTC Unix epoch day index (`1970-01-01 == 0`).
  factory CivilDate.fromDayIndex(int dayIndex) {
    if (dayIndex < minDayIndex || dayIndex > maxDayIndex) {
      throw RangeError.range(dayIndex, minDayIndex, maxDayIndex, 'dayIndex');
    }
    // Howard Hinnant's civil_from_days algorithm (O(1), zero allocations).
    final z = dayIndex + 719468;
    final era = (z >= 0 ? z : z - 146096) ~/ 146097;
    final doe = z - era * 146097;
    final yoe = (doe - doe ~/ 1460 + doe ~/ 36524 - doe ~/ 146096) ~/ 365;
    final y = yoe + era * 400;
    final doy = doe - (365 * yoe + yoe ~/ 4 - yoe ~/ 100);
    final mp = (5 * doy + 2) ~/ 153;
    final d = doy - (153 * mp + 2) ~/ 5 + 1;
    final m = mp + (mp < 10 ? 3 : -9);
    return CivilDate._(y + (m <= 2 ? 1 : 0), m, d);
  }

  /// Parses strict `YYYY-MM-DD`. Throws [FormatException] if malformed or invalid.
  static CivilDate parse(String iso) {
    final parsed = tryParse(iso);
    if (parsed == null) {
      throw FormatException('Invalid ISO-8601 CivilDate: "$iso"', iso);
    }
    return parsed;
  }

  /// Parses strict `YYYY-MM-DD`, returning `null` if malformed or invalid (e.g. `2025-02-29`).
  static CivilDate? tryParse(String iso) {
    final match = _isoPattern.firstMatch(iso);
    if (match == null) return null;
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    if (y < minYear || y > maxYear || m < 1 || m > 12) return null;
    if (d < 1 || d > daysInMonth(y, m)) return null;
    return CivilDate._(y, m, d);
  }

  static bool isLeapYear(int year) =>
      year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

  static int daysInMonth(int year, int month) => switch (month) {
        2 => isLeapYear(year) ? 29 : 28,
        4 || 6 || 9 || 11 => 30,
        >= 1 && <= 12 => 31,
        _ => throw RangeError.range(month, 1, 12, 'month'),
      };

  /// Days since `1970-01-01` (Howard Hinnant's days_from_civil, O(1), zero allocations).
  int get dayIndex {
    final y = month <= 2 ? year - 1 : year;
    final era = (y >= 0 ? y : y - 399) ~/ 400;
    final yoe = y - era * 400;
    final doy = (153 * (month + (month > 2 ? -3 : 9)) + 2) ~/ 5 + day - 1;
    final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
    return era * 146097 + doe - 719468;
  }

  /// Signed number of days from `this` to [other]: positive when [other] is after `this`.
  int daysBetween(CivilDate other) => other.dayIndex - dayIndex;

  /// Returns a new [CivilDate] shifted by [days] (`days` may be negative).
  /// Throws [RangeError] if the result falls outside `0001-01-01..9999-12-31`.
  CivilDate addDays(int days) {
    final current = dayIndex;
    if (days > maxDayIndex - current || days < minDayIndex - current) {
      throw RangeError('Date overflow: $this + $days days');
    }
    return CivilDate.fromDayIndex(current + days);
  }

  /// 1 = Monday, 7 = Sunday (ISO 8601). `1970-01-01` (dayIndex 0) was Thursday (4).
  int get weekday => ((dayIndex + 3) % 7) + 1;

  /// First day (Monday) of the ISO-8601 week containing this date.
  CivilDate get startOfWeek => addDays(-(weekday - 1));

  /// Last day (Sunday) of the ISO-8601 week containing this date.
  CivilDate get endOfWeek => addDays(7 - weekday);

  bool operator <(CivilDate other) => compareTo(other) < 0;
  bool operator <=(CivilDate other) => compareTo(other) <= 0;
  bool operator >(CivilDate other) => compareTo(other) > 0;
  bool operator >=(CivilDate other) => compareTo(other) >= 0;

  @override
  int compareTo(CivilDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CivilDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
```

##### P0-4: Fix 28-Exercise Catalogue, Goal Clamping, 10,000 Reps/Day Saturating Monoid & Key Canonicalization (`packages/domain/lib/src/progression.dart`)
1. Add clamping & saturating constants/helpers at top of `packages/domain/lib/src/progression.dart`:
```dart
const int kMinGoalPush = 1;
const int kMinGoalPull = 0;
const int kMaxDailyReps = 10000;
const int kMaxExerciseWeight = 8;
const int kMaxDailyRepXP = kMaxDailyReps * kMaxExerciseWeight;

int clampGoalPush(int goalPush) => goalPush.clamp(kMinGoalPush, kMaxDailyReps);
int clampGoalPull(int goalPull) => goalPull.clamp(kMinGoalPull, kMaxDailyReps);

int _saturatingAdd(int a, int b, int cap) {
  final remaining = cap - a;
  if (remaining <= 0) return cap;
  return b >= remaining ? cap : a + b;
}
```
2. Complete the 5 missing Pull variants in `exerciseCatalogue` (`progression.dart:144-216`) and align canonical §6 names (`pull_row`: `'Australian row'`, `pull_band`: `'Band assisted'`):
```dart
  'pull_towel': Exercise(
    id: 'pull_towel',
    name: 'Towel pull-up',
    category: ExerciseCategory.pull,
    weight: 5,
  ),
  'pull_chest': Exercise(
    id: 'pull_chest',
    name: 'Chest to bar',
    category: ExerciseCategory.pull,
    weight: 6,
  ),
  'pull_lsit': Exercise(
    id: 'pull_lsit',
    name: 'L-sit',
    category: ExerciseCategory.pull,
    weight: 6,
  ),
  'pull_archer': Exercise(
    id: 'pull_archer',
    name: 'Archer',
    category: ExerciseCategory.pull,
    weight: 7,
  ),
  'pull_muscle_up': Exercise(
    id: 'pull_muscle_up',
    name: 'Muscle-up',
    category: ExerciseCategory.pull,
    weight: 8,
  ),
```
3. Consolidate rep/XP/variant aggregation into single-pass commutative `_DayMetrics.compute`, clamp goals in `calculateGoalXP`, `evaluateStars`, and `DayLog.dayDamage`, and guard `entry.key == log.date` in `evaluateProgression`:
```dart
class _DayMetrics {
  final int pushReps;
  final int pullReps;
  final int repXP;
  final int distinctVariants;

  const _DayMetrics({
    required this.pushReps,
    required this.pullReps,
    required this.repXP,
    required this.distinctVariants,
  });

  bool get trained => (pushReps + pullReps) > 0;

  factory _DayMetrics.compute(
    List<WorkoutSet> sets,
    Map<String, Exercise> catalogue,
  ) {
    var push = 0;
    var pull = 0;
    var xp = 0;
    final variants = <String>{};

    for (final s in sets) {
      if (s.count <= 0) continue;
      final ex = catalogue[s.exerciseId];
      if (ex == null || ex.weight <= 0) continue;

      final safeCount = math.min(s.count, kMaxDailyReps);
      final safeWeight = math.min(ex.weight, kMaxExerciseWeight);

      if (ex.category == ExerciseCategory.push) {
        push = _saturatingAdd(push, safeCount, kMaxDailyReps);
      } else {
        pull = _saturatingAdd(pull, safeCount, kMaxDailyReps);
      }

      xp = _saturatingAdd(xp, safeCount * safeWeight, kMaxDailyRepXP);
      variants.add(s.exerciseId);
    }

    return _DayMetrics(
      pushReps: push,
      pullReps: pull,
      repXP: xp,
      distinctVariants: variants.length,
    );
  }
}

int calculateGoalXP({required int goalPush, required int goalPull}) {
  final gp = clampGoalPush(goalPush);
  final gl = clampGoalPull(goalPull);
  return gp * 2 + gl * 4;
}

int evaluateStars(
  DayLog log, {
  Map<String, Exercise> catalogue = exerciseCatalogue,
}) {
  final m = _DayMetrics.compute(log.sets, catalogue);
  if (!m.trained) return 0;
  final goalsMet = m.pushReps >= clampGoalPush(log.goalPush) &&
      m.pullReps >= clampGoalPull(log.goalPull);
  if (!goalsMet) return 1;
  return m.distinctVariants >= 2 ? 3 : 2;
}
```
And inside `evaluateProgression`: ignore entries where `entry.key != entry.value.date` or `entry.value.date > asOfDate`, and update `domain_test.dart:258` from `equals(23)` to `equals(28)`.

##### P0-5: Hardened `Dockerfile` & `.dockerignore` (`Dockerfile:1-30`, `.dockerignore:17, 21`)
```dockerfile
# syntax=docker/dockerfile:1.7
# NOTE: Pin base images to immutable @sha256 digests before production release.
FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
WORKDIR /app

# Public client-side build config ONLY (never pass private/service-account secrets via ARG)
ARG BACKEND=local
ARG FIREBASE_API_KEY=""
ARG FIREBASE_AUTH_DOMAIN=""
ARG FIREBASE_PROJECT_ID=""
ARG FIREBASE_APP_ID=""
ARG FIREBASE_SENDER_ID=""

# Copy manifests only to preserve Docker dependency layer cache
COPY pubspec.yaml pubspec.lock ./
COPY packages/domain/pubspec.yaml ./packages/domain/
RUN flutter pub get

COPY . .
# NOTE: Point WORKDIR to the Flutter app package once added (root is currently a pure-Dart workspace).
RUN flutter build web --release \
    --no-web-resources-cdn \
    "--dart-define=BACKEND=${BACKEND}" \
    "--dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
    "--dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
    "--dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
    "--dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
    "--dart-define=FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"

FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/healthz || exit 1
```
In `.dockerignore`: replace `test/` → `**/test/` and `*.md` → `**/*.md`.

---

#### Priority 1 — High Severity (Land Before Milestone 1 Exit)

##### P1-1: Eliminate $O(\Delta\text{days})$ DoS, Add `catalogue` Param & Effective-Dated `RestSchedule` (`packages/domain/lib/src/streak.dart:37-87`)
- Add `Map<String, Exercise> catalogue = exerciseCatalogue` to `evaluateStreak`.
- Filter `logs.entries` by `e.key == e.value.date && e.value.date <= asOfDate && e.value.trainedWith(catalogue)` and sort unique trained dates $t_0 < t_1 < \dots < t_{k-1}$.
- Enforce `RestSchedule` (`effectiveFrom: CivilDate`, `weekdays: Set<int>` with `weekdays.length <= 3`, `1..7`) so historical rest days are non-retroactive (§7.5) and capped at 3/week (§5.1).
- In gap traversal between $t_i$ and $t_{i+1}$ (and between $t_{k-1}$ and `asOfDate`), break immediately when `chain == 0 && miss == 0 && flame == FlameState.unlit` (absorbing state), jumping in $O(1)$ to the next trained date.

##### P1-2: Add `Cache-Control` Header to SPA Fallback (`nginx.conf:50-56`)
```nginx
location / {
    add_header Cache-Control "no-cache, no-store, must-revalidate" always;
    try_files $uri $uri/ /index.html;
}
```

##### P1-3: Fix Root Test Runner & Unnamed Library Directive (`packages/domain/lib/domain.dart:2`, `dart_test.yaml:1-2`)
- Replace `library domain;` with `library;` in `packages/domain/lib/domain.dart:2`.
- Remove hardcoded `paths: [packages/domain/test]` from root `dart_test.yaml` (or run `dart test` per workspace package via CI matrix) so root `dart test` does not fail on missing `package:test` or ignore future packages.

---

#### Priority 2 — Medium Severity (Hardening & Documentation Hygiene)

- **`analysis_options.yaml`:** Include `package:lints/recommended.yaml`; add `discarded_futures`, `avoid_equals_and_hash_code_on_mutable_classes`, `close_sinks`, `throw_in_finally`, `unnecessary_library_name`; escalate `unawaited_futures` and `avoid_dynamic_calls` to `error`.
- **`docs/art_direction/README.md` & `docs/DESIGN.md`:** Remove all *One Punch Man* / "Saitama" character references and `[SIT 100][SQUAT 100][RUN 10K]` wireframes to align with the original character (Ren) push-up/pull-up product spec; reconcile conflicting color hex tokens between frontmatter and prose.
- **`REUSE.toml` & `docs/`:** Extend `REUSE.toml` globs to cover `assets/*.png` and `docs/art_direction/*.png`; scrub local Windows paths (`C:\Users\rouca\...`, `file:///d:/rouca/...`) from `docs/notes/viral-campaign-launch.md` and `docs/art_direction/*.md`.
- **Mandatory Next-Stage Verification Checkpoints:** Before closing M1, directly audit unseen files `packages/domain/lib/src/monsters.dart` (verify `denom <= 0` guard, Mon–Sun boundary, `HP = 400`, deterministic seeding), `firestore.rules`, `pubspec.lock`, and `ONE_MORE_product_spec.md` §9–§13, and add property/boundary tests for `2025-02-29` rejection, `goalPush <= 0`, `10,000` rep saturation, and 10,000-year streak gaps.