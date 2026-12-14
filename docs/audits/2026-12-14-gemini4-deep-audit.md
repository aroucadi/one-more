> **Target Artifact Path:** `docs/audits/2026-12-14-gemini4-deep-audit.md`  
> **Audit Date:** 2026-12-14  
> **Repository:** `aroucadi/one-more`  
> **Audited Specification:** `ONE_MORE_product_spec.md` — Product and Build Specification **v1.3**  
> **Prior Audit Baselines:** `docs/audits/2026-12-12-gemini4-deep-audit.md`, `docs/audits/2026-12-13-gemini4-deep-audit.md`

---

# Deep Architectural & Engineering Audit: aroucadi/one-more

## Executive Summary & Evidence Boundary

Between the `2026-12-13` baseline audit (Specification **v1.1** — TypeScript/React/Vite/IndexedDB PWA) and `ONE_MORE_product_spec.md` **v1.3**, `aroucadi/one-more` executed a foundational architectural pivot to **Flutter + Dart + Riverpod + Drift (SQLite) + Firebase Spark**, designating Specification v1.3 as the single source of truth (`GO for M1`). This pivot resolves native iOS storage durability (eliminating iOS Safari 7-day ITP eviction via native Drift SQLite) and introduces clean hexagonal isolation (`packages/domain/` pure Dart core behind a single `TrainingStore` port, §0.3).

However, cross-vector synthesis across all 13 inspected repository artifacts exposes **four release-blocking gaps**:
1. **Context Truncation Gate on Core Spec Clauses:** Sections **§7, §10, §10.4, §10.6, and §13** of `ONE_MORE_product_spec.md` v1.3 (35,157 chars) fell beyond the ingestion token boundary after §1A. Per strict non-fabrication policy, zero unseen numeric constants or rule clauses are assumed; formal mathematical and systems proofs are provided against v1.3's verified §0–§1A commitments, and final sign-off on §7/§10/§13 remains **`BLOCKED` pending untruncated section inspection**.
2. **Severe Repository-Wide Stack Drift:** `README.md`, `CONTRIBUTING.md`, `CREDITS.md`, `.gitignore`, and `.dockerignore` still describe **Spec v1.1** (Node.js/TypeScript/React/Vite/IndexedDB PWA), directly contradicting `ONE_MORE_product_spec.md` v1.3 (Flutter/Dart/Drift/SQLite), while **zero executable application files** (`pubspec.yaml`, `package.json`, `packages/domain/`, `firestore.rules`, `Dockerfile`, `nginx.conf`) exist in the repository.
3. **Domain & Concurrency Hazards Inherent to v1.3 Commitments:** The §0.7 progress rule creates a formal state-invariant contradiction under `undo`/`delete`; §0.6's integer domain is exposed to `dart2js` 53-bit/32-bit bitwise divergence and Dart's DST `DateTime.difference().inDays` truncation bug; Firestore Spark `1-doc/day` + `1-doc/year` scaling at 1,000 seats faces write-quota exhaustion, UUID map index-bloat, and serverless seat-guard TOCTOU/read-tax traps; and Flutter Web Drift SQLite (`COOP`/`COEP`) deadlocks with Google Sign-In OAuth popups.
4. **Critical Infrastructure & Secret-Hygiene Defects:** The documented Docker build silently strips `.env` via `.dockerignore` with zero build `ARG`s (`BUG-01`), `.gitignore` permits committing `.env.development`/`.env.staging` and private keys (`BUG-02`), the runtime Nginx container executes as `root` with unpinned base images and a missing `nginx.conf` (`INFRA-01`/`INFRA-02`), and `docs/audits/README.md` suffers same-day filename collisions that silently clobber historical reports (`BUG-03`).

### Evidence Boundary & Partition Reconciliation

Both audit passes operated over complementary slices of the repository (13 unique artifacts total). Reconciling both slices confirms that `ONE_MORE_product_spec.md`, `LICENSE`, `LICENSE-ASSETS`, and both historical audits **do exist** in the repository, whereas all runtime code and deployment configs remain absent (pre-code state):

| Artifact | Verified Scope | Audit Status |
| :--- | :--- | :--- |
| `ONE_MORE_product_spec.md` (v1.3, 35,157 chars) | Header, *At a glance*, **§0 (1–9)**, **§1**, **§1A** (mid-table) | **Partially Truncated** — **§7, §10, §10.4, §10.6, §13** `PENDING UNTRUNCATED INSPECTION` |
| `README.md` (5,255 chars), `CONTRIBUTING.md`, `CREDITS.md` | Intro through Self-Hosting / Option B (`README.md:1-102`); full `CONTRIBUTING.md` & `CREDITS.md` | **Verified** — Severe v1.1 (TS/React/Vite) vs. v1.3 (Flutter/Drift) drift |
| `LICENSE` (2,399 chars), `LICENSE-ASSETS`, `CODE_OF_CONDUCT.md`, `SECURITY.md` | Complete (100%) | **Verified** — PolyForm Noncommercial 1.0.0 + CC BY-NC-SA 4.0 assets |
| `.gitignore`, `.dockerignore`, `docs/audits/README.md` | Complete (100%) | **Verified** — Secret asymmetry, Docker `.env` stripping, audit index collisions |
| `docs/audits/2026-12-12-*.md`, `2026-12-13-*.md` | Executive Summaries & matrices | **Verified Baselines** (v1.1 & Flutter trade-off history) |
| `pubspec.yaml`, `package.json`, `packages/domain/`, `firestore.rules`, `Dockerfile`, `nginx.conf`, `firebase.json` | N/A | **Confirmed Absent** (Pre-code repository state) |

---

## Executive Score Table

| Audit Dimension | 2026-12-13 Baseline (v1.1) | 2026-12-14 Score (v1.3) | Delta | Executive Verdict |
| :--- | :---: | :---: | :---: | :--- |
| **Code Craft** | 24 / 100 | **25 / 100** | `+1` | Pre-code (0 Dart/TS files, 0 manifests, 0 tests). Pure Dart `packages/domain/` + `TrainingStore` port (§0.3) is structurally superior, offset by severe v1.1→v1.3 repo drift. |
| **Mathematical Rigor** | 71 / 100 | **66 / 100** | `-5` | Pure integer commitment (§0.6) preserved, but §0.7 introduces a monotonic-latch vs. pure-fold ambiguity under undo/delete; `dart2js` 53-bit/32-bit traps & DST bugs need formal guards; §7/§13 unverified. |
| **Systems Safety** | 50 / 100 | **52 / 100** | `+2` | Native Drift SQLite eliminates iOS Safari ITP eviction, but Firestore Spark write/index ceilings, serverless seat-guard TOCTOU/read-tax, Flutter Web COOP/COEP vs. OAuth deadlock, and silent Docker `.env` stripping remain severe risks. |
| **Infrastructure & Hygiene** | 54 / 100 | **38 / 100** | `-16` | **Major regression from spec drift:** `README.md`/`CONTRIBUTING.md`/`CREDITS.md` contradict v1.3; unpinned root Nginx Dockerfile references missing `nginx.conf`; `.gitignore` leaks `.env.*`/keys; `docs/audits/README.md` clobbers reports. |
| **Overall Readiness** | **50 / 100** | **45 / 100** | **`-5`** | **NO-GO for Production / Conditional GO for M1 Scaffolding** (gated on untruncated §7/§10/§13 verification & P0 hygiene fixes). |

---

## Consolidated Findings (Vectors 1–5)

### Vector 1: Mathematical, Statistical & Domain Logic Validity

#### [MATH-01] State-Invariant Contradiction in the Progress Rule (`ONE_MORE_product_spec.md` §0.7) — **HIGH**
- **Observable Clause (§0.7):** *"Progress rule: time and missed days never lower level, stars, chapters or lifetime totals. The user's own undo or delete can lower totals. A chapter or card already unlocked stays unlocked."*
- **Formal Failure Analysis:** Let $\mathcal{E}_t$ be the active (non-deleted) set of workout events and $T(\mathcal{E}_t) \in \mathbb{Z}_{\ge 0}$ be lifetime totals (reps/XP).
  1. **Breakage of Pure Event Projection:** Latching unlocked chapters $C_t$ and cards $K_t$ across `undo`/`delete` transforms domain state from a pure fold $f(\mathcal{E}_t)$ into a history-dependent join-semilattice:
     $$C_t = C_{t-1} \cup \Phi_C\big(T(\mathcal{E}_t)\big), \qquad K_t = K_{t-1} \cup \Phi_K\big(T(\mathcal{E}_t)\big)$$
     Consequently, `TrainingStore` cannot reconstruct $C_t$ and $K_t$ by replaying the event log alone; unlocked IDs **must** be persisted as first-class G-Set CRDTs (`union` on sync) in both Drift SQLite and Firestore, or a fresh device sync will silently re-lock earned story chapters.
  2. **Under-Specified `level` and `stars` Behavior:** Sentence 1 protects `{level, stars, chapters, totals}` from missed days; Sentence 2 allows `undo`/`delete` to lower `{totals}`; Sentence 3 latches only `{chapters, cards}`.
     - If `level` is latched while `totalXp` drops below `xpForLevel(level)` (e.g., typo `200 XP` $\rightarrow$ `Level 3` $\rightarrow$ `Undo` back to `90 XP`), HUD progress computation yields a **negative fraction** $(\text{totalXp} - \text{xpForLevel}(L)) / \Delta L < 0$, risking assertion failures or frozen progress bars.
     - If `level` drops with `totalXp`, a 6-second undo of an accidental set still permanently unlocks downstream manga chapters (a **phantom unlock / spoiler bug**).
- **Required Fix:** Formally distinguish **ephemeral 6-second Undo** (transactional rollback prior to committing story unlocks) from **retroactive Delete** (totals/level/stars recomputed purely from $T(\mathcal{E}_t)$ while previously committed chapters/cards stay latched via G-Set, OR clamp HUD progress at `0` if `level` is also latched).

#### [MATH-02] Cross-Target Dart VM vs. `dart2js` Integer & Bitwise Divergence (`ONE_MORE_product_spec.md` §0.6) — **HIGH**
- **Observable Clause (§0.6 & *At a glance*):** *"One Flutter codebase: iOS, Android and web with cloud sync; desktop in local mode only."* / *"All XP, reps and day indices are integers."*
- **Cross-Compilation Hazard:** On Dart VM (iOS, Android, Desktop) and `dart2wasm`, `int` is signed 64-bit ($[-2^{63}, 2^{63}-1]$). Under `dart2js` (still required for Flutter Web browsers lacking WasmGC), Dart `int` compiles to IEEE-754 binary64:
  - Exact integer precision terminates at $\pm(2^{53} - 1) = 9.007 \times 10^{15}$ (silent rounding on nanosecond epochs or 64-bit packed IDs).
  - **All bitwise operators (`<<`, `>>`, `&`, `|`, `^`) silently truncate operands to unsigned 32-bit** (`[0, 2^32 - 1]`), corrupting any 64-bit bitfield or shifted composite key in `packages/domain/`.
  - Truncating integer division `~/` rounds toward `0` (not Euclidean floor on negative operands) and throws `UnsupportedError` on zero denominators.
- **Required Invariant:** Restrict every domain intermediate, rep total, XP sum, and `dayIndex` to strict signed 32-bit bounds ($|x| \le 2^{31} - 1$), forbid bitwise shifts $\ge 31$ bits in `packages/domain/`, and run M1 unit tests on **both** `dart test -p vm` and `dart test -p chrome` (JS compilation).

#### [MATH-03] Proof of Dart `DateTime.difference().inDays` DST Truncation Bug — **HIGH**
- **Mathematical Proof:** Consider local midnight dates across Spring-Forward DST in `America/New_York` (`2026-03-08 00:00 EST` $\rightarrow$ `2026-03-09 00:00 EDT`). Physical elapsed duration is **23 hours**. Dart's `Duration.inDays` evaluates `inMicroseconds ~/ Duration.microsecondsPerDay`:
  $$\texttt{DateTime(2026, 3, 9).difference(DateTime(2026, 3, 8)).inDays} = \left\lfloor \frac{23}{24} \right\rfloor = 0 \ne 1$$
  This collapses two consecutive civil training days into $\Delta = 0$, breaking streak increments and merging two days' XP caps—while passing 100% of naive UTC test suites.
- **Required Invariant:** `packages/domain/` must compute `dayIndex` strictly via pure-integer civil calendar arithmetic (Howard Hinnant's proleptic Gregorian bijection `daysFromCivil(y, m, d)`, provided in Vector 6) using local `(year, month, day)` integers with zero timezone or `Duration` arithmetic.

#### [MATH-04] "Two-Minute Rule" & "Never Miss Twice" State-Machine Edge Cases (`ONE_MORE_product_spec.md` §1A) — **MEDIUM**
Let $D = \{d_1 < d_2 < \dots < d_k\}$ be the sorted set of distinct civil `dayIndex` values with $\sum \text{reps}(d_i) \ge 1$, and $\delta = d_{\text{now}} - d_k$:
- **Chain Recurrence:** For consecutive active days with $\Delta_i = d_i - d_{i-1}$: $\Delta_i = 1 \Rightarrow \text{chain} + 1$; $\Delta_i = 2$ (1 missed day) $\Rightarrow \text{chain} + 1$ (must **not** add `+2` for the missed day); $\Delta_i \ge 3 \Rightarrow \text{chain} = 1$.
- **Live Flame States:** $\delta = 0 \rightarrow \texttt{lit}$; $\delta = 1 \rightarrow \texttt{ready/lit}$ (today not yet missed); $\delta = 2 \rightarrow \texttt{dimmed}$ (1-day grace window open); $\delta \ge 3 \rightarrow \texttt{extinguished}$ (earned progress preserved per §0.7).
- **Two Latent Corner Cases:**
  1. **Westward Date-Line Travel / Clock Skew ($\delta < 0$):** Training in Tokyo (`d_k`) then flying to Honolulu (`d_now = d_k - 1`) yields $\delta = -1$. Unclamped `if/else` chains fall through to `extinguished`. Must clamp $\delta_{\text{eff}} = \max(0, d_{\text{now}} - d_k)$ and compute chains over sorted deduplicated $D$.
  2. **Undo Ghost-Day Leak:** Logging 1 rep on $d_{\text{now}}$ to rescue a `dimmed` flame and immediately tapping `Undo` drops `reps(d_now)` to `0`; $d_{\text{now}}$ **must** be evicted from $D$ so a `0-rep` entry cannot permanently preserve the chain.

#### [MATH-05] Unverified Spec v1.3 §7 & §13 Clauses (`BLOCKED` — Token Truncation)
Until untruncated §7 and §13 of `ONE_MORE_product_spec.md` are ingested, the following remain **unverified M1 gates**:
- **§7 Game Rules:** Exact rep-to-XP integer formulas (zero float multipliers), daily XP cap behavior under retroactive delete/edit, level-curve monotonicity & overflow bounds, star/chapter unlock thresholds, and deterministic rounding rules.
- **§13 M1 Test Cases:** Coverage for `0`-rep rejection, `1`-rep Two-Minute Rule preservation, `1`-miss dimmed flame vs. `2`-miss reset, leap-year (`366`-day) rollover, Spring-Forward DST transition, westward IDL ($\delta < 0$), undo ghost-day eviction, and offline replay idempotency.

---

### Vector 2: Systems Concurrency, Persistence & Cloud Scaling

#### [SYS-01] Firestore Spark Quota Exhaustion, Index Bloat & Hot-Doc Contention (§10 — `1-doc/day` + `1-doc/year`) — **CRITICAL**
Under Firebase Spark's hard daily ceilings (**50,000 reads/day, 20,000 writes/day, 20,000 deletes/day, 1 GiB storage**) at **1,000 seats**:
1. **Dual-Write Quota Exhaustion:** Naive immediate dual-writes (`1-doc/day` + `1-doc/year` = 2 writes per logged set) consume `20,000 writes/day` at just **10 sets/day per active user** across 1,000 seats (dropping to **6.7 sets/day** if a profile/totals document is also updated). **Mitigation required:** Client-side coalesced/debounced sync (e.g., batching rapid sets into a single flushed write per session/window) and avoiding redundant profile writes on every set.
2. **Dynamic UUID Map-Key Index Bloat:** Storing sets inside a `1-doc/day` or `1-doc/year` document as a map keyed by dynamic UUIDs (`sets.<uuid>`) triggers **Firestore automatic single-field indexing** on every unique subfield path, multiplying stored byte footprint by **2x–4x** against the 1 GiB Spark storage cap and risking the 40,000 index-entries-per-document ceiling. **Mitigation required:** Explicit single-field index exemptions on packed map fields in `firestore.indexes.json`.
3. **1 MiB Document Ceiling & Multi-Device Lost Updates:** A `1-doc/year` document spanning 366 days plus metadata must be bounded strictly below Firestore's 1 MiB limit (compact day-keyed integer summaries rather than full set arrays). Furthermore, concurrent multi-device writes to a packed day/year document suffer **lost-update overwrites** unless written via field-level dot-notation merges (`SetOptions(merge: true)` / `update({'days.2026-12-14': ...})`) and CRDT tombstones (`deleted: true`) rather than whole-document replacement.
4. **1 Write/Sec Hot-Document Contention:** Rapid tapping of `+1` / `+5` rep buttons directly against Firestore triggers `ABORTED` / contention errors on the same day document; local Drift SQLite must act as the immediate write-ahead source of truth with debounced background sync.

#### [SYS-02] Serverless 1,000-Seat Security Rules: TOCTOU, Griefing DoS & Hidden Read Tax (§10.6 / §0.4) — **CRITICAL**
Enforcing a 1,000-seat cap in pure Firestore Security Rules without Cloud Functions (§0.4) introduces three severe hazards that must be verified once §10.6 is visible untruncated:
1. **Uncoupled-Rule Seat Bypass & Counter-Exhaustion DoS:** If `seats/{uid}` and `meta/seats` (`count`) are not symmetrically coupled inside a single Firestore transaction/batch using **`getAfter()` / `existsAfter()`** on *both* rules:
   - Attackers can create `seats/{uid}` without incrementing `meta/seats.count` (bypassing the 1,000-seat cap), OR
   - A single authenticated user can increment `meta/seats.count` from `0` to `1000` in `< 10 seconds` without creating distinct seat documents (permanent signup DoS).
   - **Rule Requirement:** `meta/seats` update must require `request.resource.data.count == resource.data.count + 1`, `request.resource.data.count <= 1000`, `!exists(/.../seats/$(request.auth.uid))`, and `existsAfter(/.../seats/$(request.auth.uid))`; symmetrically, `seats/{uid}` creation must verify `getAfter(/.../meta/seats).data.count == get(/.../meta/seats).data.count + 1` and forbid `delete` (preventing delete-and-reclaim churn) unless atomically decrementing.
2. **Hidden `+1` Read Tax Per Authorized Write:** If every user write to `days/{id}` or `years/{id}` calls `exists(/databases/$(database)/documents/seats/$(request.auth.uid))` to verify seat membership, **every write also consumes 1 billable read** against Spark's 50,000 reads/day quota (and counts toward Firestore's hard limit of 10 `get()`/`exists()` calls per rule evaluation).
3. **TOCTOU Contention Under Burst Signups:** Simultaneous signups racing on `meta/seats` require client-side `runTransaction` with exponential retry; rules alone reject colliding stale writes with `PERMISSION_DENIED` / `ABORTED`.

#### [SYS-03] Flutter Web Drift SQLite: COOP/COEP vs. Google Sign-In OAuth Popup Deadlock (§10.4) — **HIGH**
- **Mechanism:** Drift SQLite on Flutter Web (`drift_wasm` / `sqlite3.wasm`) achieves high-performance OPFS persistence via `SharedArrayBuffer`, which browsers gate behind strict cross-origin isolation headers:
  - `Cross-Origin-Opener-Policy: same-origin`
  - `Cross-Origin-Embedder-Policy: require-corp`
- **Conflict:** `COOP: same-origin` severs `window.opener` across cross-origin popups, **breaking Firebase Auth's `signInWithPopup` (Google Sign-In)** on web!
- **Fallback Hazard:** Falling back from OPFS to IndexedDB VFS avoids COOP/COEP, but re-introduces **multi-tab SQLite database corruption** unless Drift serializes access via a `SharedWorker` + Web Locks API, and fails in Safari private browsing unless gracefully handled.
- **Required Decision (for §10.4 verification):** Either (a) switch web Google Sign-In from `signInWithPopup` to `signInWithRedirect` (with Firebase Auth custom domain / reverse-proxy `/__/auth/handler` to avoid third-party cookie blocking) to safely keep OPFS, OR (b) explicitly configure Drift's `WasmDatabase` with `SharedWorker` + IndexedDB VFS fallback and `COOP: same-origin-allow-popups` while disabling OPFS on web. Native mobile/desktop builds must also explicitly enable SQLite `WAL` mode and define `schemaVersion` + `MigrationStrategy`.

---

### Vector 3: Code Architecture & Idiomatic Craft

#### [ARCH-01] Critical Technology-Stack & Specification Version Divergence — **CRITICAL**
- **Locations:** `ONE_MORE_product_spec.md` v1.3 (§0–§1A) vs. `README.md:3,5,9,30,33,35,42-43,72-78`, `CONTRIBUTING.md`, `CREDITS.md:12-17`, `.gitignore:2-16`
- **Observation:** `ONE_MORE_product_spec.md` v1.3 pivots the entire product to **Flutter + Dart + Riverpod + Drift (SQLite)** (`packages/domain/` pure Dart core + `TrainingStore` interface). Yet `README.md` (`Spec_v1.1_Review` badge at line 5), `CONTRIBUTING.md`, `CREDITS.md`, `.gitignore`, and `.dockerignore` still instruct contributors to install Node.js 20/22, run `npm ci`, write TypeScript/React/Vite/Vitest with IndexedDB, and build a Node/Nginx container.
- **Impact:** Any engineer scaffolding Milestone 1 from root repository docs will implement the wrong language, storage layer, and build pipeline.

#### [ARCH-02] Pre-Code Repository Integrity & Broken Operational References — **HIGH**
- **Locations:** `README.md:45-59, 91, 102`
- **Observation:** Zero source code or build manifests (`pubspec.yaml`, `package.json`, `packages/domain/`, `firestore.rules`) exist, yet `README.md` presents executable Quick Start commands (`npm ci`, `npm run dev`), an inline Dockerfile executing `COPY nginx.conf /etc/nginx/conf.d/default.conf` (`README.md:91`), and references to `firebase.json` (`README.md:102`)—none of which exist in the repository.

#### [ARCH-03] Unenforced Dual-License ShareAlike Boundary — **MEDIUM**
- **Locations:** `LICENSE` (PolyForm Noncommercial 1.0.0), `LICENSE-ASSETS:5` (CC BY-NC-SA 4.0), `CREDITS.md:12-21` (OFL fonts, CC0 SFX, Foley)
- **Observation:** `LICENSE-ASSETS:5` places *"manga artwork, character designs (including Ren), story panels, script texts, and audio sound effects"* under **CC BY-NC-SA 4.0** (a copyleft ShareAlike license), while code is under **PolyForm Noncommercial 1.0.0**. If "script texts" (story dialogue strings) or SVGs are authored inside Dart/TS source files (`packages/domain/` or `lib/`), ShareAlike obligations bleed into the code bundle.
- **Remediation:** Strictly isolate CC BY-NC-SA 4.0 assets under `assets/creative/` (loaded as external data bundles, never embedded as source constants) and enforce boundaries via a `REUSE.toml` SPDX manifest.

---

### Vector 4: Latent Bugs & Failure Modes

#### [BUG-01] Silent Build-Time `.env` Stripping in Docker Self-Hosting Builds — **CRITICAL**
- **Locations:** `README.md:67-93` vs. `.dockerignore:8-10`
- **Defect Mechanism:** `README.md:68-78` tells self-hosters to configure `.env` (`VITE_BACKEND=firebase`, `VITE_FIREBASE_*`) prior to running the inline Dockerfile (`README.md:83-88`). However, `.dockerignore:8-10` explicitly excludes `.env` and `.env.*` from the Docker build context, and the Dockerfile declares **zero `ARG` instructions**.
- **Failure Mode:** `docker build` exits **`0` (silent failure)** with every frontend environment variable compiled as `undefined`. The running container silently degrades to local guest mode or crashes at startup with Firebase initialization errors. *(Note: Under Flutter Web v1.3, this same class of defect occurs unless compile-time configuration is explicitly passed via `--dart-define` / `--dart-define-from-file` build args or runtime `env.json` injection.)*

#### [BUG-02] `.gitignore` vs. `.dockerignore` Secret-Leakage Asymmetry — **HIGH**
- **Locations:** `.gitignore:19-25` vs. `.dockerignore:8-10`
- **Defect Mechanism:** `.dockerignore:8-9` blocks `.env` and `.env.*`, whereas `.gitignore:19-22` only enumerates `.env`, `.env.production`, `.env.local`, and `.env.*.local`. It completely omits `.env.development`, `.env.staging`, and `.env.test` (all natively loaded by Vite), omits private key extensions (`*.key`, `*.p12`, `*.pfx`, `*.jks`), and omits Flutter/Firebase mobile signing & credential files (`google-services.json`, `GoogleService-Info.plist`, `key.properties`, `*.keystore`, `.dart_tool/`, `build/`, `*.sqlite*`).
- **Failure Mode:** Contributors creating `.env.staging` or mobile signing configs pass Git's ignore rules and commit live credentials into version history.

#### [BUG-03] Non-Idempotent Audit Index & Same-Day Report Clobbering — **MEDIUM**
- **Locations:** `docs/audits/README.md:3-6`
- **Observation:** Three distinct entries on `2026-12-13` (across `gemini-4-carbon` and `gemini-3.8-flash`) all point to the identical relative path `./2026-12-13-gemini4-deep-audit.md`.
- **Failure Mode:** Re-running audits on the same date overwrites prior reports on disk while appending duplicate index lines, leaving stale model attributions pointing to overwritten content.

#### [BUG-04] Unverified Spec v1.3 Verification Gates — **BLOCKED**
Sections **§7**, **§10**, **§10.4**, **§10.6**, and **§13** of `ONE_MORE_product_spec.md` v1.3 were truncated prior to ingestion. A dedicated follow-up pass reading lines covering §7–§13 untruncated is mandatory before M1 code freeze.

---

### Vector 5: Infrastructure, Docker & Deployment Hygiene

#### [INFRA-01] Unpinned Mutable Docker Base Images — **HIGH**
- **Locations:** `README.md:83` (`FROM node:22-alpine AS build`), `README.md:90` (`FROM nginx:alpine`)
- **Critique:** Floating tags break build reproducibility and expose deployments to unreviewed upstream OpenSSL/musl/Nginx regressions. Base images must be pinned to exact version tags + SHA-256 digests (and updated to a pinned Flutter SDK build stage for Spec v1.3 Web).

#### [INFRA-02] Root Runtime Container, Missing Healthcheck & Missing `nginx.conf` PWA Hazards — **HIGH**
- **Locations:** `README.md:90-92`
- **Critique:**
  1. `nginx:alpine` executes its master process as `root` (UID 0) to bind port 80; runtime must use `nginxinc/nginx-unprivileged` on port `8080`.
  2. Missing `EXPOSE` and `HEALTHCHECK` prevent orchestrator liveness monitoring.
  3. Missing `nginx.conf` exposes self-hosters to SPA deep-link `404`s (missing `try_files $uri $uri/ /index.html;`), permanent stale PWA lock-in (if `index.html` / service worker is cached instead of `Cache-Control: no-cache`), missing `Content-Security-Policy` / `X-Content-Type-Options: nosniff` headers, and misconfigured COOP/COEP headers for Flutter Web OAuth vs. WASM SQLite.

#### [INFRA-03] Docker Layer Cache Busting via Incomplete `.dockerignore` — **MEDIUM**
- **Locations:** `README.md:85-88`, `.dockerignore:1-12`
- **Critique:** `.dockerignore` fails to exclude `docs/`, `*.md`, `LICENSE*`, `Dockerfile*`, `docker-compose*`, `.vscode/`, `.idea/`, `.DS_Store`, `Thumbs.db`, `dist-ssr/`, `.nyc_output/`, and `*.local`. Any edit to documentation or audit reports busts the `COPY . .` layer and forces a full application rebuild.

#### [INFRA-04] Operational Hygiene Gaps in `SECURITY.md` — **LOW**
- **Locations:** `SECURITY.md:14-18`
- **Critique:** Strong 48-hour SLA and GitHub Advisory link, but lists a plaintext personal email without a PGP key/fingerprint for encrypted disclosure and omits an explicit vulnerability scope boundary (self-hosted misconfigurations vs. hosted service vs. local client-side SQLite tampering).

---

### Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

#### P0 — Release & Milestone-1 Blockers (Fix Immediately)

##### P0-1. Re-Audit Untruncated Spec v1.3 (§7, §10, §10.4, §10.6, §13) & Patch §0.7 Progress Invariant + Pure-Dart Calendar Core
- **Targets:** `ONE_MORE_product_spec.md` (§0.7, §7, §10, §13) and M1 scaffold `packages/domain/lib/src/calendar.dart`
- **Action:**
  1. Supply untruncated §7–§13 of `ONE_MORE_product_spec.md` for mathematical/rules sign-off prior to M1 freeze.
  2. Amend `ONE_MORE_product_spec.md` §0.7 to explicitly specify `level`/`stars` behavior under `undo`/`delete` and persist unlocked chapters/cards as G-Set CRDTs.
  3. Drop the following DST-immune, `dart2js`-safe civil calendar and flame-state core into M1 `packages/domain/lib/src/calendar.dart`:

```dart
// packages/domain/lib/src/calendar.dart
// Pure Dart — zero Flutter/Drift/Firebase imports.
// Safe across Dart VM, dart2wasm, and dart2js (no bitwise ops, |val| << 2^31).

/// Exact proleptic Gregorian bijection: civil (y, m, d) -> integer dayIndex (1970-01-01 == 0).
/// Immune to Spring-Forward / Fall-Back DST truncation in DateTime.difference().inDays.
int daysFromCivil(int y, int m, int d) {
  RangeError.checkValueInInterval(m, 1, 12, 'm');
  RangeError.checkValueInInterval(d, 1, 31, 'd');
  final yr = y - (m <= 2 ? 1 : 0);
  final era = (yr >= 0 ? yr : yr - 399) ~/ 400;
  final yoe = yr - era * 400;
  final doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) ~/ 5 + d - 1;
  final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
  return era * 146097 + doe - 719468;
}

enum FlameState { lit, ready, dimmed, extinguished }

/// Computes live flame status per §1A ("Two-Minute Rule" & "Never Miss Twice").
/// [activeDaysSorted] must contain only distinct dayIndex values with totalReps >= 1.
/// Clamps negative gaps (westward IDL travel / clock skew) so the flame never falsely resets.
FlameState computeFlameState(List<int> activeDaysSorted, int todayDayIndex) {
  if (activeDaysSorted.isEmpty) return FlameState.extinguished;
  final lastActiveDay = activeDaysSorted.last;
  final rawDelta = todayDayIndex - lastActiveDay;
  final delta = rawDelta < 0 ? 0 : rawDelta;

  return switch (delta) {
    0 => FlameState.lit,
    1 => FlameState.ready,
    2 => FlameState.dimmed,
    _ => FlameState.extinguished,
  };
}
```

##### P0-2. Fix Secret-Leakage Asymmetry & Add Flutter/Drift/SQLite Rules in `.gitignore`
- **Target:** `.gitignore` (lines 19–25)
- **Drop-In Diff:**

```diff
--- a/.gitignore
+++ b/.gitignore
@@ -16,10 +16,29 @@
 
 # Environment & Secrets
 .env
-.env.production
-.env.local
-.env.*.local
+.env.*
+!.env.example
 *.pem
+*.key
+*.p12
+*.pfx
+*.jks
+*.keystore
 service-account*.json
+google-services.json
+GoogleService-Info.plist
+android/key.properties
+
+# Flutter / Dart / Drift SQLite (Spec v1.3)
+.dart_tool/
+.packages
+.flutter-plugins
+.flutter-plugins-dependencies
+build/
+*.g.dart
+*.freezed.dart
+*.db
+*.sqlite
+*.sqlite3*
```

##### P0-3. Eliminate Silent `.env` Stripping (`BUG-01`), Root Nginx (`INFRA-02`), Unpinned Tags (`INFRA-01`), and Cache Busting (`INFRA-03`)
- **Targets:** `.dockerignore` (lines 1–12), new `Dockerfile`, new `nginx.conf`
- **Drop-In Diff for `.dockerignore`:**

```diff
--- a/.dockerignore
+++ b/.dockerignore
@@ -8,5 +8,23 @@
 .env
 .env.*
 !.env.example
+*.pem
+*.key
+*.p12
+*.pfx
+*.jks
+service-account*.json
+docs/
+*.md
+LICENSE*
+Dockerfile*
+docker-compose*
+.vscode/
+.idea/
+.DS_Store
+Thumbs.db
+dist-ssr/
+.nyc_output/
+*.local
+.dart_tool/
+build/
```

- **Drop-In Hardened `Dockerfile` (Flutter Web Spec v1.3 Self-Hosting Path with explicit `--dart-define` args & non-root Nginx):**

```dockerfile
# syntax=docker/dockerfile:1.7
# Pin exact digest in CI via Renovate/Dependabot (update tag+digest together)
FROM ghcr.io/cirruslabs/flutter:3.27.4 AS build
WORKDIR /app

# Explicit build-time config (prevents silent .dockerignore .env stripping)
ARG BACKEND=local
ARG FIREBASE_API_KEY=""
ARG FIREBASE_AUTH_DOMAIN=""
ARG FIREBASE_PROJECT_ID=""
ARG FIREBASE_APP_ID=""

COPY pubspec.yaml pubspec.lock ./
COPY packages/ ./packages/
RUN flutter pub get

COPY . .
RUN flutter build web --release \
    --dart-define=BACKEND=${BACKEND} \
    --dart-define=FIREBASE_API_KEY=${FIREBASE_API_KEY} \
    --dart-define=FIREBASE_AUTH_DOMAIN=${FIREBASE_AUTH_DOMAIN} \
    --dart-define=FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID} \
    --dart-define=FIREBASE_APP_ID=${FIREBASE_APP_ID}

FROM nginxinc/nginx-unprivileged:1.27.4-alpine3.21 AS runtime
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build --chown=101:101 /app/build/web /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
```

- **Drop-In Hardened `nginx.conf` (Non-root port 8080, SPA fallback, PWA-safe caching, OAuth-safe COOP header, security headers):**

```nginx
server {
    listen 8080;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    # Security headers (COOP allows Google Sign-In OAuth popups; switch to
    # same-origin + COEP require-corp ONLY if using signInWithRedirect + OPFS)
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Cross-Origin-Opener-Policy "same-origin-allow-popups" always;

    location = /healthz {
        access_log off;
        return 200 "ok\n";
        add_header Content-Type text/plain;
    }

    # Never aggressively cache entrypoints or service workers (prevents stale PWA lock-in)
    location ~* ^/(index\.html|flutter_service_worker\.js|flutter_bootstrap\.js|manifest\.json|version\.json)$ {
        add_header Cache-Control "no-cache, no-store, must-revalidate" always;
        try_files $uri =404;
    }

    # Immutable cache for hashed static assets
    location ~* \.(js|wasm|css|png|jpg|jpeg|webp|svg|woff2|otf|ttf)$ {
        add_header Cache-Control "public, max-age=31536000, immutable" always;
        try_files $uri =404;
    }

    # SPA client-side routing fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

#### P1 — Architecture, Legal & Documentation Integrity

##### P1-1. Reconcile Severe v1.1 → v1.3 Stack Drift in `README.md`, `CONTRIBUTING.md`, and `CREDITS.md`
- **Targets:** `README.md:3-93`, `CONTRIBUTING.md`, `CREDITS.md:12-17`
- **Drop-In Diff for `README.md` (header & status alignment):**

```diff
--- a/README.md
+++ b/README.md
@@ -2,10 +2,10 @@
 
-![Status](https://img.shields.io/badge/Status-Spec_v1.1_Review-blue)
+![Status](https://img.shields.io/badge/Status-Spec_v1.3_M1_Pre--Code-blue)
 ![Code License](https://img.shields.io/badge/Code_License-PolyForm_Noncommercial-orange)
 ![Asset License](https://img.shields.io/badge/Asset_License-CC_BY--NC--SA_4.0-lightgrey)
 
-> **Authoritative Specification:** [`ONE_MORE_product_spec.md`](./ONE_MORE_product_spec.md) (**v1.3** — Flutter, Dart, Riverpod, Drift SQLite, Firebase Spark).
+> **Repository State:** Pre-code (Milestone 1 scaffolding pending). All previous v1.1 React/Vite/IndexedDB instructions have been superseded by Spec v1.3.
```
- **Follow-up:** Update `CONTRIBUTING.md` (replace Node 20/22 + `npm ci` + TypeScript rules with Flutter SDK + `dart analyze` + `dart test -p vm,chrome` + `packages/domain/` purity rule) and update `CREDITS.md:12-17` to credit Flutter, Dart, Riverpod, Drift, and Firebase instead of React/Vite/Tailwind/Vitest.

##### P1-2. Fix Non-Idempotent Audit Index & Filename Collisions (`BUG-03`)
- **Target:** `docs/audits/README.md` (lines 3–6)
- **Drop-In Diff:**

```diff
--- a/docs/audits/README.md
+++ b/docs/audits/README.md
@@ -1,6 +1,8 @@
 # Architecture & Security Audits
 
+> **Naming Convention:** `YYYY-MM-DD-<model>-<short-sha>-deep-audit.md` (prevents same-day cross-model filename clobbering).
+
 - [2026-12-12 - Gemini 4 Deep Audit](./2026-12-12-gemini4-deep-audit.md) (Model: `gemini-4-carbon`)
-- [2026-12-13 - Gemini 4 Deep Audit](./2026-12-13-gemini4-deep-audit.md) (Model: `gemini-4-carbon`)
-- [2026-12-13 - Gemini 4 Deep Audit](./2026-12-13-gemini4-deep-audit.md) (Model: `gemini-3.8-flash`)
-- [2026-12-13 - Gemini 4 Deep Audit](./2026-12-13-gemini4-deep-audit.md) (Model: `gemini-3.8-flash`)
+- [2026-12-13 - Deep Audit (Note: consolidated file; prior same-day runs overwrote this path)](./2026-12-13-gemini4-deep-audit.md)
+- [2026-12-14 - Deep Architectural & Engineering Audit (Spec v1.3)](./2026-12-14-gemini4-deep-audit.md)
```

##### P1-3. Enforce PolyForm vs. CC BY-NC-SA 4.0 Dual-License Boundary (`ARCH-03`)
- **Target:** New root file `REUSE.toml` (enforces machine-readable SPDX separation so CC BY-NC-SA 4.0 "script texts" never contaminate PolyForm code packages)
- **Drop-In File:**

```toml
# REUSE.toml
version = 1

[[annotations]]
path = ["packages/**", "lib/**", "test/**", "Dockerfile", "nginx.conf", "firestore.rules"]
SPDX-FileCopyrightText = "aroucadi"
SPDX-License-Identifier = "PolyForm-Noncommercial-1.0.0"

[[annotations]]
path = ["assets/creative/**"]
SPDX-FileCopyrightText = "aroucadi"
SPDX-License-Identifier = "CC-BY-NC-SA-4.0"
```

---

#### P2 — Cloud Scaling Guardrails, Security Policy & CI Hardening

##### P2-1. Harden `SECURITY.md` Scope & Encrypted Disclosure Channel (`INFRA-04`)
- **Target:** `SECURITY.md` (lines 14–18)
- **Drop-In Diff:**

```diff
--- a/SECURITY.md
+++ b/SECURITY.md
@@ -15,4 +15,12 @@
 - **GitHub Security Advisories** (preferred): Private vulnerability reporting via the repository Security tab.
-- **Email**: `alaaeddineroucadi@gmail.com`
+- **Encrypted Email**: `alaaeddineroucadi@gmail.com` (PGP Fingerprint: `TODO_PUBLISH_PGP_KEY_FINGERPRINT`)
+
+## Scope
+- **In Scope:** `packages/domain/` integrity bugs, `firestore.rules` authorization/seat-limit bypasses, OAuth/sync data leaks, and officially hosted endpoints.
+- **Out of Scope:** Local client-side SQLite/browser storage tampering by a user on their own device, and misconfigurations in third-party self-hosted deployments.
```

##### P2-2. Pre-Wire Firestore Spark Index Exemptions (`SYS-01`) & Dual-Target Dart CI (`MATH-02`) for M1
- **Target 1:** New `firestore.indexes.json` (prevents 2x–4x Spark storage inflation from dynamic UUID map keys in packed day/year documents):

```json
{
  "indexes": [],
  "fieldOverrides": [
    {
      "collectionGroup": "days",
      "fieldPath": "sets",
      "indexes": []
    },
    {
      "collectionGroup": "years",
      "fieldPath": "days",
      "indexes": []
    }
  ]
}
```

- **Target 2:** New `.github/workflows/domain-ci.yml` (enforces pure-Dart isolation, VM + JS `dart2js` integer parity, and link-hygiene checks on every PR):

```yaml
name: Domain & Hygiene CI
on: [push, pull_request]
jobs:
  domain-tests:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: dart-lang/setup-dart@v1
        with:
          sdk: stable
      - working-directory: packages/domain
        run: |
          dart pub get
          dart analyze --fatal-infos
          dart test -p vm
          dart test -p chrome
  link-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: lycheeverse/lychee-action@v2
        with:
          args: --no-progress --offline README.md CONTRIBUTING.md docs/audits/README.md
```