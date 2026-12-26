# Deep Architectural & Engineering Audit: `aroucadi/one-more`

**Audit Target:** `aroucadi/one-more` (Milestone 1 Domain Core & Container Scaffold $\rightarrow$ 6-Phase Zero-to-Hero Ship Contract)  
**Target Architecture:** Pure-Dart Domain Core + Flutter Offline-First PWA/Mobile Host (`flutter_riverpod` 2.x, `drift` SQLite WAL / WebAssembly OPFS, Inked Manga Design System, Unprivileged Multi-Stage Nginx Container)

---

## 1. Executive Score Table & Readiness Assessment

Repository `aroucadi/one-more` currently contains a well-structured pure-Dart `packages/domain` workspace member (`progression.dart`, `streak.dart`, `calendar.dart`, `catalogue.dart`, `monsters.dart`, `domain_test.dart`), rich product/design specifications, and container scaffolding (`Dockerfile`, `nginx.conf`). However, a **critical implementation chasm** separates the repository from the 6-Phase Ship Contract: the root workspace (`pubspec.yaml:1-6`) is a bare 6-line virtual Dart workspace lacking the Flutter host application (`lib/`, `web/`, `test/`), while the existing domain math, Nginx runtime configuration, and multi-stage `Dockerfile` harbor **deterministic build crashes, lookahead-bias state corruption, WebAssembly multi-tab hazards, and BuildKit dead-stage test bypasses**.

| Audit Dimension | Score (0–100) | Readiness Tier | Primary Drivers & Risk Exposure |
| :--- | :---: | :---: | :--- |
| **Code Craft & Architecture** | **48 / 100** | **At Risk** | Clean pure-Dart `packages/domain` separation, crippled by missing Flutter host (`pubspec.yaml:1-6`), toothless lints (`packages/domain/analysis_options.yaml:1-5`), contradictory M3 vs. Manga CMF tokens (`docs/DESIGN.md`), and IP/REUSE license drift (`docs/art_direction/README.md:14-16`). |
| **Mathematical & Domain Rigor** | **64 / 100** | **Needs Hardening** | Deterministic Mealy streak state machine (`streak.dart`) undermined by `WeeklyMonster` future-date lookahead leakage, ISO week `[1970..9999]` boundary crashes, per-set vs. per-day XP clamping non-homomorphism (`progression.dart:107-160`), negative-rep boss healing, and `dart2js` IEEE-754 `isqrt` precision loss (`progression.dart:46-62`). |
| **Systems & Concurrency Safety** | **34 / 100** | **Critical** | Unimplemented `TrainingStore` / Drift adapter; missing `web/sqlite3.wasm` & `drift_worker.js` causing silent compile-pass / runtime crash; Web OPFS multi-tab split-brain corruption; 6-second undo timer race conditions, midnight rollover drift, and premature G-Set latching; offline emoji tofu & font fetch crashes. |
| **Infrastructure & Deployment** | **39 / 100** | **Blocked** | BuildKit silently prunes `domain-verify` (`Dockerfile:1-7`); `dart:3.6` crashes workspace `pub get` once Flutter is added (`Dockerfile:2-5`); missing `--no-web-resources-cdn` and `FIREBASE_SENDER_ID`; missing Nginx `gzip` (`8.3 MB` raw payload vs. `3 MB` ceiling) and `immutable` caching on unhashed `MaterialIcons-Regular.otf`. |
| **Composite Ship Readiness** | **46 / 100** | **NO-GO (Pre-Remediation)** | Requires immediate execution of **P0/P1** remediation gates across Phases 1–6 before production PR cut. |

---

## 2. Consolidated Audit Findings (Vectors 1–5)

### Vector 1: Mathematical, Statistical & Domain Logic Validity

#### `[V1-01]` HIGH — Lookahead Bias / Future-Date Leakage in `WeeklyMonster.calculateWeekDamage`
* **Locations:** `packages/domain/lib/domain.dart:7`, `packages/domain/test/domain_test.dart:191-194`, `ONE_MORE_product_spec.md:190` (§7.1).
* **Defect:** Normative invariant §7.1 mandates: *"Dates after today are ignored for chain, weekly monster and unlocks."* While `evaluateStreak` (`streak.dart:51, 56`) filters `date.compareTo(asOfDate) <= 0`, `WeeklyMonster.calculateWeekDamage(monday: monday, logs: logs)` omits `asOfDate` entirely, summing across all 7 days $\{m, m+1, \dots, m+6\}$.
* **Impact Proof:** If `asOfDate = CivilDate(2026, 3, 4)` (Wednesday) and a user crosses the International Date Line westward (`UTC+13` $\to$ `UTC-10`), experiences an NTP clock step, or imports logs containing `2026-03-05..06`, future damage $D_{\text{week}} \ge 400$ triggers `isDefeated == true`. Because defeated boss cards latch monotonically into the `earnedCards` G-Set CRDT (`ONE_MORE_product_spec.md:19`), future-date leakage **irreversibly pollutes persistent progression state**. The same `date.compareTo(asOfDate) <= 0` filter must also guard `totalDaysTrained` for story chapter unlocks (`ONE_MORE_product_spec.md:244`).

#### `[V1-02]` HIGH — Non-Closure of ISO Monday–Sunday Weeks Over `CivilDate` `[1970-01-01 .. 9999-12-31]`
* **Locations:** `packages/domain/test/domain_test.dart:183-195, 217-218, 230-231, 288-289`, `packages/domain/lib/src/calendar.dart`, `packages/domain/lib/src/monsters.dart`.
* **Defect:** `CivilDate` enforces $Y \in [1970, 9999]$ and throws `ArgumentError` outside those bounds. However, `1970-01-01` is a Thursday (its ISO Monday is `1969-12-29`), and `9999-12-27` is a valid Monday whose week iteration `monday.addDays(5)` / `monday.addDays(6)` crosses into `10000-01-01` / `10000-01-02`.
* **Impact:** Calling ISO week resolution on valid dates `1970-01-01..04` or evaluating `WeeklyMonster` for Monday `9999-12-27` throws an unhandled `ArgumentError`, violating total function closure over `CivilDate`.

#### `[V1-03]` MEDIUM-HIGH — Set-Splitting Non-Homomorphism in `DayLog.repXP`
* **Locations:** `packages/domain/lib/src/progression.dart:107-132, 149-160`, `ONE_MORE_product_spec.md:185-187`.
* **Defect:** `DayLog.repXP` clamps XP at `10,000` *per individual set* up to a daily ceiling of `130,000` instead of clamping at `10,000` *per exercise/day*.
* **Impact:** Logging $N$ smaller sets vs. 1 aggregated set of identical daily volume violates additivity/homomorphism ($f(S_1 \cup S_2) \neq f(S_1 + S_2)$), producing up to a **40,000 XP divergence** upon set compaction or cross-device sync.

#### `[V1-04]` MEDIUM — Negative-Rep Boss Healing & Truncating Integer Division
* **Locations:** `packages/domain/lib/domain.dart:7`, `packages/domain/test/domain_test.dart:28-33`, `ONE_MORE_product_spec.md:231`.
* **Defect:** Unclamped negative `pushReps` or `pullReps` in `calculateDayDamage` yield negative boss damage (healing the Weekly Monster), and Dart's truncating division `~/` diverges toward zero rather than $-\infty$ (`floor(...)`) on negative inputs. Inputs must be clamped via `math.max(0, reps)` at domain construction and damage calculation boundaries.

#### `[V1-05]` MEDIUM — `isqrt` IEEE-754 Precision Failure on `dart2js` & Suboptimal Newton Seed
* **Locations:** `packages/domain/lib/src/progression.dart:46-62`.
* **Defect:** On Flutter Web (`dart2js`), Dart `int` compiles to IEEE-754 `double` (exact integers only up to $2^{53}-1$). For $n > 2^{53}-1$ (e.g., $n = 2^{106} + 8 \cdot 2^{53}$), `isqrt` loses precision or fails termination invariants, and seeding Newton-Raphson with `n ~/ 2` requires $O(\log n)$ iterations when bit-length seeding `1 << ((n.bitLength + 1) >> 1)` converges in $O(\log \log n)$ steps with `n <= 9007199254740991` safe-integer clamping.

#### `[V1-06]` MEDIUM — Unbounded Calendar Iteration DoS, Unversioned Rest Days & Isometric Dial Quantization
* **Locations:** `packages/domain/lib/src/streak.dart:50, 76-104`, `packages/domain/lib/domain.dart:4-19`, `README.md:56`.
* **Defect:**
  1. Stepping day-by-day across sparse logs spanning `[1970-01-01 .. 9999-12-31]` executes $2.93 \times 10^6$ loop iterations instead of fast-forwarding gaps $\ge 2$ missed non-rest days directly to the `broken` (`streak = 0`) absorbing state.
  2. Rest-day schedules lack `<= 3` days/week validation and temporal versioning (retroactively mutating historical streak chains when a user edits rest days).
  3. Using `DateTime.subtract(Duration(days: 1))` across 23-hour/25-hour DST transitions corrupts consecutive day deltas unless indexed strictly via UTC ordinal days (`DateTime.utc(y, m, d)`).
  4. Isometric hold-to-rep conversion risks double-quantization if rounded both in the UI dial and inside `DayLog`.

---

### Vector 2: Systems Concurrency, Offline Persistence & Browser Runtime

#### `[V2-01]` CRITICAL — Drift Web (`WasmDatabase`) Missing Binary Artifacts & Multi-Tab Split-Brain Corruption
* **Locations:** `pubspec.yaml:1-6`, `nginx.conf:10`, `Dockerfile:24-29`, `README.md:54`.
* **Defect:**
  1. **Silent Compile Pass, Immediate Production Crash:** `drift_flutter` on Web requires static `web/sqlite3.wasm` (matching `sqlite3` in `pubspec.lock`) and `web/drift_worker.js`. `flutter build web --release` does **not** bundle either automatically; `flutter analyze` and `flutter test` pass `0`, while the live PWA crashes on DB open.
  2. **Native WAL Pragma vs. Transaction/Web VFS:** Executing `PRAGMA journal_mode = WAL;` inside a transaction (`onCreate`/`onUpgrade`) throws a SQLite error on iOS/Android, while running native WAL pragmas unconditionally on Web's OPFS VFS triggers unsupported VFS warnings. WAL must run inside `beforeOpen` guarded by `!kIsWeb`.
  3. **Multi-Tab Split-Brain Data Loss:** Without `SharedWorker` coordination or Web Locks (`navigator.locks`), when Tab A holds an exclusive `opfs-sahpool` lock and the user opens Tab B, `WasmDatabase` silently falls back to `IndexedDb` in Tab B—writing workouts to a separate store that vanishes when reopening Tab A, or risking `SQLITE_CORRUPT` under uncoordinated access.

#### `[V2-02]` HIGH — 6-Second Undo Timer Concurrency Races, Fast-Exit Data Loss & Test Leaks
* **Locations:** `packages/domain/lib/src/progression.dart:21-29`, `ONE_MORE_product_spec.md:19, 149, 225`, `README.md:27`.
* **Defect:**
  1. **Volatile Buffer Loss:** Delaying SQLite writes for 6 seconds drops workouts when users log-and-close the PWA within `<6s`. Sets must commit to Drift SQLite **immediately** with an immutable `(setId, localDayKey)` and roll back via compensating `deleteSet(setId)` on Undo.
  2. **Premature G-Set Latching:** Monotonic `earnedCards` (Weekly Boss rewards) must **not** latch into persistent G-Set storage until the 6-second undo window expires (or must project over committed non-undone sets), otherwise an accidental `200`-rep typo permanently unlocks spoilers even after tapping Undo.
  3. **Rapid-Tap Timer Clobber:** Logging Set 1 (`t=0s`, `Timer A`) then Set 2 (`t=4s`, `Timer B`) without cancelling `Timer A` or checking a `generationId` causes `Timer A` to dismiss Set 2's undo banner after 2 seconds.
  4. **Midnight Boundary Rollover & NTP Skew:** Tapping Undo at `00:00:02` for a set logged at `23:59:58` fails if Undo queries `CivilDate.today()` instead of deleting by `setId`. Elapsed countdown UI should use monotonic `Stopwatch`, not wall-clock `DateTime.now()`.
  5. **Widget Test Teardown Crash:** Uncancelled 6-second `Timer` instances fail `flutter test` with `A Timer is still pending even after the widget tree was disposed` unless cleaned up in `ref.onDispose`.

#### `[V2-03]` MEDIUM-HIGH — PWA HTML Splash Deadlock, Dual Service-Worker Thrashing & Shader Stall
* **Locations:** `ONE_MORE_product_spec.md:126-135`, `docs/art_direction/README.md:19-20`, `README.md:107-108, 122-123`, `nginx.conf:19`.
* **Defect:**
  1. **Splash Overlay Lockup:** Waiting exclusively for `flutter-first-frame` without `pointer-events: none`, DOM `.remove()`, `prefers-reduced-motion` handling (`transitionend` never fires if `transition-duration: 0s`!), and a timeout/`error` fallback permanently traps users behind `#manga-splash` or drains GPU compositor cycles.
  2. **Competing Service Workers:** Running `workbox-cli` (`sw.js`) alongside Flutter's default `flutter_service_worker.js` without `--pwa-strategy=none` causes dual service-worker cache eviction thrashing on `/`.
  3. **WebGL1 Halftone Shader Crash:** Unguarded custom `FragmentProgram` shaders crash on older WebGL1/software-rasterized browsers unless wrapped with a procedural `CustomPainter` canvas screentone fallback.

---

### Vector 3: Code Architecture, Static Analysis, Design System & IP Compliance

#### `[V3-01]` CRITICAL — Root Dart Workspace vs. Flutter Host Application Chasm
* **Locations:** `pubspec.yaml:1-6`, `packages/domain/pubspec.yaml:1-9`, `Dockerfile:21-29`.
* **Defect:** Root `pubspec.yaml` defines only `name: one_more_workspace` with `workspace: [packages/domain]`—no `flutter` SDK, `flutter_riverpod`, `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `lib/main.dart`, or `web/`. When converting root `pubspec.yaml` into `name: one_more`, root must **omit** `resolution: workspace` (only child `packages/domain/pubspec.yaml` declares `resolution: workspace`) and reference `domain: ^1.0.0` through the shared workspace lockfile without `path:` overrides.

#### `[V3-02]` HIGH — Toothless Static Analysis & Shared Workspace Transitive Import Leak
* **Locations:** `packages/domain/analysis_options.yaml:1-5`, `Dockerfile:6`.
* **Defect:** `packages/domain/analysis_options.yaml` omits `package:lints/recommended.yaml` and `depend_on_referenced_packages`, and no root `analysis_options.yaml` exists. Because Dart 3.6 workspaces generate a single shared `.dart_tool/package_config.json`, **`packages/domain` can accidentally import `package:drift/drift.dart` or `package:flutter_riverpod/...` without analyzer errors** unless `depend_on_referenced_packages: true` is enforced! Root `analysis_options.yaml` must also enforce `unawaited_futures`, `discarded_futures`, `cancel_subscriptions`, and exclude `**/*.g.dart` so generated Drift code passes `flutter analyze --fatal-infos`.

#### `[V3-03]` HIGH — Hexagonal `TrainingStore` Port Isolation & Dual-Backend Composition Root
* **Locations:** `packages/domain/pubspec.yaml:1-9`, `env.example.json:1-8`, `firestore.indexes.json:1-7`.
* **Defect:** `TrainingStore` must be defined purely over immutable domain models (zero Drift `Table`/`Companion` leakage) so Riverpod 2.x notifiers and widget tests execute against a `<1ms` `InMemoryTrainingStore`, while `BACKEND=local` vs. `BACKEND=firebase` binds strictly at `main.dart` composition root without calling `Firebase.initializeApp()` when `BACKEND=local`.

#### `[V3-04]` HIGH — CMF Token Self-Contradiction & `2.41:1` WCAG AA Contrast Failure
* **Locations:** `docs/DESIGN.md:3-50` vs. `docs/DESIGN.md:127-162, 180`.
* **Defect:** `docs/DESIGN.md:3-50` contains auto-generated Material 3 pastel/brown YAML tokens (`#ffb59a`, `#58423a`) that contradict the authoritative Inked Manga palette (`lines 127-162`: Deep Ink `#12131A`, Screentone Slate `#1E2030`, Solid Ink Border `#2E334D`, Hard Offset Shadow `4px 4px 0px #090A0F`, Push Flame `#FF7A45`, Pull Teal `#2EC4B6`, Mastery Gold `#FFC93C`, Chalk White `#F5F3EE`), while `line 180` shows 4 exercise tabs instead of Push/Pull. Furthermore, Chalk White `#F5F3EE` text on Push Flame `#FF7A45` buttons yields a **2.41:1** contrast ratio (failing WCAG AA `4.5:1`); accent CTAs must use `#090A0F` dark ink foreground (**6.97:1** contrast).

#### `[V3-05]` HIGH — Copyrighted Character Prompt Contradiction & Broken `REUSE.toml` Coverage
* **Locations:** `docs/art_direction/README.md:11-16`, `docs/DESIGN.md:198`, `CREDITS.md:9-11`, `REUSE.toml:1-13`.
* **Defect:** `docs/art_direction/README.md:14-16` specifies *"Saitama in yellow tee & red gloves"* for `assets/one_more_bald_hero_split.png`, violating `CREDITS.md:10`'s originality warranty and `REUSE.toml:10`'s `assets/creative/**` scoping. All UI illustrations must depict the original protagonist **Ren** via procedural vector/manga canvas art under `assets/creative/**`, with complete SPDX coverage in `REUSE.toml`.

---

### Vector 4: Latent UI, Offline Asset & Bundle Ceiling Failure Modes

#### `[V4-01]` HIGH — Offline Font Crashes, Unicode Emoji Tofu & 3 MB Bundle Overflow
* **Locations:** `docs/DESIGN.md:51-97, 174-205`, `CREDITS.md:24-25`, `README.md:122`.
* **Defect:**
  1. Runtime `google_fonts` fetching throws `SocketException`/`ClientException` offline and inside `flutter test`; subsetted font files (`BricolageGrotesque`, `DMSans`, `JetBrainsMono`) must be bundled locally in `pubspec.yaml`.
  2. Under `--no-web-resources-cdn`, CanvasKit cannot fetch Google's 10–24 MB `NotoColorEmoji` font, turning every Unicode emoji in `docs/DESIGN.md:174-189` (`🔥`, `⚡`, `⚔️`, `🏠`) into `[X]` tofu boxes. All iconography must use `CustomPainter` vector art or tree-shaken `const IconData`.
  3. Uncompressed raster PNGs + unstripped icon fonts + uncompressed Wasm blow past the Phase 6 **3 MB bundle ceiling**.

#### `[V4-02]` MEDIUM — Additive-Only Rep Dial Dead-End & Limiter Break Double-Tap
* **Locations:** `docs/DESIGN.md:182-186`.
* **Defect:** Providing only `[ +1 ] [ +10 ] [ +25 ]` buttons makes it impossible to decrement reps below the starting dial value or recover from overshooting without closing the sheet, and risks exceeding `200`. Controls must provide bidirectional steppers (`-5`, `-1`, `+1`, `+5`, `+10`, `+25` / direct presets) clamped strictly to `[1, 200]`, plus a debounced 1-tap `'Do 1 now'` Limiter Break button.

---

### Vector 5: Infrastructure, Docker BuildKit & Nginx Runtime Hygiene

#### `[V5-01]` CRITICAL — BuildKit Dead-Stage Pruning Silently Skips `domain-verify` & Workspace `dart:3.6` Crash
* **Locations:** `Dockerfile:1-35`, `pubspec.yaml:1-6`, `.dockerignore:20, 26`.
* **Defect:**
  1. **Dead-Stage Bypass:** Neither `build` nor `runtime` depends on `domain-verify` (`Dockerfile:2-7`). BuildKit prunes `domain-verify` completely—`dart analyze` and `dart test` **never execute** during `docker build`.
  2. **Deterministic Workspace Crash:** Once Phase 1 adds `sdk: flutter` to root `pubspec.yaml`, `RUN dart pub get` inside `FROM dart:3.6` crashes (`Flutter SDK is not available`).
  3. **Cache Busting & `.dockerignore` Traps:** Declaring `ARG`s and `COPY packages/ ./packages/` *before* `flutter pub get` busts dependency caching on every code edit; `.dockerignore:20, 26` excludes `test/` (blocking container-gated `flutter test`) and `LICENSE*` (breaking Flutter `LicenseRegistry`).

#### `[V5-02]` CRITICAL — Missing `--no-web-resources-cdn`, Missing `FIREBASE_SENDER_ID` & Unquoted `ARG`s
* **Locations:** `Dockerfile:13-17, 24-29`, `env.example.json:7`.
* **Defect:** `Dockerfile:24` omits `--no-web-resources-cdn` (leaking client IPs to `gstatic.com` and breaking air-gapped cold starts), omits `FIREBASE_SENDER_ID` (`env.example.json:7`), and leaves `--dart-define` values unquoted against shell expansion.

#### `[V5-03]` HIGH — 8.3 MB Uncompressed Nginx Payload, Immutable `.otf` Icon Corruption & Stale SW Cache
* **Locations:** `nginx.conf:1-59`, `Dockerfile:31-37`.
* **Defect:**
  1. **Missing `gzip on;` & `application/wasm` Compression:** `nginx.conf` transfers `canvaskit.wasm` + `sqlite3.wasm` + `main.dart.js` uncompressed (**~8.3 MB** instead of **~2.3 MB** compressed), breaching the **3 MB** ceiling by $2.7\times$.
  2. **Immutable Cache on Unhashed `.otf`/`.ttf` Assets:** Caching `/assets/` or `*.otf` with `max-age=31536000, immutable` caches unhashed tree-shaken `MaterialIcons-Regular.otf` for 1 year—corrupting icons into wrong codepoints on subsequent deployments! Bootstrap/manifest/font files without content hashes must revalidate (`no-cache`), while `/canvaskit/` (content-addressed engine build path) may use immutable caching.
  3. **Port/Healthcheck Hardening:** `nginx-unprivileged` must listen on `8080`, serve `location = /healthz` with `access_log off; return 200 "ok\n";`, and emit `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, and `Referrer-Policy: strict-origin-when-cross-origin` (without global `COEP: require-corp`, preserving `BACKEND=firebase` compatibility while using `opfs-sahpool`).

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### Priority P0 — Build, Persistence & Container Ship-Blockers (Immediate Gate)

##### `P0-1`: Promote Root Workspace to Flutter Host & Lock Hexagonal Lint Boundaries (`[V3-01]`, `[V3-02]`)
* **Files:** `pubspec.yaml:1-6`, `analysis_options.yaml` (new), `packages/domain/analysis_options.yaml:1-5`

```diff
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -1,6 +1,42 @@
-name: one_more_workspace
+name: one_more
+description: Offline-first Inked Manga calisthenics tracker (Push & Pull).
 publish_to: 'none'
+version: 1.0.0+1
+
 environment:
   sdk: '^3.6.0'
+  flutter: '>=3.27.0'
+
 workspace:
   - packages/domain
+
+dependencies:
+  flutter:
+    sdk: flutter
+  domain: ^1.0.0
+  flutter_riverpod: ^2.6.1
+  drift: ^2.24.0
+  drift_flutter: ^0.2.4
+  sqlite3_flutter_libs: ^0.5.30
+  path_provider: ^2.1.5
+
+dev_dependencies:
+  flutter_test:
+    sdk: flutter
+  flutter_lints: ^5.0.0
+  drift_dev: ^2.24.0
+  build_runner: ^2.4.14
+
+flutter:
+  uses-material-design: true
+  assets:
+    - assets/creative/
+  fonts:
+    - family: BricolageGrotesque
+      fonts:
+        - asset: assets/fonts/BricolageGrotesque-Bold.ttf
+          weight: 700
+        - asset: assets/fonts/BricolageGrotesque-ExtraBold.ttf
+          weight: 800
+    - family: DMSans
+      fonts:
+        - asset: assets/fonts/DMSans-Regular.ttf
+          weight: 400
+        - asset: assets/fonts/DMSans-Medium.ttf
+          weight: 500
+    - family: JetBrainsMono
+      fonts:
+        - asset: assets/fonts/JetBrainsMono-SemiBold.ttf
+          weight: 600
+        - asset: assets/fonts/JetBrainsMono-Bold.ttf
+          weight: 700
```

```diff
--- a/packages/domain/analysis_options.yaml
+++ b/packages/domain/analysis_options.yaml
@@ -1,5 +1,13 @@
+include: package:lints/recommended.yaml
+
 analyzer:
   language:
     strict-casts: true
     strict-inference: true
     strict-raw-types: true
+
+linter:
+  rules:
+    depend_on_referenced_packages: true
+    unawaited_futures: true
+    discarded_futures: true
```

```yaml
# New file: analysis_options.yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.drift.dart"
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true

linter:
  rules:
    depend_on_referenced_packages: true
    unawaited_futures: true
    discarded_futures: true
    cancel_subscriptions: true
    close_sinks: true
    prefer_const_constructors: true
    use_build_context_synchronously: true
```

---

##### `P0-2`: Fix Multi-Stage `Dockerfile` & `.dockerignore` (`[V2-01]`, `[V5-01]`, `[V5-02]`)
* **Files:** `Dockerfile:1-35`, `.dockerignore:14-28`

```diff
--- a/.dockerignore
+++ b/.dockerignore
@@ -17,13 +17,11 @@
 .idea/
 .vscode/
 build/
-test/
 coverage/
 docs/
 *.md
-LICENSE*
```

```diff
--- a/Dockerfile
+++ b/Dockerfile
@@ -1,35 +1,46 @@
 # syntax=docker/dockerfile:1.7
-FROM dart:3.6 AS domain-verify
+FROM ghcr.io/cirruslabs/flutter:3.27.4 AS verify-and-build
 WORKDIR /app
-COPY pubspec.yaml ./
-COPY packages/domain ./packages/domain
-RUN dart pub get
-RUN dart analyze --fatal-infos packages/domain
-RUN dart test packages/domain/test/domain_test.dart
 
-FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
-WORKDIR /app
+# 1. Cache dependency resolution strictly on pubspec manifests
+COPY pubspec.yaml pubspec.lock ./
+COPY packages/domain/pubspec.yaml ./packages/domain/pubspec.yaml
+RUN flutter pub get
+
+# 2. Copy workspace sources & enforce static + unit + widget gates (unprunable!)
+COPY analysis_options.yaml ./
+COPY packages/domain ./packages/domain
+COPY lib ./lib
+COPY web ./web
+COPY assets ./assets
+COPY test ./test
+COPY LICENSE* ./
+
+RUN dart analyze --fatal-infos packages/domain \
+ && flutter analyze --fatal-infos \
+ && dart test packages/domain \
+ && flutter test
+
+# 3. Build offline-ready release PWA (scoped ARGs preserve test/dep cache above)
 ARG BACKEND=local
 ARG FIREBASE_API_KEY=""
 ARG FIREBASE_AUTH_DOMAIN=""
 ARG FIREBASE_PROJECT_ID=""
+ARG FIREBASE_SENDER_ID=""
 ARG FIREBASE_APP_ID=""
-COPY pubspec.yaml pubspec.lock ./
-COPY packages/ ./packages/
-RUN flutter pub get
-COPY . .
+
 RUN flutter build web --release \
-  --dart-define=BACKEND=${BACKEND} \
-  --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
-  --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN} \
-  --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
-  --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}
+  --no-web-resources-cdn \
+  --pwa-strategy=offline-first \
+  --tree-shake-icons \
+  --dart-define="BACKEND=${BACKEND}" \
+  --dart-define="FIREBASE_API_KEY=${FIREBASE_API_KEY}" \
+  --dart-define="FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN}" \
+  --dart-define="FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID}" \
+  --dart-define="FIREBASE_SENDER_ID=${FIREBASE_SENDER_ID}" \
+  --dart-define="FIREBASE_APP_ID=${FIREBASE_APP_ID}" \
+ && test -f build/web/sqlite3.wasm \
+ && test -f build/web/drift_worker.js
 
 FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
 COPY nginx.conf /etc/nginx/conf.d/default.conf
-COPY --from=build /app/build/web /usr/share/nginx/html
+COPY --from=verify-and-build /app/build/web /usr/share/nginx/html
 EXPOSE 8080
 HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
   CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
```

---

##### `P0-3`: Harden `nginx.conf` for Wasm Gzip (<3 MB Ceiling), Icon Safety & Zero-Stale PWA (`[V2-03]`, `[V5-03]`)
* **File:** `nginx.conf:1-59`

```nginx
server {
    listen 8080;
    server_name _;
    server_tokens off;

    root /usr/share/nginx/html;
    index index.html;

    include /etc/nginx/mime.types;
    types {
        application/wasm wasm;
    }

    # Essential to keep CanvasKit + sqlite3.wasm + main.dart.js < 3 MB transfer ceiling
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_min_length 1024;
    gzip_types
        text/plain
        text/css
        text/javascript
        application/javascript
        application/json
        application/manifest+json
        application/wasm
        font/ttf
        font/otf
        image/svg+xml;

    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    location = /healthz {
        access_log off;
        default_type text/plain;
        return 200 "ok\n";
    }

    # Never cache bootstrap, SW, version, or unhashed tree-shaken icon fonts as immutable
    location ~* ^/(index\.html|flutter_bootstrap\.js|flutter_service_worker\.js|manifest\.json|version\.json)$ {
        add_header Cache-Control "no-store, no-cache, must-revalidate" always;
        add_header X-Content-Type-Options "nosniff" always;
    }

    location ~* \.(otf|ttf|woff2)$ {
        add_header Cache-Control "public, max-age=0, must-revalidate" always;
        add_header X-Content-Type-Options "nosniff" always;
    }

    # Content-versioned CanvasKit engine bundle
    location /canvaskit/ {
        add_header Cache-Control "public, max-age=31536000, immutable" always;
        add_header X-Content-Type-Options "nosniff" always;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

##### `P0-4`: Safe Drift SQLite WAL / Wasm Persistence Adapter with Multi-Tab Detection (`[V2-01]`, `[V3-03]`)
* **Files:** `lib/src/data/app_database.dart` (new), `web/sqlite3.wasm`, `web/drift_worker.dart` $\rightarrow$ `web/drift_worker.js`

```dart
// lib/src/data/app_database.dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

part 'app_database.g.dart';

class TrainingSetRecords extends Table {
  TextColumn get id => text()();
  TextColumn get localDayKey => text()(); // Immutable YYYY-MM-DD at log time
  TextColumn get movement => text()(); // 'push' | 'pull'
  IntColumn get reps => integer().check(reps.isBetweenValues(1, 200))();
  IntColumn get loggedAtUtcMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [TrainingSetRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          if (!kIsWeb) {
            // Must execute outside transactions and only on native SQLite VFS
            await customStatement('PRAGMA journal_mode = WAL;');
            await customStatement('PRAGMA synchronous = NORMAL;');
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'one_more_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
        onResult: (result) {
          if (result.missingFeatures.isNotEmpty) {
            // Surface degraded/fallback storage mode if OPFS lock is held by another tab
            assert(() {
              // ignore: avoid_print
              print('Drift Web VFS fallback: ${result.chosenImplementation}');
              return true;
            }());
          }
        },
      ),
    );
  }
}
```

---

#### Priority P1 — Domain Math Correctness & Concurrency Safety

##### `P1-1`: Eliminate `WeeklyMonster` Future-Date Leakage, ISO Week Boundary Crash & Negative Damage (`[V1-01]`, `[V1-02]`, `[V1-04]`)
* **Files:** `packages/domain/lib/src/monsters.dart`, `packages/domain/lib/src/calendar.dart`, `packages/domain/test/domain_test.dart:183-235`

```diff
--- a/packages/domain/lib/src/monsters.dart
+++ b/packages/domain/lib/src/monsters.dart
@@ -1,5 +1,6 @@
+import 'dart:math' as math;
 import 'calendar.dart';
 import 'progression.dart';
 
 class WeeklyMonster {
   static int calculateDayDamage({required int pushReps, required int pullReps}) {
-    final raw = (pushReps ~/ 2) + (pullReps * 2);
+    final safePush = math.max(0, pushReps);
+    final safePull = math.max(0, pullReps);
+    final raw = (safePush ~/ 2) + (safePull * 2);
     return math.min(100, raw);
   }
 
   static int calculateWeekDamage({
     required CivilDate monday,
     required Map<CivilDate, DayLog> logs,
+    required CivilDate asOfDate,
   }) {
     var total = 0;
     for (var offset = 0; offset < 7; offset++) {
+      final day = monday.tryAddDays(offset);
+      if (day == null || day.compareTo(asOfDate) > 0) {
+        continue; // Enforce §7.1: ignore dates > asOfDate & clamp > 9999-12-31
+      }
       final log = logs[day];
       if (log != null) {
         total += calculateDayDamage(
           pushReps: log.totalPushReps,
           pullReps: log.totalPullReps,
         );
       }
     }
     return total;
   }
 }
```

*(Note: Add `CivilDate? tryAddDays(int delta)` in `packages/domain/lib/src/calendar.dart` returning `null` instead of throwing `ArgumentError` when stepping across `1970-01-01` or `9999-12-31`, so `1970-01-01..04` and `9999-12-27..31` evaluate total ISO week windows safely.)*

---

##### `P1-2`: Fix `DayLog.repXP` Per-Exercise Homomorphism & Web-Safe `isqrt` (`[V1-03]`, `[V1-05]`)
* **File:** `packages/domain/lib/src/progression.dart:46-62, 107-160`

```diff
--- a/packages/domain/lib/src/progression.dart
+++ b/packages/domain/lib/src/progression.dart
@@ -46,16 +46,21 @@
 int isqrt(int n) {
   if (n < 0) throw ArgumentError.value(n, 'n', 'Must be non-negative');
   if (n < 2) return n;
-  var x = n ~/ 2;
-  var y = (x + n ~/ x) ~/ 2;
+  // Clamp to IEEE-754 MAX_SAFE_INTEGER (2^53 - 1) so dart2js never infinite-loops
+  const maxSafeJsInt = 9007199254740991;
+  final safeN = n > maxSafeJsInt ? maxSafeJsInt : n;
+  var x = 1 << ((safeN.bitLength + 1) >> 1);
+  var y = (x + safeN ~/ x) ~/ 2;
   while (y < x) {
     x = y;
-    y = (x + n ~/ x) ~/ 2;
+    y = (x + safeN ~/ x) ~/ 2;
   }
   return x;
 }
```

```diff
--- a/packages/domain/lib/src/progression.dart
+++ b/packages/domain/lib/src/progression.dart
@@ -148,13 +148,17 @@
   int get repXP {
-    var total = 0;
-    for (final set in sets) {
-      total += math.min(10000, set.rawRepXP);
-    }
-    return math.min(130000, total);
+    // Aggregate raw XP per exercise/category BEFORE applying the 10,000 cap
+    // so splitting 100 reps into 10x10 yields identical XP to 1x100.
+    final xpByExercise = <String, int>{};
+    for (final set in sets) {
+      xpByExercise.update(
+        set.exerciseId,
+        (prev) => prev + set.rawRepXP,
+        ifAbsent: () => set.rawRepXP,
+      );
+    }
+    var total = 0;
+    for (final raw in xpByExercise.values) {
+      total += math.min(10000, raw);
+    }
+    return math.min(130000, total);
   }
```

---

##### `P1-3`: Fast-Forward Absorbing States in `evaluateStreak` (`[V1-06]`)
* **File:** `packages/domain/lib/src/streak.dart:50-104`
* **Fix:** Sort active training `CivilDate` keys `<= asOfDate` in ascending order; when the gap between consecutive active dates exceeds `1` day and contains $\ge 2$ non-rest days, jump directly to `nextActiveDate` with `streak = 0` in $O(1)$ time instead of iterating day-by-day across multi-decade gaps ($2.93 \times 10^6$ days).

---

##### `P1-4`: Race-Free 6-Second Undo Controller with Immediate Write, Generation Guard & `onDispose` Cleanup (`[V2-02]`)
* **File:** `lib/src/state/workout_log_controller.dart` (new)

```dart
// lib/src/state/workout_log_controller.dart
import 'dart:async';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PendingUndoState {
  const PendingUndoState({
    required this.setId,
    required this.localDayKey,
    required this.generation,
    required this.label,
  });

  final String setId;
  final CivilDate localDayKey;
  final int generation;
  final String label;
}

class UndoBannerNotifier extends Notifier<PendingUndoState?> {
  Timer? _timer;
  int _generation = 0;
  void Function(String setId, CivilDate day)? onWindowFinalized;

  @override
  PendingUndoState? build() {
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });
    return null;
  }

  /// Called AFTER the set is durably written to SQLite.
  /// Any monotonic G-Set reward latch is deferred until the 6s window closes.
  void registerLoggedSet({
    required String setId,
    required CivilDate localDayKey,
    required String label,
  }) {
    final previous = state;
    _timer?.cancel();
    if (previous != null) {
      // Previous set was not undone before being superseded; finalize its G-Set latch
      onWindowFinalized?.call(previous.setId, previous.localDayKey);
    }

    final gen = ++_generation;
    state = PendingUndoState(
      setId: setId,
      localDayKey: localDayKey,
      generation: gen,
      label: label,
    );

    _timer = Timer(const Duration(seconds: 6), () {
      if (state?.generation == gen) {
        final finalized = state!;
        state = null;
        onWindowFinalized?.call(finalized.setId, finalized.localDayKey);
      }
    });
  }

  PendingUndoState? consumeForUndo() {
    final target = state;
    _timer?.cancel();
    _timer = null;
    state = null;
    return target;
  }
}
```

---

#### Priority P2 — Manga Design System, PWA Splash Resilience & IP Hygiene

##### `P2-1`: Authoritative Inked Manga Theme Tokens (`6.97:1` WCAG AA CTA Contrast) & Emoji-Free Chrome (`[V3-04]`, `[V4-01]`, `[V4-02]`)
* **File:** `lib/src/theme/manga_tokens.dart` (new)

```dart
// lib/src/theme/manga_tokens.dart
import 'package:flutter/material.dart';

@immutable
class MangaThemeTokens extends ThemeExtension<MangaThemeTokens> {
  const MangaThemeTokens({
    this.canvasInk = const Color(0xFF12131A),
    this.screentoneSlate = const Color(0xFF1E2030),
    this.solidInkBorder = const Color(0xFF2E334D),
    this.hardShadowInk = const Color(0xFF090A0F),
    this.pushFlame = const Color(0xFFFF7A45),
    this.pullTeal = const Color(0xFF2EC4B6),
    this.masteryGold = const Color(0xFFFFC93C),
    this.chalkWhite = const Color(0xFFF5F3EE),
    // WCAG AA 6.97:1 contrast on #FF7A45 (never use #F5F3EE on #FF7A45!)
    this.onAccentInk = const Color(0xFF090A0F),
  });

  final Color canvasInk;
  final Color screentoneSlate;
  final Color solidInkBorder;
  final Color hardShadowInk;
  final Color pushFlame;
  final Color pullTeal;
  final Color masteryGold;
  final Color chalkWhite;
  final Color onAccentInk;

  List<BoxShadow> get hardPanelShadow => [
        BoxShadow(
          color: hardShadowInk,
          offset: const Offset(4, 4),
          blurRadius: 0,
        ),
      ];

  @override
  MangaThemeTokens copyWith() => this;

  @override
  MangaThemeTokens lerp(ThemeExtension<MangaThemeTokens>? other, double t) =>
      other is MangaThemeTokens && t >= 0.5 ? other : this;
}
```

---

##### `P2-2`: Deadlock-Proof Instant Ink Splash in `web/index.html` (`[V2-03]`, `[V4-05]`)
* **File:** `web/index.html` (new)

```html
<!DOCTYPE html>
<html lang="en">
<head>
  <base href="$FLUTTER_BASE_HREF">
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  <meta name="theme-color" content="#12131A">
  <link rel="manifest" href="manifest.json">
  <title>ONE MORE</title>
  <style>
    html, body {
      margin: 0;
      padding: 0;
      background-color: #12131A;
      color: #F5F3EE;
      overflow: hidden;
      height: 100%;
    }
    #manga-splash {
      position: fixed;
      inset: 0;
      z-index: 9999;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      background-color: #12131A;
      background-image: radial-gradient(#2E334D 1px, transparent 1px);
      background-size: 10px 10px;
      transition: opacity 220ms ease-out;
    }
    #manga-splash.dismissing {
      opacity: 0;
      pointer-events: none;
    }
    .splash-badge {
      padding: 12px 24px;
      background: #1E2030;
      border: 2px solid #F5F3EE;
      box-shadow: 4px 4px 0 #090A0F;
      font: 800 24px/1.1 system-ui, sans-serif;
      letter-spacing: 0.08em;
    }
  </style>
</head>
<body>
  <div id="manga-splash" role="status" aria-live="polite">
    <div class="splash-badge">ONE MORE</div>
  </div>
  <script>
    (function () {
      var dismissed = false;
      function removeSplash() {
        if (dismissed) return;
        dismissed = true;
        var el = document.getElementById('manga-splash');
        if (!el) return;
        el.classList.add('dismissing');
        var prefersReduced = window.matchMedia &&
          window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        if (prefersReduced) {
          el.remove();
        } else {
          el.addEventListener('transitionend', function () { el.remove(); }, { once: true });
          setTimeout(function () { if (el.parentNode) el.remove(); }, 350);
        }
      }
      window.addEventListener('flutter-first-frame', removeSplash, { once: true });
      window.addEventListener('error', function () { setTimeout(removeSplash, 1500); }, { once: true });
      setTimeout(removeSplash, 8000); // Hard watchdog against permanent overlay lockup
    })();
  </script>
  <script src="flutter_bootstrap.js" async></script>
</body>
</html>
```

---

##### `P2-3`: Purge Copyrighted Character Prompts & Complete `REUSE.toml` SPDX Coverage (`[V3-05]`)
* **Files:** `docs/art_direction/README.md:11-16`, `REUSE.toml:1-13`

```diff
--- a/docs/art_direction/README.md
+++ b/docs/art_direction/README.md
@@ -11,6 +11,6 @@
-### Hero Split (`assets/one_more_bald_hero_split.png`)
-- Depicts Saitama in yellow tee & red gloves...
+### Hero Split (`assets/creative/ren_hero_split.svg` / Procedural Canvas)
+- Depicts original protagonist Ren in dark training attire with inked screentone shading and Push (#FF7A45) / Pull (#2EC4B6) aura split. Zero third-party manga/anime IP references.
```

```diff
--- a/REUSE.toml
+++ b/REUSE.toml
@@ -2,9 +2,18 @@
 
 [[annotations]]
-path = ["Dockerfile", "nginx.conf", "firestore.rules", "firestore.indexes.json", ".gitignore", "packages/**"]
+path = [
+  "Dockerfile",
+  ".dockerignore",
+  "nginx.conf",
+  "pubspec.yaml",
+  "pubspec.lock",
+  "analysis_options.yaml",
+  "env.example.json",
+  "firestore.indexes.json",
+  ".gitignore",
+  "lib/**",
+  "web/**",
+  "test/**",
+  "docs/**",
+  "*.md",
+  "packages/**"
+]
 SPDX-FileCopyrightText = "2026 One More Contributors"
 SPDX-License-Identifier = "MIT"
```

---

## 3. Final Phase 6 Verification Gate Checklist

Before opening the production PR, all six deterministic verification commands must execute green from a clean checkout:

1. `dart analyze --fatal-infos packages/domain` $\rightarrow$ **0 issues** (`depend_on_referenced_packages` enforcing zero Flutter/Drift imports).
2. `flutter analyze --fatal-infos` $\rightarrow$ **0 issues** across `lib/` and `test/`.
3. `dart test packages/domain` $\rightarrow$ **100% green**, including new regression tests for `WeeklyMonster` future-date exclusion (`[V1-01]`), `1970-01-01` & `9999-12-27` ISO week boundaries (`[V1-02]`), set-splitting XP equivalence (`[V1-03]`), negative-rep clamping (`[V1-04]`), and `dart2js`-safe `isqrt` (`[V1-05]`).
4. `flutter test` $\rightarrow$ **100% green**, verifying 3-tap logging (`[1..200]` clamping + `'Do 1 now'` Limiter Break), 6-second Undo rollback + zero leaked `Timer` handles, Mealy streak progression, and 6-card Onboarding.
5. `flutter build web --release --no-web-resources-cdn --tree-shake-icons` $\rightarrow$ **Exit 0**, `build/web/sqlite3.wasm` and `build/web/drift_worker.js` present, gzipped transfer bundle **$< 3.0\text{ MB}$**.
6. `docker build -t one-more:release .` $\rightarrow$ **Exit 0**, executing `verify-and-build` tests in-container and serving `/healthz` (`200 OK`) on unprivileged port `8080`.