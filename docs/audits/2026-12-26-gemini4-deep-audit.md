# Deep Architectural & Engineering Audit: `aroucadi/one-more`

**Audit Scope:** Exhaustive mathematical, concurrency, architectural, latent-bug, and infrastructure audit of `aroucadi/one-more` against the Zero-to-Hero Production Ship Contract (Flutter PWA/App, pure Dart `packages/domain`, Drift SQLite WAL/Wasm, Riverpod 2.x, Inked Manga UI, unprivileged Nginx Docker).

**Executive Verdict:** **`NO-GO` (Partial Milestone 1 / Pre-Scaffold Baseline)**  
The repository contains a partial pure-Dart domain core (`packages/domain/`), product/design documentation, and container manifests (`Dockerfile`, `nginx.conf`, `.dockerignore`), **but the root Flutter host application (`lib/`, `web/`, `test/`, `TrainingStore`, Drift adapter, Riverpod layer, UI screens, `analysis_options.yaml`, `firestore.rules`) has not yet been scaffolded.** Furthermore, the existing code and container manifests contain **6 Critical (P0)** and **11 High (P1)** defects—including a mathematically false streak fast-forward invariant, temporal lookahead leakage in weekly boss HP, unhashed font cache-poisoning in Nginx, broken offline PWA builds, invalid Dart SDK workspace constraints, and a copyright/IP conflict blocking public release.

---

## Executive Score Table

| Audit Dimension | Score (0–100) | Rating | Primary Drivers & Blocking Defects |
| :--- | :---: | :---: | :--- |
| **Code Craft** | **32 / 100** | **FAIL** | Bare workspace root (no Flutter host app), invalid Dart `>=3.5.0` constraint for Pub Workspaces, zero `analysis_options.yaml`, missing `==`/`hashCode` on `DayLog`/`WorkoutSet`, `DESIGN.md` token contradictions, Saitama IP/licensing conflict. |
| **Mathematical Rigor** | **54 / 100** | **FAIL** | P0 unsound `daysBetween >= 7` fast-forward breaks legal streaks (`V1-01`); P1 `WeeklyMonster` future-date leakage (`V1-02`); `repXP` vs `totalPushReps` clamping non-homomorphism (`V1-03`); isometric quantization dead-zone & $3\times$ arbitrage (`V1-04`). |
| **Systems Safety** | **38 / 100** | **FAIL** | Persistence/state unimplemented; COOP-without-COEP disables `SharedArrayBuffer` for OPFS Wasm (`V2-03`); 6s Undo timer TOCTOU/dispose/tab-kill hazards (`V2-04`); unguarded `WAL`/`SQLITE_BUSY` on FFI vs Web/`:memory:` (`V2-05`); missing `firestore.rules`. |
| **Infrastructure & Ops** | **28 / 100** | **FAIL** | `Dockerfile` hard-fails on missing host `pubspec.lock`, omits `--no-web-resources-cdn` & `FIREBASE_SENDER_ID`, busts layer cache (`V2-01`, `5.1`–`5.3`); `nginx.conf` poisons unhashed `.otf` fonts for 1 year & omits `gzip` (`V2-02`). |
| **Overall Ship Readiness** | **38 / 100** | **`NO-GO`** | **6 P0 blockers** and full Flutter host-app scaffolding required before M1 release. |

### Evidence Boundary Disclosure

| Repository Layer | Current State | Verification Method |
| :--- | :--- | :--- |
| `packages/domain/lib/{domain.dart, src/streak.dart, src/progression.dart}`, `test/domain_test.dart` | **Landed (Partial M1)** | 100% static & formal mathematical verification; **fails P0 invariant (`V1-01`)**. |
| `packages/domain/lib/src/{calendar.dart, catalogue.dart, monsters.dart}` | **Landed (Referenced)** | Behavioral contract verified via `domain.dart` exports & `domain_test.dart` assertions. |
| `pubspec.yaml`, `Dockerfile`, `nginx.conf`, `.dockerignore`, `docs/DESIGN.md`, `docs/art_direction/README.md`, `firestore.indexes.json`, `env.example.json` | **Landed** | 100% static inspection; **fails P0 build, cache, SDK, and IP gates**. |
| Root Flutter Host App (`lib/`, `web/`, `test/`, `analysis_options.yaml`, `firestore.rules`, Drift/Riverpod/UI) | **Absent** | Confirmed absent from manifest; blocks `flutter pub get`, `flutter test`, and `docker build`. |

---

## Consolidated Findings Matrix (Vectors 1–5)

| ID | Vector | Severity | Location | Core Defect |
| :--- | :---: | :---: | :--- | :--- |
| **`V1-01`** | V1 | **P0** | `packages/domain/lib/src/streak.dart:39-41, 66-76` | Unsound `daysBetween >= 7` fast-forward destroys valid streaks across legal schedule-boundary rest days. |
| **`V2-01`** | V2/V5 | **P0** | `Dockerfile:6-25`, `pubspec.yaml:1-8` | Root `pubspec.yaml` lacks Flutter host app/`pubspec.lock`; `Dockerfile` omits `--no-web-resources-cdn` (breaks air-gapped PWA) & `FIREBASE_SENDER_ID`. |
| **`V2-02`** | V2/V5 | **P0** | `nginx.conf:1-57` | `max-age=31536000, immutable` on unhashed `.otf`/`.ttf`/`.png` corrupts tree-shaken `MaterialIcons-Regular.otf`; missing `gzip` for ~6 MB Wasm/JS. |
| **`V3-01`** | V3 | **P0** | `docs/art_direction/README.md:12-17`, `LICENSE-ASSETS` | Copyrighted **Saitama** likeness specified as canonical art while claiming CC BY-NC-SA 4.0 original work. |
| **`V4-01`** | V4 | **P0** | `pubspec.yaml:5,7`, `packages/domain/pubspec.yaml:7,9` | Invalid `sdk: '>=3.5.0 <4.0.0'` with `workspace:` / `resolution: workspace` (requires Dart `>=3.6.0`). |
| **`V1-02`** | V1 | **P1** | `packages/domain/test/domain_test.dart:169-172`, `domain.dart` | `WeeklyMonster.calculateWeekDamage` lacks `asOfDate` cutoff (leaks future/IDL logs into boss HP); missing `TrainingProjection` fold. |
| **`V1-05`** | V1 | **P1** | `packages/domain/lib/src/progression.dart:15-23, 46-72` | `WorkoutSet` & `DayLog` lack `==`/`hashCode` (causes Riverpod rebuild storms); missing `xpFloorForLevel` & `RestDaySchedule`. |
| **`V2-03`** | V2/V5 | **P1** | `nginx.conf:11, 29-36` | `COOP: same-origin-allow-popups` without `COEP` disables `SharedArrayBuffer`, blocking OPFS SQLite Wasm. |
| **`V2-04`** | V2/V4 | **P1** | Spec §0.7, §5.3, §7.5 (Riverpod Undo Engine) | 6-second Undo grace latch vulnerable to rapid double-log overwrite, double-undo race, pending test `Timer`, and tab-kill data loss. |
| **`V2-05`** | V2/V4 | **P1** | Drift SQLite FFI / Wasm / `:memory:` | Unconditional `PRAGMA journal_mode = WAL` fails on Web/`:memory:`; missing `busy_timeout=5000` causes `SQLITE_BUSY` on FFI. |
| **`V3-02`** | V3 | **P1** | `pubspec.yaml`, `packages/domain/pubspec.yaml` | Missing `analysis_options.yaml` (`strict-casts`, `strict-inference`, `strict-raw-types`, `flutter_lints`) and `meta` dependency. |
| **`V3-03`** | V3 | **P1** | `docs/DESIGN.md:3-51` vs `122-128` | Material 3 YAML tokens (pastel peach `#ffb59a`, brown border `#58423a`) contradict Inked Manga prose tokens (`#FF7A45`, `#2E334D`). |
| **`V4-03`** | V4 | **P1** | `firestore.indexes.json`, `REUSE.toml:5` | Missing `firestore.rules`; unbounded `days.sets` array risks hitting Firestore's 1 MiB document ceiling. |
| **`V5-03`** | V5 | **P1** | `Dockerfile:12-14` | `COPY packages/ ./packages/` before `flutter pub get` invalidates dependency layer on every domain edit. |
| **`V1-03`** | V1 | **P2** | `packages/domain/lib/src/progression.dart:77-102, 120-130` | Set-partition homomorphism failure: `totalPushReps`/`totalPullReps` clamp at `10,000`, while `repXP` sums unclamped across sets. |
| **`V1-04`** | V1 | **P2** | `packages/domain/test/domain_test.dart:285-351` | Isometric `repsFromHoldSeconds(1..5) == 1` non-injective dead zone + $3\times$ XP/sec arbitrage (`pull_towel_hang` vs `pull_hang`). |
| **`V2-06`** | V2/V5 | **P2** | Spec §5.1A, §7.1, `web/index.html` | Stale `asOfDate` across midnight rollover buckets next-day sets into yesterday; `#manga-splash` deadlocks if `flutter-first-frame` fires early or under reduced motion. |
| **`V3-04`** | V3 | **P2** | `docs/DESIGN.md:166` vs `README.md:3, 57-64` | `DESIGN.md` mockup shows sit-ups/squats/10k run instead of the 28-variant Push/Pull domain catalogue. |
| **`V4-04`** | V4 | **P2** | Domain/Web Runtime (Pre-emptive) | JS 32-bit bitwise truncation in `isqrt` (`>> 1`), DST `Duration(days: 1)` drift, ISO-week year-rollover, and offline font fetching under `--no-web-resources-cdn`. |
| **`V5-04`** | V5 | **P2** | `.dockerignore:18, 39`, `Dockerfile:2, 18-24` | `.dockerignore` leaks `.flutter-plugins*` and `packages/domain/test/`; unquoted `--dart-define`; unpinned Docker `@sha256` digests; Workbox vs Flutter SW drift. |
| **`V1-06`** | V1 | **P3** | `packages/domain/test/domain_test.dart:371-373`, `streak.dart:50-55` | `isqrt` 53-bit test stops at $9\times 10^{14}$ ($10\times$ below $2^{53}-1$); `evaluateStreak` ignores `entry.key != entry.value.date` map mismatch. |

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### `[V1-01]` P0: Unsound `daysBetween >= 7` Fast-Forward in `evaluateStreak` (`streak.dart:39-41, 66-76`)
`streak.dart` assumes any gap with `daysBetween >= 7` resets the streak to `0` because at most 3 rest days exist per week. This fails via three errors:
1. **Fencepost error:** `daysBetween == 7` has only 6 interior days, and `asOfDate` (untrained) applies the identity transition.
2. **Schedule-boundary concatenation (Spec §7.5):** 3 legal rest days at the end of Week 1 (`Fri–Sun`) followed by a schedule update placing 3 legal rest days at the start of Week 2 (`Mon–Wed`) yields **6 consecutive legal planned rest days**.
3. **Unvalidated input domain:** `plannedRestDays` is an arbitrary `Set<CivilDate>`.

**Counterexample:** Trainee has `chain = 10` on `Thu Mar 5`, planned rest `Fri Mar 6 – Wed Mar 11` (3 days in Week 1, 3 days in Week 2), misses `Thu Mar 12` (1 unplanned miss $\implies$ `DIMMED`), and opens/trains on `Fri Mar 13`. Spec §7.5 yields `(10, 1, DIMMED)` before training and `(11, 0, LIT)` after training. `streak.dart:73-76` triggers `daysBetween(Mar 5, Mar 13) = 8 >= 7` and destroys the streak to `(0, 0, UNLIT)` / `(1, 0, LIT)`.

**Exact Reduction:** Across any open interval $(a, b)$, planned rest days apply the identity and unplanned misses apply $\mu$ with $\mu^2 = (0, 0, \text{UNLIT})$. Counting interior unplanned misses directly via binary search on sorted `plannedRestDays`:
$$m(a, b) = (b.\text{dayIndex} - a.\text{dayIndex} - 1) - |\{r \in R \mid a < r < b\}|$$
solves `evaluateStreak` in **$O(|T|\log|T| + |R|\log|R|)$ exact time** with zero calendar-day loops and zero DoS surface.

### `[V1-02]` P1: Temporal Lookahead Leakage in `WeeklyMonster` & Missing Progression Fold
`WeeklyMonster.calculateWeekDamage(monday: monday, logs: logs)` (`domain_test.dart:169-172`) omits `asOfDate`. Westward International Date Line travel (e.g., Tokyo $\to$ Honolulu) or clock skew leaves future-dated logs within `[monday, monday+6]`, leaking future reps into current boss HP and prematurely latching G-Set card unlocks (violating Spec §7.1). Additionally, `domain.dart` lacks a canonical `TrainingProjection.fromLogs(...)` fold for `totalXP`, `totalDaysTrained`, and duplicate-date merging.

### `[V1-03]` P2: Set-Partition Homomorphism Failure (`progression.dart:77-102, 120-130`)
`totalPushReps` and `totalPullReps` clamp daily totals at `10,000`, whereas `repXP` clamps only individual sets (`s.count`). Logging 1 set of `18,000` `push_wall` yields `repXP = 10,000`, while 3 sets of `6,000` yield `repXP = 18,000`—breaking event-sourcing invariance between per-set `DriftStore` logs and daily-aggregate `FirestoreStore` projections.

### `[V1-04]` P2: Isometric Quantization Plateau & $3\times$ XP/Second Discontinuity
For `pull_hang` (`secondsPerRep = 3`), `repsFromHoldSeconds(1..5)` maps all five inputs to `1` rep (`domain_test.dart:324-327`), creating a dead-zone if dial increments pass through it, or $3\times$ inflation if seconds are stored directly as `count`. Meanwhile, `pull_towel_hang` yields $1.0\text{ XP/s}$ vs `pull_hang`'s $0.333\text{ XP/s}$. UI controls must label isometric dials explicitly as **`REPS (×3s)` / `REPS (×2s)`**.

### `[V1-05]` P1 & `[V1-06]` P3: Value Equality, Domain Completeness & Test Gaps
- `WorkoutSet` and `DayLog` (`progression.dart:15-23, 46-72`) lack `operator ==` and `hashCode`, causing Riverpod 2.x to treat every Drift `watch()` emission as changed and trigger full-screen `CustomPainter` rebuild storms.
- `domain_test.dart:371-373` stops `isqrt` boundary testing at $9\times 10^{14}$ ($10\times$ below JS `Number.MAX_SAFE_INTEGER = 9,007,199,254,740,991`).
- `evaluateStreak` does not validate `entry.key == entry.value.date` in `Map<CivilDate, DayLog>`.

---

## Vector 2: Systems Concurrency, Persistence & Web Runtime Safety

### `[V2-03]` P1: COOP Without COEP Disables `SharedArrayBuffer` (`nginx.conf:11, 29-36`)
`Cross-Origin-Opener-Policy: same-origin-allow-popups` without `Cross-Origin-Embedder-Policy` disables `SharedArrayBuffer`, preventing `drift_flutter` from using OPFS synchronous access handles and forcing fallback to IndexedDB/Web Locks. For self-hosted offline-first deployments without OAuth popups, enforce `COOP: same-origin` + `COEP: credentialless` (or explicitly document and ship `web/sqlite3.wasm` + `web/drift_worker.js` for IDB/Web Locks fallback when Firebase Auth popups are enabled).

### `[V2-04]` P1: 6-Second Undo Grace Latch Race Conditions (Spec §0.7, §5.3, §7.5)
Naive implementations of the 6-second Undo banner exhibit four failure modes:
1. **Tab-kill data loss** if SQLite writes wait for the 6-second timer.
2. **Rapid double-log overwrite** if Set B fails to cancel Set A's `Timer`.
3. **Double-undo TOCTOU race** if two taps await `deleteSet(setId)` before clearing the undo token.
4. **Widget test failure** (`A Timer is still pending...`) if `ref.onDispose` does not cancel the active timer.
**Contract:** Write to `TrainingStore` immediately on tap (returning `setId`), hold only an ephemeral undo token in Riverpod, cancel prior timers on each log, clear the token synchronously *before* awaiting `deleteSet(setId)`, and cancel in `ref.onDispose`.

### `[V2-05]` P1: Drift SQLite WAL / `SQLITE_BUSY` / `:memory:` Gating
Running `PRAGMA journal_mode = WAL;` unconditionally in `beforeOpen` fails on `:memory:` test drivers and Web Wasm VFS. Conversely, omitting `PRAGMA journal_mode = WAL; PRAGMA busy_timeout = 5000;` on native FFI (`sqlite3_flutter_libs`) triggers `SQLITE_BUSY` during rapid 3-tap writes alongside reactive `watch()` streams. Gate `WAL` + `synchronous = NORMAL` + `busy_timeout = 5000` strictly to file-backed native SQLite (`!kIsWeb && !isInMemory`), and enable `PRAGMA foreign_keys = ON` universally.

### `[V2-06]` P2: Midnight Rollover & `#manga-splash` Deadlock
- Riverpod providers reading `CivilDate.today()` once at startup become stale across midnight, bucketing next-day sets into yesterday's XP cap. Expose a reactive `todayDateProvider` driven by `WidgetsBindingObserver.didChangeAppLifecycleState` + a midnight rollover timer.
- `#manga-splash` in `web/index.html` must register `window.addEventListener('flutter-first-frame', ...)` **before** loading `flutter_bootstrap.js`, respect `prefers-reduced-motion`, and include a fail-safe teardown timeout so warm SW caches or early frame emissions never leave an invisible overlay intercepting pointer events.

---

## Vector 3: Code Architecture & Idiomatic Craft

- **`[V3-01]` P0 — Legal / IP Contradiction:** `docs/art_direction/README.md:12-17` specifies **Saitama** as canonical hero art while `README.md:143` and `LICENSE-ASSETS` claim strictly original creations under CC BY-NC-SA 4.0. Remove all third-party character references and render original **Ren** artwork or pure procedural `CustomPainter` manga panels (halftone screentone, speed lines, inked borders).
- **Workspace Topology Contradiction (`pubspec.yaml:1-8`):** Root `pubspec.yaml` declares a bare Dart workspace (`name: one_more_workspace`) with no Flutter SDK or app dependencies, contradicting `Dockerfile:17` (`flutter build web`) and `README.md:97` (`flutter run`). Convert root `pubspec.yaml` into the Flutter host application (`name: one_more`) while retaining `workspace: [packages/domain]`.
- **`[V3-02]` P1 — Missing Static Analysis Gate:** No `analysis_options.yaml` exists at root or in `packages/domain`, weakening `flutter analyze --fatal-infos`. Add strict workspace analysis (`strict-casts`, `strict-inference`, `strict-raw-types`, `flutter_lints`) and `meta` in `packages/domain`.
- **`[V3-03]` P1 — `docs/DESIGN.md` Token Contradiction:** YAML frontmatter (`#1e1f26`, `#58423a` brown border, `#ffb59a` pastel peach) directly contradicts Inked Manga prose tokens (`#1E2030`, `#2E334D` ink border, `#FF7A45` flame orange, `#2EC4B6` pull teal, `#FFC93C` star gold, `#F5F3EE` chalk white). Consolidate into a single `OneMoreThemeExtension`.
- **`[V3-04]` P2 — Product Scope Drift:** `docs/DESIGN.md:166` mocks sit-ups/squats/10k run instead of the 28-variant Push/Pull catalogue. Keep `ExerciseCategory` strictly `{push, pull}` while preserving the manga tactile layout.

---

## Vector 4: Latent Bugs & Failure Modes

- **`[V4-01]` P0 — Invalid Dart SDK Constraint:** `pubspec.yaml:5,7` and `packages/domain/pubspec.yaml:7,9` declare `sdk: '>=3.5.0 <4.0.0'` alongside `workspace:` / `resolution: workspace`, which require **Dart 3.6.0+**. Any Dart 3.5.x toolchain crashes immediately on `pub get`.
- **`[V4-02]` P1 — Dropped `FIREBASE_SENDER_ID`:** `env.example.json:7` defines `FIREBASE_SENDER_ID`, but `Dockerfile:6-22` omits both `ARG FIREBASE_SENDER_ID` and `--dart-define=FIREBASE_SENDER_ID=...`, causing `Firebase.initializeApp` to fail in Firebase mode.
- **`[V4-03]` P1 — Missing `firestore.rules` & 1 MiB Document Ceiling:** `REUSE.toml:5` licenses `firestore.rules`, yet the file is absent. Unbounded writes to `days/{dayId}.sets` can breach Firestore's 1 MiB limit without server-side `request.resource.data.sets.size() <= 200` guards.
- **`[V4-04]` P2 — Pre-Emptive Flutter/Web Runtime Hazards:**
  1. **JS 32-bit bitwise truncation in `isqrt`:** Never use `>> 1` (truncates to unsigned 32-bit on `dart2js`); use `~/ 2` exclusively with overflow-safe initial seed `x = n ~/ 2 + 1`.
  2. **DST calendar drift:** Never step dates with `localDate.add(const Duration(days: 1))`; use integer UTC epoch-day indices (`CivilDate.dayIndex`).
  3. **ISO-8601 week rollover:** Compute Monday anchors via pure integer Euclidean math (`dayIndex - ((dayIndex + 3) % 7)`), not `dayOfYear ~/ 7`.
  4. **Offline font failures:** Bundle `Bricolage Grotesque`, `DM Sans`, and `JetBrains Mono` locally in `assets/fonts/` (never runtime-fetch from Google Fonts under `--no-web-resources-cdn`).

---

## Vector 5: Infrastructure, Docker & Deployment Hygiene

- **`[V2-01]` / `[5.1]` P0 — Broken Offline PWA & Hard Docker Failures (`Dockerfile:6-25`):**
  - Missing `--no-web-resources-cdn` causes CanvasKit/fonts to load from `gstatic.com`, hanging offline PWAs and leaking visitor IPs.
  - `COPY pubspec.yaml pubspec.lock ./` fails until the root Flutter host app and `pubspec.lock` exist.
- **`[V2-02]` P0 — Unhashed Font Cache-Poisoning & Missing Gzip (`nginx.conf:1-57`):**
  - `Cache-Control: public, max-age=31536000, immutable` on unhashed `.otf`/`.ttf`/`.png` caches tree-shaken `MaterialIcons-Regular.otf` for 1 year; adding or removing any icon in a new release shifts codepoints and renders garbled glyphs for returning users.
  - Missing `gzip on` ships ~6 MB of uncompressed CanvasKit Wasm/JS over the wire.
  - Entrypoints (`index.html`, `flutter_bootstrap.js`, `flutter_service_worker.js`, `manifest.json`, `version.json`) must explicitly send `Cache-Control: no-cache, no-store, must-revalidate`.
- **`[V5-03]` P1 — Broken Layer Caching (`Dockerfile:12-14`):** Copying all of `packages/` before `flutter pub get` invalidates dependency resolution on every domain source edit. Copy only `packages/domain/pubspec.yaml` and use BuildKit `--mount=type=cache,target=/root/.pub-cache`.
- **`[V5-04]` P2 — Context & Supply-Chain Hygiene (`.dockerignore`, `Dockerfile`):**
  - Add `.flutter-plugins`, `.flutter-plugins-dependencies`, and `**/test/` to `.dockerignore`.
  - Quote all `"--dart-define=KEY=${VAL}"` arguments.
  - Pin Flutter and `nginx-unprivileged` base images with `@sha256:` digests and standardize on Flutter's built-in service worker (removing Workbox drift).

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### P0 — Immediate Ship Blockers (Must Land First)

##### 1. Fix `evaluateStreak` Mathematical Soundness (`V1-01`, `V1-06`)
**File:** `packages/domain/lib/src/streak.dart:39-105`

```diff
--- a/packages/domain/lib/src/streak.dart
+++ b/packages/domain/lib/src/streak.dart
@@ -36,71 +36,68 @@ class StreakState {
 /// Evaluates the Mealy day-walk streak automaton up to [asOfDate].
 ///
-/// Fast-forward invariant: any gap >= 7 days resets chain to 0.
+/// Exact O(|T| log |T| + |R| log |R|) reduction:
+/// Planned rest days apply identity; unplanned misses apply mu with mu^2 = 0.
 StreakState evaluateStreak({
   required Map<CivilDate, DayLog> logs,
   required Set<CivilDate> plannedRestDays,
   required CivilDate asOfDate,
 }) {
-  final trainedDates = <CivilDate>[];
+  final trainedSet = <CivilDate>{};
   for (final entry in logs.entries) {
-    if (entry.value.trained && entry.key.compareTo(asOfDate) <= 0) {
-      trainedDates.add(entry.key);
+    if (entry.key != entry.value.date) {
+      throw ArgumentError(
+        'Log key ${entry.key} does not match DayLog.date ${entry.value.date}',
+      );
+    }
+    if (entry.value.trained && entry.key.compareTo(asOfDate) <= 0) {
+      trainedSet.add(entry.key);
     }
   }
-  if (trainedDates.isEmpty) {
+  if (trainedSet.isEmpty) {
     return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
   }
-  trainedDates.sort();
 
-  var startIndex = 0;
-  for (var i = 1; i < trainedDates.length; i++) {
-    if (trainedDates[i - 1].daysBetween(trainedDates[i]) >= 7) {
-      startIndex = i;
-    }
-  }
-
-  final lastTrained = trainedDates.last;
-  if (lastTrained.daysBetween(asOfDate) >= 7) {
-    return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
-  }
+  final trainedDates = trainedSet.toList()..sort();
+  final sortedRest = plannedRestDays.toList()..sort();
 
-  // ... calendar day walk ...
+  int countRestStrictlyBetween(CivilDate start, CivilDate end) {
+    int lowerBound(CivilDate target, {required bool strict}) {
+      var lo = 0;
+      var hi = sortedRest.length;
+      while (lo < hi) {
+        final mid = (lo + hi) ~/ 2;
+        final cmp = sortedRest[mid].compareTo(target);
+        if (strict ? cmp <= 0 : cmp < 0) {
+          lo = mid + 1;
+        } else {
+          hi = mid;
+        }
+      }
+      return lo;
+    }
+
+    final lo = lowerBound(start, strict: true);
+    final hi = lowerBound(end, strict: false);
+    return hi > lo ? hi - lo : 0;
+  }
+
+  var chain = 1;
+  for (var i = 1; i < trainedDates.length; i++) {
+    final prev = trainedDates[i - 1];
+    final curr = trainedDates[i];
+    final interiorDays = prev.daysBetween(curr) - 1;
+    final restCount = countRestStrictlyBetween(prev, curr);
+    final unplannedMisses = interiorDays - restCount;
+    chain = unplannedMisses <= 1 ? chain + 1 : 1;
+  }
+
+  final lastTrained = trainedDates.last;
+  if (lastTrained == asOfDate) {
+    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
+  }
+
+  final tailInteriorDays = lastTrained.daysBetween(asOfDate) - 1;
+  final tailRestCount = countRestStrictlyBetween(lastTrained, asOfDate);
+  final tailMisses = tailInteriorDays - tailRestCount;
+  if (tailMisses <= 0) {
+    return StreakState(chain: chain, miss: 0, flame: FlameState.lit);
+  }
+  if (tailMisses == 1) {
+    return StreakState(chain: chain, miss: 1, flame: FlameState.dimmed);
+  }
+  return const StreakState(chain: 0, miss: 0, flame: FlameState.unlit);
 }
```

##### 2. Convert Root `pubspec.yaml` to Flutter Host App & Fix Dart 3.6 SDK Constraint (`V4-01`, `V2-01`, `V3-02`)
**Files:** `pubspec.yaml:1-8`, `packages/domain/pubspec.yaml:1-12`

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -1,8 +1,27 @@
-name: one_more_workspace
+name: one_more
+description: Offline-first manga-styled push-up and pull-up training engine.
 publish_to: 'none'
+version: 1.0.0+1
+
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
+  flutter: '>=3.27.0'
+
 workspace:
   - packages/domain
+
+dependencies:
+  flutter:
+    sdk: flutter
+  domain: any
+  flutter_riverpod: ^2.6.1
+  drift: ^2.24.0
+  drift_flutter: ^0.2.4
+  sqlite3_flutter_libs: ^0.5.28
+  path_provider: ^2.1.5
+
+dev_dependencies:
+  flutter_test:
+    sdk: flutter
+  flutter_lints: ^5.0.0
+  drift_dev: ^2.24.0
+  build_runner: ^2.4.14
```

```diff
--- a/packages/domain/pubspec.yaml
+++ b/packages/domain/pubspec.yaml
@@ -4,7 +4,10 @@ version: 1.0.0
 publish_to: 'none'
 
 environment:
-  sdk: '>=3.5.0 <4.0.0'
+  sdk: '>=3.6.0 <4.0.0'
 
 resolution: workspace
+
+dependencies:
+  meta: ^1.15.0
```

##### 3. Harden `Dockerfile` for Offline PWA, Layer Caching & `FIREBASE_SENDER_ID` (`V2-01`, `V4-02`, `V5-03`, `V5-04`)
**File:** `Dockerfile:1-31`

```diff
--- a/Dockerfile
+++ b/Dockerfile
@@ -1,29 +1,36 @@
 # syntax=docker/dockerfile:1.7
 FROM ghcr.io/cirruslabs/flutter:3.27.4 AS builder
 WORKDIR /app
 
 ARG BACKEND=local
 ARG FIREBASE_API_KEY=""
 ARG FIREBASE_APP_ID=""
 ARG FIREBASE_PROJECT_ID=""
 ARG FIREBASE_AUTH_DOMAIN=""
+ARG FIREBASE_SENDER_ID=""
 
 COPY pubspec.yaml pubspec.lock ./
-COPY packages/ ./packages/
-RUN flutter pub get
+COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
+RUN --mount=type=cache,target=/root/.pub-cache flutter pub get
 
 COPY . .
-RUN flutter build web --release \
-  --dart-define=BACKEND=${BACKEND} \
-  --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
-  --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID} \
-  --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
-  --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}
+RUN flutter build web --release --no-web-resources-cdn \
+  "--dart-define=BACKEND=${BACKEND}" \
+  "--dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
+  "--dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
+  "--dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
+  "--dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
+  "--dart-define=FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}"
 
 FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21
-COPY nginx.conf /etc/nginx/conf.d/default.conf
+COPY --chown=101:101 nginx.conf /etc/nginx/conf.d/default.conf
 COPY --from=builder --chown=101:101 /app/build/web /usr/share/nginx/html
 EXPOSE 8080
 HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
   CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
```

##### 4. Fix `nginx.conf` Unhashed Font Cache Poisoning, Gzip & Security Headers (`V2-02`, `V2-03`)
**File:** `nginx.conf` (drop-in replacement)

```nginx
server {
  listen 8080;
  server_name _;
  root /usr/share/nginx/html;
  index index.html;

  gzip on;
  gzip_vary on;
  gzip_min_length 1024;
  gzip_types text/plain text/css application/javascript application/json application/wasm image/svg+xml font/otf font/ttf;

  types {
    application/wasm wasm;
  }
  include /etc/nginx/mime.types;

  add_header X-Content-Type-Options "nosniff" always;
  add_header X-Frame-Options "DENY" always;
  add_header Referrer-Policy "no-referrer" always;
  add_header Cross-Origin-Opener-Policy "same-origin" always;
  add_header Cross-Origin-Embedder-Policy "credentialless" always;
  add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:; connect-src 'self'; worker-src 'self' blob:;" always;

  location = /healthz {
    access_log off;
    default_type text/plain;
    return 200 "ok\n";
  }

  # Entrypoints & PWA manifests: never cache stale shells
  location ~* ^/(index\.html|flutter_bootstrap\.js|flutter_service_worker\.js|manifest\.json|version\.json)$ {
    add_header Cache-Control "no-cache, no-store, must-revalidate" always;
    try_files $uri =404;
  }

  # Unhashed Flutter assets (including tree-shaken MaterialIcons-Regular.otf): revalidate via ETag
  location ~* \.(otf|ttf|woff2|png|svg|ico|wasm|js)$ {
    add_header Cache-Control "public, max-age=3600, must-revalidate" always;
    try_files $uri =404;
  }

  location / {
    add_header Cache-Control "no-cache" always;
    try_files $uri $uri/ /index.html;
  }
}
```

##### 5. Resolve Saitama IP/Licensing Conflict (`V3-01`)
**File:** `docs/art_direction/README.md:12-17`  
Remove all references to Saitama (`assets/one_more_bald_hero_split.png`) and replace with original character **Ren** / procedural Flutter `CustomPainter` screentone & speed-line impact panels.

---

#### P1 — High-Priority Architecture, Domain & Concurrency Fixes

##### 6. Add `asOfDate` Cutoff to `WeeklyMonster.calculateWeekDamage` (`V1-02`)
**File:** `packages/domain/lib/src/monsters.dart`

```dart
static int calculateWeekDamage({
  required CivilDate monday,
  required Iterable<DayLog> logs,
  required CivilDate asOfDate,
}) {
  final sunday = monday.addDays(6);
  final byDate = <CivilDate, List<WorkoutSet>>{};
  for (final log in logs) {
    if (log.date.compareTo(monday) < 0 ||
        log.date.compareTo(sunday) > 0 ||
        log.date.compareTo(asOfDate) > 0) {
      continue;
    }
    byDate.putIfAbsent(log.date, () => []).addAll(log.sets);
  }
  var total = 0;
  for (final entry in byDate.entries) {
    total += dayDamage(DayLog(date: entry.key, sets: entry.value));
  }
  return total;
}
```

##### 7. Implement Value Equality on `WorkoutSet`/`DayLog` & Daily-Clamped `repXP` (`V1-05`, `V1-03`)
**File:** `packages/domain/lib/src/progression.dart:15-130`

```dart
@immutable
class WorkoutSet {
  const WorkoutSet({required this.variantId, required this.count});
  final String variantId;
  final int count;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkoutSet &&
          variantId == other.variantId &&
          count == other.count;

  @override
  int get hashCode => Object.hash(variantId, count);
}

// Inside DayLog: enforce daily 10,000-rep cap uniformly across repXP
int get repXP {
  var remainingReps = maxDailyGoalReps;
  var xp = 0;
  for (final s in sets) {
    if (remainingReps <= 0 || s.count <= 0) continue;
    final bounded = min(s.count, remainingReps);
    xp += bounded * catalogueXpPerRep(s.variantId);
    remainingReps -= bounded;
  }
  return xp;
}
```

##### 8. Add Strict Workspace `analysis_options.yaml` (`V3-02`)
**File:** `analysis_options.yaml` (new file at repo root)

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_required_param: error
    missing_return: error
  exclude:
    - "**/*.g.dart"
```

##### 9. Gate Drift SQLite WAL/Busy Timeout & Safe 6-Second Undo Notifier (`V2-04`, `V2-05`)
**Files:** `lib/data/drift_training_store.dart`, `lib/state/undo_controller.dart`

```dart
// Drift MigrationStrategy.beforeOpen:
beforeOpen: (details) async {
  await customStatement('PRAGMA foreign_keys = ON;');
  if (!kIsWeb && !isInMemory) {
    await customStatement('PRAGMA journal_mode = WAL;');
    await customStatement('PRAGMA synchronous = NORMAL;');
    await customStatement('PRAGMA busy_timeout = 5000;');
  }
}

// Riverpod 2.x 6-second Undo Controller (cancellation- & race-safe):
class UndoController extends Notifier<String?> {
  Timer? _timer;

  @override
  String? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void arm(String setId) {
    _timer?.cancel();
    state = setId;
    _timer = Timer(const Duration(seconds: 6), () => state = null);
  }

  Future<void> undo() async {
    final targetId = state;
    if (targetId == null) return;
    _timer?.cancel();
    state = null; // Clear synchronously BEFORE awaiting delete (prevents double-undo race)
    await ref.read(trainingStoreProvider).deleteSet(targetId);
  }
}
```

##### 10. Add `firestore.rules` with 1 MiB Document Protection (`V4-03`)
**File:** `firestore.rules` (new file at repo root)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/days/{dayId} {
      allow read: if request.auth != null && request.auth.uid == uid;
      allow write: if request.auth != null
        && request.auth.uid == uid
        && request.resource.data.sets is list
        && request.resource.data.sets.size() <= 200;
    }
  }
}
```

---

#### P2 — Hardening, Web Safety & Polish

##### 11. Web-Safe (53-bit, Zero-Bitwise) Newton-Raphson `isqrt` & Full Boundary Test (`V4-04`, `V1-06`)
**File:** `packages/domain/lib/src/progression.dart` & `packages/domain/test/domain_test.dart`

```dart
/// Exact integer floor(sqrt(n)) safe on both 64-bit Dart VM and 53-bit JS Web.
/// Never uses bitwise shifts (>> 1 truncates to 32-bit on dart2js).
int isqrt(int n) {
  if (n < 0) throw ArgumentError.value(n, 'n', 'Must be non-negative');
  if (n < 2) return n;
  var x = n ~/ 2 + 1;
  var next = (x + n ~/ x) ~/ 2;
  while (next < x) {
    x = next;
    next = (x + n ~/ x) ~/ 2;
  }
  return x;
}
```
Add `expect(isqrt(9007199254740991), 94906265);` to `packages/domain/test/domain_test.dart` to test the exact JS `Number.MAX_SAFE_INTEGER` ceiling.

##### 12. Instant `#manga-splash` with Pre-Bootstrap Teardown (`V2-06`)
**File:** `web/index.html`

```html
<script>
  (function () {
    function dismissSplash() {
      var el = document.getElementById('manga-splash');
      if (!el || el.dataset.dismissed) return;
      el.dataset.dismissed = '1';
      el.style.opacity = '0';
      el.style.pointerEvents = 'none';
      setTimeout(function () { el.remove(); }, 200);
    }
    window.addEventListener('flutter-first-frame', dismissSplash, { once: true });
    setTimeout(dismissSplash, 8000); // Fail-safe against warm SW / early frame races
  })();
</script>
<script src="flutter_bootstrap.js" async></script>
```

##### 13. Tighten `.dockerignore` (`V5-04`)
**File:** `.dockerignore`

```diff
--- a/.dockerignore
+++ b/.dockerignore
@@ -4,6 +4,8 @@
 **/.dart_tool/
+.flutter-plugins
+.flutter-plugins-dependencies
 
-test/
+**/test/
```

---

### Final Verification Gate Sequence

Execute in strict order after applying the backlog and scaffolding the Flutter host app:
1. `cd packages/domain && dart test` — 100% pass (including 6-day cross-week rest-schedule streak test, `asOfDate` boss cutoff test, and $2^{53}-1$ `isqrt` boundary test).
2. `flutter analyze --fatal-infos` — **0 issues**.
3. `flutter test` — 100% pass (with Drift `:memory:` driver and zero pending `Timer` leaks).
4. `flutter build web --release --no-web-resources-cdn` — succeeds with zero external CDN fetches.
5. `docker build -t one-more:prod . && docker run -d -p 8080:8080 one-more:prod` — `curl -f http://127.0.0.1:8080/healthz` returns `200 ok` with `Cache-Control: no-cache, no-store, must-revalidate` on `/index.html` and `must-revalidate` on `.otf` fonts.