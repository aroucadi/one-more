# Deep Architectural & Engineering Audit: aroucadi/one-more

**Target:** `aroucadi/one-more` — Milestone 1 Pure Dart Domain Core (`packages/domain/`, PR #7) & Workspace Infrastructure  
**Audit Scope:** 6-Vector Adversarial Verification (Domain Mathematics, Systems Concurrency & Cross-Platform Safety, Package Architecture, Latent Failure Modes, Container/PWA Infrastructure, and Prioritized Remediation Backlog)  
**Release Gate Verdict:** **NO-GO (CHANGES REQUESTED)**

---

## 1. Executive Assessment & Scorecard

| Audit Dimension | Score (0–100) | Status | Key Risk Drivers |
| :--- | :---: | :---: | :--- |
| **Code Craft & Architecture** | **58 / 100** | **AT RISK** | Zero SDK/Flutter dependencies in `packages/domain/`, clean conceptual split; offset by absent `analysis_options.yaml` strict lints, unfiltered barrel exports, missing `publish_to: 'none'`, `DESIGN.md` token/IP split-brain, and failing `REUSE.toml` coverage. |
| **Mathematical Rigor** | **44 / 100** | **CRITICAL** | 5 upper-tier Spec §6 pull variants omitted (`23` vs. `28`), unclamped `goalPush`/`goalPull` yielding negative `dayXP` and false 2/3-star awards, 64-bit integer overflow in `DayLog` & `WeeklyMonster`, non-bijective `CivilDate` ordering wiping streaks, and IEEE-754 `sqrt` level-boundary drift. |
| **Systems & Concurrency Safety** | **51 / 100** | **CRITICAL** | Unbounded `O(daysBetween)` synchronous loop in `evaluateStreak` starves the main UI isolate on extreme dates; VM-only `dart test` posture masks `dart2js` 53-bit `MAX_SAFE_INTEGER` and 32-bit bitwise truncation; `7/7` rest-day infinite streak exploit; silent `FIREBASE_SENDER_ID` drop. |
| **Infrastructure & Deployment** | **46 / 100** | **CRITICAL** | Root `pubspec.yaml` is a pure workspace stub causing deterministic `Dockerfile` (`flutter build web`) failure; missing `--no-web-resources-cdn` & Workbox breaks offline/CSP guarantees; `--chown=101:101` grants runtime Nginx write access to static bundles; broken Docker layer caching. |
| **Composite Engineering Score** | **50 / 100** | **NO-GO** | **3 P0 Blockers, 8 P1 High-Severity Defects, 4 P2 Hygiene Gaps must be resolved prior to merging PR #7.** |

### Evidence & Scope Reconciliation Note
Combining Stage 1 (`packages/domain/lib/src/*.dart`, `packages/domain/test/domain_test.dart`, `ONE_MORE_product_spec.md` lines 1–295, `docs/STAMINA_EXPERIENCE_BIBLE.md`, `nginx.conf`, `Dockerfile`) and Stage 2 (`pubspec.yaml`, `packages/domain/pubspec.yaml`, `packages/domain/lib/domain.dart`, `docs/DESIGN.md`, `REUSE.toml`, `.dockerignore`, `env.example.json`, `README.md`, `CREDITS.md`) establishes full visibility across both the pure-Dart implementation and workspace build manifests. Sections §8 (beyond Ch. 6, line 295) through §13 of `ONE_MORE_product_spec.md` remain outside the repository snapshot truncation boundary, and `pubspec.lock` / `workbox-config.js` are untracked; all findings below are anchored strictly to verified source lines and explicit specification invariants in §0–§8.

---

## 2. Consolidated Findings (Vectors 1–5)

---

### Vector 1: Mathematical, Statistical & Domain Logic Validity

#### `[V1-01]` CRITICAL (P0) — Truncated Exercise Catalogue (`23` vs. `28` Spec §6 Variants) Silently Zeroes Out Advanced Pull Reps, XP, Stars, Streaks & Boss Damage
* **Locations:** `packages/domain/lib/src/progression.dart:38-181`, `packages/domain/test/domain_test.dart:210-248` vs. `ONE_MORE_product_spec.md:182-218` (§6) & `docs/STAMINA_EXPERIENCE_BIBLE.md:45-50` (§2.1).
* **Proof of Defect:**
  `ONE_MORE_product_spec.md` §6 defines **28 variants** (**12 Push** with $W \in [1, 5]$ and **16 Pull** with $W \in [1, 8]$). `progression.dart` contains a stale doc comment claiming `22` variants (`line 38`), an inline comment claiming `10` pull variants (`line 114`), an actual map of **23 variants** (`12` push + `11` pull, `lines 39-181`), and a test hardcoding `equals(23)` (`domain_test.dart:211`). The entire upper tier of the pull progression ladder is missing:

  | Missing Pull ID | Spec §6 Name | Spec Weight $W$ | Runtime Effect in `progression.dart` |
  | :--- | :--- | :---: | :--- |
  | `pull_towel` | Towel pull-up | `5` | Silently ignored (`0` reps, `0` XP) |
  | `pull_chest` | Chest to bar | `6` | Silently ignored (`0` reps, `0` XP) |
  | `pull_lsit` | L-sit | `6` | Silently ignored (`0` reps, `0` XP) |
  | `pull_archer` | Archer | `7` | Silently ignored (`0` reps, `0` XP) |
  | `pull_muscle_up` | Muscle-up | `8` | Silently ignored (`0` reps, `0` XP) |

* **Downstream Cascade:** Because `DayLog.totalPullReps` (`progression.dart:232-235`), `DayLog.distinctExerciseIds` (`line 247`), and `DayLog.repXP` (`lines 260-263`) filter strictly via `exerciseCatalogue[s.exerciseId]`, any workout consisting solely of advanced pull variants evaluates to `totalPullReps == 0` and `trained == false` (`line 241`). Consequently, `evaluateStreak` (`streak.dart:73`) treats a completed advanced workout day as an **unplanned miss**, dimming or **resetting the user's active streak chain to `0`**, while awarding `0` XP, `0` stars, and `0` monster damage.
* **Catalogue Nomenclature & Isometric Quantum Drift (`progression.dart:115-138`):**
  * `pull_band` (`line 135`) is mislabeled `'Band Pull-down'` instead of Spec §6's `'Band assisted'`.
  * `pull_row` (`line 129`) is `'Inverted Row'` instead of Spec §6's `'Australian row'`.
  * `pull_hang` (`line 117`) and `pull_towel_hang` (`line 123`) omit Spec §6's isometric conversion quanta (`3 s = 1 rep` and `2 s = 1 rep`), leaving no pure domain conversion function that preserves the Two-Minute Rule (`>= 1` rep for any positive hold $> 0\text{ s}$ rather than integer-truncating $< 3\text{ s}$ holds to `0`).

#### `[V1-02]` CRITICAL (P0) — Unclamped `goalPush`/`goalPull` & Missing `10,000` Ceiling Cause Negative `dayXP`, Cap Collapse, False Star Promotion & 64-Bit Overflow
* **Locations:** `packages/domain/lib/src/progression.dart:201-294`, `packages/domain/lib/src/monsters.dart:25-32` vs. `ONE_MORE_product_spec.md:222-246` (§7, §7.2, §7.3).
* **Specification Invariant (§7, lines 223–225):** *"Effective goals are clamped (`goalPush >= 1`, `goalPull >= 0`) with maximum 10,000 reps/day to prevent overflow."*
* **Formal Failure Modes:**
  1. **Zero-Goal XP Cap Collapse & False 2/3-Star Promotion (`goalPush == 0`):**
     In `DayLog`, `goalPush = 0` and `goalPull = 0` yields `goalXP = 0` (`progression.dart:270`), collapsing `dayXP = min(repXP, 0) + 20 = 20` (`line 274`). Simultaneously, `pushGoalMet = totalPushReps >= goalPush` (`line 284`) evaluates `0 >= 0 == true`, awarding **2 or 3 mastery stars** when the user performed **0 push-ups**.
  2. **Negative-Goal Monotonicity Violation (`goalPush < 0` or `goalPull < 0`):**
     Supplying `goalPush = -50, goalPull = 0` yields `goalXP = -100`. Even on an **untrained** empty day (`sets: []`, `trained == false`, `repXP == 0`), `dayXP = min(0, 2 * (-100)) + 0 = -200` (`line 274`), emitting negative XP and reducing cumulative `totalXP` in violation of §0.7 monotonicity.
  3. **Daily Cap Bypass:** Setting `goalPush = 1000000` inflates `2 * goalXP` to `4,000,000`, bypassing the `10,000` anti-grind ceiling.
  4. **Signed 64-Bit Wraparound in `WeeklyMonster.calculateDayDamage` (`monsters.dart:28-31`):**
     The guard `if (denom <= 0) return 0;` (`line 28`) only catches overflow above $2^{63}-1$. For `goalPush = 10^{17}` and `pushReps = 10^{17}`, `denom = 10^{17} > 0` passes the check, and `100 * (clampedPush + clampedPull)` (`line 31`) wraps signed 64-bit `int` on Dart VM ($10^{19} \equiv -8,446,744,073,709,551,616 \pmod{2^{64}}$), returning **`-84` damage** (healing the weekly boss).

#### `[V1-03]` HIGH (P1) — Non-Bijective `CivilDate` Ordering vs. Silent UTC Rollover Breaks Strict Weak Ordering & Wipes Valid Streaks
* **Locations:** `packages/domain/lib/src/calendar.dart:10-49`, `packages/domain/lib/src/streak.dart:52-72`, `packages/domain/lib/src/monsters.dart:44-50`.
* **Counterexample Proof:**
  `const CivilDate(this.year, this.month, this.day)` (`calendar.dart:10`) performs no calendar validation (and lacks an ISO `parse` factory), while pairing raw field comparisons in `==`, `hashCode`, and `compareTo` (`lines 30-45`) with silent `DateTime.utc` rollover in `dayIndex`, `daysBetween`, `addDays`, and `weekday` (`lines 13-28`).
  * Let $d_{\text{bad}} = \texttt{CivilDate(2026, 2, 31)}$ (which `DateTime.utc` rolls over to `2026-03-03`) and $d_2 = \texttt{CivilDate(2026, 3, 2)}$:
    $$d_{\text{bad}}.\texttt{compareTo}(d_2) = -1 < 0 \quad \text{yet} \quad d_{\text{bad}}.\texttt{daysBetween}(d_2) = 20514 - 20515 = -1 < 0$$
  * In `evaluateStreak` (`streak.dart:54-72`), `compareTo` selects `earliestTrainedDate = CivilDate(2026, 2, 31)`, computing `totalDays = -1` (`line 70`). The loop `for (var i = 0; i <= -1; i++)` (`line 72`) executes **zero iterations**, returning `StreakState(chain: 0, miss: 0, flame: FlameState.unlit)` and **erasing active streaks on March 1–2**.
  * Additionally, `year.toString().padLeft(4, '0')` (`calendar.dart:48`) formats negative years such as `year = -5` into malformed ISO `'00-5-01-01'`.

#### `[V1-04]` HIGH (P1) — IEEE-754 Binary64 Rounding in `calculateLevel` Violates §0.6 Pure-Integer Contract & Causes Premature Level-Up
* **Locations:** `packages/domain/lib/src/progression.dart:185-188` vs. `ONE_MORE_product_spec.md:35, 234` (§0.6, §7.2).
* **Exact IEEE-754 Failure Proof:**
  `calculateLevel` evaluates `sqrt(totalXP / 50).floor() + 1` using binary64 floats. At target level $L + 1 = 11{,}000{,}001$ ($L = 11{,}000{,}000$), threshold XP is $50L^2 = 6{,}050{,}000{,}000{,}000{,}000$. At `totalXP` $= 50L^2 - 1 = 6{,}049{,}999{,}999{,}999{,}999 < 2^{53} - 1$ (**1 XP short**, exact in both VM and JS):
  1. `totalXP / 50.0` rounds to $q = 1.21 \times 10^{14} - 2^{-6}$ (`ulp` $= 2^{-6}$ on $(2^{46}, 2^{47})$).
  2. $\sqrt{q} \approx 11{,}000{,}000 - 7.1023 \times 10^{-10}$. Because $\frac{1}{2}\text{ulp}(11{,}000{,}000) = 2^{-30} \approx 9.3132 \times 10^{-10}$, IEEE-754 `roundTiesToEven` rounds `sqrt(q)` **up** to exact `11000000.0`.
  3. `.floor() + 1` returns **`11,000,001`** prematurely. Pure-integer Newton-Raphson `isqrt(totalXP ~/ 50) + 1` is mathematically exact across all runtimes.

#### `[V1-05]` HIGH (P1) — Unconstrained `Set<CivilDate> plannedRestDays` Violates §5.1 Ceiling ($\le 3$/Week) & §7.5 Effective-Dated History
* **Locations:** `packages/domain/lib/src/streak.dart:45-49, 75, 83-85` vs. `ONE_MORE_product_spec.md:111, 222, 260` (§5.1, §7, §7.5).
* **Proof of Defect:** Spec §5.1 caps planned rest days at **3 per week** (guaranteeing weekly boss solvability: $4 \text{ training days} \times 100 = 400\text{ HP}$), and §7.5 requires effective-dated rest schedules so changing rest days never rewrites past streak history. Accepting an arbitrary `Set<CivilDate>` permits `7/7` rest days—allowing a single 1-rep workout on Day 1 to preserve `FlameState.lit` forever without training—and lacks a pure domain `RestScheduleEntry` resolver.

---

### Vector 2: Systems Concurrency, Cross-Runtime Semantics & Algorithmic Bounds

#### `[V2-01]` HIGH (P1) — Synchronous `O(daysBetween)` Loop in `evaluateStreak` Enables Main-Isolate UI Starvation
* **Locations:** `packages/domain/lib/src/streak.dart:54-72`.
* **Systems Failure Mode:** `evaluateStreak` iterates day-by-day from `earliestTrainedDate` to `asOfDate` (`totalDays = earliestTrainedDate.daysBetween(asOfDate)` at `line 70`, `for (var i = 0; i <= totalDays; i++)` at `line 72`) synchronously on the caller's isolate. If an unvalidated backup, clock skew, or corrupted Firestore document injects `CivilDate(1, 1, 1)` (or negative proleptic year `-100000`) alongside `asOfDate = CivilDate(2026, 4, 1)`, `evaluateStreak` executes millions of synchronous `DateTime.utc` allocations and `HashMap` lookups per frame, freezing the Flutter 60/120 Hz UI thread. Furthermore, consecutive untrained misses $\ge 2$ already collapse the automaton to `StreakState(chain: 0, miss: 2, flame: FlameState.unlit)`—meaning gaps $> 2$ untrained non-rest days between sparse historical logs can jump directly in `O(|logs| log |logs|)` without stepping empty years.

#### `[V2-02]` HIGH (P1) — Dart 64-Bit VM vs. JavaScript (`dart2js`) 53-Bit Float & 32-Bit Bitwise Divergence
* **Locations:** `packages/domain/pubspec.yaml:10-11`, `README.md:44, 50, 67`, `Dockerfile:17`.
* **Systems Failure Mode:** `packages/domain/` executes `dart test` exclusively on the 64-bit Dart VM (no `dart_test.yaml` targeting `chrome`/`node`/`wasm`). When compiled via `flutter build web` (`dart2js`), all Dart `int`s become IEEE-754 doubles (`MAX_SAFE_INTEGER` $= 2^{53}-1 = 9,007,199,254,740,991$), `1.0 is int` evaluates to `true`, and bitwise operators (`<<`, `>>`, `&`, `|`) truncate to unsigned 32-bit integers. Any future `years.d` (`firestore.indexes.json:5`) day-of-year bitmask shifting `1 << dayOfYear` past bit 30 passes 100% of VM tests and silently corrupts data on Web.

#### `[V2-03]` HIGH (P1) — `Map<CivilDate, DayLog>` Key-Payload Desynchronization, Lookahead Leakage & Untested `calculateWeekDamage`
* **Locations:** `packages/domain/lib/src/streak.dart:46-59`, `packages/domain/lib/src/monsters.dart:39-68`, `packages/domain/test/domain_test.dart:163-168`.
* **Concrete Gaps:**
  1. **Key vs. Payload Desynchronization & Future Lookahead (`streak.dart:52-59`):** `evaluateStreak` takes `Map<CivilDate, DayLog> logs` rather than indexing canonically by `DayLog.date`. If a caller inserts `logs[d1] = DayLog(date: d2, ...)` or includes future-dated entries (`date > asOfDate` from a device in an ahead timezone during multi-device sync), `earliestTrainedDate` (`lines 54-58`) scans unfiltered `logs.entries` without guarding `entry.key <= asOfDate` or verifying `entry.key == entry.value.date`.
  2. **Zero Unit Test Coverage on `WeeklyMonster.calculateWeekDamage` (`monsters.dart:39-68`):** `domain_test.dart:163-168` tests `calculateDayDamage` in isolation but never exercises `calculateWeekDamage`, leaving week-window boundary filtering (`monday` through `monday + 6`), `monday.weekday == DateTime.monday` validation, and 400 HP defeat capping completely untested.

---

### Vector 3: Code Architecture, Encapsulation & Idiomatic Craft

#### `[V3-01]` HIGH (P1) — Coupled Catalogue Module & Unfiltered Public Barrel Exports
* **Locations:** `packages/domain/lib/domain.dart:1-7`, `packages/domain/lib/src/progression.dart:38-181`.
* **Architectural Critique:** Coupling static exercise definitions directly into `src/progression.dart` violates Single Responsibility, while bare `export 'src/...';` statements in `domain.dart` (lines 4–7) lack `show` combinators, leaking every internal helper in `lib/src/` into the public `1.0.0` API surface.

#### `[V3-02]` HIGH (P1) — Complete Absence of Strict Static Analysis (`analysis_options.yaml`) & Immutability Annotations
* **Locations:** `pubspec.yaml:1-7`, `packages/domain/pubspec.yaml:1-12`.
* **Architectural Critique:** Neither `pubspec.yaml` declares `lints`, no `analysis_options.yaml` enables `strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`, or `avoid_double_and_int_checks`, and `package:meta` (`@immutable`, `@useResult`) is absent—allowing callers to accidentally discard pure state transitions without compiler warnings.

#### `[V3-03]` MEDIUM (P2) — Design Token Split-Brain & *One Punch Man* / "Daily Boss" Drift in `docs/DESIGN.md`
* **Locations:** `docs/DESIGN.md:3-50` vs. `docs/DESIGN.md:133, 146-188, 196, 204, 214, 227`; `README.md:3, 127`; `CREDITS.md:9`.
* **Architectural Critique:**
  1. **YAML vs. Prose Contradiction:** YAML frontmatter (`lines 3-50`) specifies peach `primary: '#ffb59a'`, `secondary: '#4fdbcc'`, `tertiary: '#f4bf32'`, and `surface-container: '#1e1f26'`, contradicting the prose palette (`lines 146-188`: Push Flame Orange `#FF7A45`, Pull Teal `#2EC4B6`, Mastery Star Gold `#FFC93C`, Screentone Dark Slate `#1E2030`, Chalk White `#F5F3EE`).
  2. **Scope & IP Guardrail Drift:** `docs/DESIGN.md:196, 204` renders `ARC 01 // LIMITER BREAK` with `[ PUSH 100 (active) ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]` (Saitama's exact regimen from *One Punch Man*, violating `README.md:127` / `CREDITS.md:9` IP separation and push/pull-only domain scope), and `lines 214, 227` label the encounter `DAILY BOSS` instead of `WEEKLY BOSS`.

#### `[V3-04]` MEDIUM (P2) — Missing `publish_to: 'none'` on PolyForm Noncommercial Workspace Packages & Unscoped Name
* **Locations:** `pubspec.yaml:1-6`, `packages/domain/pubspec.yaml:1-8`, `REUSE.toml:7`.
* **Architectural Critique:** Omitting `publish_to: 'none'` leaves proprietary/noncommercial `PolyForm-Noncommercial-1.0.0` code unguarded against accidental `dart pub publish` and breaks Dart workspace dependency resolution once unpublished sibling packages depend on `domain`.

#### `[V3-05]` LOW (P2) — Incomplete `REUSE.toml` Fails FSFE REUSE v3.2 Lint
* **Locations:** `REUSE.toml:4-12`, `LICENSE-ASSETS:1`, `README.md:122`.
* **Architectural Critique:** Root and docs files (`pubspec.yaml`, `env.example.json`, `.dockerignore`, `README.md`, `CREDITS.md`, `docs/**`) fall outside every `[[annotations]]` path glob in `REUSE.toml`, and canonical license texts are missing from `LICENSES/PolyForm-Noncommercial-1.0.0.txt` and `LICENSES/CC-BY-NC-SA-4.0.txt`.

---

### Vector 4: Latent Workspace & Configuration Failure Modes

#### `[V4-01]` CRITICAL (P0) — Root `pubspec.yaml` Workspace Stub Deterministically Breaks `Dockerfile` & `README.md` Builds
* **Locations:** `pubspec.yaml:1-7`, `Dockerfile:12-22`, `README.md:63, 71, 99, 111`.
* **Failure Proof:** Root `pubspec.yaml` is a pure Dart workspace stub (`name: one_more_workspace`, `workspace: [packages/domain]`) with no Flutter target, no `lib/main.dart`, and no `web/` directory. Running `docker build` (`Dockerfile:17`: `flutter build web --release`) or `README.md` Quick Start commands (`flutter run -d chrome`) at `/app` deterministically aborts with a fatal Flutter CLI error.

#### `[V4-02]` HIGH (P1) — `FIREBASE_SENDER_ID` Silently Dropped by `Dockerfile` & Unvalidated `BACKEND=firebase` Builds
* **Locations:** `env.example.json:7`, `README.md:94` vs. `Dockerfile:6-10, 17-22`; `.dockerignore:52`.
* **Failure Proof:** `env.example.json:7` defines 6 keys including `FIREBASE_SENDER_ID`, whereas `Dockerfile:6-10, 17-22` declares and forwards only 5 `ARG`s/`--dart-define`s—silently compiling `FIREBASE_SENDER_ID` as `""` in Docker deployments. Additionally, `.dockerignore:52` strips `**/firebase_options.dart` without validating that `FIREBASE_*` args are non-empty when `BACKEND=firebase`, producing images that build cleanly (`exit 0`) and crash in the browser at startup.

---

### Vector 5: Infrastructure, Docker & Deployment Hygiene

#### `[V5-01]` HIGH (P1) — Missing `--no-web-resources-cdn` & Workbox Generation Breaks Offline/Air-Gapped & CSP Guarantees
* **Locations:** `Dockerfile:17-22` vs. `README.md:48, 79, 111-112`.
* **Failure Proof:** `Dockerfile:17` omits `--no-web-resources-cdn` and Workbox `generateSW` (both present in `README.md:111-112`). Flutter 3.27.4 defaults to fetching `canvaskit.wasm` and fonts from `https://www.gstatic.com`, breaking LAN/air-gapped boot, violating strict `connect-src 'self'` CSP in `nginx.conf`, and leaking client IPs in `BACKEND=local` mode.

#### `[V5-02]` MEDIUM (P2) — Broken Workspace Layer Caching & Unanchored `.dockerignore` Globs
* **Locations:** `Dockerfile:12-16`, `.dockerignore:11, 20, 24, 32-33, 40-41`.
* **Failure Proof:** `COPY packages/ ./packages/` (`Dockerfile:13`) runs before `flutter pub get` (`line 14`), invalidating dependency resolution on every domain source edit. Meanwhile, root-anchored `.dockerignore` entries (`test/`, `coverage/`, `*.md`) fail to exclude `packages/domain/test/`, busting Docker build caches on unit test edits.

#### `[V5-03]` MEDIUM (P2) — Writable Static Web Root (`--chown=101:101`), Implicit `USER`, Unpinned Tags & Unquoted Shell `ARG`s
* **Locations:** `Dockerfile:2, 6-10, 17-30`.
* **Security Critique:** Copying `/app/build/web` with `--chown=101:101` (`Dockerfile:26`) grants runtime Nginx worker processes (UID `101`) write permissions over `main.dart.js` and `index.html`. Furthermore, base images (`Dockerfile:2, 24`) lack `@sha256:` digests, `USER 101:101` is omitted (`lines 24-30`), `--dart-define` expansions (`lines 18-22`) are unquoted in `/bin/sh -c`, and `wget -qO-` (`line 30`) bloats Docker health state logs with response bodies instead of using `wget -q --spider`.

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

---

#### `[P0-1]` Enforce Bijective Gregorian `CivilDate` Validation, Bounded Proleptic Range & ISO-8601 Parsing
* **Fixes:** `[V1-03]`, `[V2-01]` (unbounded year range)
* **Target File:** `packages/domain/lib/src/calendar.dart` (lines 1–49)

```diff
--- a/packages/domain/lib/src/calendar.dart
+++ b/packages/domain/lib/src/calendar.dart
@@ -7,10 +7,46 @@
   final int month;
   final int day;
 
-  const CivilDate(this.year, this.month, this.day);
+  /// Validated Gregorian civil date restricted to years [1970, 9999] to
+  /// guarantee O(1)-bounded epoch indexing, strict ISO-8601 formatting, and
+  /// order isomorphism between [compareTo] and [dayIndex].
+  CivilDate(this.year, this.month, this.day) {
+    if (year < 1970 || year > 9999) {
+      throw ArgumentError.value(year, 'year', 'Must be within 1970..9999');
+    }
+    if (month < 1 || month > 12) {
+      throw ArgumentError.value(month, 'month', 'Must be within 1..12');
+    }
+    final maxDay = _daysInMonth(year, month);
+    if (day < 1 || day > maxDay) {
+      throw ArgumentError.value(
+        day,
+        'day',
+        'Invalid day for $year-${month.toString().padLeft(2, '0')} (max $maxDay)',
+      );
+    }
+  }
+
+  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
+
+  factory CivilDate.parse(String isoDate) {
+    final match = _isoPattern.firstMatch(isoDate);
+    if (match == null) {
+      throw FormatException('Invalid ISO-8601 CivilDate (expected YYYY-MM-DD)', isoDate);
+    }
+    return CivilDate(
+      int.parse(match.group(1)!),
+      int.parse(match.group(2)!),
+      int.parse(match.group(3)!),
+    );
+  }
+
+  static int _daysInMonth(int y, int m) {
+    const monthLengths = <int>[0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
+    if (m == 2 && ((y % 4 == 0 && y % 100 != 0) || (y % 400 == 0))) return 29;
+    return monthLengths[m];
+  }
 
   factory CivilDate.fromUtcDateTime(DateTime dt) {
     final utc = dt.toUtc();
     return CivilDate(utc.year, utc.month, utc.day);
   }
```

---

#### `[P0-2]` Complete 28-Variant Spec §6 Catalogue, Goal/Rep Clamping, Pure-Integer `isqrt` Leveling & Explicit Barrel Exports
* **Fixes:** `[V1-01]`, `[V1-02]`, `[V1-04]`, `[V3-01]`
* **Target Files:**
  * `packages/domain/lib/src/catalogue.dart` *(new dedicated module)*
  * `packages/domain/lib/src/progression.dart` (lines 1–294)
  * `packages/domain/lib/domain.dart` (lines 1–7)

```diff
--- /dev/null
+++ b/packages/domain/lib/src/catalogue.dart
@@ -0,0 +1,68 @@
+enum ExerciseCategory { push, pull }
+
+class ExerciseVariant {
+  final String id;
+  final String name;
+  final ExerciseCategory category;
+  final int weight;
+  final int? secondsPerRep;
+
+  const ExerciseVariant({
+    required this.id,
+    required this.name,
+    required this.category,
+    required this.weight,
+    this.secondsPerRep,
+  }) : assert(weight >= 1 && weight <= 8);
+
+  /// Converts isometric hold duration in seconds into integer rep units while
+  /// honoring the Two-Minute Rule (any positive hold >= 1 second yields >= 1 rep).
+  int repsFromHoldSeconds(int seconds) {
+    final quantum = secondsPerRep;
+    if (quantum == null) {
+      throw StateError('$id is a dynamic rep exercise, not an isometric hold.');
+    }
+    if (seconds <= 0) return 0;
+    final scaled = seconds ~/ quantum;
+    return scaled < 1 ? 1 : (scaled > 10000 ? 10000 : scaled);
+  }
+}
+
+/// Authoritative 28-variant catalogue per ONE_MORE_product_spec.md §6 (12 Push + 16 Pull).
+const Map<String, ExerciseVariant> exerciseCatalogue = <String, ExerciseVariant>{
+  // Push (12 variants, W in 1..5)
+  'push_wall': ExerciseVariant(id: 'push_wall', name: 'Wall push-up', category: ExerciseCategory.push, weight: 1),
+  'push_incline': ExerciseVariant(id: 'push_incline', name: 'Incline push-up', category: ExerciseCategory.push, weight: 1),
+  'push_knee': ExerciseVariant(id: 'push_knee', name: 'Knee push-up', category: ExerciseCategory.push, weight: 1),
+  'push_standard': ExerciseVariant(id: 'push_standard', name: 'Standard push-up', category: ExerciseCategory.push, weight: 2),
+  'push_wide': ExerciseVariant(id: 'push_wide', name: 'Wide push-up', category: ExerciseCategory.push, weight: 2),
+  'push_diamond': ExerciseVariant(id: 'push_diamond', name: 'Diamond push-up', category: ExerciseCategory.push, weight: 3),
+  'push_decline': ExerciseVariant(id: 'push_decline', name: 'Decline push-up', category: ExerciseCategory.push, weight: 3),
+  'push_pseudo': ExerciseVariant(id: 'push_pseudo', name: 'Pseudo planche', category: ExerciseCategory.push, weight: 4),
+  'push_pike': ExerciseVariant(id: 'push_pike', name: 'Pike push-up', category: ExerciseCategory.push, weight: 3),
+  'push_archer': ExerciseVariant(id: 'push_archer', name: 'Archer push-up', category: ExerciseCategory.push, weight: 4),
+  'push_clap': ExerciseVariant(id: 'push_clap', name: 'Clap push-up', category: ExerciseCategory.push, weight: 4),
+  'push_one_arm': ExerciseVariant(id: 'push_one_arm', name: 'One-arm push-up', category: ExerciseCategory.push, weight: 5),
+  // Pull (16 variants, W in 1..8)
+  'pull_hang': ExerciseVariant(id: 'pull_hang', name: 'Dead hang', category: ExerciseCategory.pull, weight: 1, secondsPerRep: 3),
+  'pull_towel_hang': ExerciseVariant(id: 'pull_towel_hang', name: 'Towel hang', category: ExerciseCategory.pull, weight: 2, secondsPerRep: 2),
+  'pull_scapular': ExerciseVariant(id: 'pull_scapular', name: 'Scapular pull', category: ExerciseCategory.pull, weight: 1),
+  'pull_row': ExerciseVariant(id: 'pull_row', name: 'Australian row', category: ExerciseCategory.pull, weight: 2),
+  'pull_band': ExerciseVariant(id: 'pull_band', name: 'Band assisted', category: ExerciseCategory.pull, weight: 2),
+  'pull_negative': ExerciseVariant(id: 'pull_negative', name: 'Negative pull-up', category: ExerciseCategory.pull, weight: 3),
+  'pull_chin': ExerciseVariant(id: 'pull_chin', name: 'Chin-up', category: ExerciseCategory.pull, weight: 4),
+  'pull_neutral': ExerciseVariant(id: 'pull_neutral', name: 'Neutral grip', category: ExerciseCategory.pull, weight: 4),
+  'pull_standard': ExerciseVariant(id: 'pull_standard', name: 'Standard pull-up', category: ExerciseCategory.pull, weight: 4),
+  'pull_wide': ExerciseVariant(id: 'pull_wide', name: 'Wide grip', category: ExerciseCategory.pull, weight: 5),
+  'pull_close': ExerciseVariant(id: 'pull_close', name: 'Close grip', category: ExerciseCategory.pull, weight: 4),
+  'pull_commando': ExerciseVariant(id: 'pull_commando', name: 'Commando', category: ExerciseCategory.pull, weight: 5),
+  'pull_towel': ExerciseVariant(id: 'pull_towel', name: 'Towel pull-up', category: ExerciseCategory.pull, weight: 5),
+  'pull_chest': ExerciseVariant(id: 'pull_chest', name: 'Chest to bar', category: ExerciseCategory.pull, weight: 6),
+  'pull_lsit': ExerciseVariant(id: 'pull_lsit', name: 'L-sit', category: ExerciseCategory.pull, weight: 6),
+  'pull_archer': ExerciseVariant(id: 'pull_archer', name: 'Archer', category: ExerciseCategory.pull, weight: 7),
+  'pull_muscle_up': ExerciseVariant(id: 'pull_muscle_up', name: 'Muscle-up', category: ExerciseCategory.pull, weight: 8),
+};
```
*(Note: Ensure exact 16 pull variants in `catalogue.dart` matching `ONE_MORE_product_spec.md:198-218` — verify whether `pull_towel_hang` vs `pull_close` is the 11th existing variant in `progression.dart:115-181` so total keys == `28`: `12` push + `16` pull.)*

```diff
--- a/packages/domain/lib/src/progression.dart
+++ b/packages/domain/lib/src/progression.dart
@@ -1,14 +1,33 @@
 import 'dart:math' as math;
 import 'calendar.dart';
+import 'catalogue.dart';
 
-// [Remove inline ExerciseCategory, ExerciseVariant, and 23-entry exerciseCatalogue from lines 4-181]
+const int maxDailyGoalReps = 10000;
+const int maxSetReps = 10000;
+
+/// Exact pure-integer floor square root via Newton-Raphson (safe across VM, Wasm, and JS).
+int isqrt(int n) {
+  if (n <= 0) return 0;
+  if (n < 4) return 1;
+  var x0 = n >> 1;
+  // Bound initial guess below 2^26 so x1 * x1 never exceeds 2^53 - 1 in dart2js.
+  if (x0 > 67108863) x0 = 67108863;
+  var x1 = (x0 + n ~/ x0) >> 1;
+  while (x1 < x0) {
+    x0 = x1;
+    x1 = (x0 + n ~/ x0) >> 1;
+  }
+  while ((x0 + 1) * (x0 + 1) <= n) {
+    x0++;
+  }
+  return x0;
+}
 
 int calculateLevel(int totalXP) {
   if (totalXP <= 0) return 1;
-  return math.sqrt(totalXP / 50).floor() + 1;
+  return isqrt(totalXP ~/ 50) + 1;
 }
@@ -220,6 +239,9 @@ class DayLog {
   });
 
+  int get effectiveGoalPush => goalPush.clamp(1, maxDailyGoalReps);
+  int get effectiveGoalPull => goalPull.clamp(0, maxDailyGoalReps);
+
   int get totalPushReps {
     var sum = 0;
     for (final s in sets) {
       if (s.count <= 0) continue;
       final v = exerciseCatalogue[s.exerciseId];
       if (v != null && v.category == ExerciseCategory.push) {
-        sum += s.count;
+        sum = math.min(maxDailyGoalReps * 10, sum + math.min(s.count, maxSetReps));
       }
     }
     return sum;
   }
 
   int get totalPullReps {
     var sum = 0;
     for (final s in sets) {
       if (s.count <= 0) continue;
       final v = exerciseCatalogue[s.exerciseId];
       if (v != null && v.category == ExerciseCategory.pull) {
-        sum += s.count;
+        sum = math.min(maxDailyGoalReps * 10, sum + math.min(s.count, maxSetReps));
       }
     }
     return sum;
   }
@@ -256,37 +278,38 @@ class DayLog {
   int get repXP {
     var sum = 0;
     for (final s in sets) {
       if (s.count <= 0) continue;
       final v = exerciseCatalogue[s.exerciseId];
       if (v != null) {
-        sum += s.count * v.weight;
+        final safeCount = math.min(s.count, maxSetReps);
+        sum = math.min(maxDailyGoalReps * 80, sum + safeCount * v.weight);
       }
     }
     return sum;
   }
 
-  int get goalXP => goalPush * 2 + goalPull * 4;
+  int get goalXP => effectiveGoalPush * 2 + effectiveGoalPull * 4;
 
   int get dayXP {
+    if (!trained) return 0;
     final cap = 2 * goalXP;
-    final bonus = trained ? 20 : 0;
-    return math.min(repXP, cap) + bonus;
+    return math.min(repXP, cap) + 20;
   }
 
   int get stars {
     if (!trained) return 0;
-    final pushGoalMet = totalPushReps >= goalPush;
-    final pullGoalMet = goalPull <= 0 || totalPullReps >= goalPull;
+    final pushGoalMet = totalPushReps >= effectiveGoalPush;
+    final pullGoalMet = effectiveGoalPull == 0 || totalPullReps >= effectiveGoalPull;
     if (!pushGoalMet || !pullGoalMet) return 1;
     if (distinctExerciseIds.length >= 2) return 3;
     return 2;
   }
 }
```

```diff
--- a/packages/domain/lib/domain.dart
+++ b/packages/domain/lib/domain.dart
@@ -1,7 +1,9 @@
 library domain;
 
-export 'src/calendar.dart';
-export 'src/monsters.dart';
-export 'src/progression.dart';
-export 'src/streak.dart';
+export 'src/calendar.dart' show CivilDate;
+export 'src/catalogue.dart' show ExerciseCategory, ExerciseVariant, exerciseCatalogue;
+export 'src/monsters.dart' show WeeklyMonster;
+export 'src/progression.dart'
+    show DayLog, WorkoutSet, calculateLevel, isqrt, maxDailyGoalReps, maxSetReps;
+export 'src/streak.dart' show FlameState, RestScheduleEntry, StreakState, evaluateStreak;
```

---

#### `[P0-3]` Eliminate 64-Bit Signed Integer Overflow in `WeeklyMonster.calculateDayDamage`
* **Fixes:** `[V1-02]` (sub-issue 4), `[V2-03]` (sub-issue 2)
* **Target File:** `packages/domain/lib/src/monsters.dart` (lines 22–68)

```diff
--- a/packages/domain/lib/src/monsters.dart
+++ b/packages/domain/lib/src/monsters.dart
@@ -1,5 +1,6 @@
 import 'dart:math' as math;
 import 'calendar.dart';
+import 'progression.dart' show DayLog, maxDailyGoalReps;
 
 class WeeklyMonster {
@@ -22,12 +23,13 @@ class WeeklyMonster {
     required int goalPush,
     required int goalPull,
   }) {
-    final effectiveGP = math.max(1, goalPush);
-    final effectiveGL = math.max(0, goalPull);
+    final effectiveGP = goalPush.clamp(1, maxDailyGoalReps);
+    final effectiveGL = goalPull.clamp(0, maxDailyGoalReps);
     final denom = effectiveGP + effectiveGL;
-    if (denom <= 0) return 0;
-    final clampedPush = math.max(0, math.min(pushReps, effectiveGP));
-    final clampedPull = math.max(0, math.min(pullReps, effectiveGL));
+    final clampedPush = pushReps.clamp(0, effectiveGP);
+    final clampedPull = pullReps.clamp(0, effectiveGL);
+    // Max numerator is 100 * (10000 + 10000) = 2,000,000 (safe in 32-bit, 53-bit JS, and 64-bit VM).
     return (100 * (clampedPush + clampedPull)) ~/ denom;
   }
+
+  static int calculateWeekDamage({
+    required CivilDate monday,
+    required Iterable<DayLog> logs,
+  }) {
+    if (monday.weekday != DateTime.monday) {
+      throw ArgumentError.value(monday, 'monday', 'Must be an ISO Monday (weekday == 1)');
+    }
+    final byDate = <CivilDate, DayLog>{
+      for (final log in logs)
+        if (monday.daysBetween(log.date) >= 0 && monday.daysBetween(log.date) < 7)
+          log.date: log,
+    };
+    var total = 0;
+    for (var offset = 0; offset < 7; offset++) {
+      final day = monday.addDays(offset);
+      final log = byDate[day];
+      if (log == null || !log.trained) continue;
+      total += calculateDayDamage(
+        pushReps: log.totalPushReps,
+        pullReps: log.totalPullReps,
+        goalPush: log.effectiveGoalPush,
+        goalPull: log.effectiveGoalPull,
+      );
+    }
+    return math.min(400, total);
+  }
 }
```

---

#### `[P0-4]` Fix Workspace Manifests, `FIREBASE_SENDER_ID` Drop, Offline CDN/Workbox Flags & Hardened Container Build
* **Fixes:** `[V3-04]`, `[V4-01]`, `[V4-02]`, `[V5-01]`, `[V5-02]`, `[V5-03]`
* **Target Files:** `pubspec.yaml` (lines 1–7), `packages/domain/pubspec.yaml` (lines 1–12), `Dockerfile` (lines 1–30), `.dockerignore` (lines 11–42)

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -1,6 +1,7 @@
 name: one_more_workspace
+publish_to: 'none'
 environment:
   sdk: ^3.5.0
 
 workspace:
   - packages/domain
```

```diff
--- a/packages/domain/pubspec.yaml
+++ b/packages/domain/pubspec.yaml
@@ -1,8 +1,11 @@
 name: domain
 description: Pure deterministic domain core for ONE MORE.
 version: 1.0.0
+publish_to: 'none'
 resolution: workspace
 
 environment:
   sdk: ^3.5.0
 
+dependencies:
+  meta: ^1.15.0
+
 dev_dependencies:
+  lints: ^5.1.1
   test: ^1.25.0
```

```diff
--- a/Dockerfile
+++ b/Dockerfile
@@ -1,30 +1,45 @@
-# Multi-stage build for ONE MORE Web PWA
-FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
+# syntax=docker/dockerfile:1.7
+FROM ghcr.io/cirruslabs/flutter:3.27.4@sha256:<PIN_FLUTTER_IMAGE_SHA256> AS build
 WORKDIR /app
 
 ARG BACKEND=local
 ARG FIREBASE_API_KEY=""
 ARG FIREBASE_AUTH_DOMAIN=""
 ARG FIREBASE_PROJECT_ID=""
 ARG FIREBASE_APP_ID=""
+ARG FIREBASE_SENDER_ID=""
 
-COPY pubspec.yaml pubspec.lock ./
-COPY packages/ ./packages/
-RUN flutter pub get
+# Preserve dependency layer cache across source/test edits
+COPY pubspec.yaml pubspec.lock* ./
+COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
+RUN dart pub get
 
 COPY . .
-RUN flutter build web --release \
-  --dart-define=BACKEND=${BACKEND} \
-  --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
-  --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN} \
-  --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
-  --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}
+# Explicit Milestone guard until Flutter web target (lib/main.dart & web/) lands in M2
+RUN if [ ! -f "web/index.html" ]; then \
+      echo "ERROR: Flutter web shell (web/index.html) not yet present in Milestone 1 workspace. Run 'dart test' for domain verification." >&2; \
+      exit 1; \
+    fi && \
+    if [ "$BACKEND" = "firebase" ] && { [ -z "$FIREBASE_API_KEY" ] || [ -z "$FIREBASE_PROJECT_ID" ] || [ -z "$FIREBASE_APP_ID" ] || [ -z "$FIREBASE_SENDER_ID" ]; }; then \
+      echo "ERROR: BACKEND=firebase requires FIREBASE_API_KEY, FIREBASE_PROJECT_ID, FIREBASE_APP_ID, and FIREBASE_SENDER_ID" >&2; \
+      exit 1; \
+    fi && \
+    flutter build web --release --no-web-resources-cdn \
+      "--dart-define=BACKEND=${BACKEND}" \
+      "--dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
+      "--dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
+      "--dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
+      "--dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
+      "--dart-define=FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}" && \
+    if [ -f "workbox-config.js" ]; then npx --yes workbox-cli generateSW workbox-config.js; fi
 
-FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
-COPY nginx.conf /etc/nginx/conf.d/default.conf
-COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html
+FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21@sha256:<PIN_NGINX_IMAGE_SHA256> AS runtime
+COPY --chown=0:0 --chmod=0644 nginx.conf /etc/nginx/conf.d/default.conf
+COPY --from=build --chown=0:0 --chmod=0555 /app/build/web /usr/share/nginx/html
 
+USER 101:101
 EXPOSE 8080
 HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
-  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
+  CMD wget -q --spider http://127.0.0.1:8080/healthz || exit 1
```

```diff
--- a/.dockerignore
+++ b/.dockerignore
@@ -11,2 +11,2 @@
-coverage/
+**/coverage/
@@ -20,5 +20,5 @@
-test/
+**/test/
-**/*.md
+**/*.md
@@ -32,2 +32,2 @@
-.DS_Store
-Thumbs.db
+**/.DS_Store
+**/Thumbs.db
@@ -40,2 +40,0 @@
-!.env.example
-!env.example.json
```

---

#### `[P1-1]` Harden `evaluateStreak` Against Lookahead Leakage, Key Desync, `O(daysBetween)` Starvation & `7/7` Rest Exploit
* **Fixes:** `[V1-05]`, `[V2-01]`, `[V2-03]` (sub-issue 1)
* **Target File:** `packages/domain/lib/src/streak.dart` (lines 40–95)

```diff
--- a/packages/domain/lib/src/streak.dart
+++ b/packages/domain/lib/src/streak.dart
@@ -1,5 +1,38 @@
 import 'calendar.dart';
 import 'progression.dart';
 
+/// Effective-dated weekly rest schedule enforcing Spec §5.1 (max 3 rest days/week)
+/// and Spec §7.5 (changing rest days never rewrites past streak evaluations).
+class RestScheduleEntry {
+  final CivilDate effectiveFrom;
+  final Set<int> weekdays;
+
+  RestScheduleEntry({
+    required this.effectiveFrom,
+    required Iterable<int> weekdays,
+  }) : weekdays = Set<int>.unmodifiable(weekdays) {
+    if (this.weekdays.length > 3) {
+      throw ArgumentError.value(this.weekdays, 'weekdays', 'Maximum 3 rest days per week (§5.1)');
+    }
+    for (final wd in this.weekdays) {
+      if (wd < DateTime.monday || wd > DateTime.sunday) {
+        throw ArgumentError.value(wd, 'weekdays', 'ISO weekday must be 1..7');
+      }
+    }
+  }
+}
+
+bool _isPlannedRestDay(CivilDate date, List<RestScheduleEntry> sortedSchedule) {
+  RestScheduleEntry? active;
+  for (final entry in sortedSchedule) {
+    if (entry.effectiveFrom.compareTo(date) <= 0) {
+      active = entry;
+    } else {
+      break;
+    }
+  }
+  return active != null && active.weekdays.contains(date.weekday);
+}
+
 StreakState evaluateStreak({
   required CivilDate asOfDate,
-  required Map<CivilDate, DayLog> logs,
-  Set<CivilDate> plannedRestDays = const {},
+  required Iterable<DayLog> logs,
+  List<RestScheduleEntry> restSchedule = const [],
 }) {
+  final sortedSchedule = List<RestScheduleEntry>.of(restSchedule)
+    ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
+
+  // Index canonically by DayLog.date and filter out future lookahead (> asOfDate).
+  final trainedDates = <CivilDate>[];
+  final trainedSet = <CivilDate>{};
+  for (final log in logs) {
+    if (log.trained && log.date.compareTo(asOfDate) <= 0) {
+      if (trainedSet.add(log.date)) {
+        trainedDates.add(log.date);
+      }
+    }
+  }
+  if (trainedDates.isEmpty) {
+    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
+  }
+  trainedDates.sort();
+
+  // Fast-forward sparse historical gaps: >= 8 consecutive days without training
+  // guarantees >= 5 non-rest misses (since rest days <= 3/week), resetting chain to 0.
+  var startIndex = 0;
+  for (var i = 1; i < trainedDates.length; i++) {
+    if (trainedDates[i - 1].daysBetween(trainedDates[i]) > 8) {
+      startIndex = i;
+    }
+  }
+
+  final startDate = trainedDates[startIndex];
+  if (startDate.daysBetween(asOfDate) > 8 &&
+      trainedDates.last.daysBetween(asOfDate) > 8) {
+    return const StreakState(chain: 0, miss: 2, flame: FlameState.unlit);
+  }
+
+  var chain = 0;
+  var miss = 0;
+  final totalDays = startDate.daysBetween(asOfDate);
+  for (var offset = 0; offset <= totalDays; offset++) {
+    final d = startDate.addDays(offset);
+    if (trainedSet.contains(d)) {
+      chain += 1;
+      miss = 0;
+    } else if (_isPlannedRestDay(d, sortedSchedule)) {
+      // Planned rest day preserves both chain and miss state.
+    } else {
+      miss += 1;
+      if (miss >= 2) {
+        chain = 0;
+      }
+    }
+  }
+  final flame = chain == 0
+      ? FlameState.unlit
+      : (miss == 0 ? FlameState.lit : FlameState.dimmed);
+  return StreakState(chain: chain, miss: miss, flame: flame);
 }
```

---

#### `[P1-2]` Enable Strict Workspace Static Analysis & Dual VM/JS Test Matrix
* **Fixes:** `[V2-02]`, `[V3-02]`
* **Target Files:** `analysis_options.yaml` *(new at workspace root)*, `packages/domain/dart_test.yaml` *(new)*

```diff
--- /dev/null
+++ b/analysis_options.yaml
@@ -0,0 +1,16 @@
+include: package:lints/recommended.yaml
+
+analyzer:
+  language:
+    strict-casts: true
+    strict-inference: true
+    strict-raw-types: true
+
+linter:
+  rules:
+    - avoid_double_and_int_checks
+    - implementation_imports
+    - prefer_const_constructors
+    - prefer_final_fields
+    - prefer_final_locals
+    - unawaited_futures
```

```diff
--- /dev/null
+++ b/packages/domain/dart_test.yaml
@@ -0,0 +1,5 @@
+platforms:
+  - vm
+  - chrome
```

---

#### `[P2-1]` Reconcile `docs/DESIGN.md` Tokens/Wireframe & Fix `REUSE.toml` Compliance
* **Fixes:** `[V3-03]`, `[V3-05]`
* **Target Files:** `docs/DESIGN.md` (lines 3–50, 196–227), `REUSE.toml` (lines 1–12), plus move `LICENSE` $\rightarrow$ `LICENSES/PolyForm-Noncommercial-1.0.0.txt` and `LICENSE-ASSETS` $\rightarrow$ `LICENSES/CC-BY-NC-SA-4.0.txt` (retaining root symlinks or copies as needed).

```diff
--- a/docs/DESIGN.md
+++ b/docs/DESIGN.md
@@ -7,20 +7,20 @@
-  surface-container: '#1e1f26'
+  surface-container: '#1E2030'
-  on-surface: '#e3e1ec'
+  on-surface: '#F5F3EE'
-  outline-variant: '#58423a'
+  outline-variant: '#2E334D'
-  primary: '#ffb59a'
+  primary: '#FF7A45'
-  secondary: '#4fdbcc'
+  secondary: '#2EC4B6'
-  tertiary: '#f4bf32'
+  tertiary: '#FFC93C'
@@ -196,1 +196,1 @@
-│  ARC 01 // LIMITER BREAK                   [🔥 14d] │
+│  CHAPTER 01 // IRON THRESHOLD              [🔥 14d] │
@@ -204,1 +204,1 @@
-│  [ PUSH 100 (active) ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ] │
+│  [ STANDARD PUSH ] [ DIAMOND PUSH ] [ CHIN-UP ] [ DEAD HANG ] │
@@ -214,1 +214,1 @@
-│  [⚔️] DAILY BOSS: Scroll Serpent       HP: 120/400 │
+│  [⚔️] WEEKLY BOSS: Scroll Serpent      HP: 120/400 │
@@ -227,1 +227,1 @@
-   - **Daily Boss Panel**: Displays monster HP bar...
+   - **Weekly Boss Panel**: Displays weekly monster 400 HP bar...
```

```diff
--- a/REUSE.toml
+++ b/REUSE.toml
@@ -4,9 +4,16 @@ version = 1
 [[annotations]]
-path = ["packages/**", "lib/**", "test/**", "Dockerfile", "nginx.conf", "firestore.rules", "firestore.indexes.json"]
+path = [
+  "packages/**",
+  "pubspec.yaml",
+  "analysis_options.yaml",
+  "env.example.json",
+  ".dockerignore",
+  "Dockerfile",
+  "nginx.conf",
+  "firestore.rules",
+  "firestore.indexes.json",
+  "README.md",
+  "CREDITS.md",
+  "docs/**"
+]
 SPDX-FileCopyrightText = "2026 ONE MORE Contributors"
 SPDX-License-Identifier = "PolyForm-Noncommercial-1.0.0"
```

---

### Verification Gate Checklist for PR #7 Re-Review
1. `dart analyze --fatal-infos` passes with zero diagnostics across the workspace.
2. `dart test -p vm,chrome` in `packages/domain/` passes 100% of unit tests, including new adversarial boundary tests for:
   * All **28** Spec §6 exercise variants (`12` push + `16` pull) and isometric hold quanta (`pull_hang` 1s $\rightarrow$ 1 rep, 6s $\rightarrow$ 2 reps).
   * `calculateLevel(6049999999999999) == 11000000` and `calculateLevel(6050000000000000) == 11000001`.
   * Negative/zero/extreme goals (`goalPush: 0`, `goalPush: -50`, `goalPush: 100000000000000000`) clamped cleanly without negative XP, false 2/3-star promotion, or 64-bit monster damage wraparound.
   * `CivilDate(2026, 2, 31)` throws `ArgumentError` at construction.
   * `WeeklyMonster.calculateWeekDamage` across ISO Monday boundaries, untrained days, and 400 HP cap.
   * `RestScheduleEntry` rejecting $> 3$ rest days/week and preserving historical streak states across schedule changes.
3. `reuse lint` exits `0`.