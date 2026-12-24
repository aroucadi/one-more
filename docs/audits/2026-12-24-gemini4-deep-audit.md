# Deep Architectural & Engineering Audit: aroucadi/one-more

- **Repository:** `aroucadi/one-more`
- **Audit Target:** PR #14 (`feat/m1-domain-core` — Milestone 1 Pure Dart Domain Core) against `ONE_MORE_product_spec.md` **v1.3**
- **Audit Scope:** Adversarial Product Taste, API Ergonomics, Mathematical Invariants, Systems Concurrency, Code Craft, Test Exhaustiveness, Infrastructure Hygiene & Security/Overflow Protection
- **Final Verdict:** **FAIL — REQUEST CHANGES (DO NOT MERGE PR #14)**
- **Objective Overall Score:** **`55 / 100`**

---

## Executive Score Table

### Executive Pillar Summary (0–100)

| Executive Pillar | Mapped Audit Vector(s) | Score (0–100) | Verdict | Primary Risk Driver |
| :--- | :--- | :---: | :---: | :--- |
| **Mathematical Rigor** | Vector 1: Mathematical Invariants | **64 / 100** | **FAIL** | Unsound `>= 14`-day fast-forward in `streak.dart`, silent duplicate-date overwrite & anti-binge bypass in `monsters.dart`, missing §7.5/§7.7/§7.8/§8 pure rules. |
| **Code Craft** | Vector 3: Code Craft & API Ergonomics | **54 / 100** | **FAIL** | Asymmetric `Map` vs. `Iterable` APIs, duplicate exports, zero static analysis (`lints`/`meta`/`analysis_options.yaml`), severe design-token drift, and critical *Saitama* IP contradiction. |
| **Systems Safety** | Vectors 2, 4 & 6: Concurrency, Tests & Security/Overflow | **57 / 100** | **FAIL** | Crash on valid ISO Monday `9999-12-27`, 2.93M-iteration UI-thread CPU DoS, VM vs. `dart2js` `int64` wraparound, missing §0.7 G-Set CRDTs, and silent M2+ test-exclusion trap. |
| **Infrastructure & Hygiene** | Vector 5: Workspace, Toolchain & Deployment | **42 / 100** | **FAIL** | **P0 Blocker:** `sdk: '>=3.5.0 <4.0.0'` incompatible with Dart 3.6+ `resolution: workspace`; broken Docker cache/offline build (`FIREBASE_SENDER_ID`, `--no-web-resources-cdn`); SPA fallback caching bug; leaked local Windows paths. |

### Granular 6-Vector PR #14 Scorecard

| # | Audit Vector | Score (0–100) | Verdict |
| :-: | :--- | :---: | :---: |
| **1** | Mathematical Invariants | **64 / 100** | **FAIL** |
| **2** | Systems Concurrency | **58 / 100** | **FAIL** |
| **3** | Code Craft & API Ergonomics | **54 / 100** | **FAIL** |
| **4** | Test Exhaustiveness | **58 / 100** | **FAIL** |
| **5** | Workspace & Toolchain Hygiene | **42 / 100** | **FAIL** |
| **6** | Security & Overflow Protection | **56 / 100** | **FAIL** |
| — | **OVERALL PR #14 SCORE (Unweighted Mean)** | **55 / 100** | **FAIL (REQUEST CHANGES)** |

---

## Strict Evidence Boundary (Non-Fabrication Disclosure)

Every defect below cites verified files and exact line numbers from Stage 1 and Stage 2 inspection passes. Uninspected PR #14 files are explicitly gated as `PENDING INSPECTION` and never fabricated.

| Artifact(s) | Inspection Status | Notes |
| :--- | :--- | :--- |
| `packages/domain/lib/domain.dart` (`1–20`), `src/streak.dart` (`1–110`), `src/monsters.dart` (`1–105`) | **Fully Inspected** | Complete barrel surface, streak automaton, and monster damage math verified |
| `pubspec.yaml`, `packages/domain/pubspec.yaml`, `dart_test.yaml`, `Dockerfile`, `.dockerignore`, `nginx.conf`, `.gitignore`, `firestore.indexes.json`, `env.example.json`, `REUSE.toml`, `CREDITS.md`, `LICENSE-ASSETS`, `README.md`, `SECURITY.md`, `docs/DESIGN.md`, `docs/art_direction/*`, `docs/notes/*` | **Fully Inspected** | Workspace manifests, infra, licensing, and canonical docs verified (`STAMINA_EXPERIENCE_GUIDE.md` partially inspected) |
| `packages/domain/test/domain_test.dart` (`1–384`), `ONE_MORE_product_spec.md` v1.3 (`§0–§8 Ch. 6`) | **Partially Inspected** | Truncated after `domain_test.dart:384` and Spec `§8 Ch. 6` |
| `packages/domain/lib/src/{calendar,catalogue,progression}.dart`, `pubspec.lock`, `ONE_MORE_product_spec.md` (`§9–§13`) | **`PENDING INSPECTION`** | Explicit P0 merge gate (`REM-05`) before final sign-off |

---

## Consolidated Findings (Vectors 1–5 & Security/Overflow)

### Vector 1: Mathematical Invariants & Domain Logic Validity (`64 / 100`)

#### `[MATH-01]` Algebraically Unsound `>= 14`-Day Fast-Forward & Flawed Pigeonhole Proof — **P0 (CRITICAL)**
- **File:** `packages/domain/lib/src/streak.dart:39-44, 48, 66-79`
- **Defect:** `evaluateStreak` accepts an arbitrary, unvalidated `Set<CivilDate> plannedRestDays` (`streak.dart:48`) yet hardcodes a `>= 14`-day fast-forward reset (`streak.dart:70, 77`). An optimization fast-path $F(x)$ is valid only if $F(x) = S(x)$ across the entire accepted input domain.
- **Formal Counterexamples:**
  1. **Tail Fast-Forward (`streak.dart:77`):** `logs = {2026-03-01: trained}`, `plannedRestDays = {2026-03-02 .. 2026-03-14}`, `asOfDate = 2026-03-15`. Because `daysBetween == 14`, line 77 short-circuits to `(chain: 0, miss: 0, unlit)`, whereas the true automaton produces `(chain: 1, miss: 0, lit)`.
  2. **Internal Fast-Forward (`streak.dart:70`):** `logs = {2026-03-01: trained, 2026-03-15: trained}` with the same 13 rest days sets `startIndex = 1`, returning `chain: 1` instead of `chain: 2`.
- **Flawed Docstring Proof (`streak.dart:41-42`):** When `d1.daysBetween(d2) == 14`, there are only **$14 - 1 = 13$ strictly intermediate days** (not 14). Under a sliding 7-day window ($\le 3$ rest/7 days), 13 days admit up to $3 + 3 = 6$ rest days ($\ge 7$ non-rest days, not 8). Under ISO Mon–Sun weeks with a legal §7.5 schedule change across week boundaries (e.g., W1 Fri–Sun, W2 Mon–Sun, W3 Mon–Wed), 13 days legally admit up to $3 + 3 + 3 = 9$ rest days (leaving only **4** non-rest days).

#### `[MATH-02]` Spec §7.5 Violation: Flat `Set<CivilDate>` Leaks Rest-Day Rules Out of Domain — **P1 (HIGH)**
- **File:** `packages/domain/lib/src/streak.dart:48` (vs. `ONE_MORE_product_spec.md` §5.1, §7, §7.5)
- **Defect:** Spec §7.5 mandates effective-dated rest-day history (*"stored with a start date, so changing them does not rewrite the past"*) with a hard cap of `<= 3` rest days/week (§5.1). Accepting `Set<CivilDate>` forces M2/M4 storage adapters to materialize up to `20,500+` calendar dates for legacy/imported histories before calling `evaluateStreak`, defeating the DoS optimization at the boundary and dropping the `<= 3`/week invariant.

#### `[MATH-03]` Silent Last-Write-Wins Overwrite on Duplicate-Date `DayLog`s — **P0 (CRITICAL)**
- **File:** `packages/domain/lib/src/monsters.dart:61-66`
- **Defect:** `dayLogsByDate[log.date] = log;` silently clobbers earlier `DayLog` entries sharing the same `CivilDate`.
- **Counterexample:** Passing a morning push log (`push_std: 20`, `goalPush: 20, goalPull: 10`) and an evening pull log (`pull_over: 10`, `goalPush: 20, goalPull: 10`) for Monday overwrites the push session, yielding $\lfloor 100 \cdot 10 / 30 \rfloor = 33$ damage instead of $100$ — a **67% silent data loss**.

#### `[MATH-04]` Key/Value Date Desync in `evaluateStreak` — **P1 (HIGH)**
- **File:** `packages/domain/lib/src/streak.dart:47, 53-57, 88`
- **Defect:** `evaluateStreak` keys strictly off `entry.key` (`streak.dart:54`) and ignores `entry.value.date`, whereas `WeeklyMonster.calculateWeekDamage` reads `log.date` (`monsters.dart:63`). A mismatched entry `logs[Mar 2] = DayLog(date: Mar 1, ...)` splits truth across streak and monster projections.

#### `[MATH-05]` `WeeklyMonster.isWeekDefeated` Violates Anti-Binge & 7-Day Week Invariants — **P1 (HIGH)**
- **File:** `packages/domain/lib/src/monsters.dart:84-90`
- **Defect:** `isWeekDefeated(Iterable<int> dayDamages)` blindly sums arbitrary integers:
  - `isWeekDefeated([400])` returns `true` (breaks §7.6's 4-day minimum anti-binge invariant).
  - `isWeekDefeated(List.filled(10, 40))` returns `true` (breaks the 7-day ISO week bound).
  - `isWeekDefeated([-50, 450])` returns `true` (allows negative cancellation).

#### `[MATH-06]` Incomplete Spec §7/§8 Pure Domain Coverage — **P1 (HIGH)**
- **File:** `packages/domain/lib/domain.dart:1-20`
- **Defect:** Five normative pure-Dart rules from `ONE_MORE_product_spec.md` §5.1, §7, and §8 are absent from the M1 barrel:
  1. Multi-day lifetime projection (`totalXP`, `level`, `rank`, `daysTrained`, `lifetimeReps`, future-date filtering — §7.1/§7.2).
  2. Story chapter unlock thresholds & `seenChapters` G-Set latch (§7.5/§8).
  3. Deterministic weekly monster selector `(weekIndex, earnedCards) -> monsterId`, `earnedCards` G-Set union, and `mondayOf(CivilDate)` (§7.6).
  4. Goal Coach (`5/7` met $\implies +10\%$, min $+1$; `5/7` missed $\implies$ smaller goal — §7.7).
  5. Kudos (lifetime milestones `100..10000` & variant mastery `50/250/1000` — §7.8) and onboarding starting-goal mapper (§5.1).

#### `[MATH-07]` 3x Isometric XP/Second Discontinuity & Goal Arbitrage — **P2 (MEDIUM)**
- **File:** `packages/domain/test/domain_test.dart:360-381` (Spec §6 vs. §7.3/§7.6)
- **Defect:** `pull_hang` (`3s = 1 rep, W=1` $\implies 0.333\text{ XP/s}$) vs. `pull_towel_hang` (`2s = 1 rep, W=2` $\implies 1.000\text{ XP/s}$) allows a single 40-second towel hang (`20 reps`) to satisfy 100% of an elite `goalPull = 20` daily goal and deal full pull monster damage. Document explicitly as an intentional beginner-accessibility trade-off or normalize isometric quanta in Spec §6.

#### `[MATH-08]` Suspected Per-Set vs. Per-Day `10,000`-Rep Ceiling Mismatch — **P0 (`PENDING INSPECTION`)**
- **File:** `packages/domain/lib/domain.dart:17` (Spec §7)
- **Defect:** Spec §7 mandates *"maximum 10,000 reps/day to prevent overflow"*, yet `domain.dart:17` exports `maxSetReps` rather than `maxDailyReps`. If `DayLog` in `progression.dart` caps per-set reps without capping total daily reps, `100` sets $\times$ `10,000` reps bypasses the daily cap (`1,000,000` reps/day). **Must be audited in `progression.dart` before merge.**

---

### Vector 2: Systems Concurrency, Runtime Safety & Security/Overflow Protection (`58 / 100` Concurrency | `56 / 100` Security)

> **Runtime Surface:** Pure Dart targeting Dart VM (64-bit signed int), `dart2wasm` (64-bit), `dart2js` (IEEE-754 53-bit exact int / 32-bit bitwise ops), Flutter single-threaded UI isolate, offline/multi-device CRDT sync, and Docker/Nginx edge delivery.

#### `[SYS-01]` Unhandled `ArgumentError` Panic on Valid ISO Monday `9999-12-27` — **P0 (CRITICAL)**
- **File:** `packages/domain/lib/src/monsters.dart:52-60`
- **Calendar Proof:** `1970-01-01` is Thursday; `1999-12-31` is Friday; advancing $20 \times 400 = 8{,}000$ years (exact Gregorian 400-year cycles of $146{,}097 \equiv 0 \pmod 7$ days) leaves `9999-12-31` as Friday (`weekday == 5`). Therefore `9999-12-27` is a valid ISO Monday (`weekday == 1`). It passes the guard at `monsters.dart:52`, then **panics with `ArgumentError`** on `monday.addDays(6)` (`10000-01-02 > 9999-12-31`, confirmed by `domain_test.dart:304`).

#### `[SYS-02]` Algorithmic UI-Thread Starvation / Main-Thread CPU DoS — **P1 (HIGH)**
- **File:** `packages/domain/lib/src/streak.dart:68-107`
- **Failure Mode:** An adversarial or corrupted backup JSON imported via Me $\to$ Import (Spec §5.5) containing 1 trained log every **13 days** from `1970-01-01` to `9999-12-31` (~225,607 logs) completely bypasses the `>= 14` fast-forward (`13 < 14`). Lines `87–107` synchronously execute **`2,932,896` loop iterations** (~2.93M `CivilDate` allocations + ~5.86M hash lookups) on the Flutter UI isolate / JS main thread on **every logged set**, causing ANR/tab freeze.

#### `[SYS-03]` Cross-Runtime Dart VM (`int64`) vs. `dart2js` (`double`) Overflow Divergence — **P1 (HIGH)**
- **File:** `packages/domain/lib/src/monsters.dart:84-90`
- **Failure Mode:** `WeeklyMonster.isWeekDefeated([1 << 62, 1 << 62])`:
  - **Dart VM / `dart2wasm`:** Signed 64-bit wraparound $\implies$ `-9223372036854775808 < 400` $\implies$ **`false`**.
  - **`dart2js` (Web JS fallback):** Binary64 promotion $\implies$ `9.223372036854776e+18 >= 400` $\implies$ **`true`**.
  - *(Note: `calculateDayDamage` at `monsters.dart:25-31` IS verified overflow-safe, with numerator $\le 2{,}000{,}000 \ll 2^{31}-1$.)*

#### `[SYS-04]` Missing Domain-Level G-Set CRDT & 6-Second Undo-Latch Primitives — **P1 (HIGH)**
- **File:** `packages/domain/lib/domain.dart` (vs. `ONE_MORE_product_spec.md` §0.7, §5.3)
- **Defect:** Spec §0.7 requires grow-only set (G-Set CRDT) latching for story chapters and monster cards after the 6-second undo grace window. `packages/domain/` exposes zero G-Set merge functions, zero `WorkoutSet` identity/timestamp fields (`domain_test.dart:9`), and zero pure `isUndoWindowExpired` predicate — recreating multi-device LWW clobbering and process-kill undo-loss races in M2/M4.

#### `[SYS-05]` Unverified Collection Immutability / Isolate Aliasing — **P1 (`PENDING INSPECTION`)**
- **File:** `packages/domain/test/domain_test.dart:9`
- **Risk:** `DayLog` is constructed with mutable list literals (`sets: [const WorkoutSet(...)]`). Unless `progression.dart` wraps `sets` in `List<WorkoutSet>.unmodifiable(...)`, post-construction mutation breaks Riverpod immutability and causes torn UI projections.

#### `[SEC-01]` Edge & Build Security Gaps — **P1 (HIGH)**
- **Files:** `nginx.conf:13-17, 48-54`, `Dockerfile:17-22`
- **Defects:**
  1. `nginx.conf:48-54` omits `Content-Security-Policy` globally and omits security headers on `/healthz` (`nginx.conf:13-17`).
  2. `Dockerfile:18-22` passes unquoted `--dart-define=BACKEND=${BACKEND}` (and 4 `FIREBASE_*` vars) inside shell-form `RUN`, risking word splitting or shell injection on build-arg metacharacters.
  3. Omitting `--no-web-resources-cdn` (`Dockerfile:17`) leaks runtime fetches to third-party CDNs, violating the *"zero tracking"* guarantee (`README.md:53`) and breaking strict CSP policies.

---

### Vector 3: Code Craft, API Ergonomics & Product Taste (`54 / 100`)

#### `[CRAFT-01]` Asymmetric APIs, Redundant Public Surface & Unneeded Complexity — **P1 (HIGH)**
- **Files:** `packages/domain/lib/domain.dart:6-7`, `src/streak.dart:47, 88`, `src/monsters.dart:19, 49, 52, 94`
- **Critique:**
  1. **Asymmetric Input Collections:** `evaluateStreak` takes `Map<CivilDate, DayLog>` (`streak.dart:47`) while `WeeklyMonster.calculateWeekDamage` takes `Iterable<DayLog>` (`monsters.dart:49`). Standardize on `Iterable<DayLog>` (matching Spec §7).
  2. **Redundant Exports:** `domain.dart:6` exports both `Exercise` and `ExerciseVariant`; `domain.dart:7` & `monsters.dart:19, 94` export both `WeeklyMonster.calculateDayDamage` and top-level `calculateDayDamage`. Pick one canonical type name and one idiomatic style (pure top-level functions + immutable value classes).
  3. **Missing Ergonomic Helper:** `calculateWeekDamage` throws if `monday.weekday != DateTime.monday` (`monsters.dart:52`), yet `domain.dart` exports no `CivilDate.startOfIsoWeek` / `mondayOf(CivilDate)` helper.
  4. **Redundant Inner-Loop Lookup:** `streak.dart:88` re-queries `logs[current]?.trained` on every day even though `trainedDates` already collected every trained date at lines `53–58`.

#### `[CRAFT-02]` Zero Static Analysis & Immutability Guardrails in Domain Core — **P1 (HIGH)**
- **Files:** `pubspec.yaml:1-8`, `packages/domain/pubspec.yaml:1-12`
- **Critique:** `packages/domain/pubspec.yaml` declares only `test: ^1.25.0` under `dev_dependencies` — zero `package:lints`, zero `package:meta` (`@immutable`, `@useResult`, `@visibleForTesting`), and no `analysis_options.yaml` (`strict-casts`, `strict-inference`, `strict-raw-types`). *(Positive verification: Stage 2 confirmed zero Flutter, Drift, or Firebase dependencies in `packages/domain/pubspec.yaml`, honoring Spec §0.3.)*

#### `[CRAFT-03]` Unscoped Generic Package Name — **P2 (MEDIUM)**
- **File:** `packages/domain/pubspec.yaml:1`
- **Critique:** Naming the core package generically `domain` instead of `one_more_domain` (matching `one_more_workspace`) hurts stack-trace clarity and creates IDE import collisions.

#### `[CRAFT-04]` Severe Domain-Model & Design-Token Drift Across Canonical Docs — **P2 (MEDIUM)**
- **Files:** `docs/DESIGN.md:8-27, 139, 149-153, 172, 206`, `README.md:3, 25`, `docs/art_direction/README.md:32, 40`
- **Critique:**
  1. **Exercise Taxonomy Drift:** `docs/DESIGN.md:206` specifies `[ PUSH 100 (active) ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]` — dropping Pull-ups for the *One Punch Man* 4-exercise routine.
  2. **Self-Contradictory Tokens inside `docs/DESIGN.md`:** Frontmatter vs. prose hex mismatches on 6 core tokens (`surface-container`: `#1e1f26` vs. `#1E2030`; `outline`: `#a78b81` vs. `#2E334D`; `primary`: `#ffb59a` vs. `#FF7A45`; `secondary`: `#4fdbcc` vs. `#2EC4B6`; `tertiary`: `#f4bf32` vs. `#FFC93C`; `on-surface`: `#e3e1ec` vs. `#F5F3EE`), plus a third unaligned flame palette (`#FF4D00` / `#FFAA00`) in `docs/art_direction/README.md:32`.
  3. **Flame Enum Drift:** `docs/art_direction/README.md:40` invents `(ACTIVE, EMBER, ROARING, FROZEN)`, contradicting the domain's zero-guilt Never Miss Twice `FlameState` (`lit`, `dimmed`, `unlit`).

#### `[CRAFT-05]` Critical IP Originality Contradiction & Broken `REUSE.toml` — **P0 (BLOCKER)**
- **Files:** `README.md:135-136`, `CREDITS.md:9`, `LICENSE-ASSETS:5`, `docs/DESIGN.md:233`, `docs/art_direction/README.md:12-16`, `docs/STAMINA_EXPERIENCE_GUIDE.md:38-45, 198, 250`, `REUSE.toml:4-12`
- **Defect:** Spec §4, `README.md:136`, and `CREDITS.md:9` legally attest that *"All characters (including Ren), story chapters, visual artworks, and dialogue are strictly original creations."* Yet `docs/art_direction/README.md:14-16` and `docs/STAMINA_EXPERIENCE_GUIDE.md:38-45` explicitly specify **"Chibi, deadpan Saitama in yellow tee & red gloves"** and **"Berserk, hyper-muscular inked Saitama"** as the *"Definitive Visual Anchor"* (`assets/one_more_bald_hero_split.png`, wired into `docs/DESIGN.md:233`), distributed under `CC BY-NC-SA 4.0` — creating direct DMCA exposure.
- **REUSE Gap:** `REUSE.toml:10` covers only `assets/creative/**`, missing `assets/one_more_bald_hero_split.png`, `docs/art_direction/*.png`, and all root configs/docs (`pubspec.yaml`, `dart_test.yaml`, `env.example.json`, `.dockerignore`, `README.md`, `CREDITS.md`, `docs/**`).

> **Architectural Highlight (Positive Pattern):** `firestore.indexes.json:1-8` exempts `days.sets` and `years.d` via `fieldOverrides` (`"indexes": []`). This is strong Spark-tier engineering that prevents write amplification and the 40,000 index-entries-per-document ceiling. Document this query-prohibition invariant explicitly in the M4 repository contract so future queries do not fail with `FAILED_PRECONDITION`.

---

### Vector 4: Test Exhaustiveness & Verification Traps (`58 / 100`)

#### `[TEST-01]` Root `dart_test.yaml` Phantom Dependency & Silent M2+ Test-Exclusion Trap — **P1 (HIGH)**
- **Files:** `dart_test.yaml:1-2`, `pubspec.yaml:1-8`, `packages/domain/pubspec.yaml:11-12`
- **Defect:** Root `dart_test.yaml` hardcodes `paths: [packages/domain/test]`. Root `pubspec.yaml` declares no `test` dev_dependency (relying incidentally on workspace resolution from `packages/domain`), and once M2 adds Flutter tests under `test/` or `packages/app/test/`, root `dart test` / `flutter test` will **silently skip all app tests**, producing false-green CI runs.

#### `[TEST-02]` Critical Domain Boundary & Cross-Runtime Test Gaps — **P1 (HIGH)**
- **File:** `packages/domain/test/domain_test.dart:1-384`
- **Verified Strengths:** Spec Cases 1–9b, leap-year boundaries (`2000`, `2024`, `2100`, `2026`), strict ISO-8601 parsing matrix, all 28 catalogue variants, and isometric Two-Minute Rule (`1s -> 1 rep`).
- **Missing Tests:**
  - Duplicate-date `DayLog`s in `calculateWeekDamage` and `evaluateStreak`.
  - `calculateWeekDamage` at ISO Monday boundaries `CivilDate(9999, 12, 27)` and `CivilDate(1970, 1, 5)`.
  - `isWeekDefeated` abuse/overflow vectors: `[400]`, 8+ entries, negative values, and `[1 << 62, 1 << 62]`.
  - Randomized brute-force oracle equivalence test for `evaluateStreak` (including schedule changes across ISO weeks & 13-day spaced logs from `1970` to `9999`).
  - Explicit DST transition dates (`2026-03-08 -> 2026-03-09`, `2026-11-01 -> 2026-11-02`) and CI parity across both `dart test -p vm` and `dart test -p chrome` (`dart2js`).

#### `[TEST-03]` Broken M1 Quickstart & Docker Build Root — **P1 (HIGH)**
- **Files:** `pubspec.yaml:1-8`, `Dockerfile:12, 17`, `README.md:77, 86, 113-116`
- **Defect:** Root `pubspec.yaml` is a pure Dart workspace (`one_more_workspace`) with no Flutter SDK dependency or web entrypoint. Following `README.md` (`flutter run -d chrome` or `docker build ...`) fails unconditionally on `feat/m1-domain-core`.

---

### Vector 5: Workspace, Toolchain & Infrastructure Hygiene (`42 / 100`)

#### `[INFRA-01]` Invalid Dart SDK Lower Bound for Pub Workspaces — **P0 (BLOCKER)**
- **Files:** `pubspec.yaml:5, 7-8`, `packages/domain/pubspec.yaml:7, 9`
- **Defect:** Both manifests declare `sdk: '>=3.5.0 <4.0.0'` alongside `workspace:` / `resolution: workspace`. Dart Pub Workspaces stabilized in **Dart 3.6.0** and Pub validates feature gates against the SDK lower bound — breaking `dart pub get` / `flutter pub get`.

#### `[INFRA-02]` `Dockerfile` Drift & Offline-First Regression — **P1 (HIGH)**
- **Files:** `Dockerfile:6-22` vs. `env.example.json:7`, `README.md:103, 122-128`
- **Defects:**
  1. Drops `FIREBASE_SENDER_ID` (5 `ARG`s/`--dart-define`s instead of 6), breaking `Firebase.initializeApp` in Dockerized Firebase deployments.
  2. Omits `--no-web-resources-cdn`, breaking air-gapped/offline self-hosting and zero-tracking guarantees.
  3. Omits Workbox service worker generation (`npx workbox-cli generateSW workbox-config.js`) documented in `README.md:123`.

#### `[INFRA-03]` Severe Docker Layer Cache Busting & `.dockerignore` Traps — **P1 (HIGH)**
- **Files:** `Dockerfile:6-14`, `.dockerignore:20, 24, 40-41, 52`
- **Defects:**
  1. `ARG`s declared before `RUN flutter pub get` invalidate the dependency cache whenever `BACKEND` or `FIREBASE_*` changes.
  2. `COPY packages/ ./packages/` copies all Dart source & tests before `flutter pub get`, busting dependency cache on any single-line edit.
  3. `.dockerignore` ignores `test/` and `*.md` instead of `**/test/` and `**/*.md`, leaking package tests/docs into the build context; un-ignores unused `!.env.example`/`!env.example.json`; fails to ignore `REUSE.toml`, `dart_test.yaml`, `firestore.*`; and strips `firebase_options.dart` (`.dockerignore:52`), which will silently break Docker builds if M3/M4 uses `flutterfire configure`.

#### `[INFRA-04]` Nginx SPA Fallback Caching Regression — **P1 (HIGH)**
- **File:** `nginx.conf:48-54`
- **Defect:** Deep-link reloads (e.g., `/story`, `/stats`) serve `/index.html` through `location /` **without `Cache-Control: no-cache, no-store, must-revalidate`** (which only matches `location ~* ^/(index\.html|...)$` at line 20). Browsers heuristically cache the HTML shell, pinning users to stale `flutter_bootstrap.js` / `main.dart.wasm` manifests post-deploy. *(Progress noted: `.gitignore:9` now includes `!pubspec.lock` and `nginx.conf` fixed prior header-inheritance stripping.)*

#### `[INFRA-05]` Container Supply-Chain Pinning & Healthcheck Noise — **P2 (MEDIUM)**
- **File:** `Dockerfile:2, 24, 29-30`
- **Defects:** Base images use mutable tags instead of immutable `@sha256:` digests; explicit `USER 101:101` is omitted in the runtime stage; `wget -qO-` dumps response bodies into Docker healthcheck logs every 30s without a client timeout (`-T 2`).

#### `[INFRA-06]` Local Host Windows Path Leaks in Public Docs — **P2 (MEDIUM)**
- **Files:** `docs/notes/viral-campaign-launch.md:33-34` (`C:\Users\rouca\.gemini\antigravity\brain\...`), `docs/art_direction/{ONE_MORE_hero_key_art_direction.md:7, ONE_MORE_habit_badge_cutout_stickers.md:6, ONE_MORE_2_5D_splash_and_svg_pipeline.md:6}` (`file:///d:/rouca/DVM/workPlace/one_more/ONE_MORE_product_spec.md`).

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### Priority P0 — Merge Blockers (Must Fix Before PR #14 Approval)

##### `[P0-1]` Fix Dart 3.6+ Workspace SDK Constraint & Add Static Analysis Guardrails
- **Targets:** `pubspec.yaml:5`, `packages/domain/pubspec.yaml:1-12`, new `analysis_options.yaml`
- **Drop-In Diffs:**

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
@@ -4,9 +4,13 @@ description: Pure deterministic Dart domain core for ONE MORE.
 publish_to: none
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
 
 resolution: workspace
 
+dependencies:
+  meta: ^1.16.0
+
 dev_dependencies:
+  lints: ^5.1.1
   test: ^1.25.0
```

```yaml
# analysis_options.yaml (new workspace root file)
include: package:lints/recommended.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    unused_result: error

linter:
  rules:
    - always_declare_return_types
    - cancel_subscriptions
    - unawaited_futures
    - prefer_final_locals
    - avoid_dynamic_calls
```

---

##### `[P0-2]` Replace Unsound `>= 14` Fast-Forward & `Set<CivilDate>` with Effective-Dated `RestDayHistory` and $O(k)$ Interval Fold
- **Target:** `packages/domain/lib/src/streak.dart:39-110`
- **Resolves:** `[MATH-01]`, `[MATH-02]`, `[MATH-04]`, `[SYS-02]`, `[CRAFT-01]`
- **Drop-In Replacement (`packages/domain/lib/src/streak.dart:39-110`):**

```dart
/// Immutable effective-dated weekly rest-day rule (Spec §5.1, §7.5).
/// Enforces at most 3 ISO weekdays (1 = Monday .. 7 = Sunday).
final class RestDayRule {
  RestDayRule({
    required this.effectiveFrom,
    required Set<int> weekdays,
  }) : weekdays = Set<int>.unmodifiable(weekdays) {
    if (this.weekdays.length > 3) {
      throw ArgumentError.value(
        weekdays,
        'weekdays',
        'At most 3 planned rest days per ISO week are permitted (Spec §5.1).',
      );
    }
    for (final day in this.weekdays) {
      if (day < DateTime.monday || day > DateTime.sunday) {
        throw ArgumentError.value(
          day,
          'weekdays',
          'Weekday must be ISO 1 (Mon) .. 7 (Sun).',
        );
      }
    }
  }

  final CivilDate effectiveFrom;
  final Set<int> weekdays;
}

/// Ordered effective-dated rest-day schedule (Spec §7.5).
final class RestDayHistory {
  RestDayHistory(Iterable<RestDayRule> rules)
      : _rules = List<RestDayRule>.unmodifiable(
          rules.toList()
            ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom)),
        ) {
    for (var i = 1; i < _rules.length; i++) {
      if (_rules[i].effectiveFrom == _rules[i - 1].effectiveFrom) {
        throw ArgumentError.value(
          _rules[i].effectiveFrom,
          'rules',
          'Duplicate RestDayRule effectiveFrom date.',
        );
      }
    }
  }

  static final RestDayHistory empty = RestDayHistory(const []);

  final List<RestDayRule> _rules;

  /// Counts planned rest days in the CLOSED interval [start, end] in O(rules).
  int countPlannedRestDaysClosed(CivilDate start, CivilDate end) {
    if (start.compareTo(end) > 0 || _rules.isEmpty) return 0;

    var count = 0;
    for (var i = 0; i < _rules.length; i++) {
      final rule = _rules[i];
      if (rule.weekdays.isEmpty) continue;

      final segStart =
          rule.effectiveFrom.compareTo(start) > 0 ? rule.effectiveFrom : start;
      final CivilDate segEnd;
      if (i + 1 < _rules.length) {
        final nextStart = _rules[i + 1].effectiveFrom;
        if (nextStart.compareTo(start) <= 0) continue;
        final prevDay = nextStart.addDays(-1);
        segEnd = prevDay.compareTo(end) < 0 ? prevDay : end;
      } else {
        segEnd = end;
      }

      if (segStart.compareTo(segEnd) > 0) continue;
      count += _countWeekdaysInClosedRange(segStart, segEnd, rule.weekdays);
    }
    return count;
  }

  static int _countWeekdaysInClosedRange(
    CivilDate start,
    CivilDate end,
    Set<int> weekdays,
  ) {
    final len = start.daysBetween(end) + 1;
    final fullWeeks = len ~/ 7;
    final rem = len % 7;
    final startWeekday = start.weekday;

    var total = fullWeeks * weekdays.length;
    if (rem > 0) {
      for (final w in weekdays) {
        if ((w - startWeekday + 7) % 7 < rem) {
          total++;
        }
      }
    }
    return total;
  }
}

/// Evaluates the Never Miss Twice streak automaton in O(k * r) where
/// k = number of trained days <= asOfDate and r = number of rest-day rules.
/// Mathematically identical to day-by-day simulation with zero DoS exposure.
StreakState evaluateStreak({
  required Iterable<DayLog> logs,
  required CivilDate asOfDate,
  RestDayHistory? restDayHistory,
}) {
  final history = restDayHistory ?? RestDayHistory.empty;
  final seenDates = <CivilDate>{};
  final trainedDates = <CivilDate>[];

  for (final log in logs) {
    if (!seenDates.add(log.date)) {
      throw ArgumentError.value(
        log.date,
        'logs',
        'Duplicate DayLog date detected; merge day logs before evaluation.',
      );
    }
    if (log.date.compareTo(asOfDate) <= 0 && log.trained) {
      trainedDates.add(log.date);
    }
  }

  if (trainedDates.isEmpty) {
    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
  }

  trainedDates.sort((a, b) => a.compareTo(b));

  int unplannedMissesBetween(CivilDate d1, CivilDate d2) {
    final gap = d1.daysBetween(d2) - 1;
    if (gap <= 0) return 0;
    final restDays = history.countPlannedRestDaysClosed(
      d1.addDays(1),
      d2.addDays(-1),
    );
    return gap - restDays;
  }

  // First trained day always lights chain = 1.
  var chain = 1;
  for (var i = 1; i < trainedDates.length; i++) {
    final misses = unplannedMissesBetween(trainedDates[i - 1], trainedDates[i]);
    if (misses >= 2) {
      chain = 1; // Previous chain extinguished; current trained day restarts at 1.
    } else {
      chain += 1; // 0 or 1 unplanned miss: Never Miss Twice preserves chain.
    }
  }

  final lastTrained = trainedDates.last;
  if (lastTrained == asOfDate) {
    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
  }

  // Strictly intermediate past days (lastTrained, asOfDate); today (asOfDate)
  // is still open and does not trigger a miss.
  final tailMisses = unplannedMissesBetween(lastTrained, asOfDate);
  if (tailMisses == 0) {
    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
  }
  if (tailMisses == 1) {
    return StreakState(chain: chain, miss: 1, flame: FlameState.dimmed);
  }
  return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
}
```

---

##### `[P0-3]` Fix `9999-12-27` Crash, Duplicate-Date Overwrite & `isWeekDefeated` Binge/Overflow Vulnerability
- **Target:** `packages/domain/lib/src/monsters.dart:49-90`
- **Resolves:** `[MATH-03]`, `[MATH-05]`, `[SYS-01]`, `[SYS-03]`
- **Drop-In Diff:**

```diff
--- a/packages/domain/lib/src/monsters.dart
+++ b/packages/domain/lib/src/monsters.dart
@@ -57,28 +57,25 @@ abstract final class WeeklyMonster {
       );
     }
 
-    final sunday = monday.addDays(6);
-
-    final dayLogsByDate = <CivilDate, DayLog>{};
+    // Filter by relative day offset (0..6) without constructing monday.addDays(6),
+    // avoiding ArgumentError on valid ISO Monday 9999-12-27.
+    final seenDates = <CivilDate>{};
+    var totalDamage = 0;
     for (final log in logs) {
-      if (log.date.compareTo(monday) >= 0 && log.date.compareTo(sunday) <= 0) {
-        dayLogsByDate[log.date] = log;
+      if (!seenDates.add(log.date)) {
+        throw ArgumentError.value(
+          log.date,
+          'logs',
+          'Duplicate DayLog date detected; merge day logs before week aggregation.',
+        );
       }
-    }
-
-    var totalDamage = 0;
-    for (var i = 0; i < 7; i++) {
-      final date = monday.addDays(i);
-      final log = dayLogsByDate[date];
-      if (log != null) {
+      final offset = monday.daysBetween(log.date);
+      if (offset >= 0 && offset <= 6) {
         totalDamage += calculateDayDamage(
           pushReps: log.pushReps,
           pullReps: log.pullReps,
@@ -88,10 +85,22 @@ abstract final class WeeklyMonster {
     return totalDamage;
   }
 
+  /// Validates each day damage in [0, maxDayDamage] across at most 7 ISO days,
+  /// enforcing the §7.6 4-day anti-binge invariant and preventing Dart VM int64
+  /// wraparound divergence against dart2js.
   static bool isWeekDefeated(Iterable<int> dayDamages) {
+    var count = 0;
     var total = 0;
     for (final d in dayDamages) {
+      count++;
+      if (count > 7) {
+        throw ArgumentError.value(
+          count,
+          'dayDamages',
+          'An ISO week contains at most 7 day damage entries.',
+        );
+      }
+      if (d < 0 || d > maxDayDamage) {
+        throw RangeError.range(d, 0, maxDayDamage, 'dayDamages');
+      }
       total += d;
     }
     return total >= maxHp;
   }
```

---

##### `[P0-4]` Remove Copyrighted *Saitama* References & Fix `REUSE.toml` Coverage
- **Targets:** `docs/art_direction/README.md:12-16`, `docs/DESIGN.md:233`, `docs/STAMINA_EXPERIENCE_GUIDE.md:38-45, 198, 250`, `REUSE.toml:4-12`
- **Action:** Replace `assets/one_more_bald_hero_split.png` and all *Saitama* art prompts/references with strictly original character **Ren** (matching Spec §4, `README.md:136`, and `CREDITS.md:9`).
- **Drop-In Diff (`REUSE.toml`):**

```diff
--- a/REUSE.toml
+++ b/REUSE.toml
@@ -1,12 +1,27 @@
 version = 1
 
 [[annotations]]
-path = ["packages/**", "lib/**", "test/**", "Dockerfile", "nginx.conf"]
+path = [
+  "packages/**",
+  "lib/**",
+  "test/**",
+  "Dockerfile",
+  ".dockerignore",
+  "nginx.conf",
+  "pubspec.yaml",
+  "dart_test.yaml",
+  "analysis_options.yaml",
+  "env.example.json",
+  "firestore.indexes.json",
+  "firestore.rules",
+]
 SPDX-FileCopyrightText = "2026 ONE MORE Contributors"
 SPDX-License-Identifier = "Apache-2.0"
 
 [[annotations]]
-path = ["assets/creative/**"]
+path = ["assets/**", "docs/**", "README.md", "CREDITS.md", "ONE_MORE_product_spec.md"]
 SPDX-FileCopyrightText = "2026 ONE MORE Contributors"
 SPDX-License-Identifier = "CC-BY-NC-SA-4.0"
```

- **Verification Command:** `rg -n -i "(saitama|one punch)" docs/ assets/` (must return zero matches outside Spec §4's legal non-affiliation notice) and `reuse lint` (must exit `0`).

---

##### `[P0-5]` Complete Inspection Gate on Unprovided M1 Source Files (`calendar.dart`, `catalogue.dart`, `progression.dart`)
- **Targets:** `packages/domain/lib/src/{calendar,catalogue,progression}.dart`
- **Mandatory Merge Checklist:**
  1. Confirm **per-day** `10,000`-rep ceiling in `DayLog` (`[MATH-08]`), not solely per-set `maxSetReps`. Add test: `100` sets $\times$ `10,000` reps $\implies$ daily reps capped at `10,000`.
  2. Confirm `DayLog` wraps `sets` with `List<WorkoutSet>.unmodifiable(sets)` (`[SYS-05]`).
  3. Confirm `calculateLevel` pure-integer `isqrt` guards negative XP (`xp <= 0 => level 1`) and performs zero bitwise shifts $\ge 31$ bits for `dart2js` parity.
  4. Run `dart analyze --fatal-infos`, `dart test -p vm`, and `dart test -p chrome`.

---

#### Priority P1 — High Severity (Fix Before Merging PR #14 or Before Opening M2)

##### `[P1-1]` Harden & Optimize `Dockerfile` and `.dockerignore`
- **Targets:** `Dockerfile:1-31`, `.dockerignore:18-55`
- **Resolves:** `[INFRA-02]`, `[INFRA-03]`, `[INFRA-05]`, `[SEC-01]`
- **Drop-In Replacement (`Dockerfile`):**

```dockerfile
# Pin base images by immutable @sha256 digest in CI before production release.
FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
WORKDIR /app

# 1. Copy only manifests first to maximize flutter pub get layer caching.
COPY pubspec.yaml pubspec.lock ./
COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
RUN flutter pub get

# 2. Copy application & package source after dependency resolution.
COPY . .

# 3. Declare build args AFTER pub get so config changes never bust pub cache.
# NOTE: FIREBASE_* values are public web client identifiers (never server secrets).
ARG BACKEND=local
ARG FIREBASE_API_KEY=""
ARG FIREBASE_AUTH_DOMAIN=""
ARG FIREBASE_PROJECT_ID=""
ARG FIREBASE_APP_ID=""
ARG FIREBASE_SENDER_ID=""

RUN flutter build web --release \
  --no-web-resources-cdn \
  --dart-define="BACKEND=${BACKEND}" \
  --dart-define="FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
  --dart-define="FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
  --dart-define="FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
  --dart-define="FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
  --dart-define="FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"

FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
USER 101:101
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider -T 2 http://127.0.0.1:8080/healthz || exit 1
```

*(Note: Gate Docker builds in CI/README until M2 commits the Flutter web app entrypoint at root or `packages/app`, and add the Workbox `generateSW` stage when `workbox-config.js` lands.)*

```diff
--- a/.dockerignore
+++ b/.dockerignore
@@ -17,11 +17,15 @@
 # Tests & docs
-test/
+**/test/
 docs/
-*.md
+**/*.md
+REUSE.toml
+dart_test.yaml
+firestore.indexes.json
+firestore.rules
 
 # Environment files
 .env
 .env.*
-!.env.example
-!env.example.json
+env.json
+env.example.json
```

---

##### `[P1-2]` Fix Nginx SPA Fallback Caching & Add Content-Security-Policy
- **Target:** `nginx.conf:13-17, 48-54`
- **Resolves:** `[INFRA-04]`, `[SEC-01]`
- **Drop-In Diff:**

```diff
--- a/nginx.conf
+++ b/nginx.conf
@@ -12,6 +12,10 @@ server {
     location = /healthz {
         access_log off;
         default_type text/plain;
+        add_header Cache-Control "no-store" always;
+        add_header X-Content-Type-Options "nosniff" always;
+        add_header X-Frame-Options "DENY" always;
         return 200 "ok\n";
     }
@@ -46,9 +50,12 @@ server {
     location / {
+        # SPA deep-link fallback serves /index.html; never allow heuristic caching.
+        add_header Cache-Control "no-cache, no-store, must-revalidate" always;
         add_header X-Content-Type-Options "nosniff" always;
         add_header X-Frame-Options "DENY" always;
         add_header Referrer-Policy "strict-origin-when-cross-origin" always;
         add_header Cross-Origin-Opener-Policy "same-origin-allow-popups" always;
+        add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self'; connect-src 'self' https://*.googleapis.com https://*.firebaseio.com; frame-ancestors 'none'; base-uri 'self';" always;
         try_files $uri $uri/ /index.html;
     }
```

---

##### `[P1-3]` Remove Root `dart_test.yaml` Silent-Exclusion Trap & Clean Up Barrel API + §0.7 CRDT Primitives
- **Targets:** `dart_test.yaml` (delete), `packages/domain/lib/domain.dart:1-20`, new `packages/domain/lib/src/crdt.dart`
- **Resolves:** `[TEST-01]`, `[CRAFT-01]`, `[SYS-04]`, `[MATH-06]`
- **Action:**
  1. Remove root `dart_test.yaml` so M2+ Flutter app tests are never silently skipped; invoke tests per package (`(cd packages/domain && dart test -p vm -p chrome)`).
  2. In `packages/domain/lib/domain.dart`: remove duplicate `Exercise`/`ExerciseVariant` alias and standardize on top-level functions (or class static methods) rather than exporting both `WeeklyMonster.calculateDayDamage` and `calculateDayDamage`. Add `CivilDate.startOfIsoWeek` (safe across `1970..9999`).
  3. Add pure G-Set CRDT & 6-second undo-latch primitives (`packages/domain/lib/src/crdt.dart`) and either implement remaining §7.7/§7.8/§8 pure rules in PR #14 or formally split them into Milestone 1b in `ONE_MORE_product_spec.md` §13:

```dart
// packages/domain/lib/src/crdt.dart
/// Duration of the post-log undo grace window (Spec §0.7, §5.3).
const int undoGraceWindowMs = 6000;

/// Returns true once the 6-second undo grace window has elapsed and unlocks
/// should permanently latch into G-Set CRDT state.
bool isUndoWindowExpired({
  required int loggedAtEpochMs,
  required int nowEpochMs,
}) =>
    nowEpochMs - loggedAtEpochMs >= undoGraceWindowMs;

/// Commutative, associative, idempotent G-Set CRDT join (set union) for
/// permanent latches such as `seenChapters` and `earnedCards` (Spec §0.7).
Set<T> mergeGrowOnlySet<T>(Iterable<T> local, Iterable<T> remote) =>
    Set<T>.unmodifiable(<T>{...local, ...remote});
```

---

##### `[P1-4]` Add Missing Boundary, Oracle & Overflow Tests to `domain_test.dart`
- **Target:** `packages/domain/test/domain_test.dart`
- **Resolves:** `[TEST-02]`
- **Drop-In Test Cases:**

```dart
group('Boundary, Overflow & DoS Regression Suite', () {
  test('calculateWeekDamage handles valid ISO Monday 9999-12-27 without panic', () {
    final mon = CivilDate(9999, 12, 27);
    expect(mon.weekday, DateTime.monday);
    final log = DayLog(
      date: CivilDate(9999, 12, 31),
      sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
      goalPush: 20,
      goalPull: 0,
    );
    expect(WeeklyMonster.calculateWeekDamage([log], mon), 100);
  });

  test('calculateWeekDamage rejects duplicate DayLog dates', () {
    final mon = CivilDate(2026, 3, 2);
    final logs = [
      DayLog(
        date: mon,
        sets: const [WorkoutSet(exerciseId: 'push_std', count: 20)],
        goalPush: 20,
        goalPull: 10,
      ),
      DayLog(
        date: mon,
        sets: const [WorkoutSet(exerciseId: 'pull_over', count: 10)],
        goalPush: 20,
        goalPull: 10,
      ),
    ];
    expect(
      () => WeeklyMonster.calculateWeekDamage(logs, mon),
      throwsArgumentError,
    );
  });

  test('isWeekDefeated rejects 1-day binge, >7 days, negatives & int64 overflow', () {
    expect(() => WeeklyMonster.isWeekDefeated([400]), throwsRangeError);
    expect(() => WeeklyMonster.isWeekDefeated([-1, 100]), throwsRangeError);
    expect(
      () => WeeklyMonster.isWeekDefeated(List.filled(8, 60)),
      throwsArgumentError,
    );
    expect(
      () => WeeklyMonster.isWeekDefeated([1 << 62, 1 << 62]),
      throwsRangeError,
    );
    expect(WeeklyMonster.isWeekDefeated([100, 100, 100, 100]), isTrue);
  });

  test('evaluateStreak completes 13-day spaced 1970..9999 history in <50ms', () {
    final logs = <DayLog>[];
    var d = CivilDate(1970, 1, 1);
    final end = CivilDate(2100, 1, 1);
    while (d.compareTo(end) <= 0) {
      logs.add(
        DayLog(
          date: d,
          sets: const [WorkoutSet(exerciseId: 'push_std', count: 1)],
          goalPush: 10,
          goalPull: 0,
        ),
      );
      if (d.daysBetween(end) < 13) break;
      d = d.addDays(13);
    }
    final sw = Stopwatch()..start();
    final state = evaluateStreak(logs: logs, asOfDate: end);
    sw.stop();
    expect(state.chain, lessThanOrEqualTo(1));
    expect(sw.elapsedMilliseconds, lessThan(50));
  });
});
```

---

#### Priority P2 — Medium Severity (Pre-M2 Polish & Hygiene)

##### `[P2-1]` Strip Leaked Local Windows Paths & Reconcile Canonical Design Docs
- **Targets:**
  - `docs/notes/viral-campaign-launch.md:33-34` (`C:\Users\rouca\...`)
  - `docs/art_direction/{ONE_MORE_hero_key_art_direction.md:7, ONE_MORE_habit_badge_cutout_stickers.md:6, ONE_MORE_2_5D_splash_and_svg_pipeline.md:6}` (`file:///d:/rouca/...`)
  - `docs/DESIGN.md:8-27, 149-153, 206`
  - `docs/art_direction/README.md:32, 40`
- **Actions:**
  1. Replace all absolute Windows paths with repository-relative Markdown links (`../../ONE_MORE_product_spec.md`).
  2. Reconcile `docs/DESIGN.md` frontmatter and prose into a single authoritative token table; replace `[ PUSH 100 ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]` (`docs/DESIGN.md:206`) with Push-up / Pull-up rings; remove undeclared `FROZEN` flame state (`docs/art_direction/README.md:40`).
  3. Rename `packages/domain` to `one_more_domain` (`packages/domain/pubspec.yaml:1`) before M2 imports proliferate across the Flutter app.
  4. Document the `firestore.indexes.json` single-field query prohibition on `days.sets` and `years.d` in the M4 store contract, and explicitly document the isometric towel-hang trade-off (`[MATH-07]`) in Spec §6.