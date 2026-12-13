# Deep Architectural & Engineering Audit: `aroucadi/one-more`

## Executive Summary & Audit Scorecard

An adversarial inspection of `aroucadi/one-more` (11 indexed files, anchored by `ONE_MORE_product_spec.md` v1.1) confirms that the repository remains in a **Pre-Code / Specification-Review Phase** (`0` executable TypeScript, test, container, or Firebase rule files exist). Compared to earlier specification drafts, `ONE_MORE_product_spec.md` v1.1 introduces explicit architectural guardrails—enforcing integer-only domain types (§0.6), strict separation of pure TypeScript domain logic behind `TrainingStore` (§0.3), a zero-backend-compute constraint (§0.4), and a refined **Progress & Undo Rule** (§0.7).

However, rigorous formal verification of Specification v1.1 and repository governance files surfaces **critical state-machine contradictions, serverless security traps, timezone/DST boundary hazards, and container secret-leakage vectors** that must be resolved before Milestone 1 code scaffolding begins.

| Audit Dimension | Score (0–100) | Assessment Summary |
| :--- | :---: | :--- |
| **Code Craft** | **18 / 100** | Zero source, test, or package manifest files exist (`npm ci` and `docker build` fail immediately). `README.md` (L11) now transparently flags pre-code status, and `ONE_MORE_product_spec.md` (§0.3) mandates a clean Hexagonal (`TrainingStore` port + pure `src/domain/`) boundary. |
| **Mathematical Rigor** | **68 / 100** | Spec v1.1 (§0.6) rightly mandates integer-only XP, reps, and day indices, eliminating IEEE-754 float drift. However, §0.7 introduces a **path-dependent hysteresis paradox** (undo/delete lowers totals while unlocks stay permanent), and `dayIndex` lacks a formal local-timezone + DST-safe bijection. |
| **Systems Safety** | **50 / 100** | Enforcing a hard **1,000 cloud seat cap** on Firebase Spark *without* Cloud Functions (§0.4) is vulnerable to **Denial-of-Seats griefing** and quota-bypass races unless implemented with `getAfter()` atomic cross-document Firestore rules. Multi-tab IndexedDB serialization and guest-to-cloud merge semantics remain underspecified. |
| **Infrastructure & Hygiene** | **56 / 100** | Strong `.gitignore` and `SECURITY.md`, but `README.md` (L88–98) ships a root-privileged `Dockerfile` referencing a non-existent `nginx.conf` without a `.dockerignore`—meaning `COPY . .` will bake local `.env` secrets directly into the Vite production bundle. |

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### 1.1 The Undo-Unlock Hysteresis Paradox & "Log-Unlock-Undo" Exploit (`ONE_MORE_product_spec.md` L24)
Specification v1.1 §0.7 states:
> *"Progress rule: time and missed days never lower level, stars, chapters or lifetime totals. The user's own undo or delete can lower totals. A chapter or card already unlocked stays unlocked."*

This introduces two severe mathematical defects:

1. **Typo Spoiling / Infinite Unlock Exploit:** Suppose a user accidentally types `1000` push-ups instead of `10` (or intentionally inputs `9999`), logs the set, and immediately taps **Undo** 2 seconds later. Under §0.7, lifetime totals revert to `0`, **but every story chapter and collector card unlocked by the erroneous `1000`-rep spike remains permanently unlocked**. For Persona "Lina, 22, the collector" (§2), a single fat-fingered input permanently destroys progression pacing.
2. **Ambiguity on Level & Star Reversion:** Sentence 1 groups `{level, stars, chapters, lifetime totals}` against time decay. Sentence 2 states undo/delete *"can lower totals"*, while Sentence 3 states *"A chapter or card already unlocked stays unlocked"*—leaving `level` and `stars` mathematically undefined under undo/delete:
   - If `level` and `stars` **do not** decrease on undo, a reverted typo permanently grants max rank while `lifetimeTotals` shows 10 reps (state incoherence: $\text{level}(S) \neq g(\text{XP}(S))$).
   - If `level` and `stars` **do** decrease on undo, crossing the threshold again re-triggers level-up transitions unless high-water celebration state is tracked separately.

**Formal Resolution:** Distinguish **Undo** (ephemeral grace window / mistake correction) from **Historical Delete**, or separate committed unlocks from uncommitted log buffer:
- **Pure Projection over Active Sets + Committed Unlocks:** Let $E_{\text{active}}$ be non-deleted sets. Recompute `lifetimeReps`, `totalXp`, `level`, and `stars` purely from $E_{\text{active}}$.
- **Mistake-Safe Unlock Latching:** Only latch `unlockedIds` permanently once a set survives past the immediate undo toast window (e.g., $\Delta t > 10\text{s}$ or explicit chapter view), OR impose a physiological per-set sanity bound ($1 \le \text{reps} \le R_{\max}$, e.g., $R_{\max} = 200$ push-ups / $100$ pull-ups per single set) so single-tap typos cannot cascade across multi-chapter thresholds.

### 1.2 Non-Associativity of Per-Set XP Storage Under Daily Caps (`ONE_MORE_product_spec.md` L23, L56)
Section 0.6 requires integer XP, and Section 3 mandates: *"XP is capped daily"*.
If an engineer stores `earnedXp` as an immutable field on each `WorkoutSet` at write time:
- Suppose the daily cap is $C = 100\text{ XP}$.
- Set $e_1$ at 09:00 earns $100\text{ XP}$ (hitting the cap).
- Set $e_2$ at 18:00 earns $0\text{ XP}$ (capped).
- If the user deletes $e_1$, naive subtraction yields $100 - 100 = 0\text{ XP}$ for the day, even though $e_2$ remains valid and should now yield up to $100\text{ XP}$!

**Mathematical Invariant:** XP must **never** be persisted as a mutable scalar or static per-set delta. Total XP must be a pure function partitioned by integer `dayIndex` $d$:
$$\text{XP}_{\text{total}}(E_{\text{active}}) = \sum_{d \in D(E_{\text{active}})} \min\!\left(C_{\text{daily}},\; B_{\text{showUp}} + \sum_{e \in E_{d}} w(\text{exercise}(e), \text{reps}(e))\right)$$
where $B_{\text{showUp}} \in \mathbb{Z}_{\ge 0}$ rewards the 1-rep "showing up" rule (§3) and $w(\cdot) \in \mathbb{Z}_{\ge 1}$. Because addition over integers is commutative and associative within each day bucket $E_d$, out-of-order multi-device sync and arbitrary deletions always converge to the exact same integer XP without NaN, float drift, or ordering bias.

### 1.3 Integer `dayIndex` vs. Timezone Travel & DST Boundaries (`ONE_MORE_product_spec.md` L23)
Section 0.6 mandates: *"All XP, reps and day indices are integers."*
- **Failure Mode A (UTC Epoch Division):** Defining `dayIndex = Math.floor(Date.now() / 86_400_000)` anchors day rollovers to `00:00:00 UTC`. A user in New York (`UTC-5`) logging at 6:30 PM (`18:30 EST`) and again at 7:30 PM (`19:30 EST` = `00:30 UTC` next day) has two sets in the same evening split across two consecutive `dayIndex` values—corrupting both the daily XP cap and the "Never Miss Twice" chain.
- **Failure Mode B (Dynamic Local Offset on Historical Timestamps):** Computing `dayIndex` at read time using the browser's *current* timezone offset causes historical workouts to shift across midnight boundaries whenever the user travels across timezones or crosses Daylight Saving Time (23-hour spring-forward / 25-hour fall-back days).

**Exact Bijection Formula:** At write time, extract the user's **local civil calendar date** `(year, month, day)` via `Intl.DateTimeFormat` / local `Date` getters, and map `(Y, M, D)` to an integer **Rata Die / Epoch Civil Day Index** using pure UTC calendar math:
$$d(Y, M, D) = \frac{\text{Date.UTC}(Y, M - 1, D)}{86\,400\,000} \in \mathbb{Z}$$
Because `Date.UTC(Y, M - 1, D)` ignores local DST transitions and always produces an exact integer multiple of $86\,400\,000\text{ ms}$, $d(Y, M, D)$ is guaranteed to be an exact integer where consecutive local calendar days differ by strictly $+1$, forever immune to future timezone travel.

### 1.4 Formalizing the "Never Miss Twice" Flame Automaton (`ONE_MORE_product_spec.md` L54)
Let $D = \{d_1 < d_2 < \dots < d_k\}$ be the sorted distinct integer `dayIndex` values with $\ge 1$ active rep, and let $d_{\text{today}}$ be today's local `dayIndex`:
- **Consecutive Gap ($\Delta_i = d_i - d_{i-1}$):**
  - If $\Delta_i = 1$: chain increments by $+1$ (`LIT`).
  - If $\Delta_i = 2$ (1 missed day—"Once is rain", §4): chain survives without reset! (Specify explicitly whether a bridged miss increments chain length by $+1$ for active training days only—recommended—rather than counting the missed day).
  - If $\Delta_i \ge 3$ (2+ consecutive missed days): chain resets to $1$ at $d_i$.
- **Live Display State at $d_{\text{today}}$:**
  - $d_{\text{today}} - d_k \le 0$: `LIT` (trained today; handles minor negative clock skew gracefully via $\le 0$).
  - $d_{\text{today}} - d_k = 1$: `LIT_PENDING` (trained yesterday; today still open).
  - $d_{\text{today}} - d_k = 2$: `DIMMED` (missed yesterday; **1 rep today saves the chain**).
  - $d_{\text{today}} - d_k \ge 3$: `RESET` (2+ days missed; active chain $= 0$).

---

## Vector 2: Systems Rigor & Concurrency

*(Note: No Rust, C, Go, or PyO3 native modules exist in the repository; systems analysis targets browser storage concurrency, Service Worker lifecycle, and serverless Firestore distributed consistency.)*

### 2.1 Serverless 1,000-Seat Cap Race & Denial-of-Seats Attack (`ONE_MORE_product_spec.md` L10, L21)
The spec mandates **Firebase Spark (free) plan**, a **1,000 cloud seat limit**, and **zero Cloud Functions / Cloud Run** (§0.4).
In client-only Firestore, Security Rules **cannot query collection counts**. A naive client-side seat check (`getDoc('/meta/capacity')` $\rightarrow$ `if (count < 1000)` $\rightarrow$ `setDoc('/users/' + uid)` + `updateDoc('/meta/capacity', { count: increment(1) })`) fails catastrophically under adversarial clients:
1. **Seat Exhaustion Griefing (DoS):** If `/meta/capacity` simply checks `request.auth != null && request.resource.data.count == resource.data.count + 1`, a single malicious user can sign in once and execute 1,000 `updateDoc` calls in 5 seconds, locking out all legitimate users without creating 1,000 accounts.
2. **Quota Bypass:** Conversely, if `/users/{uid}` creation does not verify that `/meta/capacity` was atomically incremented in the same batch, an attacker can script 50,000 Firebase Auth accounts and write directly to `/users/{uid}`, bypassing the 1,000-seat cap and exhausting the Spark plan's 20,000 daily writes / 1 GiB storage limit.

**Zero-Cloud-Function Atomic Enforcement:** Firestore Security Rules support `getAfter()`. Seat allocation must require a single `writeBatch` that creates `/users/{uid}` **and** increments `/meta/capacity` simultaneously:
- `/users/{uid}` `allow create` verifies `!exists(/users/{uid})` AND `getAfter(/meta/capacity).data.count == get(/meta/capacity).data.count + 1` AND `getAfter(/meta/capacity).data.count <= 1000`.
- `/meta/capacity` `allow update` requires the caller to pass `lastClaimedUid == request.auth.uid`, verifying `!exists(/users/$(request.auth.uid))` (before) AND `existsAfter(/users/$(request.auth.uid))` (after).
This cryptographically binds 1 seat increment $\iff$ 1 new UID enrollment with zero server code.

### 2.2 Multi-Tab IndexedDB Read-Modify-Write Contention
As an installable PWA, users frequently keep an older tab open while launching the homescreen shortcut.
- If `LocalTrainingStore` caches state in React memory and writes serialized snapshots back to IndexedDB or `localStorage`, logging a set in Tab A followed by viewing/undoing in Tab B causes a **Lost Update (TOCTOU)** overwrite.
- **Mitigation:** Store normalized append-only/tombstoned set records in an IndexedDB object store (`sets`, keyPath `id`), execute mutations exclusively inside atomic `readwrite` IndexedDB transactions, and broadcast a lightweight invalidation signal over `BroadcastChannel('one-more-store')` so sibling tabs re-project state immediately.

### 2.3 Guest-to-Cloud Sign-In Split-Brain (`ONE_MORE_product_spec.md` L9)
Users begin in `local` mode with no account and later optionally sign in with Google for cloud sync.
- **Failure Mode:** User logs 14 days locally on Device A, logs 3 days locally on Device B, then signs into the same Google account on both. If sign-in performs a naive `overwriteCloudWithLocal` or `overwriteLocalWithCloud`, either 14 days or 3 days of workouts are silently destroyed.
- **Mitigation:** On Google sign-in, perform a **set-union merge by deterministic `setId` (UUIDv4/UUIDv7)** where tombstones (`deletedAt !== null`) win over live copies of the *same* `setId` (2P-Set CRDT: $E_{\text{merged}} = (A_{\text{local}} \cup A_{\text{cloud}}) \setminus (R_{\text{local}} \cup R_{\text{cloud}})$).

---

## Vector 3: Code Architecture & Idiomatic Craft

### 3.1 Specification-Implementation Gap & Governance Drift
1. **Broken Developer Onboarding (`README.md` L47–61, `CONTRIBUTING.md` L19–32):** Although `README.md` L11 notes pre-code status, both `README.md` and `CONTRIBUTING.md` instruct contributors to run `npm ci`, `npm run dev`, and `npm test` without a minimal workspace skeleton (`package.json`), causing immediate CLI errors.
2. **Future-Dated Audit Artifact (`docs/audits/README.md` L3, `docs/audits/2026-12-12-gemini4-deep-audit.md`):** The repository indexes an audit dated `2026-12-12` (a future calendar date relative to early/mid-2026) targeting an older spec version without noting supersession by v1.1 in `docs/audits/README.md`.
3. **Dual-License Boundary Friction (`LICENSE` vs. `LICENSE-ASSETS`):** Code is licensed under **PolyForm Noncommercial 1.0.0** (`LICENSE`), while creative assets are under **CC BY-NC-SA 4.0** (`LICENSE-ASSETS`). If manga panels, character sprites, or sound triggers are embedded inline as `.tsx` React components or base64 TypeScript constants inside `src/`, CC BY-NC-SA's *ShareAlike* copyleft clause collides legally with PolyForm Noncommercial. All CC BY-NC-SA assets must stay strictly isolated under `public/assets/` or `assets/` loaded as data/media files, never compiled as inline TypeScript source code.

### 3.2 `TrainingStore` Port Design (`ONE_MORE_product_spec.md` L20)
Rule 0.3 mandates: *"All storage goes through `TrainingStore`. `src/domain/` is pure TypeScript: no React, DOM, IndexedDB or Firebase."*
To keep `src/domain/` 100% pure and testable under Vitest in milliseconds:
- `src/domain/` must never call `new Date()` or `crypto.randomUUID()` internally; `dayIndex`, `timestampMs`, and `id` must be passed in as explicit value parameters.
- `TrainingStore` should expose event-oriented primitives (`appendSet`, `tombstoneSet`, `commitUnlocks`, `getSnapshot`, `subscribe`) rather than leaking Firestore `DocumentReference` or IndexedDB cursor types.

---

## Vector 4: Latent Bugs & Failure Modes

| ID | Failure Mode | Trigger Condition | Impact |
| :--- | :--- | :--- | :--- |
| **LB-01** | **Safari / iOS Storage Eviction** | iOS Safari evicts non-persistent IndexedDB storage after 7 days of browser-tab inactivity if the PWA is not installed to the Home Screen or `navigator.storage.persist()` is never requested. | Complete silent data loss for `local`-mode users returning after an illness or vacation. |
| **LB-02** | **Spark Read-Quota Amplification** | Fetching an unbounded `/users/{uid}/sets` subcollection on every app open (`365 days × 5 sets = 1,825 reads` per cold start if uncached). Across 1,000 users, just 28 cold opens exhausts Firebase Spark's **50,000 daily document reads**. | Hard `resource-exhausted` errors locking out all cloud users until midnight Pacific Time. |
| **LB-03** | **Negative / Float / Overflow Rep Injection** | Untrusted JSON import, DevTools mutation, or Firestore REST API write injecting `reps: -50`, `reps: 1.5`, `reps: NaN`, or `reps: Number.MAX_SAFE_INTEGER`. | Corrupts lifetime totals, produces `NaN` XP bars, or permanently unlocks all chapters. |
| **LB-04** | **Clock-Skew Future Set Lockout** | User device clock is accidentally set 1 year ahead (`2027`), logs 1 set, then NTP fixes clock back to `2026`. | $d_{\text{today}} < d_k$, causing naive streak calculators expecting $d_{\text{today}} \ge d_k$ to throw or compute negative gap $\Delta < 0$ (resetting flame). |
| **LB-05** | **PWA Stale Asset White-Screen** | Deploying a new Vite build removes old hashed JS chunks while an active Service Worker serves cached `index.html` referencing purged chunks (or vice versa). | Unhandled chunk load error / blank screen when launching offline on a rooftop. |

**Critical Fix for LB-02 (Spark Read Amplification):** Enable Firebase IndexedDB local persistence (`persistentLocalCache({ tabManager: persistentMultipleTabManager() })`) AND sync using incremental `updatedAt > lastSyncCursor` queries (or compact monthly/yearly set bundles), reducing steady-state daily reads per active user from $\mathcal{O}(N_{\text{lifetime}})$ to $\mathcal{O}(1)$.

---

## Vector 5: Infrastructure, Docker & Deployment Hygiene

### 5.1 Missing `.dockerignore` + Build-Layer Secret Leakage (`README.md` L88–98)
Lines 88–94 of `README.md` specify:
```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build
```
Because **no `.dockerignore` exists in the repository** (Docker ignores `.gitignore`!), running `docker build` in a developer directory containing `.env` or `.env.local`:
1. Copies `.env` (and any local `node_modules/`, `.git/` history, and `.firebase/` caches) into the build container via `COPY . .`.
2. Causes `RUN npm run build` (Vite) to automatically read `.env.local` / `.env` and inline `VITE_*` credentials or unintended secrets directly into `/usr/share/nginx/html/assets/*.js`.

### 5.2 Root Container Execution, Missing `nginx.conf`, & Unpinned Base Tags (`README.md` L88–98)
1. **Unprivileged Runtime Violation:** `FROM nginx:alpine` runs master processes as `UID 0 (root)` and binds privileged port `80`. Production containers should use `nginxinc/nginx-unprivileged:1.27-alpine` running as `UID 101` on port `8080`.
2. **Broken Build Context:** `COPY nginx.conf /etc/nginx/conf.d/default.conf` fails because `nginx.conf` does not exist in the repo, nor are SPA fallback routing (`try_files $uri $uri/ /index.html;`) or immutable Service Worker cache headers (`Cache-Control: no-cache` on `sw.js` and `index.html`) defined.
3. **Mutable Image Tags:** `node:22-alpine` and `nginx:alpine` are floating tags vulnerable to upstream breaking changes and supply-chain drift.

---

## Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

### P0 — Critical Blockers (Fix Prior to / During Milestone 1)

#### P0-1: Resolve Undo-Unlock Hysteresis & Define Formal `dayIndex` Math in `ONE_MORE_product_spec.md`
- **Target:** `ONE_MORE_product_spec.md` (Lines 23–25)
- **Remediation:** Eliminate the typo-unlock exploit by enforcing per-set integer bounds ($1 \le \text{reps} \le 500$), deferring permanent chapter/card unlock latching until outside the ephemeral Undo toast window (or upon explicit chapter view), clarifying `level`/`stars` derivation from active sets, and specifying the exact DST-safe civil `dayIndex` formula.

```diff
--- a/ONE_MORE_product_spec.md
+++ b/ONE_MORE_product_spec.md
@@ -20,8 +20,10 @@
 3. All storage goes through `TrainingStore`. `src/domain/` is pure TypeScript: no React, DOM, IndexedDB or Firebase.
 4. No Cloud Functions, Cloud Run, Cloud Storage, phone auth or paid APIs.
 5. Offline first: logging, undo and viewing work with no network.
-6. All XP, reps and day indices are integers.
-7. **Progress rule:** time and missed days never lower level, stars, chapters or lifetime totals. The user's own undo or delete can lower totals. A chapter or card already unlocked stays unlocked.
+6. All XP, reps (`1 <= reps <= 500` per set) and day indices are safe integers. Compute `dayIndex` at log time from the user's local calendar date `(Y, M, D)` via `Date.UTC(Y, M - 1, D) / 86_400_000` so DST and future timezone changes never shift historical days.
+7. **Progress rule:** time and missed days never lower level, stars, chapters or lifetime totals. XP, level, stars and lifetime totals are pure projections over non-deleted sets (partitioned by `dayIndex` for daily XP caps), so undo or delete recalculates them cleanly. Chapters and cards latch permanently once committed (after the 10-second undo grace window expires or when opened), preventing accidental single-set typos from spoiling all unlocks.
 8. Visual first: no screen needs a paragraph to be understood.
 9. Use current stable versions of dependencies and pin them in the lockfile.
```

#### P0-2: Add `.dockerignore` and Harden Multi-Stage Non-Root `Dockerfile` + `nginx.conf` in `README.md`
- **Target:** `.dockerignore` (new file) and `README.md` (Lines 87–99)
- **Drop-in `.dockerignore`:**
```dockerignore
.git
.github
node_modules
dist
coverage
.firebase
*.log
.env
.env.*
!.env.example
*.pem
service-account*.json
docs/audits
```
- **Diff for `README.md`:**
```diff
--- a/README.md
+++ b/README.md
@@ -86,15 +86,19 @@ VITE_FIREBASE_APP_ID=
 ### Option A: Docker (Self-Hosted VPS / Nginx)
 ```dockerfile
-FROM node:22-alpine AS build
+FROM node:22.14-alpine AS build
 WORKDIR /app
 COPY package*.json ./
 RUN npm ci
 COPY . .
+ARG VITE_BACKEND=local
+ENV VITE_BACKEND=${VITE_BACKEND}
 RUN npm run build
 
-FROM nginx:alpine
+FROM nginxinc/nginx-unprivileged:1.27-alpine
 COPY nginx.conf /etc/nginx/conf.d/default.conf
 COPY --from=build /app/dist /usr/share/nginx/html
+USER 101
+EXPOSE 8080
 ```
```

#### P0-3: Implement Atomic Zero-Function 1,000-Seat Guard in `firestore.rules` (Milestone 4 Gate)
- **Target:** `firestore.rules` (new file required before enabling `VITE_BACKEND=firebase`)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() {
      return request.auth != null;
    }

    function isValidInt(val, min, max) {
      return val is int && val >= min && val <= max;
    }

    // Global atomic seat counter: 1 increment strictly paired with 1 new user doc
    match /meta/capacity {
      allow read: if isSignedIn();
      allow create: if isSignedIn()
        && request.resource.data.keys().hasOnly(['count', 'lastUid'])
        && request.resource.data.count == 1
        && request.resource.data.lastUid == request.auth.uid
        && !exists(/databases/$(database)/documents/users/$(request.auth.uid))
        && existsAfter(/databases/$(database)/documents/users/$(request.auth.uid));

      allow update: if isSignedIn()
        && request.resource.data.keys().hasOnly(['count', 'lastUid'])
        && request.resource.data.count == resource.data.count + 1
        && request.resource.data.count <= 1000
        && request.resource.data.lastUid == request.auth.uid
        && !exists(/databases/$(database)/documents/users/$(request.auth.uid))
        && existsAfter(/databases/$(database)/documents/users/$(request.auth.uid));
    }

    match /users/{uid} {
      allow read: if isSignedIn() && request.auth.uid == uid;
      allow create: if isSignedIn()
        && request.auth.uid == uid
        && getAfter(/databases/$(database)/documents/meta/capacity).data.lastUid == uid
        && getAfter(/databases/$(database)/documents/meta/capacity).data.count <= 1000;
      allow update: if isSignedIn() && request.auth.uid == uid;

      match /sets/{setId} {
        allow read: if isSignedIn() && request.auth.uid == uid;
        allow create, update: if isSignedIn()
          && request.auth.uid == uid
          && request.resource.data.keys().hasOnly([
            'id', 'exercise', 'variant', 'reps', 'dayIndex', 'createdAtMs', 'updatedAtMs', 'deletedAtMs'
          ])
          && isValidInt(request.resource.data.reps, 1, 500)
          && isValidInt(request.resource.data.dayIndex, 18000, 100000)
          && isValidInt(request.resource.data.updatedAtMs, 0, 4102444800000);
      }
    }
  }
}
```

---

### P1 — High-Priority Architectural Safeguards (Milestones 1–2)

#### P1-1: Reference Pure Domain Engine (`src/domain/progression.ts`)
- **Target:** `src/domain/progression.ts` (Milestone 1 blueprint)
- **Guarantees:** Pure integer math, zero DOM/storage imports, DST-immune `dayIndex`, daily XP capinvariant under arbitrary set deletion, and clock-skew-safe flame evaluation.
```typescript
export type ExerciseType = 'pushup' | 'pullup';
export type FlameState = 'RESET' | 'DIMMED' | 'LIT_PENDING' | 'LIT';

export interface WorkoutSet {
  readonly id: string;
  readonly exercise: ExerciseType;
  readonly reps: number;        // Safe integer: 1..500
  readonly dayIndex: number;    // Safe integer: local civil day index
  readonly createdAtMs: number;
  readonly deletedAtMs: number | null;
}

export function toCivilDayIndex(year: number, month1Based: number, day: number): number {
  const utcMs = Date.UTC(year, month1Based - 1, day);
  const idx = utcMs / 86_400_000;
  if (!Number.isSafeInteger(idx)) {
    throw new RangeError(`Invalid civil date: ${year}-${month1Based}-${day}`);
  }
  return idx;
}

export function evaluateFlame(
  activeSets: readonly WorkoutSet[],
  todayDayIndex: number
): { readonly state: FlameState; readonly chainDays: number } {
  const uniqueDays = Array.from(
    new Set(activeSets.filter((s) => s.deletedAtMs === null && s.reps >= 1).map((s) => s.dayIndex))
  ).sort((a, b) => a - b);

  if (uniqueDays.length === 0) {
    return { state: 'RESET', chainDays: 0 };
  }

  let chain = 1;
  for (let i = 1; i < uniqueDays.length; i++) {
    const gap = uniqueDays[i]! - uniqueDays[i - 1]!;
    if (gap === 1 || gap === 2) {
      chain += 1; // "Never miss twice": 1 missed day (gap === 2) preserves active chain
    } else if (gap >= 3) {
      chain = 1;
    }
  }

  const lastDay = uniqueDays[uniqueDays.length - 1]!;
  const daysSinceLast = todayDayIndex - lastDay;

  if (daysSinceLast <= 0) return { state: 'LIT', chainDays: chain };
  if (daysSinceLast === 1) return { state: 'LIT_PENDING', chainDays: chain };
  if (daysSinceLast === 2) return { state: 'DIMMED', chainDays: chain };
  return { state: 'RESET', chainDays: 0 };
}
```

#### P1-2: Request Persistent Storage & SPA Cache-Control Headers
- **Target:** `nginx.conf` (new file) & `src/storage/localStore.ts` (Milestone 2)
- Call `if (navigator.storage?.persist) { await navigator.storage.persist(); }` upon the user's first logged set to prevent iOS/Safari 7-day IndexedDB eviction.
- Serve `index.html`, `manifest.webmanifest`, and `sw.js` with `Cache-Control: no-cache, no-store, must-revalidate` while serving `/assets/*` with `Cache-Control: public, max-age=31536000, immutable`.

---

### P2 — Governance & Repository Hygiene

#### P2-1: Enforce Code/Asset License Physical Separation (`CONTRIBUTING.md` & Directory Layout)
- **Target:** `CONTRIBUTING.md` (Lines 6–9)
- Add an explicit rule prohibiting CC BY-NC-SA 4.0 artwork/dialogue from being inlined as `.ts`/`.tsx` source modules; enforce loading creative assets strictly from `public/assets/` or JSON data packs so PolyForm Noncommercial 1.0.0 code remains cleanly separable from CC BY-NC-SA 4.0 media.

#### P2-2: Correct Historical Audit Metadata (`docs/audits/README.md`)
- **Target:** `docs/audits/README.md` (Line 3)
- Annotate `2026-12-12-gemini4-deep-audit.md` as a historical pre-v1.1 audit and correct the anomalous `2026-12-12` date label so contributors do not confuse v1.0 findings with the authoritative `ONE_MORE_product_spec.md` v1.1 source of truth.