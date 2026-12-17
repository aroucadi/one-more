# Deep Architectural & Engineering Audit: aroucadi/one-more

> **Target Artifact Path:** `docs/audits/2026-12-17-gemini4-neon-spec-review.md`  
> **Audit Date:** `2026-12-17`  
> **Repository:** `aroucadi/one-more`  
> **Audited Specification:** `ONE_MORE_product_spec.md` (v1.3), `docs/notes/positioning-strategy.md`, `REUSE.toml`, `LICENSE-ASSETS`, `Dockerfile`, `nginx.conf`, `.dockerignore`, `.gitignore`, `firestore.indexes.json`, `env.example.json`, `CREDITS.md`, `README.md`  
> **Prior Audit Baseline:** `docs/audits/2026-12-14-gemini4-deep-audit.md`  
> **Executive Verdict:** **CONDITIONAL HOLD (NO-GO for M1 CI/Release)** — Domain mathematics (§6–§7) and G-Set CRDT progress semantics (§0.7) are structurally sound and ready for `packages/domain/` scaffolding, but **5 Critical/P0 defects** block Milestone 1 CI, Docker builds, PWA caching, and secret hygiene.

---

## Executive Score Table

| Audit Dimension | 2026-12-14 Baseline | 2026-12-17 Score | Delta | Executive Verdict |
| :--- | :---: | :---: | :---: | :--- |
| **Code Craft & Spec Precision** | 25 / 100 | **36 / 100** | `+11` | Pre-code state (0 Dart files). §0.7, §5.1A, §6, and §7 are cohesive, but `REUSE.toml` fails `reuse lint`, `env.example.json` lacks multi-platform `appId` support, local Windows `file:///` paths leak in public docs, and §9–§13 remain truncated. |
| **Mathematical Rigor** | 66 / 100 | **78 / 100** | `+12` | Core §7 formulas (`dayXP`, `level`, `dayDamage`, rank partition) and weekly monster solvability are verified. Blocked by an unguarded div-by-zero/`NaN` crash (`MATH-01`), floating-point `sqrt` (`MATH-02`), date rollover (`MATH-03`), and isometric hang rep-inflation (`CAT-01`). |
| **Systems & Concurrency Safety** | 52 / 100 | **64 / 100** | `+12` | §0.7 G-Set CRDT latching is algebraically valid. Requires durable `loggedAtEpochMs` persistence to survive app kill during the 6s undo window (`SYS-01`), atomic Firestore `arrayUnion` + monotonicity rules (`SYS-02`), and a race-free §5.1A splash lifecycle (`SYS-03`). |
| **Infrastructure & Hygiene** | 38 / 100 | **48 / 100** | `+10` | Non-root `Dockerfile` landed, but `.dockerignore` fails to ignore nested mobile signing secrets (`V5-01`), `.gitignore:8` (`*.lock`) breaks `Dockerfile:12` (`INFRA-02`), `nginx.conf` strips all security headers from `index.html` and caches unhashed `.js`/`.wasm` for 1 year (`INFRA-01`), and `Dockerfile` breaks offline/Firebase modes (`V4-01`, `V4-02`). |
| **Overall M1 Readiness** | **45 / 100** | **56 / 100** | **`+11`** | **CONDITIONAL HOLD** — Remediate all **P0** defects before tagging M1 or enabling CI/Docker builds. |

---

## Strict Evidence Boundary (Non-Fabrication Disclosure)

| Objective / Artifact | Inspection Status | Verification Verdict |
| :--- | :--- | :--- |
| `ONE_MORE_product_spec.md` **§0–§8** (incl. **§5.1A**, **§6**, **§7**) | **Fully Inspected** (lines 1–287; truncated at §8 Ch. 8) | **VERIFIED** (defects itemized in Vectors 1–2) |
| `ONE_MORE_product_spec.md` **§9–§13** (incl. **§10.2 `earnedCards`**, **§13 M1 tests**) | **Truncated Beyond Token Budget** | **CONTRACT-VERIFIED VIA §0.7, §7.5–§7.6 & `firestore.indexes.json`; WIRE SCHEMA `PENDING UNTRUNCATED §10/§13 PASS`** |
| `docs/notes/positioning-strategy.md` | **Fully Inspected** (100%) | **VERIFIED** (minor §0.7 undo copy drift on line 25) |
| `REUSE.toml`, `LICENSE-ASSETS`, `CREDITS.md` | **Fully Inspected** (100%) | **FAILED `reuse lint` COMPLIANCE** (see Vector 3) |
| `Dockerfile`, `nginx.conf`, `.dockerignore`, `.gitignore`, `env.example.json`, `firestore.indexes.json`, `README.md` | **Fully Inspected** (100%) | **FAILED M1 INFRASTRUCTURE GATE** (see Vectors 4–5) |
| Executable App Code (`pubspec.yaml`, `packages/domain/`, `lib/`, `web/index.html`, `firestore.rules`, `firebase.json`, `workbox-config.js`) | **Absent** (Pre-Code State) | **0 executable files / 0 tests** |

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### 1.1 Section 6 Exercise Catalogue Expansion (`pull_towel_hang` & `pull_towel`)
Section 6 defines **12 push variants** (`W ∈ [1, 5]`) and **16 pull variants** (`W ∈ [1, 8]`), adding:
- `pull_towel_hang`: *Towel hang (2 s = 1 rep)*, $W = 2$ (*Vertical cloth grip*)
- `pull_towel`: *Towel pull-up*, $W = 5$ (*Draped cloth grip*)

**Verified Invariants:**
- **Weight Monotonicity:** $1\ (\text{hang}) < 2\ (\text{towel\_hang, row, band}) < 3\ (\text{negative}) < 4\ (\text{over, under, neutral, close}) < 5\ (\text{wide, commando, towel}) < 6\ (\text{chest, lsit}) < 7\ (\text{archer}) < 8\ (\text{muscle\_up})$. Against the pull baseline ($W = 4$), `pull_towel` yields $1.25\times$ XP/rep and `pull_towel_hang` yields $0.5\times$ XP/rep.
- **Strict Lookup Rule:** All push/pull IDs share `push_`/`pull_` prefixes, but `packages/domain/` must classify strictly via a static `ExerciseCatalog` map—never via `.startsWith()`—so unknown IDs are rejected per §7.

#### `[CAT-01]` Isometric Time-Quantum Overload & Rep-Inflation Arbitrage (`ONE_MORE_product_spec.md` §6 vs. §7.3, §7.6, §7.8) — **MEDIUM**
1. **3x XP/Second Discontinuity:** `pull_hang` yields $1\text{ XP} / 3\text{ s} = 0.333\text{ XP/s}$, whereas `pull_towel_hang` yields $2\text{ XP} / 2\text{ s} = 1.000\text{ XP/s}$ — a 3x jump for an isometric hold.
2. **Goal & Monster Distortion:** Under §7.3 (*"Goals count reps of any variant"*), a trainee with `goalPull = 20` can satisfy 100% of their daily pull goal, 100% of pull monster damage (§7.6), and +20 lifetime kudos reps (§7.8) with a single **40-second towel hang**.
3. **Unspecified Conversion Locus & Truncation:** §5.3 specifies a rep dial (`+1 +5 +10`). If raw seconds are entered and converted via `seconds ~/ 2`, a 1-second attempt truncates to `0` reps, violating the Two-Minute Rule (*"1 rep counts as showing up"*).
- **Remediation:** Specify whether isometric sets store discrete intervals or raw seconds converted via `seconds == 0 ? 0 : max(1, seconds ~/ quantum)`. Add cloth grips to the §6 grip glossary and mark `pull_towel` with the *"master the basics first"* badge.

---

### 1.2 Section 7 Integer XP Math, `2x goalXP` Cap & Solvable Monster Math

**Verified Progression Formulas (§7.1–§7.4):**
```text
dayIndex = DateTime.utc(y, m, d).millisecondsSinceEpoch ~/ 86400000
repXP    = sum(count * W)
goalXP   = goalPush * 2 + goalPull * 4
dayXP    = min(repXP, 2 * goalXP) + (trained ? 20 : 0)
level    = floor(sqrt(totalXP / 50)) + 1
```
- **Worked Example Verified (`goalPush=20, goalPull=0`, 20 `push_std` daily $\implies 60\text{ XP/day}$):** Day 1 = `60 XP` $\rightarrow$ **Lv 2**; Day 30 = `1,800 XP` $\rightarrow$ **Lv 7**; Day 365 = `21,900 XP` $\rightarrow$ **Lv 21** (exact match to §7.2).
- **Rank Partition Verified (§7.4):** $\text{XP}_{\min}(L) = 50(L-1)^2$ partitions $\mathbb{Z}_{\ge 1}$ cleanly across `Spark [1–4]`, `Ember [5–9]`, `Flame [10–14]`, `Blaze [15–19]`, `Comet [20–29]`, and `Star [30+]` with zero gaps or overlaps.
- **Weekly Monster Solvability Proof Verified (§7.6):** Given $g_p \ge 1, g_l \ge 0$ ($G = g_p + g_l \ge 1$), $\text{dayDamage} = \lfloor 100 \cdot (\min(\text{push}, g_p) + \min(\text{pull}, g_l)) / G \rfloor \le 100$. Defeating `monsterHP = 400` requires at least **4 distinct training days** (anti-binge invariant). Because §5.1 caps planned rest days at **3/week**, 4 training days remain, and meeting both goals on those 4 days yields exact integer damage $4 \times 100 = 400 \ge 400$ with zero truncation loss. Monday-aligned week index is exact via $\text{weekIndex}(d) = \lfloor (d + 3) / 7 \rfloor$ (`1970-01-01` = Thursday, `dayIndex = 0`).

#### `[MATH-01]` Unhandled Division-by-Zero & Negative-`sqrt` `NaN` Crash (`ONE_MORE_product_spec.md` §7, §7.2, §7.6) — **CRITICAL (P0)**
- **Defect:** §7 sanitizes reps (*"Unknown exercise IDs and negative or non-integer counts are ignored"*), but places **no validation guards on `goalPush` or `goalPull`**.
- **Failure Proof:**
  1. If an imported JSON backup or corrupted Drift/Firestore row supplies `goalPush = 0, goalPull = 0`, §7.6 evaluates `0 ~/ 0` (`UnsupportedError` on Dart VM) or `(0.0 / 0.0).floor()` (`UnsupportedError: Infinity or NaN toInt` on Dart VM/`dart2js`).
  2. If `goalPush < 0` (e.g., `-10`), `goalXP = -20`, `dayXP = min(repXP, -40) + 20 = -20`, driving `totalXP < 0` into `sqrt(totalXP / 50)` $\rightarrow$ `NaN` crash.
- **Fix:** Sanitize `effectiveGoalPush = goalPush.clamp(1, 1000)` and `effectiveGoalPull = goalPull.clamp(0, 1000)` (plus per-day rep ceiling `10000` to stay safely within JS 53-bit integers and block goal-inflation cap bypass), and independently guard `denom <= 0 ? 0 : ...` in `dayDamage`.

#### `[MATH-02]` Floating-Point `sqrt(totalXP / 50)` Violates Pure-Integer Contract (`ONE_MORE_product_spec.md` §0.6 vs. §7.2) — **MEDIUM (P1)**
- **Exact Identity:** For all $x \ge 0, d \in \mathbb{Z}_{>0}$, $\lfloor \sqrt{x / d} \rfloor = \operatorname{isqrt}(x \mathbin{\texttt{\textasciitilde/}} d)$.
- **Fix:** Use pure integer Newton-Raphson `isqrt(totalXP ~/ 50) + 1` to eliminate `dart:math` floating-point drift across Dart VM, `dart2wasm`, and `dart2js`.

#### `[MATH-03]` Silent Date Rollover Collisions & Future-Date Paradox (`ONE_MORE_product_spec.md` §7.1) — **HIGH (P1)**
1. **Silent Rollover:** `DateTime.utc(2026, 2, 31)` silently normalizes to `2026-03-03` in Dart. Must strictly validate regex `^\d{4}-\d{2}-\d{2}$` AND verify `dt.year == y && dt.month == m && dt.day == d`. (Also never apply bitwise operators to `millisecondsSinceEpoch`, as `dart2js` truncates bitwise operands to 32-bit unsigned ints.)
2. **Future-Date Desync:** §7.1 excludes `date > today` from chain, weekly monster, and unlocks, but leaves XP/level/lifetime totals unspecified—causing progression desynchronization for users crossing the International Date Line westward. Explicitly specify the global vs. temporal rule in §7.1 and cover it in §13 tests.

#### `[MATH-04]` Monster Sub-Additivity & Missing Deterministic Identity (`ONE_MORE_product_spec.md` §7.6) — **MEDIUM (P2)**
1. **Floor Sub-Additivity:** For partial days (`goalPush=2, goalPull=1`, logging `(2, 0)` on 6 days), $6 \times \lfloor 200/3 \rfloor = 396 < 400$ despite exact fractional work $= 400$. Acceptable if UI displays per-day integer damage (`-66 HP`).
2. **Missing Pure Selection Function:** §7.6 does not define `(weekIndex, earnedCards) -> activeMonsterId`. Without deterministic week-to-monster mapping (or synced weekly encounter ID), two offline devices can battle different monsters in the same week and award mismatched cards upon sync.

#### `[MATH-05]` Chain Iteration DoS & Goal Coach Ambiguities (`ONE_MORE_product_spec.md` §7.5, §7.7, §7.3) — **MEDIUM (P2)**
1. **Unbounded Gap DoS (§7.5):** A corrupted date (`0001-01-01`) forces ~740,000 loop iterations per logged rep. Bound dates (`>= 2020-01-01`) or fast-forward any empty gap $\ge 7$ days in $O(1)$ (since $\le 3$ rest days/week guarantees $\ge 4$ non-rest days, forcing `(chain=0, miss=0, UNLIT)`). Also clamp imported rest-day schedules to $\le 3$/week inside `packages/domain/` and specify empty-history base state `(0, 0, UNLIT)`.
2. **Post-Filter Counting (§7.3):** Compute `trained` and `variantCount >= 2` strictly **after** discarding unknown IDs and `count <= 0`.
3. **Goal Coach Spec Gaps (§7.7):** Define whether *"last 7 training days"* means 7 logged days or 7 scheduled non-rest calendar days, exact integer rounding (`max(1, (goal + 5) ~/ 10)`), and independent vs. joint push/pull coaching.

---

## Vector 2: Systems Rigor & Concurrency Safety

### 2.1 Section 10.2 `earnedCards` G-Set CRDT Latching & Migration Union
> *Evidence Note:* §10.2 lies past the Stage 1 token truncation boundary; this analysis verifies the normative contract from §0.7, §7.5–§7.6, and `firestore.indexes.json`.

For finite card catalog $\mathcal{U}$, $(\mathcal{P}(\mathcal{U}), \cup, \emptyset)$ forms a valid **State-Based Grow-Only Set (G-Set) CvRDT** (commutative, associative, idempotent, monotonic), guaranteeing Strong Eventual Consistency for multi-device sync and Guest $\rightarrow$ Cloud migration (`E_merged = E_local ∪ E_cloud`).

#### `[SYS-01]` 6-Second Undo Grace Window Lost on Process Kill / Tab Close (`ONE_MORE_product_spec.md` §0.7, §5.3) — **HIGH (P1)**
- **Race Condition:** If latching `earnedCards` / `seenChapters` after the 6-second undo window relies solely on an in-memory Dart `Timer`, OS process termination or PWA tab closure at $t = 2\text{ s}$ drops the callback while the `WorkoutSet` remains committed in Drift SQLite—leaving earned unlocks permanently unlatched on cold restart.
- **Fix:** Persist `loggedAtEpochMs` on each `WorkoutSet` row in Drift SQLite. On app startup, resume, pre-sync, and pre-migration, execute an idempotent `commitExpiredUndoUnlocks(nowEpochMs)` sweep inside a single Drift `BEGIN IMMEDIATE` transaction for all sets with `nowEpochMs - loggedAtEpochMs >= 6000`.

#### `[SYS-02]` Firestore LWW Clobbering, Monotonicity & Index Explosion (`ONE_MORE_product_spec.md` §0.7, `firestore.indexes.json`) — **HIGH (P1)**
1. **LWW Clobbering:** Full array replacement (`set({'earnedCards': localList})`) allows two offline devices earning different cards to overwrite each other. Must write strictly via atomic **`FieldValue.arrayUnion(deltaCards)`** (or map-key dot-merge with `SetOptions(merge: true)`).
2. **Server-Side Monotonicity Rules:** Enforce `request.resource.data.earnedCards.hasAll(resource.data.earnedCards) && request.resource.data.earnedCards.size() <= 64` (and `<= 32` for `seenChapters`) in `firestore.rules` to prevent client shrinking or 1 MiB document bloat DoS.
3. **Migration Pre-Flush:** Force-commit any active `<6 s` undo toast **before** computing `E_local ∪ E_cloud` during Guest $\rightarrow$ Cloud migration so a set cannot be undone locally after its card is unioned into Firestore.
4. **CRDT Map Indexing (`firestore.indexes.json`):** If §10.2 stores `earnedCards` as a Firestore map (`{ "<cardId>": true }`) rather than a bounded array, exempt its field path in `firestore.indexes.json` to avoid 2 automatic index entries per key.

### 2.2 Section 5.1A `flutter-first-frame` Web Splash Screen Removal

#### `[SYS-03]` Splash Listener Race, `prefers-reduced-motion` Deadlock & Missing Failure Watchdog (`ONE_MORE_product_spec.md` §5.1A) — **HIGH (P1)**
1. **Listener Registration Race:** If `<script src="flutter_bootstrap.js" async>` finishes from a warm Service Worker cache before the `flutter-first-frame` listener attaches, `#manga-splash` deadlocks permanently over the app.
2. **`transitionend` Zombie Overlay:** Under `prefers-reduced-motion: reduce` or background tab loading, CSS transitions are skipped and `transitionend` never fires. Omitting `pointer-events: none` on `.fade-out` also blocks taps for 300ms.
3. **Wasm/CanvasKit Load Failure:** If network/Wasm initialization fails, `.brush-ring` spins indefinitely with no recovery path.
- **Fix:** Attach the listener inline **strictly before** `flutter_bootstrap.js`, pair `transitionend` with a 350ms `setTimeout` fallback, set `pointer-events: none` immediately on fade, and add a 15-second reload watchdog (see Vector 6).

### 2.3 Drift Web Concurrency Under `COOP: same-origin-allow-popups`
- `nginx.conf:10` sets `Cross-Origin-Opener-Policy: same-origin-allow-popups` (without `COEP`), which preserves Google Sign-In OAuth popups but disables `crossOriginIsolated` (`SharedArrayBuffer`). Drift on Flutter Web therefore **cannot** use OPFS SharedWorker VFS and must be explicitly configured for IndexedDB-backed `WasmDatabase` with Web Locks / `BroadcastChannel` multi-tab coordination.

---

## Vector 3: Code Architecture, Licensing & Configuration Craft

#### `[V3-01]` `REUSE.toml` Fails REUSE Compliance & Misattributes Third-Party Assets (`REUSE.toml:1-12`, `CREDITS.md:22-24`, `LICENSE-ASSETS:3-25`) — **HIGH (P1)**
1. **Incomplete Coverage (`reuse lint` failure):** `REUSE.toml:5,10` omits `README.md`, `CREDITS.md`, `env.example.json`, `.dockerignore`, `.gitignore`, `docs/**`, `ONE_MORE_product_spec.md`, `CONTRIBUTING.md`, and upcoming M1 Flutter scaffolding (`pubspec.yaml`, `pubspec.lock`, `web/**`, `android/**`, `ios/**`, `firebase.json`, `.github/**`).
2. **Missing `LICENSES/<SPDX-ID>.txt` & Summary-Only Deed:** REUSE v3.2/3.3 requires full canonical license texts under `LICENSES/`. `LICENSE-ASSETS:25` only contains the Creative Commons summary deed (`For the full legal code, visit...`).
3. **Third-Party OFL/CC0 Misattribution:** `CREDITS.md:23-24` declares OFL fonts and CC0 audio, while `REUSE.toml:10-12` blanket-assigns `assets/creative/**` to `aroucadi` under `CC-BY-NC-SA-4.0`. Segregate third-party assets into `assets/third_party/**` with dedicated `[[annotations]]` blocks.
4. **Copyright Holder Drift:** `REUSE.toml:6,11` uses `"aroucadi"` (no year) vs. `LICENSE-ASSETS:3` (`"Copyright (c) 2026 Alaaeddine Roucadi and ONE MORE contributors."`).

#### `[V3-02]` Single-Scalar `FIREBASE_APP_ID` Breaks Multi-Platform Builds (`env.example.json:1-8`, `README.md:52,97-105`) — **MEDIUM (P2)**
- `env.example.json:6` models a single `"FIREBASE_APP_ID": ""`, but Web, Android, and iOS each require distinct Firebase `appId`s (plus `iosBundleId` on iOS/macOS). Split into platform-scoped keys (`FIREBASE_WEB_APP_ID`, `FIREBASE_ANDROID_APP_ID`, `FIREBASE_IOS_APP_ID`) or per-target files (`env.web.json`, `env.android.json`, `env.ios.json`).

#### `[V3-03]` Positioning & Metadata Drift (`docs/notes/positioning-strategy.md:25`, `docs/audits/README.md:3-7`, `README.md:5`) — **LOW (P2)**
- `docs/notes/positioning-strategy.md:25` still states *"earned progress never drops"* without the §0.7 clarification (*"missed days never lower earned progress; undo allows correcting typos"*).
- `README.md:5` links its M1 badge to a dead `#` anchor instead of `./ONE_MORE_product_spec.md`.

---

## Vector 4: Latent Bugs & Failure Modes

#### `[V4-01]` Docker `firebase` Mode Broken by Omitted `FIREBASE_SENDER_ID` (`Dockerfile:6-10,17-22` vs. `env.example.json:7`, `README.md:104`) — **HIGH (P1)**
- `Dockerfile` declares only 5 build args and omits `ARG FIREBASE_SENDER_ID=""` and `--dart-define=FIREBASE_SENDER_ID=...`. Compiling with `--build-arg BACKEND=firebase` passes an empty `messagingSenderId` to `FirebaseOptions`, failing Firebase initialization exclusively in Docker builds. Add a Dart startup `StateError` assertion when `BACKEND == 'firebase'` and any required define is empty.

#### `[V4-02]` Docker Web Build Silently Breaks Offline-First PWA & Self-Hosting (`Dockerfile:17-22` vs. `README.md:122-123`) — **HIGH (P1)**
1. **Missing `--no-web-resources-cdn`:** Without this flag, Flutter Web fetches CanvasKit/Skwasm and fonts from `www.gstatic.com`, failing under strict CSP, offline cold launch, or air-gapped self-hosting (leaving §5.1A splash stuck) and violating `README.md:55` ("zero tracking").
2. **Missing Workbox Service Worker Stage:** `Dockerfile` omits `npx workbox-cli generateSW workbox-config.js`, shipping an image without the Workbox precache manifest documented in `README.md:123`.

#### `[V4-03]` Quick Start Fails Without Dart Pub Workspaces (`README.md:71-78`) — **MEDIUM (P2)**
- Running `flutter pub get` at repo root followed by `cd packages/domain && dart test` fails unless Dart 3.6+ Pub Workspaces (`workspace: [packages/domain]`) are configured in M1 scaffolding (otherwise update `README.md:76` to `dart pub get && dart test`).

#### `[V4-04]` Firestore Index Exemptions & `firebase.json` Wiring (`firestore.indexes.json:1-7`) — **MEDIUM (P2)**
- Exempting `days.sets` (`line 4`) and `years.d` (`line 5`) via `"indexes": []` is a sound Spark-tier protection against the 40k index-entry limit, but any future `array-contains` or nested field query on those fields will throw `FAILED_PRECONDITION`. Document this query invariant and wire `firestore.indexes.json` in `firebase.json` during M1 CI setup.

---

## Vector 5: Infrastructure, Docker & Deployment Hygiene

#### `[V5-01]` `.dockerignore` Fails to Exclude Nested Mobile Secrets & `.dart_tool` (`.dockerignore:6-7,34-44`, `Dockerfile:13,16`) — **CRITICAL (P0)**
- **Root Cause:** Bare patterns without `**/` in `.dockerignore` match **only at repo root**. `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `*.jks`, `*.keystore`, `*.pem`, `*.key`, `*.p12`, `*.pfx`, `firebase_options.dart`, and `.dart_tool/` fail to ignore nested Flutter paths (`android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, `android/key.properties`, `packages/domain/.dart_tool/`).
- **Impact:** Running `docker build` from a mobile-configured workstation leaks private signing keystores and Firebase credentials into BuildKit context/layers via `COPY . .` (`Dockerfile:16`), and copies host Windows/macOS `.dart_tool/package_config.json` URIs into the Linux container via `COPY packages/ ./packages/` (`Dockerfile:13`).

#### `[INFRA-01]` `nginx.conf` Strips Security Headers on `index.html` & Locks Users on Stale Unhashed `.js`/`.wasm` for 1 Year (`nginx.conf:7-26`) — **CRITICAL (P0)**
1. **Nginx `add_header` Inheritance Drop (`nginx.conf:7-10` vs. `17-25`):** Declaring `add_header` inside any `location` block silently **drops all `server`-level `add_header` directives**. Because `index.html` matches line 17, Nginx strips `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, and `Cross-Origin-Opener-Policy` from `index.html`.
2. **1-Year `immutable` Lock-In (`nginx.conf:22-25`):** Flutter Web emits **unhashed** entry binaries (`main.dart.js`, `main.dart.wasm`, `canvaskit.wasm`), and `README.md:123` generates a Workbox `sw.js` (not exempted on line 17). Caching all `\.(js|wasm)$` with `max-age=31536000, immutable` locks returning users onto stale binaries and bricks PWA updates for 365 days.

#### `[INFRA-02]` `.gitignore` Ignores `pubspec.lock`, Breaking `Dockerfile` & Violating §0.9 (`.gitignore:8` vs. `Dockerfile:12`) — **CRITICAL (P0)**
- `.gitignore:8` contains `*.lock`, preventing `pubspec.lock` from being committed. `Dockerfile:12` runs `COPY pubspec.yaml pubspec.lock ./`, which will immediately fail in clean CI clones and violates §0.9 (*"Pin the Flutter version and commit `pubspec.lock`"*).

#### `[V5-02]` Leaked Local Windows `file:///` URIs & Username PII (`README.md:13`, `ONE_MORE_product_spec.md` §1A) — **HIGH (P0)**
- `README.md:13` exposes `file:///C:/Users/rouca/.gemini/antigravity/brain/...` and `ONE_MORE_product_spec.md` §1A exposes `file:///d:/rouca/DVM/workPlace/one_more/docs/notes/positioning-strategy.md`. Both leak local workstation paths/username and break for all external users.

#### `[V5-03]` Docker Layer Cache Busting, Writable Webroot, Unquoted Args & Mutable Tags (`Dockerfile:2,13,18-22,24-30`) — **MEDIUM (P2)**
- `COPY packages/ ./packages/` (`line 13`) busts `flutter pub get` cache on every domain edit (copy only `packages/domain/pubspec.yaml` first).
- `COPY --from=build --chown=101:101` (`line 26`) makes static web assets writable by the runtime Nginx user (leave owned by `root:root` read-only and clear stock `50x.html`).
- Quote all `"${VAR}"` expansions in `--dart-define`, pin base images by `@sha256:` digest, and redirect `HEALTHCHECK` `wget` output to `/dev/null` with `-T 2`.

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### P0 — Immediate Blockers (Must Land Before M1 Tag / CI)

| ID | Target File(s) | Summary |
| :--- | :--- | :--- |
| **V5-01** | `.dockerignore:6-44` | Prefix all secret/keystore/plist/`.dart_tool` patterns with `**/`; exclude non-web platform dirs. |
| **INFRA-02** | `.gitignore:8` | Un-ignore `pubspec.lock` so §0.9 and `Dockerfile:12` succeed in CI. |
| **INFRA-01** | `nginx.conf:7-26` | Preserve security headers inside every `location` with `add_header`; exempt `sw.js`, `workbox-*.js`, `main.dart.(js|wasm)`, and `flutter_bootstrap.js` from `immutable` caching. |
| **V5-02** | `README.md:13`, `ONE_MORE_product_spec.md` §1A | Remove local `file:///` Windows paths and replace with relative repo links. |
| **MATH-01** | `packages/domain/` (M1) & `ONE_MORE_product_spec.md` §7 | Enforce `goalPush >= 1`, `goalPull >= 0`, upper caps, and `denom <= 0` guard in `dayDamage`. |

**Drop-in Patch 1 — `.dockerignore` (`V5-01`):**
```diff
-.dart_tool/
-build/
+**/.dart_tool/
+**/build/
+android/
+ios/
+macos/
+linux/
+windows/
+test/
 
-*.jks
-*.keystore
-*.pem
-*.key
-*.p12
-*.pfx
-key.properties
-google-services.json
-GoogleService-Info.plist
-firebase_options.dart
+**/*.jks
+**/*.keystore
+**/*.pem
+**/*.key
+**/*.p12
+**/*.pfx
+**/key.properties
+**/google-services.json
+**/GoogleService-Info.plist
+**/service-account*.json
```

**Drop-in Patch 2 — `.gitignore:8` (`INFRA-02`):**
```diff
 *.lock
+!pubspec.lock
```

**Drop-in Patch 3 — `nginx.conf:7-26` (`INFRA-01`):**
```nginx
# Never cache entrypoints, service workers, or unhashed Flutter Web entry binaries
location ~* ^/(index\.html|sw\.js|workbox-.*\.js|flutter_service_worker\.js|flutter_bootstrap\.js|main\.dart\.(js|wasm)|manifest\.json|version\.json)$ {
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Cross-Origin-Opener-Policy "same-origin-allow-popups" always;
    add_header Cache-Control "no-cache, no-store, must-revalidate" always;
    try_files $uri =404;
}

# Revalidate other unhashed JS/WASM assets; reserve immutable strictly for static media/fonts
location ~* \.(js|wasm)$ {
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Cross-Origin-Opener-Policy "same-origin-allow-popups" always;
    add_header Cache-Control "public, max-age=0, must-revalidate" always;
    try_files $uri =404;
}

location ~* \.(png|jpg|jpeg|webp|svg|ico|woff2|ttf|otf|ogg|mp3)$ {
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Cross-Origin-Opener-Policy "same-origin-allow-popups" always;
    add_header Cache-Control "public, max-age=31536000, immutable" always;
    try_files $uri =404;
}
```

**Drop-in Patch 4 — `README.md:13` & `ONE_MORE_product_spec.md` §1A (`V5-02`):**
```diff
- > 🏛️ **Architecture Blueprint:** [Executive Summary Artifact](file:///C:/Users/rouca/.gemini/antigravity/brain/9d25a904-9877-4a5c-92cf-bb6a02d85cc3/ONE_MORE_v1_spec_summary.md).
+ > 🏛️ **Architecture Blueprint:** [Product & Build Specification v1.3](./ONE_MORE_product_spec.md).
```
*(In `ONE_MORE_product_spec.md` §1A, replace `file:///d:/rouca/DVM/workPlace/one_more/docs/notes/positioning-strategy.md` with `./docs/notes/positioning-strategy.md`.)*

---

#### P1 — High Priority (Required for M1 Completion & M2/M4 Correctness)

| ID | Target File(s) | Summary |
| :--- | :--- | :--- |
| **V4-01, V4-02** | `Dockerfile:6-26` | Add `ARG FIREBASE_SENDER_ID=""`, quote `--dart-define` values, pass `--no-web-resources-cdn`, and generate Workbox SW in a dedicated Node build stage. |
| **V3-01** | `REUSE.toml`, `LICENSES/` | Add full `LICENSES/<SPDX-ID>.txt` files, cover all repo/M1 paths in `REUSE.toml`, segregate third-party OFL/CC0 assets out of `assets/creative/**`, and standardize copyright text. |
| **MATH-01/02/03** | `packages/domain/` | Implement pure-integer `isqrt`, strict `parseCivilDayIndex`, Monday `isoWeekIndex`, and clamped `computeDayDamage`. |
| **SYS-01, SYS-02** | `lib/data/` & `firestore.rules` | Persist `loggedAtEpochMs` for crash-safe 6s undo latch sweeps; use `FieldValue.arrayUnion` + Firestore monotonicity rules. |
| **SYS-03** | `web/index.html` (§5.1A) | Attach `flutter-first-frame` before `flutter_bootstrap.js`, add 350ms reduced-motion fallback & 15s failure watchdog. |
| **EVIDENCE** | `ONE_MORE_product_spec.md` §10, §13 | Run untruncated verification pass over §10.2 (`earnedCards` schema) and §13 (M1 proof commands) prior to final sign-off. |

**Drop-in Patch 5 — `Dockerfile:6-26` (`V4-01`, `V4-02`, `V5-03`):**
```diff
 ARG BACKEND=local
 ARG FIREBASE_API_KEY=""
 ARG FIREBASE_AUTH_DOMAIN=""
 ARG FIREBASE_PROJECT_ID=""
 ARG FIREBASE_APP_ID=""
+ARG FIREBASE_SENDER_ID=""
 
 COPY pubspec.yaml pubspec.lock ./
-COPY packages/ ./packages/
+COPY packages/domain/pubspec.yaml ./packages/domain/
 RUN flutter pub get
 
 COPY . .
-RUN flutter build web --release \
-  --dart-define=BACKEND=${BACKEND} \
-  --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
-  --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN} \
-  --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
-  --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}
+RUN flutter build web --release --no-web-resources-cdn \
+  --dart-define=BACKEND="${BACKEND}" \
+  --dart-define=FIREBASE_API_KEY="${FIREBASE_API_KEY}" \
+  --dart-define=FIREBASE_AUTH_DOMAIN="${FIREBASE_AUTH_DOMAIN}" \
+  --dart-define=FIREBASE_PROJECT_ID="${FIREBASE_PROJECT_ID}" \
+  --dart-define=FIREBASE_APP_ID="${FIREBASE_APP_ID}" \
+  --dart-define=FIREBASE_SENDER_ID="${FIREBASE_SENDER_ID}"
+
+# Optional Workbox stage once workbox-config.js lands in M2:
+# FROM node:22-alpine AS sw
+# WORKDIR /app
+# COPY --from=build /app/build/web ./build/web
+# COPY workbox-config.js ./
+# RUN npx --yes workbox-cli@7 generateSW workbox-config.js
 
 FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
 COPY nginx.conf /etc/nginx/conf.d/default.conf
-COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html
+RUN rm -rf /usr/share/nginx/html/*
+COPY --from=build /app/build/web /usr/share/nginx/html
 EXPOSE 8080
-HEALTHCHECK --interval=30s --timeout=3s --retries=3 CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
+HEALTHCHECK --interval=30s --timeout=3s --retries=3 CMD wget -qO /dev/null -T 2 http://127.0.0.1:8080/healthz || exit 1
```

**Drop-in Patch 6 — Pure-Dart M1 Reference Primitives (`packages/domain/`, fixes `MATH-01`, `MATH-02`, `MATH-03`):**
```dart
/// Exact integer floor(sqrt(n)) for n >= 0; zero IEEE-754 float ops.
int isqrt(int n) {
  if (n <= 0) return 0;
  int x = n;
  int y = (x + 1) ~/ 2;
  while (y < x) {
    x = y;
    y = (x + n ~/ x) ~/ 2;
  }
  return x;
}

/// Level from totalXP (>= 0) per Spec §7.2: floor(sqrt(totalXP / 50)) + 1.
int levelFromXp(int totalXp) => totalXp <= 0 ? 1 : isqrt(totalXp ~/ 50) + 1;

/// Strict YYYY-MM-DD -> UTC day index per Spec §7.1 (rejects 2026-02-31 rollover).
int? parseCivilDayIndex(String isoDate) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(isoDate);
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime.utc(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  return dt.millisecondsSinceEpoch ~/ 86400000;
}

/// Monday-aligned ISO week index (1970-01-01 was Thursday, dayIndex = 0).
int isoWeekIndex(int dayIndex) {
  final shifted = dayIndex + 3;
  return shifted >= 0 ? shifted ~/ 7 : -((-shifted + 6) ~/ 7);
}

/// Safe weekly monster daily damage per Spec §7.6 (immune to div-by-zero & negatives).
int computeDayDamage({
  required int pushReps,
  required int pullReps,
  required int goalPush,
  required int goalPull,
}) {
  final gp = goalPush.clamp(1, 1000);
  final gl = goalPull.clamp(0, 1000);
  final denom = gp + gl;
  if (denom <= 0) return 0;
  final p = pushReps.clamp(0, gp);
  final l = pullReps.clamp(0, gl);
  return (100 * (p + l)) ~/ denom;
}
```

**Drop-in Patch 7 — Hardened §5.1A Web Splash (`web/index.html`, fixes `SYS-03`):**
```html
<style>
  #manga-splash { position: fixed; inset: 0; z-index: 9999; transition: opacity 300ms ease-out; }
  #manga-splash.fade-out { opacity: 0; pointer-events: none; }
  @media (prefers-reduced-motion: reduce) {
    #manga-splash { transition: none; }
    .brush-ring { animation: none !important; }
  }
</style>
<script>
  (function () {
    var removed = false;
    function dismissSplash() {
      if (removed) return;
      removed = true;
      var el = document.getElementById('manga-splash');
      if (!el) return;
      el.classList.add('fade-out');
      var cleanup = function () { if (el.parentNode) el.parentNode.removeChild(el); };
      el.addEventListener('transitionend', cleanup, { once: true });
      window.setTimeout(cleanup, 350);
    }
    window.addEventListener('flutter-first-frame', dismissSplash, { once: true });
    window.setTimeout(function () {
      if (!removed) {
        var sub = document.querySelector('#manga-splash .ink-subtitle');
        if (sub) sub.textContent = 'Slow connection — tap to reload.';
        var el = document.getElementById('manga-splash');
        if (el) el.addEventListener('click', function () { window.location.reload(); }, { once: true });
      }
    }, 15000);
  })();
</script>
<script src="flutter_bootstrap.js" async></script>
```

---

#### P2 — Polish & Architectural Hardening (Pre-M2 / Ongoing Hygiene)

| ID | Target File(s) | Required Action |
| :--- | :--- | :--- |
| **CAT-01** | `ONE_MORE_product_spec.md` §6 | Clarify isometric hang conversion (`max(1, seconds ~/ quantum)`), add cloth grips to glossary, badge `pull_towel`. |
| **MATH-04, MATH-05** | `ONE_MORE_product_spec.md` §7.5–§7.7 | Specify deterministic `(weekIndex, earnedCards) -> activeMonsterId`, $O(1)$ gap fast-forward / date lower bound, and exact §7.7 Goal Coach window & integer delta. |
| **V3-02, V4-03, V4-04** | `env.example.json`, `README.md`, `firebase.json` | Split multi-platform Firebase `appId`s, align `packages/domain` Quick Start with Dart Pub Workspaces, and wire `firestore.indexes.json` in `firebase.json`. |
| **V3-03** | `docs/notes/positioning-strategy.md:25`, `README.md:5` | Align undo copy with §0.7 and fix dead `#` M1 badge link. |
| **V5-03** | `Dockerfile:2,24` | Pin `flutter:3.27.4` and `nginx-unprivileged:1.27.4-alpine3.21` by immutable `@sha256:` digests. |