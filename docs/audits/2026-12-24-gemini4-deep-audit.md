# Deep Architectural & Engineering Audit: aroucadi/one-more

**Target:** `aroucadi/one-more` — PR #14 (`feat/m1-domain-core`: Milestone 1 Pure Dart Domain Core)  
**Authoritative Baseline:** `ONE_MORE_product_spec.md` (v1.3)  
**Audit Verdict:** **FAIL — Conditional Merge Block (`76 / 100`)**

---

## 1. Executive Score Table & Audit Verdict

| Audit Dimension | Mapped Vectors | Score (0–100) | Status | Executive Summary |
| :--- | :--- | :---: | :---: | :--- |
| **Mathematical Rigor** | Vector 1 (Mathematical & Domain Invariants) | **74 / 100** | **FAIL** | Exact `isqrt` progression, `2x goalXP` anti-grind cap, and isometric Two-Minute Rule holds; blocked by non-commutative duplicate-date `DayLog` loss, `9999-12-27` Gregorian crash, and unvalidated `plannedRestDays` fast-forward drift. |
| **Systems Safety** | Vector 2 & Security (Concurrency, Determinism & Overflow) | **78 / 100** | **FAIL** | Stateless pure-Dart core and `dart2js` IEEE-754 safe arithmetic in `calculateDayDamage` and `CivilDate.dayIndex`; blocked by 64-bit signed `int` wraparound & single-day binge bypass in `isWeekDefeated` and multi-session sync overwrite. |
| **Code Craft** | Vectors 3 & 4 (Architecture, Idioms & Test Exhaustiveness) | **81 / 100** | **PASS (Warn)** | Exemplary zero-dependency hexagonal boundary in `packages/domain/pubspec.yaml` and solid Spec M1 (`1–9b`) + 28-exercise test suite; penalized for missing edge-case property tests and `docs/DESIGN.md` token/domain split-brain. |
| **Infra & Hygiene** | Vector 5 (Workspace, Toolchain & Compliance) | **72 / 100** | **FAIL** | Clean Dart Pub Workspace setup (`resolution: workspace`), but zero managed static-analysis/linter dependencies (`lints`) in `pubspec.yaml` and incomplete SPDX license globs in `REUSE.toml`. |
| **Composite Score** | **All 6 Grading Vectors** | **76 / 100** | **FAIL** | **Merge blocked pending resolution of 1 P0 and 5 P1 defects in Vector 6.** |

### Scope & Strict Non-Fabrication Boundary

Every proof, citation, and remediation diff in this report is strictly anchored to inspected repository artifacts:
- **100% Inspected Domain & Workspace Sources:** `packages/domain/lib/domain.dart` (`1–19`), `packages/domain/lib/src/streak.dart` (`1–115`), `packages/domain/lib/src/monsters.dart` (`1–98`), `pubspec.yaml` (`1–8`), `packages/domain/pubspec.yaml` (`1–12`), `dart_test.yaml`, `Dockerfile` (`1–29`), `nginx.conf` (`1–55`), `.dockerignore`, `.gitignore` (`1–95`), `firestore.indexes.json`, `env.example.json`, `REUSE.toml` (`1–12`), `README.md`, `CREDITS.md`, `LICENSE`, `LICENSE-ASSETS`, `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `docs/DESIGN.md`, `docs/audits/README.md`, and `docs/art_direction/README.md`.
- **Partially Truncated Inspection Windows:** `packages/domain/test/domain_test.dart` (`1–355`, truncated at `isqrt`/goal-clamping group) and `ONE_MORE_product_spec.md` (`1–263`, v1.3 `§0–§8` Ch. 6).
- **Gated Internal Implementations:** `packages/domain/lib/src/{calendar,catalogue,progression}.dart`, `firestore.rules`, and `pubspec.lock` were outside the direct source-file window; their public contracts are audited strictly through `domain.dart` and `domain_test.dart:1–355` without fabricating internal line numbers.

---

## 2. Consolidated Findings (Vectors 1–5)

### Vector 1: Mathematical, Statistical & Domain Logic Invariants

#### Verified Invariants
1. **Daily XP, `2x goalXP` Cap & Rank Partition (`ONE_MORE_product_spec.md:199–220`, `domain_test.dart:6–86`):**
   - Daily XP satisfies $\text{dayXP}(d) = \min\!\left(\sum_{s \in S_d} \text{count}(s) \cdot W(\text{id}(s)),\, 2(2g_p + 4g_l)\right) + 20 \cdot \mathbb{I}[\text{trained}(d)]$.
   - Integer square-root level curve $L(\text{totalXP}) = \operatorname{isqrt}(\text{totalXP} \mathbin{\texttt{\textasciitilde/}} 50) + 1$ with inverse threshold $\text{XP}_{\min}(L) = 50(L - 1)^2$ matches all specification anchors (`60 XP -> Lv 2`, `1,800 XP -> Lv 7`, `21,900 XP -> Lv 21`) and cleanly partitions $\mathbb{Z}_{\ge 1}$ across `Spark [1–4]`, `Ember [5–9]`, `Flame [10–14]`, `Blaze [15–19]`, `Comet [20–29]`, and `Star [30+]`.
2. **Proleptic Gregorian & Isometric Two-Minute Rule (`domain_test.dart:237–353`):**
   - `CivilDate` rejects invalid calendar rollovers (`2026-02-29`, `2026-04-31`, `2100-02-29`), anchors `1970-01-01` at `dayIndex == 0`, and maps `pull_hang` / `pull_towel_hang` at $1\text{ s} \mapsto 1\text{ rep}$ (`domain_test.dart:328, 342`) so short isometric holds never zero-truncate.

#### Defects Identified

- **`[V1-MATH-01]` (P0 / HIGH) — Silent Duplicate-Date Overwrite & Non-Commutativity in `WeeklyMonster.calculateWeekDamage`**
  - **Location:** `packages/domain/lib/src/monsters.dart:42–59` (line `57`)
  - **Analysis:** `calculateWeekDamage` accepts an unconstrained `Iterable<DayLog> logs` and indexes entries via `dayLogsByDate[log.date] = log;`. When two `DayLog` records share a `CivilDate` (e.g., morning push session $L_1$ with `20 push_std` and evening pull session $L_2$ with `10 pull_over` against goals $(20, 10)$, or unmerged multi-device offline sync batches), `calculateWeekDamage` overwrites earlier records instead of aggregating sets:
    - Combined truth $L_1 \oplus L_2$: $\lfloor 100 \cdot (20 + 10) / 30 \rfloor = \mathbf{100}$ HP damage.
    - Order $[L_1, L_2]$: overwrites $L_1 \implies \lfloor 100 \cdot 10 / 30 \rfloor = \mathbf{33}$ HP damage.
    - Order $[L_2, L_1]$: overwrites $L_2 \implies \lfloor 100 \cdot 20 / 30 \rfloor = \mathbf{66}$ HP damage.
  - **Impact:** Violates commutativity ($f([L_1, L_2]) \ne f([L_2, L_1])$) and silently drops earned user reps, preventing valid `>= 400 HP` weekly boss defeats.

- **`[V1-MATH-02]` (P1 / HIGH) — Proleptic Gregorian Upper-Bound `ArgumentError` on Valid ISO Monday `9999-12-27`**
  - **Location:** `packages/domain/lib/src/monsters.dart:46–53, 63` & `packages/domain/test/domain_test.dart:240, 250, 288`
  - **Analysis:** Because 400 Gregorian years equal $146,097 = 7 \times 20,871$ days ($\equiv 0 \pmod 7$), `9999-12-31` is Friday (`weekday = 5`) and `9999-12-27` is a valid ISO Monday (`year <= 9999`). Passing `monday = CivilDate(9999, 12, 27)` passes the `monday.weekday != DateTime.monday` guard (`monsters.dart:47`), then immediately crashes at `final sunday = monday.addDays(6);` (`monsters.dart:53`) and `monday.addDays(i)` (`monsters.dart:63` for $i \in \{5, 6\}$) by attempting to construct `10000-01-01` / `10000-01-02` (`ArgumentError`).

- **`[V1-MATH-03]` (P1 / HIGH) — Unvalidated `plannedRestDays` Breaks `>= 14` Fast-Forward Equivalence, Omits Start-Dated Rest History & Permits Schedule-Churn Gaming**
  - **Location:** `packages/domain/lib/src/streak.dart:38–45, 65–75, 84–111` vs. `ONE_MORE_product_spec.md:116, 189–193, 221–228`
  - **Analysis:**
    1. *Fast-Forward Divergence:* `evaluateStreak` (`streak.dart:44`) accepts raw `Set<CivilDate> plannedRestDays` without validating the $\le 3$ rest-days/week rule assumed by the `daysBetween >= 14` jump (`streak.dart:65–75`). If a caller passes 13 consecutive rest days (`2026-03-02 .. 2026-03-14`) after training `2026-03-01`, `asOfDate = 2026-03-14` (`daysBetween = 13`) evaluates the loop (`84–111`) and yields `chain: 1, flame: lit`. Training on `2026-03-15` (`daysBetween = 14`) triggers `startIndex = 1` (`streak.dart:66`), erasing prior history and yielding `chain: 1` instead of `chain: 2`.
    2. *False Sliding-Window Comment Bound:* Even when each ISO week (Mon–Sun) has $\le 3$ rest days, switching schedules across ISO-Monday boundaries (`W1: {Fri,Sat,Sun}`, `W2: {Mon,Tue,Sun}`, `W3: {Mon,Tue,Wed}`) yields **9 rest days and 5 non-rest days** (not $\ge 8$ non-rest days as claimed at `streak.dart:39–41`) in a 14-day window.
    3. *Missing Domain Model & Churn Exploit:* Spec `§7.5` (`ONE_MORE_product_spec.md:227`) requires start-dated rest-day history inside the domain engine so edits do not rewrite past streaks, and requires capping effective rest days per ISO week ($\le 3$) so mid-week schedule rotations cannot mark 100% of calendar days as rest days.

---

### Vector 2: Systems Concurrency, Determinism & Overflow Protection

#### Verified Invariants
1. **Cross-Target (`dart2js` / `dart2wasm` / VM) Safe Division (`monsters.dart:20–34`):**
   - Clamping `goalPush` to `[1, maxDailyGoalReps]` and `goalPull` to `[0, maxDailyGoalReps]` guarantees $\text{denom} \in [1, 20000]$ (zero division impossible) and numerator $100(\text{clampedPush} + \text{clampedPull}) \in [0, 2 \times 10^6] \ll 2^{53} - 1$, making `~/` identical across VM 64-bit ints and JS IEEE-754 doubles.
2. **Epoch Day-Index Bounds (`domain_test.dart:250`):**
   - `9999-12-31` produces `dayIndex = 2,932,896` ($2.534 \times 10^{14}\text{ ms} < 9.007 \times 10^{15}$ JS `MAX_SAFE_INTEGER`).
3. **Zero Shared Mutable State:**
   - Domain evaluators in `streak.dart` and `monsters.dart` operate without singletons, timers, or I/O side effects, making isolate execution inherently race-free once input collection invariants are enforced.

#### Defects Identified

- **`[V1-MATH-04]` / `[V2-SYS-01]` (P1 / MEDIUM) — Anti-Binge Bypass & 64-Bit Signed Integer Wraparound in `WeeklyMonster.isWeekDefeated`**
  - **Location:** `packages/domain/lib/src/monsters.dart:78–85`
  - **Analysis:**
    1. *4-Day Anti-Binge Bypass:* Spec `§7.6` caps daily boss damage at `100` so `maxHp = 400` requires at least 4 active days. `isWeekDefeated` sums arbitrary ints without clamping per-day damage to `[0, 100]` or bounding list length to `<= 7`, returning `true` for single-day `[400]`, 8-day `[50, 50, 50, 50, 50, 50, 50, 50]`, or mixed negative inputs.
    2. *64-Bit Two's-Complement Overflow:* Unclamped summation on 64-bit Dart VM / `dart2wasm` wraps `[0x7FFFFFFFFFFFFFFF, 1]` to `-9223372036854775808 < 400` (false negative) and wraps `[-0x7FFFFFFFFFFFFFFF, -2]` to `+9223372036854775807 >= 400` (false positive).

---

### Vector 3: Code Architecture & Idiomatic Craft

- **`[V3-POS-01]` (POSITIVE) — Pure Hexagonal Package Graph (`pubspec.yaml:7–8`, `packages/domain/pubspec.yaml:1–12`):**
  `packages/domain/pubspec.yaml` uses `resolution: workspace` (`line 9`) and declares **zero** runtime `dependencies:`, guaranteeing at compile time that Flutter, Riverpod, Drift, and Firebase symbols cannot leak into M1 domain logic.
- **`[V3-DESIGN-01]` (P2 / HIGH) — Design-System Token Split-Brain & Domain Contamination (`docs/DESIGN.md:3–50` vs. `142–146, 169–171, 192` & `docs/art_direction/README.md:31`):**
  1. `docs/DESIGN.md:3–50` embeds an unedited Material 3 auto-generated warm-brown YAML palette (`outline: '#a78b81'`, `outline-variant: '#58423a'`, `primary: '#ffb59a'`, `surface: '#1e1f26'`) that contradicts the authoritative comic-slate prose in the exact same document (`#1E2030` card surface, `#2E334D` ink border, `#FF7A45` primary, `#2EC4B6` secondary, `#FFC93C` tertiary, `#F5F3EE` chalk text, `#090A0F` hard shadow) and `docs/art_direction/README.md:31` (`#FF4D00` / `#FFAA00`).
  2. `docs/DESIGN.md:192` specifies benchmark tabs `[ PUSH 100 (active) ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]`, dropping Pull-ups and introducing unsupported exercises and floating-point distance telemetry (`RUN 10K`) into a strictly integer-rep Push/Pull product (`README.md:3`, `docs/DESIGN.md:132`).

---

### Vector 4: Test Exhaustiveness & Boundary Verification

- **Strengths (`packages/domain/test/domain_test.dart:1–355`):** Thoroughly verifies Spec M1 canonical scenarios (`1–9b`), leap-year/month-end `CivilDate` rejection (`2026-02-29`, `2100-02-29`), all 28 `exerciseCatalogue` variants, and `1s == 1 rep` isometric hold conversions.
- **`[V4-TEST-01]` (P1 / HIGH) — Missing Adversarial & Property Boundary Coverage:**
  The test suite lacks regression assertions for:
  1. Multi-session duplicate-date `DayLog` commutativity (`[L1, L2]` vs. `[L2, L1]`) in `calculateWeekDamage`.
  2. Upper-bound ISO Monday `CivilDate(9999, 12, 27)` in `calculateWeekDamage`.
  3. Adversarial inputs to `isWeekDefeated` (`[400]`, `> 7` days, negative values, 64-bit `int` overflow pairs).
  4. Streak equivalence between `daysBetween == 13` and `daysBetween == 14` across schedule transitions and invalid rest-day densities.

---

### Vector 5: Workspace, Toolchain Hygiene & Compliance Infrastructure

- **`[V5-LINT-01]` (P1 / HIGH) — Complete Absence of Managed Linter Dependencies (`pubspec.yaml:1–8`, `packages/domain/pubspec.yaml:1–12`):**
  Neither root `pubspec.yaml` nor `packages/domain/pubspec.yaml` declares `lints` (or `very_good_analysis`) in `dev_dependencies` (`packages/domain/pubspec.yaml:11–12` includes only `test: ^1.25.0`). Without a managed lint baseline and strict analyzer modes (`strict-casts`, `strict-inference`, `strict-raw-types`), implicit `dynamic` calls, unawaited futures, and accidental `/` float division regressions can land undetected.
- **`[V5-COMP-01]` (P2 / HIGH) — Incomplete `REUSE.toml` SPDX Coverage (`REUSE.toml:4–12`):**
  `REUSE.toml:5` scopes `MIT` annotations only to `["packages/**", "lib/**", "test/**", "Dockerfile", "nginx.conf", "firestore.rules", "firestore.indexes.json"]`, leaving `pubspec.yaml`, `dart_test.yaml`, `env.example.json`, `.dockerignore`, `README.md`, `CREDITS.md`, and `docs/**` unannotated for `reuse lint` compliance.

---

## Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

### `[P0-01]` Remediate Duplicate-Date Overwrite, `9999-12-27` Boundary Crash, and `isWeekDefeated` Overflow/Binge Bypass
- **Resolves:** `[V1-MATH-01]` (P0), `[V1-MATH-02]` (P1), `[V1-MATH-04]` / `[V2-SYS-01]` (P1)
- **Target File:** `packages/domain/lib/src/monsters.dart` (`lines 42–85`)
- **Drop-In Diff:**

```diff
--- a/packages/domain/lib/src/monsters.dart
+++ b/packages/domain/lib/src/monsters.dart
@@ -42,30 +42,35 @@
   static List<int> calculateWeekDamage({
     required CivilDate monday,
     required CivilDate asOfDate,
     required Iterable<DayLog> logs,
   }) {
     if (monday.weekday != DateTime.monday) {
       throw ArgumentError.value(
         monday,
         'monday',
         'Must be an ISO Monday (weekday == 1).',
       );
     }
 
-    final sunday = monday.addDays(6);
-    final dayLogsByDate = <CivilDate, DayLog>{};
+    final startIdx = monday.dayIndex;
+    final endIdx = startIdx + 6;
+    final asOfIdx = asOfDate.dayIndex;
+    final dayLogsByDayIndex = <int, DayLog>{};
+
     for (final log in logs) {
-      if (log.date.compareTo(monday) >= 0 && log.date.compareTo(sunday) <= 0) {
-        dayLogsByDate[log.date] = log;
+      final idx = log.date.dayIndex;
+      if (idx >= startIdx && idx <= endIdx) {
+        final existing = dayLogsByDayIndex[idx];
+        dayLogsByDayIndex[idx] = existing == null
+            ? log
+            : DayLog(
+                date: existing.date,
+                goalPush: log.goalPush,
+                goalPull: log.goalPull,
+                sets: <ExerciseSet>[...existing.sets, ...log.sets],
+              );
       }
     }
 
     final damages = List<int>.filled(7, 0);
     for (var i = 0; i < 7; i++) {
-      final currentDay = monday.addDays(i);
-      if (currentDay.compareTo(asOfDate) > 0) {
+      final currentIdx = startIdx + i;
+      if (currentIdx > asOfIdx) {
         break;
       }
-      final log = dayLogsByDate[currentDay];
+      final log = dayLogsByDayIndex[currentIdx];
       if (log != null) {
         damages[i] = calculateDayDamage(log);
       }
     }
     return damages;
   }
@@ -75,11 +80,25 @@
   /// Returns `true` if the sum of [dailyDamages] meets or exceeds [maxHp] (400).
   static bool isWeekDefeated(List<int> dailyDamages) {
+    if (dailyDamages.length > 7) {
+      throw ArgumentError.value(
+        dailyDamages.length,
+        'dailyDamages',
+        'A weekly monster window cannot exceed 7 days.',
+      );
+    }
     var total = 0;
     for (final d in dailyDamages) {
-      total += d;
+      if (d < 0) {
+        throw ArgumentError.value(
+          d,
+          'dailyDamages',
+          'Daily damage cannot be negative.',
+        );
+      }
+      // Enforce Spec §7.6 [0, 100] daily cap: guarantees >= 4 days to reach 400
+      // and bounds total <= 700 (eliminating 64-bit signed int wraparound).
+      total += d > 100 ? 100 : d;
     }
     return total >= maxHp;
   }
```

---

### `[P1-01]` Enforce ISO-Week Rest Cap & Start-Dated Rest Schedule History in `streak.dart`
- **Resolves:** `[V1-MATH-03]` (P1)
- **Target File:** `packages/domain/lib/src/streak.dart` (`lines 38–75`)
- **Drop-In Diff:**

```diff
--- a/packages/domain/lib/src/streak.dart
+++ b/packages/domain/lib/src/streak.dart
@@ -35,16 +35,70 @@
   });
 }
 
+/// Immutable start-dated weekly rest schedule entry per Spec §7.5.
+///
+/// At most 3 weekdays (`1` = Monday .. `7` = Sunday) may be designated as rest.
+final class RestScheduleEntry {
+  final CivilDate effectiveFrom;
+  final Set<int> restWeekdays;
+
+  RestScheduleEntry({
+    required this.effectiveFrom,
+    required Set<int> restWeekdays,
+  }) : restWeekdays = Set<int>.unmodifiable(restWeekdays) {
+    if (restWeekdays.length > 3) {
+      throw ArgumentError.value(
+        restWeekdays,
+        'restWeekdays',
+        'At most 3 planned rest days are allowed per ISO week.',
+      );
+    }
+    for (final day in restWeekdays) {
+      if (day < DateTime.monday || day > DateTime.sunday) {
+        throw ArgumentError.value(day, 'restWeekdays', 'Invalid ISO weekday.');
+      }
+    }
+  }
+}
+
+/// Validates that no ISO Monday..Sunday week in [plannedRestDays] exceeds 3 days,
+/// preventing schedule-churn exploits and preserving fast-forward equivalence.
+void _validateIsoWeekRestCap(Set<CivilDate> plannedRestDays) {
+  final countsByIsoWeek = <int, int>{};
+  for (final date in plannedRestDays) {
+    final mondayIndex = date.dayIndex - (date.weekday - DateTime.monday);
+    final nextCount = (countsByIsoWeek[mondayIndex] ?? 0) + 1;
+    if (nextCount > 3) {
+      throw ArgumentError.value(
+        plannedRestDays,
+        'plannedRestDays',
+        'Cannot exceed 3 planned rest days within any ISO Monday-Sunday week.',
+      );
+    }
+    countsByIsoWeek[mondayIndex] = nextCount;
+  }
+}
+
-/// Note on the >= 14 day jump optimization:
-/// At most 3 planned rest days can exist in any 7-day period, meaning >= 14 days
-/// contains at least 8 non-rest days. Even if the boundary days are trained,
-/// at least 6 intermediate non-rest days are missed (>= 2 consecutive misses),
-/// which guarantees a full streak reset.
+/// Note on the >= 14 day jump optimization:
+/// When every ISO Monday-Sunday week contains at most 3 planned rest days, any
+/// two trained dates with `daysBetween >= 14` have at least 13 strict
+/// intermediate calendar days containing at most 9 planned rest days (e.g.,
+/// Fri-Sun of W1, 3 days in W2, Mon-Wed of W3) and therefore at least 4 missed
+/// non-rest days (>= 2 misses), strictly guaranteeing a streak reset.
 StreakSnapshot evaluateStreak({
   required Iterable<CivilDate> trainedDates,
   required Set<CivilDate> plannedRestDays,
   required CivilDate asOfDate,
 }) {
+  _validateIsoWeekRestCap(plannedRestDays);
```

---

### `[P1-02]` Add Managed Static Analysis & Strict Compiler Lints Across Workspace
- **Resolves:** `[V5-LINT-01]` (P1)
- **Target Files:** `pubspec.yaml` (`lines 1–8`), `packages/domain/pubspec.yaml` (`lines 1–12`), and `analysis_options.yaml` (new root file)
- **Drop-In Diff:**

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -5,4 +5,7 @@
   sdk: ^3.6.0
 
 workspace:
   - packages/domain
+
+dev_dependencies:
+  lints: ^5.0.0
--- a/packages/domain/pubspec.yaml
+++ b/packages/domain/pubspec.yaml
@@ -9,4 +9,5 @@
 resolution: workspace
 
 dev_dependencies:
+  lints: ^5.0.0
   test: ^1.25.0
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
+    - always_declare_return_types
+    - avoid_dynamic_calls
+    - discarded_futures
+    - prefer_final_locals
+    - unawaited_futures
```

---

### `[P1-03]` Add Regression Tests for Duplicate-Date Commutativity, `9999-12-27`, Overflow & Rest-Cap Invariants
- **Resolves:** `[V4-TEST-01]` (P1)
- **Target File:** `packages/domain/test/domain_test.dart` (append new regression group)
- **Drop-In Diff:**

```diff
--- a/packages/domain/test/domain_test.dart
+++ b/packages/domain/test/domain_test.dart
@@ -352,4 +352,61 @@
+  group('Audit Regression Suite (Vectors 1 & 2)', () {
+    test('calculateWeekDamage merges duplicate-date DayLogs commutatively', () {
+      final monday = CivilDate(2026, 3, 2);
+      final morningPush = DayLog(
+        date: monday,
+        goalPush: 20,
+        goalPull: 10,
+        sets: [ExerciseSet(exerciseId: 'push_std', count: 20)],
+      );
+      final eveningPull = DayLog(
+        date: monday,
+        goalPush: 20,
+        goalPull: 10,
+        sets: [ExerciseSet(exerciseId: 'pull_over', count: 10)],
+      );
+
+      final forward = WeeklyMonster.calculateWeekDamage(
+        monday: monday,
+        asOfDate: monday,
+        logs: [morningPush, eveningPull],
+      );
+      final reverse = WeeklyMonster.calculateWeekDamage(
+        monday: monday,
+        asOfDate: monday,
+        logs: [eveningPull, morningPush],
+      );
+
+      expect(forward.first, equals(100));
+      expect(reverse, equals(forward));
+    });
+
+    test('calculateWeekDamage handles upper-bound ISO Monday 9999-12-27 safely', () {
+      final maxMonday = CivilDate(9999, 12, 27);
+      final maxFriday = CivilDate(9999, 12, 31);
+      expect(
+        () => WeeklyMonster.calculateWeekDamage(
+          monday: maxMonday,
+          asOfDate: maxFriday,
+          logs: const [],
+        ),
+        returnsNormally,
+      );
+    });
+
+    test('isWeekDefeated enforces 4-day anti-binge cap and prevents 64-bit overflow', () {
+      expect(WeeklyMonster.isWeekDefeated([400]), isFalse);
+      expect(WeeklyMonster.isWeekDefeated([100, 100, 100, 100]), isTrue);
+      expect(WeeklyMonster.isWeekDefeated([0x7FFFFFFFFFFFFFFF, 1]), isFalse);
+      expect(
+        () => WeeklyMonster.isWeekDefeated([-0x7FFFFFFFFFFFFFFF, -2]),
+        throwsArgumentError,
+      );
+      expect(
+        () => WeeklyMonster.isWeekDefeated(List<int>.filled(8, 50)),
+        throwsArgumentError,
+      );
+    });
+
+    test('evaluateStreak rejects > 3 planned rest days in a single ISO week', () {
+      final restOverload = {
+        CivilDate(2026, 3, 2),
+        CivilDate(2026, 3, 3),
+        CivilDate(2026, 3, 4),
+        CivilDate(2026, 3, 5),
+      };
+      expect(
+        () => evaluateStreak(
+          trainedDates: [CivilDate(2026, 3, 1)],
+          plannedRestDays: restOverload,
+          asOfDate: CivilDate(2026, 3, 6),
+        ),
+        throwsArgumentError,
+      );
+    });
+  });
```

---

### `[P2-01]` Synchronize `docs/DESIGN.md` YAML Tokens & Remove Unsupported Benchmark Exercises
- **Resolves:** `[V3-DESIGN-01]` (P2)
- **Target File:** `docs/DESIGN.md` (`lines 7–29, 192`)
- **Drop-In Diff:**

```diff
--- a/docs/DESIGN.md
+++ b/docs/DESIGN.md
@@ -7,23 +7,23 @@
     shadow: '#090A0F'
     surface-container: '#1E2030'
     surface-container-low: '#171926'
     on-surface: '#F5F3EE'
-    outline: '#a78b81'
-    outline-variant: '#58423a'
-    primary: '#ffb59a'
+    outline: '#2E334D'
+    outline-variant: '#2E334D'
+    primary: '#FF7A45'
     secondary: '#2EC4B6'
     tertiary: '#FFC93C'
@@ -189,5 +189,5 @@
-- `[ PUSH 100 (active) ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]`
+- `[ PUSH (active) ] [ PULL ]`
```

---

### `[P2-02]` Close SPDX License Coverage Gaps in `REUSE.toml`
- **Resolves:** `[V5-COMP-01]` (P2)
- **Target File:** `REUSE.toml` (`lines 4–12`)
- **Drop-In Diff:**

```diff
--- a/REUSE.toml
+++ b/REUSE.toml
@@ -4,6 +4,16 @@
 [[annotations]]
-path = ["packages/**", "lib/**", "test/**", "Dockerfile", "nginx.conf", "firestore.rules", "firestore.indexes.json"]
+path = [
+  "packages/**",
+  "lib/**",
+  "test/**",
+  "docs/**",
+  "*.md",
+  "pubspec.yaml",
+  "analysis_options.yaml",
+  "dart_test.yaml",
+  "env.example.json",
+  "Dockerfile",
+  ".dockerignore",
+  "nginx.conf",
+  "firestore.rules",
+  "firestore.indexes.json",
+]
 precedence = "aggregate"
 SPDX-FileCopyrightText = "2026 aroucadi"
 SPDX-License-Identifier = "MIT"
```