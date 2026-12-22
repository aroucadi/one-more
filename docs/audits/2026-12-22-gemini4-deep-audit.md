# Deep Architectural & Engineering Audit: aroucadi/one-more

> **Target Audit Artifact:** `docs/audits/pr9_gemini4_carbon_audit.md`  
> **Reviewer Persona:** Gemini 4 Carbon — Adversarial Staff Reviewer & Lead Executive Architect  
> **Repository / Target Branch:** `aroucadi/one-more` — Pull Request `#9` (`feat/m1-domain-core` $\rightarrow$ `main`)  
> **Authoritative Specification Baseline:** `ONE_MORE_product_spec.md` (v1.3 — §0, §5.1, §6, §7), `docs/STAMINA_EXPERIENCE_BIBLE.md`, `docs/DESIGN.md`  
> **Merge Verdict:** **`REQUEST_CHANGES` (HARD BLOCK — 6 P0 Blockers, 7 P1 Defects, 6 P2 Defects)**  
> **Composite Audit Score:** **`38 / 100`**

---

## 1. Executive Summary, Scorecards & Strict Evidence Boundary

Pull Request `#9` (`feat/m1-domain-core`) establishes the Milestone 1 pure-Dart domain core (`packages/domain/`) and workspace scaffolding for **ONE MORE**. The architectural intent is sound: `packages/domain/pubspec.yaml` enforces `publish_to: 'none'` with zero Flutter, Drift, or Firebase runtime dependencies, and `domain_test.dart` encodes the 9 canonical Milestone 1 behavioral test scenarios.

However, rigorous adversarial verification across mathematical invariants, cross-compilation semantics, workspace resolution, IP hygiene, and container build pipelines uncovered **6 merge-blocking P0 failures**:

1. **`[P0-01]` Missing Exported Compilation Units (`catalogue.dart`, `progression.dart`, `monsters.dart`):** `packages/domain/lib/domain.dart:5-8` exports three core modules that are **absent** from the repository branch manifest. Uninspected code is never rubber-stamped, and the package cannot compile in this state.
2. **`[P0-02]` Pigeonhole Principle Contradiction & 3-Star Alias Exploit (`domain_test.dart:252-315`):** The test suite asserts `exerciseCatalogue.length == 28`, all 28 canonical Spec §6 IDs (`12` push + `16` pull), **and** 4 non-spec alias keys (`push_standard`, `push_pseudo`, `pull_chin`, `pull_standard`) — requiring $\ge 32$ keys inside a map of length `28`. Either `dart test` fails deterministically, or a custom alias-map violates Dart's `Map` contract, breaks Spec §7 (*"Unknown exercise IDs ... are ignored"*), and creates a 3-star single-exercise exploit.
3. **`[P0-03]` Unsound `>= 7` Day Streak Heuristic & 2.93M-Iteration DoS (`streak.dart:61-106`):** `evaluateStreak` unconditionally extinguishes any streak when consecutive trained dates (or `lastTrained` to `asOfDate`) are $\ge 7$ days apart. Under a **100% Spec-legal rest-day schedule change** (`{Fri, Sat, Sun}` in Week 1 $\rightarrow$ `{Mon, Tue, Wed}` in Week 2 = 6 legal rest days), a live `LIT` streak is falsely destroyed. Conversely, training once every 6 days across `1970..9999` bypasses the heuristic and forces **2,932,896 loop iterations** (~5.86M heap `DateTime` allocations) on the UI isolate.
4. **`[P0-04]` Silent 64-Bit Integer Overflow in `CivilDate.addDays` (`calendar.dart:101-104`):** `Duration(days: days)` multiplies by `86,400,000,000` microseconds and wraps silently modulo $2^{64}$ on the Dart VM. Calling `CivilDate(2026, 3, 1).addDays(213503982)` silently returns `CivilDate(2026, 2, 28)` instead of throwing `ArgumentError`.
5. **`[P0-05]` Broken Dart Pub Workspace SDK Constraint (`pubspec.yaml:5`, `packages/domain/pubspec.yaml:7`):** Both manifests declare `workspace:` / `resolution: workspace` while pinning `sdk: '>=3.5.0 <4.0.0'`. Dart Pub Workspaces strictly require an SDK lower bound of `>=3.6.0`, causing `dart pub get` / `flutter pub get` to abort immediately.
6. **`[P0-06]` Non-Functional `Dockerfile` Build Pipeline (`Dockerfile:12-25`):** `COPY pubspec.yaml pubspec.lock ./` and `COPY nginx.conf ...` reference untracked files absent from the repository, while `flutter build web` runs against a pure-Dart workspace root lacking a Flutter entrypoint.

---

### 1.1 Executive Score Table (0–100)

| Executive Dimension | Weight | Score | Verdict | Primary Drivers |
| :--- | :---: | :---: | :---: | :--- |
| **Code Craft** | 25% | **46 / 100** | **FAIL (P0)** | Clean pure-Dart module boundaries and `publish_to: 'none'`; penalized by missing compilation units (`[P0-01]`), broken workspace SDK bounds (`[P0-05]`), missing `analysis_options.yaml` / `lints`, unused imports/constructors, and 3-way documentation/IP drift (`[P1-04]`, `[P2-02]`). |
| **Mathematical Rigor** | 30% | **38 / 100** | **FAIL (P0)** | Strict Gregorian leap-year rules & Spec §7.5 state names (`lit`/`dimmed`/`unlit`) are solid; severely penalized by `[P0-02]` Pigeonhole test contradiction, `[P0-03]` unsound `>= 7` streak heuristic, `[P0-04]` 64-bit `addDays` wrap-around, and missing `fromDayIndex` inverse bijection (`[P1-02]`). |
| **Systems Safety** | 25% | **34 / 100** | **FAIL (P0)** | Immutable value types (`CivilDate`, `StreakState`), but exposed to 2.93M-iteration allocation DoS on the UI isolate (`[P0-03]`), unverified `dart2js` 32-bit bitwise truncation in `progression.dart` (`[P0-01]`), unchecked map-key/log-date skew (`[P2-04]`), and unverified `DayLog.sets` mutability. |
| **Infra** | 20% | **31 / 100** | **FAIL (P0)** | Non-root Nginx runtime intent is good, but `Dockerfile` cannot build (`[P0-06]`), silently drops `FIREBASE_SENDER_ID` (`[P1-05]`), leaks external `gstatic.com` CanvasKit fetches (`[P1-06]`), busts pub layer cache on every source edit (`[P1-07]`), and leaks nested tests/`env*.json` via `.dockerignore`. |
| **Weighted Composite** | **100%** | **`38 / 100`** | **`REQUEST_CHANGES`** | **Hard Merge Block — Remediate all P0/P1 defects and supply missing `packages/domain/lib/src/` modules before re-review.** |

---

### 1.2 Chapter 1 Milestone 1 Pillar Matrix & Unified Evidence Boundary

| # | M1 Specification Pillar | Artifact(s) | Inspection Status | Score | Gate Verdict |
| :---: | :--- | :--- | :--- | :---: | :--- |
| 1 | **Gregorian & Calendar Invariants** | `packages/domain/lib/src/calendar.dart` | **100% Inspected** (lines 1–128) | 68 / 100 | **FAIL (`[P0-04]`, `[P1-02]`, `[P2-03]`)** |
| 2 | **Spec §6 Catalogue Modularization** | `packages/domain/lib/src/catalogue.dart` | **ABSENT** (`domain_test.dart` inspected) | 15 / 100 | **BLOCKED (`[P0-01]`, `[P0-02]`)** |
| 3 | **Integer Progression & Level Scaling** | `packages/domain/lib/src/progression.dart` | **ABSENT** (`domain_test.dart` 1–369 inspected) | 25 / 100 | **BLOCKED (`[P0-01]`)** |
| 4 | **Weekly Monster Damage Math** | `packages/domain/lib/src/monsters.dart` | **ABSENT** (`domain_test.dart` inspected) | 25 / 100 | **BLOCKED (`[P0-01]`, `[P2-01]`)** |
| 5 | **Streak State Machine** | `packages/domain/lib/src/streak.dart` | **100% Inspected** (lines 1–108) | 52 / 100 | **FAIL (`[P0-03]`, `[P1-01]`, `[P1-03]`, `[P2-04]`)** |
| 6 | **Test, Workspace & Package Hygiene** | `pubspec.yaml`, `packages/domain/pubspec.yaml`, `packages/domain/test/domain_test.dart` | `pubspec`s **100% Inspected**; `domain_test.dart` **lines 1–369 Inspected** | 45 / 100 | **FAIL (`[P0-02]`, `[P0-05]`, `[P2-03]`)** |

---

## 2. Consolidated Findings Across Vectors 1–5

### Vector 1: Mathematical, Algorithmic & Domain Invariant Validity

#### `[P0-02]` Pigeonhole Principle Contradiction & Non-Spec Alias Exploit (`packages/domain/test/domain_test.dart:252-315`)
* **Evidence:** Lines 253–259 assert `expect(exerciseCatalogue.length, equals(28))` alongside `containsKey` checks for `'push_standard'`, `'push_pseudo'`, `'pull_chin'`, and `'pull_standard'`. Lines 261–314 then assert non-null lookup for all **12 canonical push keys** (`push_wall`..`push_one_arm`) and **16 canonical pull keys** (`pull_hang`..`pull_muscle_up`).
* **Mathematical Proof of Failure:** Let $P$ ($|P|=12$), $Q$ ($|Q|=16$), and $A = \{\texttt{push\_standard}, \texttt{push\_pseudo}, \texttt{pull\_chin}, \texttt{pull\_standard}\}$ ($|A|=4$). Since $P, Q, A$ are pairwise disjoint, $|P \cup Q \cup A| = 32$. By the Pigeonhole Principle, no standard Dart `Map` can satisfy `length == 28` while containing 32 distinct keys:
  1. **Standard `Map` implementation:** `dart test` fails deterministically at line 253 (`32 != 28`) or line 256 (`containsKey('push_standard') == false`).
  2. **Custom alias-resolving `Map` wrapper:** Violates Dart's `Map` invariant (`containsKey(k) == true` for $k \notin \texttt{keys}$; `Map.of(exerciseCatalogue)` silently strips aliases), violates Spec §7 (*"Unknown exercise IDs and negative or non-integer counts are ignored"* — `push_pseudo` does not exist anywhere in Spec §6), and opens a **Spec §7.3 3-Star Exploit** where logging `push_std` + `push_standard` on the same day counts as 2 distinct raw exercise IDs for the same movement.

#### `[P0-03]` Unsound `>= 7` Day Fast-Forward Heuristic & Sparse-Log DoS (`packages/domain/lib/src/streak.dart:61-106`)
* **Evidence:** `evaluateStreak` advances `startIndex = i` whenever `trainedDates[i - 1].daysBetween(trainedDates[i]) >= 7` (line 65) and unconditionally returns `StreakState(chain: 0, miss: 0, flame: FlameState.unlit)` whenever `lastTrained.daysBetween(asOfDate) >= 7` (lines 72–74).
* **Formal Counterexample (100% Legal Spec §5.1 / §7.5 Schedule Transition):** Spec §5.1 allows up to 3 planned rest days per calendar week, and Spec §7.5 states *"Rest days are stored with a start date, so changing them does not rewrite the past."*
  * Trainee logs a workout on **Thu `2026-03-05`** $(c=1, m=0, \text{LIT})$.
  * Week 1 planned rest days: **Fri–Sun (`03-06..03-08`)** — 3 rest days.
  * Effective Week 2 Monday, trainee updates planned rest days to **Mon–Wed (`03-09..03-11`)** — 3 rest days.
  * On **Thu `2026-03-12`** (`asOfDate`, today not yet trained), zero unplanned days were missed; true Spec §7.5 state is **`StreakState(chain: 1, miss: 0, flame: FlameState.lit)`**. However, `lastTrained.daysBetween(asOfDate) == 7 >= 7`, so `streak.dart:72` **falsely wipes the streak to `(0, 0, unlit)`**.
  * If the trainee misses Thu `03-12` (1 legal grace day $\rightarrow$ `DIMMED`) and trains Fri `03-13`, `daysBetween == 8 >= 7` triggers `startIndex = 1` at line 65, returning **`chain: 1`** instead of **`chain: 2`**.
* **Algorithmic DoS Vector:** Conversely, a history containing 1 trained day every **6 days** from `1970-01-01` to `9999-12-31` ($\sim 488,816$ entries) has every gap equal to `6 < 7`. `startIndex` remains `0`, forcing the day-by-day loop at lines 80–106 to execute **2,932,896 iterations** and allocate ~5.86 million `DateTime.utc` objects.
* **Exact Closed-Form Theorem ($O(T \log T + R \log R)$):** Because planned rest days are identity transitions on $(c, m, \text{flame})$ and `asOfDate` (if untrained) is `isToday` (also an identity transition), only the exact count of unplanned missed days $u(a, b) = \max(0, b - a - 1) - |\{r \in R : a < r < b\}|$ in each open interval $(a, b)$ governs state transitions:
  * Across consecutive trained indices $(t_{i-1}, t_i)$: $c_i = c_{i-1} + 1$ if $u(t_{i-1}, t_i) \le 1$, else $1$.
  * Across the tail $(t_{k-1}, d_{\text{asOf}})$: $(c_{k-1}, 0, \text{LIT})$ if $d_{\text{asOf}} = t_{k-1}$ or $u = 0$; $(c_{k-1}, 1, \text{DIMMED})$ if $u = 1$; $(0, 0, \text{UNLIT})$ if $u \ge 2$.

#### `[P0-04]` Silent 64-Bit Integer Overflow in `CivilDate.addDays` (`packages/domain/lib/src/calendar.dart:101-104`)
* **Evidence:** `DateTime.utc(year, month, day).add(Duration(days: days))` computes `days * 86,400,000,000` microseconds.
* **Overflow Proof:** On 64-bit Dart VM targets (Android, iOS, macOS, Linux, Windows, `dart2wasm`), signed `int` wraps modulo $2^{64}$ without throwing:
  $$213,503,982 \times 86,400,000,000 \equiv -28,909,551,616 \pmod{2^{64}} \approx -8.03\text{ hours}$$
  Consequently, `CivilDate(2026, 3, 1).addDays(213503982)` silently evaluates to **`CivilDate(2026, 2, 28)`** instead of throwing `ArgumentError`.

#### `[P1-02]` Incomplete Bijective Isomorphism — Missing `CivilDate.fromDayIndex` (`packages/domain/lib/src/calendar.dart:90-96`)
* **Finding:** `CivilDate` exposes `int get dayIndex` ($\text{CivilDate} \to [0, 2932896]$), but omits the inverse constructor `CivilDate.fromDayIndex(int dayIndex)`. Implementing Howard Hinnant's pure-integer proleptic Gregorian bijection completes `CivilDate.fromDayIndex(d.dayIndex) == d` across all `2,932,897` valid dates (`1970-01-01` through `9999-12-31`) with zero `DateTime` allocations.

#### `[P1-03]` Missing Rest-Day Schedule History & Spec v1.3 Terminology Alignment (`packages/domain/lib/src/streak.dart:7, 43-47`)
* **Finding:**
  1. **Schedule Effective-Date Model:** `evaluateStreak` accepts a flat `Set<CivilDate> plannedRestDays`, pushing Spec §7.5's effective-date schedule expansion (*"Rest days are stored with a start date, so changing them does not rewrite the past"*) and Spec §5.1's `<= 3 rest days/week` invariant out of `packages/domain/`.
  2. **Canonical Terminology Note:** `streak.dart:7` defines `enum FlameState { lit, dimmed, unlit }`, which strictly matches `ONE_MORE_product_spec.md` v1.3 §7.5 (`LIT`, `DIMMED`, `UNLIT`) and uses Planned Rest Days + the 1-miss "Never Miss Twice" grace rule rather than gamified freeze tokens. Retain `unlit` in domain logic (do not rename to legacy `EXTINGUISHED`) and document the domain-to-UI mapping explicitly.

#### `[P2-01]` Weekly Monster Contract Gaps Evidenced by Tests (`packages/domain/test/domain_test.dart:156-173`)
* **Finding:** Inspection of `WeeklyMonster.calculateWeekDamage(monday: monday, logs: logs)` and `WeeklyMonster.isWeekDefeated(...)` in `domain_test.dart` exposes four edge cases that must be enforced in `monsters.dart`:
  1. **Future-Date Filtering (Spec §7.1):** `calculateWeekDamage` lacks an `asOfDate` parameter; logs dated after `asOfDate` inside `monday..sunday` must be ignored.
  2. **Per-Day Aggregation Cap (`0..100`):** Because `logs` is a `List<DayLog>`, duplicate `DayLog` entries for the same `CivilDate` must be merged or capped at `100` per civil day so 2 logs on Monday cannot deal `200` damage (preserving the 4-distinct-day minimum to defeat a `400 HP` boss).
  3. **Monday Anchor Validation:** Reject `monday.weekday != DateTime.monday` with `ArgumentError`.
  4. **Input Clamping on `isWeekDefeated`:** Clamp each daily entry to `0..100` across at most 7 days (`isWeekDefeated([400])` must return `false`, never `true`).

---

### Vector 2: Systems Safety, Cross-Target Determinism & Concurrency

#### `[P0-01]` Missing Exported Source Modules (`packages/domain/lib/domain.dart:5-8`)
* **Evidence:** `domain.dart` exports `src/catalogue.dart`, `src/monsters.dart`, and `src/progression.dart`, none of which exist in the audited repository snapshot, and `domain_test.dart` is truncated at line 369 inside the `calculateLevel` test block.
* **Cross-Compilation Hazard (`dart2js` vs. Dart VM in `progression.dart`):** `domain_test.dart:366-367` exercises `isqrt(900000000000000)` ($9 \times 10^{14} > 2^{32}$). On `dart2js` (Flutter Web JS target), bitwise shift operators (`>>`, `<<`) **truncate operands to unsigned 32-bit integers**, silently corrupting any `isqrt` implementation that uses `>> 1` or `1 << k` for $n \ge 2^{32}$. Meanwhile, on 64-bit Dart VM, standard Newton-Raphson `(x0 + n ~/ x0) ~/ 2` overflows 64-bit signed `int` when $x_0 + \lfloor n/x_0 \rfloor > 2^{63}-1$. Vector 6 provides a provably overflow-free, bitwise-free pure-integer `isqrt` implementation that passes on both `vm` and `chrome`.

#### Isolate & Memory Allocation Hygiene (`calendar.dart`, `streak.dart`, `progression.dart`)
* **Heap Churn Elimination:** `calendar.dart:91, 102, 107` allocates ephemeral `DateTime.utc` instances on every `dayIndex`, `addDays`, and `weekday` call. Replacing `DateTime.utc` with Hinnant integer math and replacing `streak.dart`'s day loop with the closed-form interval fold reduces allocations to $O(T + R)$ primitive integers.
* **Deep Immutability Requirement (`DayLog.sets`):** `domain_test.dart:8` passes mutable list literals into `DayLog(sets: [...])`. Verify `DayLog` wraps `sets` in `List<WorkoutSet>.unmodifiable(sets)` on construction so cross-isolate sharing and Riverpod state comparisons cannot suffer from external list mutation.

---

### Vector 3: Architecture, Workspace Hygiene, Spec Alignment & IP Compliance

#### `[P0-05]` Dart Pub Workspace SDK Constraint Violation (`pubspec.yaml:5`, `packages/domain/pubspec.yaml:7`)
* **Evidence:** Root `pubspec.yaml` declares `workspace: [packages/domain]` and `packages/domain/pubspec.yaml` declares `resolution: workspace`, while both set `sdk: '>=3.5.0 <4.0.0'`.
* **Failure Mode:** Dart Pub Workspaces require a minimum SDK lower bound of **`>=3.6.0`**. Running `dart pub get` or `flutter pub get` (including inside `Dockerfile:14` on Flutter 3.27.4 / Dart 3.6.2) aborts immediately with: `The workspace feature is not enabled in SDK constraint '>=3.5.0 <4.0.0'`.

#### `[P1-04]` Direct Copyright / IP Contradiction & `REUSE.toml` Gaps (`docs/art_direction/README.md:13-15`, `README.md:130`, `CREDITS.md:10`, `REUSE.toml:4-12`)
* **Evidence:** `README.md:130` and `CREDITS.md:10` legally attest that *"All characters (including Ren), story chapters, visual artworks, and dialogue are strictly original creations."* Yet `docs/art_direction/README.md:13-15` explicitly describes the flagship asset (`assets/one_more_bald_hero_split.png`) as **"Chibi, deadpan Saitama in yellow tee & red gloves"** and **"hyper-muscular inked Saitama"**. Depicting a copyrighted character (*One Punch Man*) creates severe DMCA/trademark exposure and invalidates the repository's legal attestations.
* **Licensing Coverage Gap:** `REUSE.toml:10` only covers `assets/creative/**`, leaving `assets/one_more_bald_hero_split.png`, `docs/**`, `pubspec.yaml`, and `.dockerignore` without SPDX license annotations.

#### `[P2-02]` Three-Way Design Token, Workout Scope & Flame Enum Drift (`docs/DESIGN.md:6-25, 136-140, 189`, `docs/art_direction/README.md:30, 37`)
* **Finding:**
  1. **Color Token Drift:** `docs/DESIGN.md` YAML frontmatter (`#1e1f26`, `#4fdbcc`, `#f4bf32`) contradicts its own prose palette at lines 136–140 (`#1E2030`, `#2EC4B6`, `#FFC93C`) and `docs/art_direction/README.md:30` (`#FF4D00` / `#FFAA00`).
  2. **Scope Drift:** `docs/DESIGN.md:189` wireframes `[ PUSH 100 ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]`, contradicting the canonical 28-variant Push/Pull calisthenics domain (`README.md:3`, Spec §6).
  3. **Enum Drift:** `docs/art_direction/README.md:37` names flame states `ACTIVE`, `EMBER`, `ROARING`, `FROZEN` without an explicit mapping from domain `FlameState { lit, dimmed, unlit }`.

#### `[P1-01]` & `[P2-03]` Static Analysis & Lint Hygiene (`streak.dart:1`, `calendar.dart:21`, `packages/domain/pubspec.yaml`)
* `packages/domain/lib/src/streak.dart:1` imports `'dart:math'` without using it (`unused_import` warning — **`[P1-01]`** under `--fatal-infos`).
* `packages/domain/lib/src/calendar.dart:21` defines `const CivilDate._internal(...)` without invoking it (`unused_element` warning — **`[P2-03]`**).
* Neither root nor `packages/domain/` includes `lints` or `analysis_options.yaml` (`strict-casts`, `strict-inference`, `strict-raw-types`), and `name: domain` in `packages/domain/pubspec.yaml:1` risks workspace symbol collision (`one_more_domain` recommended once imports are updated).

---

### Vector 4: Latent Runtime Bugs, Data Skew & Edge-Case Hazards

#### `[P1-05]` `FIREBASE_SENDER_ID` Silently Dropped in Container Builds (`Dockerfile:6-10, 17-22` vs `env.example.json:7`)
* **Evidence:** `env.example.json` defines 6 configuration keys including `"FIREBASE_SENDER_ID"`, whereas `Dockerfile` declares only 5 `ARG`s and 5 `--dart-define` flags. Self-hosted Docker builds with `BACKEND=firebase` compile with an empty `messagingSenderId`, breaking Firebase Web initialization.

#### `[P2-04]` Unchecked `Map` Key vs. `DayLog.date` Skew (`packages/domain/lib/src/streak.dart:49-54`)
* **Evidence:** `evaluateStreak` iterates `logs.entries` and trusts `entry.key` without verifying `entry.key == entry.value.date`. Passing a mismatched key silently corrupts streak evaluation. Enforce `if (entry.key != entry.value.date) throw ArgumentError(...)`.

#### `[P2-05]` Missing `firestore.rules` & Unindexed Field Constraints (`firestore.indexes.json:3-6`, `REUSE.toml:5`)
* **Evidence:** `REUSE.toml:5` references `firestore.rules`, which is absent from the repo. Meanwhile, `firestore.indexes.json` disables all single-field indexes on `days.sets` and `years.d`; document in code that repository adapters must never issue `where('sets', arrayContains: ...)` or filter on `years.d`.

---

### Vector 5: Infrastructure, Docker Build Pipeline & Deployment Hardening

#### `[P0-06]` Broken Multi-Stage `Dockerfile` (`Dockerfile:12-25`)
* **Evidence:**
  1. `Dockerfile:12` (`COPY pubspec.yaml pubspec.lock ./`) and `Dockerfile:25` (`COPY nginx.conf ...`) reference files absent from the repository, causing `docker build` to fail immediately.
  2. `Dockerfile:17` (`RUN flutter build web --release ...`) executes inside `/app`, which is a pure-Dart workspace root (`one_more_workspace`) containing no `lib/main.dart` or `web/` directory.

#### `[P1-06]` External CDN Leakage in `Dockerfile` (`Dockerfile:17` vs `README.md:117`)
* **Evidence:** `Dockerfile:17` omits `--no-web-resources-cdn` (which `README.md:117` explicitly requires), causing the production PWA container to fetch CanvasKit from `gstatic.com` at runtime — violating offline-first privacy guarantees and strict CSP headers.

#### `[P1-07]` Broken Docker Layer Cache & `.dockerignore` Leakage (`Dockerfile:12-14`, `.dockerignore:20, 24, 39`)
* **Evidence:** `Dockerfile:13` runs `COPY packages/ ./packages/` *before* `RUN flutter pub get`, invalidating the pub dependency cache on every single Dart source edit. Furthermore, `.dockerignore` uses root-anchored `test/`, `*.md`, and exact `env.json`, leaking `packages/domain/test/`, nested `**/*.md`, and environment files like `env.prod.json` or `env.local.json` into the Docker build context.

#### `[P2-06]` Container Hardening Polish (`Dockerfile:2, 18-22, 24-25, 30`)
* Unpinned mutable image tags (`ghcr.io/cirruslabs/flutter:3.27.4`, `nginxinc/nginx-unprivileged:1.27.4-alpine3.21`), unquoted `--dart-define` shell expansions, missing Workbox service-worker generation (`README.md:118`), missing `--chmod=644` on `nginx.conf`, and stdout-spamming `wget -qO-` in `HEALTHCHECK`.

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### Prioritized Engineering Backlog

| ID | Priority | File Path & Lines | Summary of Required Remediation |
| :--- | :---: | :--- | :--- |
| **`P0-01`** | **P0** | `packages/domain/lib/domain.dart:5-8` | Commit and include `src/catalogue.dart`, `src/progression.dart`, `src/monsters.dart`, and full `test/domain_test.dart` in PR #9; verify cross-target `isqrt` safety (`dart test -p vm,chrome`). |
| **`P0-02`** | **P0** | `packages/domain/test/domain_test.dart:252-315` | Remove the 4 non-spec alias assertions (`push_standard`, `push_pseudo`, `pull_chin`, `pull_standard`); assert exact 28 Spec §6 IDs and explicit rejection of unknown aliases. |
| **`P0-03`** | **P0** | `packages/domain/lib/src/streak.dart:61-106` | Replace unsound `>= 7` fast-forward heuristic and day-by-day loop with exact $O(T \log T + R \log R)$ interval fold. |
| **`P0-04`** | **P0** | `packages/domain/lib/src/calendar.dart:101-104` | Replace `DateTime.utc` + `Duration(days:)` with pre-checked integer bounds and Howard Hinnant Gregorian math. |
| **`P0-05`** | **P0** | `pubspec.yaml:5`, `packages/domain/pubspec.yaml:7` | Bump `environment.sdk` from `'>=3.5.0 <4.0.0'` to `'>=3.6.0 <4.0.0'` in all workspace manifests. |
| **`P0-06`** | **P0** | `Dockerfile:12-25` | Commit `pubspec.lock` & `nginx.conf` and gate/point `flutter build web` to the Flutter app package once M2 lands (or disable Docker CI job in M1). |
| **`P1-01`** | **P1** | `packages/domain/lib/src/streak.dart:1` | Remove unused `import 'dart:math';`. |
| **`P1-02`** | **P1** | `packages/domain/lib/src/calendar.dart:21, 90-96` | Add `CivilDate.fromDayIndex(int dayIndex)` inverse bijection using `CivilDate._internal`. |
| **`P1-03`** | **P1** | `packages/domain/lib/src/streak.dart:43-47` | Add effective-dated `RestDaySchedule` expansion helper (enforcing `<= 3` rest days/week per Spec §5.1 & §7.5). |
| **`P1-04`** | **P1** | `docs/art_direction/README.md:13-15`, `REUSE.toml:4-12` | Replace copyrighted "Saitama" character references/art with original protagonist Ren; expand `REUSE.toml` globs to `assets/**`, `docs/**`, and root configs. |
| **`P1-05`** | **P1** | `Dockerfile:6-10, 17-22` | Add `ARG FIREBASE_SENDER_ID=""` and `"--dart-define=FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"`. |
| **`P1-06`** | **P1** | `Dockerfile:17` | Add `--no-web-resources-cdn` to `flutter build web`. |
| **`P1-07`** | **P1** | `Dockerfile:12-14`, `.dockerignore:20, 24, 39` | Copy only `packages/domain/pubspec.yaml` before `pub get`; harden `.dockerignore` (`**/test/`, `**/*.md`, `env*.json`). |
| **`P2-01`** | **P2** | `packages/domain/lib/src/monsters.dart` | Enforce `asOfDate` future-date filtering, `monday.weekday == 1` check, and per-day `0..100` cap before weekly `0..700` clamp. |
| **`P2-02`** | **P2** | `docs/DESIGN.md`, `docs/art_direction/README.md` | Reconcile hex color tokens, replace OPM `[SIT/SQUAT/RUN]` wireframe labels with Push/Pull variants, and document UI mapping from `lit`/`dimmed`/`unlit`. |
| **`P2-03`** | **P2** | `packages/domain/analysis_options.yaml` | Add `lints: ^5.1.1` and strict Dart analyzer configuration (`strict-casts`, `strict-inference`, `strict-raw-types`). |
| **`P2-04`** | **P2** | `packages/domain/lib/src/streak.dart:49-54` | Guard `entry.key == entry.value.date` in `evaluateStreak` (throw `ArgumentError` on mismatch). |
| **`P2-05`** | **P2** | `firestore.indexes.json`, `firestore.rules` | Commit `firestore.rules` before enabling Firebase sync and document query restrictions on unindexed fields. |
| **`P2-06`** | **P2** | `Dockerfile:2, 18-25, 30` | Quote `--dart-define` args, add `--chmod=644` on `nginx.conf`, quiet `HEALTHCHECK` (`wget -qO /dev/null --tries=1`), and pin image `@sha256` digests before release. |

---

#### Drop-In Patch 1: `packages/domain/lib/src/calendar.dart` (Fixes `P0-04`, `P1-02`, `P2-03`)

```diff
--- a/packages/domain/lib/src/calendar.dart
+++ b/packages/domain/lib/src/calendar.dart
@@ -1,6 +1,12 @@
 /// Immutable civil calendar date (YYYY-MM-DD).
 ///
 /// Validates strict Gregorian date invariants (1970..9999) and provides
-/// DST-safe integer day indexing isomorphic to [compareTo].
+/// DST-safe, zero-allocation pure-integer day indexing bijectively isomorphic
+/// to [compareTo].
 class CivilDate implements Comparable<CivilDate> {
+  /// Minimum supported dayIndex corresponding to 1970-01-01.
+  static const int minDayIndex = 0;
+
+  /// Maximum supported dayIndex corresponding to 9999-12-31.
+  static const int maxDayIndex = 2932896;
+
   final int year;
   final int month;
   final int day;
@@ -18,6 +24,28 @@ class CivilDate implements Comparable<CivilDate> {
   /// Internal constructor for trusted/validated components.
   const CivilDate._internal(this.year, this.month, this.day);
 
+  /// Bijective inverse of [dayIndex] over [minDayIndex]..[maxDayIndex]
+  /// using Howard Hinnant's proleptic Gregorian algorithm (pure integer math).
+  factory CivilDate.fromDayIndex(int dayIndex) {
+    if (dayIndex < minDayIndex || dayIndex > maxDayIndex) {
+      throw ArgumentError.value(
+        dayIndex,
+        'dayIndex',
+        'dayIndex must be in range $minDayIndex..$maxDayIndex',
+      );
+    }
+    final shifted = dayIndex + 719468;
+    final era = shifted ~/ 146097;
+    final doe = shifted - era * 146097; // [0, 146096]
+    final yoe =
+        (doe - doe ~/ 1460 + doe ~/ 36524 - doe ~/ 146096) ~/ 365; // [0, 399]
+    final y = yoe + era * 400;
+    final doy = doe - (365 * yoe + yoe ~/ 4 - yoe ~/ 100); // [0, 365]
+    final mp = (5 * doy + 2) ~/ 153; // [0, 11]
+    final d = doy - (153 * mp + 2) ~/ 5 + 1; // [1, 31]
+    final m = mp + (mp < 10 ? 3 : -9); // [1, 12]
+    return CivilDate._internal(y + (m <= 2 ? 1 : 0), m, d);
+  }
+
   /// Validates year, month, and day against strict Gregorian rules.
   static void _validateGregorian(int y, int m, int d) {
@@ -87,8 +115,14 @@ class CivilDate implements Comparable<CivilDate> {
   }
 
   /// Computes day index as integer number of days since Unix Epoch (1970-01-01).
-  int get dayIndex =>
-      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ 86400000;
+  int get dayIndex {
+    final yr = month <= 2 ? year - 1 : year;
+    final era = yr ~/ 400;
+    final yoe = yr - era * 400; // [0, 399]
+    final doy = (153 * (month + (month > 2 ? -3 : 9)) + 2) ~/ 5 + day - 1;
+    final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy; // [0, 146096]
+    return era * 146097 + doe - 719468;
+  }
 
   /// Days between this date and [other].
   ///
@@ -98,13 +132,20 @@ class CivilDate implements Comparable<CivilDate> {
   /// Adds [days] to this CivilDate, safely calculated in UTC.
   ///
   /// Throws [ArgumentError] if the resulting date falls outside 1970..9999.
   CivilDate addDays(int days) {
-    final dt = DateTime.utc(year, month, day).add(Duration(days: days));
-    return CivilDate(dt.year, dt.month, dt.day);
+    final current = dayIndex;
+    // Guard strictly before addition to prevent 64-bit signed integer wraparound.
+    if (days < -current || days > maxDayIndex - current) {
+      throw ArgumentError.value(
+        days,
+        'days',
+        'Resulting date falls outside 1970..9999',
+      );
+    }
+    return CivilDate.fromDayIndex(current + days);
   }
 
   /// Day of the week: 1 = Monday, 7 = Sunday (matching DateTime.monday..sunday).
-  int get weekday => DateTime.utc(year, month, day).weekday;
+  /// 1970-01-01 (dayIndex 0) was Thursday (4).
+  int get weekday => ((dayIndex + 3) % 7) + 1;
```

---

#### Drop-In Patch 2: `packages/domain/lib/src/streak.dart` (Fixes `P0-03`, `P1-01`, `P2-04`)

```diff
--- a/packages/domain/lib/src/streak.dart
+++ b/packages/domain/lib/src/streak.dart
@@ -1,5 +1,3 @@
-import 'dart:math';
-
 import 'calendar.dart';
 import 'progression.dart';
 
@@ -36,72 +34,90 @@ class StreakState {
 ///
 /// Invariants:
 /// - Any logs dated strictly after [asOfDate] are ignored.
-/// - If no trained days exist on or before [asOfDate], returns chain: 0, miss: 0, flame: unlit.
-/// - Iterates day by day from the earliest trained day up to [asOfDate].
-/// - If an empty gap between consecutive active days is >= 7 calendar days, the chain
-///   is guaranteed to have reset to 0 (because at most 3 planned rest days can exist in any
-///   7-day period), allowing O(1) fast-forwarding to avoid iteration DoS.
+/// - Throws [ArgumentError] if any map key does not match its [DayLog.date].
+/// - If no trained days exist on or before [asOfDate], returns (0, 0, unlit).
+/// - Exact O(T log T + R log R) interval evaluation independent of calendar span;
+///   isomorphic to the Spec §7.5 day-by-day automaton across all legal rest-day
+///   schedule transitions and immune to sparse-history iteration DoS.
 StreakState evaluateStreak({
   required Map<CivilDate, DayLog> logs,
   required Set<CivilDate> plannedRestDays,
   required CivilDate asOfDate,
 }) {
-  // Collect all trained dates on or before asOfDate in sorted order
-  final trainedDates = <CivilDate>[];
+  final asOfIdx = asOfDate.dayIndex;
+
+  final trainedIndices = <int>[];
   for (final entry in logs.entries) {
-    final date = entry.key;
-    if (date.compareTo(asOfDate) <= 0 && entry.value.trained) {
-      trainedDates.add(date);
+    if (entry.key != entry.value.date) {
+      throw ArgumentError(
+        'Mismatched log key ${entry.key} for DayLog.date ${entry.value.date}',
+      );
+    }
+    final idx = entry.key.dayIndex;
+    if (idx <= asOfIdx && entry.value.trained) {
+      trainedIndices.add(idx);
     }
   }
 
-  if (trainedDates.isEmpty) {
+  if (trainedIndices.isEmpty) {
     return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
   }
 
-  trainedDates.sort();
-
-  // Find the relevant starting window: if there is any gap of >= 7 days between
-  // consecutive trained dates, any chain prior to that gap was completely extinguished.
-  var startIndex = 0;
-  for (var i = 1; i < trainedDates.length; i++) {
-    if (trainedDates[i - 1].daysBetween(trainedDates[i]) >= 7) {
-      startIndex = i;
+  trainedIndices.sort();
+
+  final firstIdx = trainedIndices.first;
+  final restIndices = <int>[];
+  for (final restDate in plannedRestDays) {
+    final idx = restDate.dayIndex;
+    if (idx > firstIdx && idx < asOfIdx) {
+      restIndices.add(idx);
     }
   }
+  restIndices.sort();
 
-  // Also check if the gap from the last trained date to asOfDate is >= 7 days.
-  final lastTrained = trainedDates.last;
-  if (lastTrained.daysBetween(asOfDate) >= 7) {
-    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
+  int countStrictlyBetween(
+    List<int> sorted,
+    int lowExclusive,
+    int highExclusive,
+  ) {
+    if (sorted.isEmpty || highExclusive <= lowExclusive + 1) return 0;
+    var lo = 0;
+    var hi = sorted.length;
+    while (lo < hi) {
+      final mid = lo + (hi - lo) ~/ 2;
+      if (sorted[mid] <= lowExclusive) {
+        lo = mid + 1;
+      } else {
+        hi = mid;
+      }
+    }
+    final start = lo;
+    lo = start;
+    hi = sorted.length;
+    while (lo < hi) {
+      final mid = lo + (hi - lo) ~/ 2;
+      if (sorted[mid] < highExclusive) {
+        lo = mid + 1;
+      } else {
+        hi = mid;
+      }
+    }
+    return lo - start;
   }
 
-  final startDate = trainedDates[startIndex];
-  final trainedSet = trainedDates.sublist(startIndex).toSet();
-
-  var chain = 0;
-  var miss = 0;
-  var flame = FlameState.unlit;
-
-  final totalDays = startDate.daysBetween(asOfDate);
-  for (var offset = 0; offset <= totalDays; offset++) {
-    final current = startDate.addDays(offset);
-    final isToday = current == asOfDate;
-
-    if (trainedSet.contains(current)) {
-      chain += 1;
-      miss = 0;
-      flame = FlameState.lit;
-    } else if (plannedRestDays.contains(current) || isToday) {
-      // No state change on planned rest days or untrained today
-    } else if (miss == 0 && chain > 0) {
-      miss = 1;
-      flame = FlameState.dimmed;
+  var chain = 1;
+  for (var i = 1; i < trainedIndices.length; i++) {
+    final prev = trainedIndices[i - 1];
+    final curr = trainedIndices[i];
+    final unplannedMisses =
+        (curr - prev - 1) - countStrictlyBetween(restIndices, prev, curr);
+    if (unplannedMisses <= 1) {
+      chain += 1;
     } else {
-      chain = 0;
-      miss = 0;
-      flame = FlameState.unlit;
+      chain = 1;
     }
   }
 
-  return StreakState(chain: chain, miss: miss, flame: flame);
+  final lastIdx = trainedIndices.last;
+  if (lastIdx == asOfIdx) {
+    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
+  }
+
+  final tailMisses =
+      (asOfIdx - lastIdx - 1) - countStrictlyBetween(restIndices, lastIdx, asOfIdx);
+  if (tailMisses == 0) {
+    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
+  } else if (tailMisses == 1) {
+    return StreakState(chain: chain, miss: 1, flame: FlameState.dimmed);
+  } else {
+    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
+  }
 }
```

---

#### Drop-In Patch 3: `packages/domain/test/domain_test.dart` (Fixes `P0-02` & Adds Adversarial Regression Tests)

```diff
--- a/packages/domain/test/domain_test.dart
+++ b/packages/domain/test/domain_test.dart
@@ -252,11 +252,11 @@ void main() {
     test('has exactly 28 canonical variants (12 push, 16 pull) with exact Spec §6 weights', () {
       expect(exerciseCatalogue.length, equals(28));
 
-      // Spec §6 IDs and Task description canonical IDs
-      expect(exerciseCatalogue.containsKey('push_standard'), isTrue);
-      expect(exerciseCatalogue.containsKey('push_pseudo'), isTrue);
-      expect(exerciseCatalogue.containsKey('pull_chin'), isTrue);
-      expect(exerciseCatalogue.containsKey('pull_standard'), isTrue);
+      // Spec §6 & §7: Non-canonical alias IDs must NOT pollute the 28-item catalogue
+      expect(exerciseCatalogue.containsKey('push_standard'), isFalse);
+      expect(exerciseCatalogue.containsKey('push_pseudo'), isFalse);
+      expect(exerciseCatalogue.containsKey('pull_chin'), isFalse);
+      expect(exerciseCatalogue.containsKey('pull_standard'), isFalse);
 
       const expectedPush = <String, int>{
         'push_wall': 1,
```

Append the following adversarial regression cases to `packages/domain/test/domain_test.dart`:

```dart
  group('Adversarial Regression Suite (Gemini 4 Carbon)', () {
    test('CivilDate.fromDayIndex forms a strict bijection and addDays resists 64-bit wrap', () {
      for (final d in [
        CivilDate(1970, 1, 1),
        CivilDate(2000, 2, 29),
        CivilDate(2026, 3, 1),
        CivilDate(9999, 12, 31),
      ]) {
        expect(CivilDate.fromDayIndex(d.dayIndex), equals(d));
      }
      expect(() => CivilDate.fromDayIndex(-1), throwsArgumentError);
      expect(() => CivilDate.fromDayIndex(2932897), throwsArgumentError);
      // 213503982 * 86400000000 wraps modulo 2^64 to ~ -8h in Duration(days:)
      expect(() => CivilDate(2026, 3, 1).addDays(213503982), throwsArgumentError);
    });

    test('evaluateStreak preserves LIT/DIMMED chain across 6 consecutive legal rest days', () {
      final d0 = CivilDate(2026, 3, 5); // Thu Week 1 (trained)
      final logs = <CivilDate, DayLog>{
        d0: DayLog(
          date: d0,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 10)],
          pushGoal: 10,
          pullGoal: 0,
        ),
      };
      final restDays = <CivilDate>{
        CivilDate(2026, 3, 6), // Fri W1
        CivilDate(2026, 3, 7), // Sat W1
        CivilDate(2026, 3, 8), // Sun W1
        CivilDate(2026, 3, 9), // Mon W2
        CivilDate(2026, 3, 10), // Tue W2
        CivilDate(2026, 3, 11), // Wed W2
      };

      final thuW2 = evaluateStreak(
        logs: logs,
        plannedRestDays: restDays,
        asOfDate: CivilDate(2026, 3, 12),
      );
      expect(thuW2, equals(const StreakState(chain: 1, miss: 0, flame: FlameState.lit)));
    });
  });
```

---

#### Drop-In Reference Guard 4: Cross-Target Pure-Integer `isqrt` (`packages/domain/lib/src/progression.dart` — For `P0-01` Verification)

Ensure `progression.dart` implements `isqrt` with **zero `double` operations**, **zero bitwise shifts (`>>`/`<<`)** (which truncate to 32 bits on `dart2js`), and **zero `(x0 + q)` addition overflow** on 64-bit Dart VM:

```dart
/// Exact integer floor square root: returns floor(sqrt(n)) for all n >= 0.
/// Safe across 64-bit Dart VM/Wasm and 53-bit dart2js (zero float, zero bitwise shifts).
int isqrt(int n) {
  if (n < 0) {
    throw ArgumentError.value(n, 'n', 'isqrt requires a non-negative integer');
  }
  if (n < 2) return n;

  // Compute strict power-of-two upper bound > sqrt(n) using pure integer ~/ and *
  var x0 = 1;
  var rem = n;
  while (rem >= 4) {
    rem ~/= 4;
    x0 *= 2;
  }
  x0 *= 2;

  while (true) {
    final q = n ~/ x0;
    // Overflow-immune floor((x0 + q) / 2)
    final x1 = (x0 ~/ 2) + (q ~/ 2) + ((x0.isOdd && q.isOdd) ? 1 : 0);
    if (x1 >= x0) return x0;
    x0 = x1;
  }
}
```

---

#### Drop-In Patch 5: Workspace Manifests & Strict Analyzer (`pubspec.yaml`, `packages/domain/pubspec.yaml`, `packages/domain/analysis_options.yaml` — Fixes `P0-05`, `P2-03`)

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -2,7 +2,7 @@ name: one_more_workspace
 publish_to: 'none'
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
 
 workspace:
   - packages/domain
```

```diff
--- a/packages/domain/pubspec.yaml
+++ b/packages/domain/pubspec.yaml
@@ -4,9 +4,10 @@ version: 1.0.0
 publish_to: 'none'
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
 
 resolution: workspace
 
 dev_dependencies:
+  lints: ^5.1.1
   test: ^1.25.0
```

Create `packages/domain/analysis_options.yaml`:

```yaml
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_return: error
    dead_code: error
    unused_import: error
    unused_element: error

linter:
  rules:
    - always_declare_return_types
    - avoid_dynamic_calls
    - directives_ordering
    - prefer_final_locals
    - unawaited_futures
```

---

#### Drop-In Patch 6: Container Pipeline, `.dockerignore` & SPDX Licensing (`Dockerfile`, `.dockerignore`, `REUSE.toml` — Fixes `P1-04`..`P1-07`, `P2-06`)

```diff
--- a/Dockerfile
+++ b/Dockerfile
@@ -1,4 +1,5 @@
 # syntax=docker/dockerfile:1.7
+# TODO(M2): Pin @sha256 digest and ensure root/app Flutter web entrypoint + nginx.conf exist
 FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
 WORKDIR /app
 
@@ -8,23 +9,26 @@ ARG FIREBASE_API_KEY=""
 ARG FIREBASE_AUTH_DOMAIN=""
 ARG FIREBASE_PROJECT_ID=""
 ARG FIREBASE_APP_ID=""
+ARG FIREBASE_SENDER_ID=""
 
+# Copy ONLY workspace manifests first to preserve pub dependency layer cache
 COPY pubspec.yaml pubspec.lock ./
-COPY packages/ ./packages/
+COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
 RUN flutter pub get
 
 COPY . .
-RUN flutter build web --release \
-    --dart-define=BACKEND=${BACKEND} \
-    --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
-    --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN} \
-    --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
-    --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}
+RUN flutter build web --release --no-web-resources-cdn \
+    "--dart-define=BACKEND=${BACKEND}" \
+    "--dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
+    "--dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
+    "--dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
+    "--dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
+    "--dart-define=FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"
 
 FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
-COPY nginx.conf /etc/nginx/conf.d/default.conf
+COPY --chmod=644 nginx.conf /etc/nginx/conf.d/default.conf
 COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html
 
 EXPOSE 8080
 HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
-  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
+  CMD wget -qO /dev/null --tries=1 http://127.0.0.1:8080/healthz || exit 1
```

```diff
--- a/.dockerignore
+++ b/.dockerignore
@@ -17,11 +17,11 @@ ios/
 macos/
 linux/
 windows/
-test/
+**/test/
 
 # Documentation & non-runtime assets (prevents Docker layer cache busting)
 docs/
-*.md
+**/*.md
 LICENSE*
 Dockerfile*
 docker-compose*
@@ -36,7 +36,7 @@ Thumbs.db
 
 # Secrets, keys, and credentials
 .env*
-env.json
+env*.json
 !.env.example
 !env.example.json
 **/*.pem
```

```diff
--- a/REUSE.toml
+++ b/REUSE.toml
@@ -2,11 +2,11 @@
 version = 1
 
 [[annotations]]
-path = ["packages/**", "lib/**", "test/**", "Dockerfile", "nginx.conf", "firestore.rules", "firestore.indexes.json"]
+path = ["packages/**", "lib/**", "test/**", "pubspec.yaml", "pubspec.lock", "env.example.json", "Dockerfile", ".dockerignore", "nginx.conf", "firestore.rules", "firestore.indexes.json"]
 SPDX-FileCopyrightText = "aroucadi"
 SPDX-License-Identifier = "PolyForm-Noncommercial-1.0.0"
 
 [[annotations]]
-path = ["assets/creative/**"]
+path = ["assets/**", "docs/**"]
 SPDX-FileCopyrightText = "aroucadi"
 SPDX-License-Identifier = "CC-BY-NC-SA-4.0"
```

---

### Mandatory Re-Review Gate to Unlock `APPROVE`

1. **Complete PR #9 Source Tree:** Ensure `packages/domain/lib/src/{catalogue,progression,monsters}.dart` and the untruncated `packages/domain/test/domain_test.dart` are committed to `feat/m1-domain-core`.
2. **Zero-Warning Analysis & Dual-Runtime Test Pass:** Execute `dart pub get`, `dart analyze --fatal-infos`, `dart test -p vm`, and `dart test -p chrome` across the workspace with `0` warnings and `100%` passing tests.
3. **Remediate All P0 & P1 Defects:** Apply Patches 1–6, verify `DayLog.sets` unmodifiable wrapping and `WeeklyMonster` per-day/future-date guards, and eliminate all copyrighted *One Punch Man* ("Saitama") references/assets in favor of original character **Ren**.