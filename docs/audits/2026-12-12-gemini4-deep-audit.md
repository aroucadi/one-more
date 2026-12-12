# Deep Architectural & Engineering Audit: `aroucadi/one-more`

## Executive Summary & Audit Scorecard

An exhaustive inspection of the `aroucadi/one-more` repository reveals a **Specification-Only ("Pre-Code") Repository State**. While `README.md`, `CONTRIBUTING.md`, and `CREDITS.md` document an operational React + TypeScript + Vite + Tailwind + Vitest + Firebase/IndexedDB Progressive Web App (complete with `npm ci`, `npm run dev`, `npm test`, and Docker build instructions), the repository manifest contains **9 governance and specification files** and **0 source, configuration, or build files** (`package.json`, `tsconfig.json`, `src/`, `Dockerfile`, `nginx.conf`, and `firestore.rules` are completely absent).

Consequently, this audit evaluates both:
1. **The Existing Specification & Documentation Artifacts** (identifying documentation-reality drift, container security flaws in `README.md`, and mathematical/distributed-systems ambiguities in `ONE_MORE_product_spec.md`).
2. **The Spec-Driven Development (SDD) & Test-Driven Development (TDD) Architectural Blueprint** required to materialize `ONE MORE` v1 without introducing concurrency bugs, timezone streak corruption, or Firebase Spark-plan quota exhaustion.

| Audit Dimension | Score (0–100) | Assessment Summary |
| :--- | :---: | :--- |
| **Code Craft** | **15 / 100** | Zero executable TypeScript, React, or test files exist in the repository (`npm ci` fails immediately). Strong architectural intent in `ONE_MORE_product_spec.md` (ports-and-adapters Store interface, pure TS domain core). |
| **Mathematical Rigor** | **62 / 100** | Sound conceptual habit mechanics (daily XP caps, monotonic level/star invariants, "never miss twice" chain state machine), but lacks formal calendar-day timezone boundary definitions, integer vs. IEEE-754 float invariants, and idempotent event-log aggregation formulas. |
| **Systems Safety** | **48 / 100** | Offline-first dual-mode (`local` IndexedDB / `firebase` Spark) constraint is well-scoped, yet omits multi-tab IndexedDB write serialization, clock-skew tampering guards, and serverless Firestore seat-cap enforcement mechanics without Cloud Functions. |
| **Infrastructure & Hygiene** | **55 / 100** | Clean `.gitignore`, dual licensing (`PolyForm Noncommercial 1.0.0` + `CC BY-NC-SA 4.0`), and `SECURITY.md`. However, the `README.md` Docker snippet runs Nginx as `root`, references a non-existent `nginx.conf`, and omits `.dockerignore` (risking `.env` leakage into build layers). |

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### 1.1 Compounding & Progression Invariants
- **Monotonicity Invariant (`ONE_MORE_product_spec.md` §3):** *"Level, stars, story and lifetime totals never go down."*
  - **Vulnerability in Naive State Mutation:** If levels, lifetime totals, or unlocked chapters are stored as mutable counters incremented during set logging, offline multi-device sync conflicts or duplicate retries will either double-count XP or overwrite higher totals with stale snapshots (violating monotonicity).
  - **Mathematical Fix (CRDT / Event-Sourced Projection):** State must be derived deterministically as a pure fold over an append-only, deduplicated set of `WorkoutSet` records keyed by UUIDv7/UUIDv4:
    $$S_t = f\left(\bigcup_{i=1}^{n} \{e_i\}\right)$$
    Because set union $\cup$ is commutative, associative, and idempotent (a Grow-Only Set / G-Set CRDT), lifetime reps, earned stars, and story unlocks become strictly monotonic under arbitrary offline-to-online merge orders.

### 1.2 Daily XP Cap & IEEE-754 Float Precision Loss
- **Float Drift Risk:** `README.md` highlights compounding math ($1.01^{365} \approx 37.78343433288728$). If XP multipliers, partial set bonuses, or rest-day modifiers use floating-point arithmetic (e.g., `xp += reps * 1.15`), IEEE-754 binary floating-point representation (`0.1 + 0.2 === 0.30000000000000004`) will cause threshold boundary failures (e.g., `99.99999999999999 < 100` failing to trigger a level-up).
- **Domain Rule Enforcement:** All XP, rep counts, daily XP caps ($C_{\text{day}}$), and level thresholds must operate strictly in **safe integers** (`Number.isSafeInteger`, scaled by $100\times$ as basis points if fractional multipliers exist, rounded via deterministic `Math.floor`).
- **Daily Cap Formula:** For calendar day $d$, given sets $E_d = \{e_1, \dots, e_k\}$, raw rep XP is clamped strictly before adding fixed daily check-in bonuses:
  $$\text{XP}_{\text{reps}}(d) = \min\left(C_{\text{day}}, \sum_{e \in E_d} \text{ reps}(e) \cdot w_{\text{exercise}}(e)\right)$$
  Guard against negative/zero/NaN inputs: reject any set where `!Number.isInteger(reps) || reps < 1 || reps > MAX_SINGLE_SET_REPS`.

### 1.3 "Never Miss Twice" Temporal State Machine & Timezone Edge Cases
- **The Midnight / DST / Travel Failure Mode:** `ONE_MORE_product_spec.md` §3 specifies:
  - 1 rep counts as showing up.
  - Rest days are planned and keep the chain alive.
  - One missed day dims the flame (`DIMMED`); two missed days in a row resets the active chain (`RESET` to `0`).
- **Critical Edge Case:** Using UTC timestamps (`new Date().toISOString().slice(0, 10)`) causes a user training at 11:30 PM local time and 12:30 AM local time (or a user in UTC-8 training at 5:00 PM vs. 3:00 PM) to experience phantom missed days or duplicate same-day buckets. Conversely, storing raw epoch milliseconds without anchoring to the user's **local civil calendar date** (`YYYY-MM-DD` in IANA timezone at log time) breaks streak continuity across Daylight Saving Time (23-hour and 25-hour days).
- **Formal State Transition ($\delta$):** Define calendar day index $t \in \mathbb{Z}$ using Julian Day Number or UTC-normalized civil date `Date.UTC(year, month - 1, day) / 86_400_000` (immune to local DST hour shifts). For each consecutive day $t$:
  - Let $\text{active}(t) \in \{\text{TRAINED}, \text{PLANNED\_REST}, \text{MISSED}\}$.
  - State tuple $(c_t, m_t)$ where $c_t \in \mathbb{N}_0$ is chain length and $m_t \in \{0, 1\}$ is consecutive misses:
    $$(c_t, m_t) = \begin{cases} (c_{t-1} + 1, 0) & \text{if } \text{active}(t) = \text{TRAINED} \\ (c_{t-1}, m_{t-1}) & \text{if } \text{active}(t) = \text{PLANNED\_REST} \\ (c_{t-1}, 1) & \text{if } \text{active}(t) = \text{MISSED} \land m_{t-1} = 0 \land c_{t-1} > 0 \quad (\text{Flame Dimmed}) \\ (0, 0) & \text{if } \text{active}(t) = \text{MISSED} \land (m_{t-1} = 1 \lor c_{t-1} = 0) \quad (\text{Chain Reset}) \end{cases}$$
  - **Rest-Day Abuse Guard:** Note that if $\text{PLANNED\_REST}$ resets $m_t \leftarrow 0$ without training, alternating `MISSED` $\to$ `PLANNED_REST` $\to$ `MISSED` would allow infinite chain survival with zero reps. Keeping $m_t = m_{t-1}$ on `PLANNED_REST` preserves the dimmed state until an actual `TRAINED` day ($\ge 1$ rep) relights the flame.

---

## Vector 2: Systems Rigor & Concurrency

No Rust, C, Go, or PyO3 native modules exist in `aroucadi/one-more`; the target runtime is a browser-based TypeScript PWA backed by IndexedDB (`local`) and Firestore Web SDK (`firebase` Spark plan). Browser storage and serverless synchronization present four high-severity concurrency hazards:

### 2.1 Multi-Tab IndexedDB Read-Modify-Write Race Conditions
- **Hazard:** If a user has two PWA tabs open (or background service worker + foreground UI) and logs a set, naive `localStorage` or read-modify-write IndexedDB blob updates will overwrite concurrent sets (Lost Update anomaly).
- **Mitigation:**
  1. Never use `localStorage` for workout history (`localStorage` is synchronous, main-thread blocking, capped at ~5MB, and lacks transactions).
  2. Store each `WorkoutSet` as an individual record in an IndexedDB object store (`sets`) within a `readwrite` transaction, using `BroadcastChannel('one-more-sync')` or Web Locks API (`navigator.locks.request`) to notify sibling tabs to re-project derived game state.

### 2.2 Serverless Seat-Cap Enforcement on Firebase Spark Plan
- **Hard Constraint (`ONE_MORE_product_spec.md` §0.3 & §1):** *"in `firebase` mode on the free Spark plan. No Cloud Functions, Cloud Run, Cloud Storage, phone auth or paid APIs... A $0 hosted version with a fixed seat limit."*
- **Concurrency & Security Flaw:** Without Cloud Functions, client-side seat checking (`if (userCount < MAX_SEATS) createProfile()`) suffers from both **TOCTOU (Time-of-Check to Time-of-Use) race conditions** and **malicious client bypass** (anyone can call the Firebase REST/Web SDK directly using the public `VITE_FIREBASE_API_KEY`).
- **Serverless Atomic Solution:** Enforce the seat limit inside **Firestore Security Rules** coupled with a sharded or deterministic seat-slot transaction (`runTransaction`):
  - Maintain `/meta/capacity` with `{ count: number, maxSeats: number }`.
  - Require user creation at `/users/{uid}` to execute inside a Firestore `writeBatch` / `runTransaction` that atomically increments `/meta/capacity.count` by `1` while asserting via `getAfter()` in `firestore.rules` that `getAfter(/databases/$(database)/documents/meta/capacity).data.count <= resource.data.maxSeats` and ` !exists(/databases/$(database)/documents/users/$(request.auth.uid))`.
  - Additionally, enforce Firestore Spark daily quota protection (50k reads/day, 20k writes/day) via strict schema validation rules and offline persistence (`persistentLocalCache({ tabManager: persistentMultipleTabManager() })`) so returning tabs read from local IndexedDB cache rather than burning Firestore read quota.

---

## Vector 3: Code Architecture & Idiomatic Craft

### 3.1 Documentation-to-Codebase Drift (Critical Audit Finding)
- `README.md` (lines 48–62) and `CONTRIBUTING.md` (lines 21–33) instruct developers to run `npm ci`, `npm run dev`, `npm test`, and `npm run lint`. None of `package.json`, `vite.config.ts`, `tsconfig.json`, or `src/` exist.
- `ONE_MORE_product_spec.md` appears truncated or incomplete in the repository (`34,090 chars`, referencing §9.0 Store interface and §13 Milestones).

### 3.2 SDD & TDD Hexagonal Target Architecture
To satisfy **Constraint §0.3** (*All data access goes through the store interface*) and **Constraint §0.6** (*Put game logic in pure TypeScript functions with unit tests. No Firebase imports there*), the codebase must enforce strict **Hexagonal (Ports & Adapters) Boundaries** validated via ESLint `no-restricted-imports`:

```text
src/
├── domain/                  # PURE TYPESCRIPT ONLY (Zero React, DOM, IDB, or Firebase imports)
│   ├── types.ts             # Branded primitives (LocalDateString, PositiveInt, SetId)
│   ├── calendar.ts          # DST-safe civil date math & anchor window helpers
│   ├── streak.ts            # Deterministic "Never Miss Twice" state machine
│   ├── progression.ts       # Integer XP math, daily cap clamping, monotonic levels/chapters
│   └── __tests__/           # 100% branch-covered Vitest unit + property-based tests
├── ports/
│   └── TrainingStore.ts     # Abstract async repository + sync subscription interface
├── adapters/
│   ├── idbStore.ts          # IndexedDB ('local' mode) with multi-tab BroadcastChannel
│   └── firebaseStore.ts     # Lazy-loaded Firestore SDK ('firebase' mode) + offline queue
└── ui/                      # Visual-first Manga PWA components (<= 3 taps to log)
```

---

## Vector 4: Latent Bugs & Failure Modes

Even before UI implementation, the specification and environment setup expose five latent failure modes that must be prevented in Milestone 1:

1. **Safari / iOS PWA Storage Eviction (`local` mode data loss):**
   - *Failure Mode:* WebKit imposes a 7-day script-writable storage eviction policy on non-installed browser tabs unless persistent storage is requested or the PWA is added to the Home Screen.
   - *Fix:* Invoke `navigator.storage?.persist()` upon first rep logged, and provide a 1-tap JSON backup export/import fallback in `local` mode.
2. **Firebase SDK Bundle Bloat & Cold-Start Failure in `local` Mode:**
   - *Failure Mode:* Statically importing `firebase/app` and `firebase/firestore` when `VITE_BACKEND=local` adds ~120 KB gzipped to the critical path (threatening the 90-second / instant offline startup budget) and throws runtime initialization errors when `VITE_FIREBASE_API_KEY` is blank (`README.md` lines 74–78).
   - *Fix:* Dynamically `import('./adapters/firebaseStore')` strictly inside a factory branch `if (import.meta.env.VITE_BACKEND === 'firebase')`, enabling Vite tree-shaking in `local` builds.
3. **Lookahead / Future-Timestamp Clock Skew Corruption:**
   - *Failure Mode:* A user temporarily changes their phone clock forward by 1 year, logs 1 rep, and sets the clock back. In a naive streak calculator, all subsequent real-time workouts appear "in the past" relative to `lastTrainedDate`, permanently freezing streak progression.
   - *Fix:* Domain reducer sorts sets chronologically by civil date and ignores dates strictly greater than `currentLocalDate` when computing the active streak head (while preserving lifetime rep monotonicity).
4. **Silent Service Worker Cache Stale-Lock:**
   - *Failure Mode:* Aggressive offline PWA caching without `registerType: 'prompt'` or automatic versioned precache invalidation leaves users stuck on broken schema versions after self-hosted upgrades.
5. **Windows Shell Artifact Injection in Tooling Pipelines:**
   - Ensure CI/CD scripts and npm scripts use POSIX-safe cross-platform runners (avoiding unquoted shell metacharacters).

---

## Vector 5: Infrastructure, Docker & Deployment Hygiene

Auditing the `Dockerfile` and hosting guidance in `README.md` (lines 81–108) and `.gitignore` reveals four concrete infrastructure defects:

1. **Missing `nginx.conf` Breaks Docker Build (`README.md:90`):**
   - `COPY nginx.conf /etc/nginx/conf.d/default.conf` fails immediately with `COPY failed: file not found in build context` because `nginx.conf` is absent from the repository. Furthermore, without `try_files $uri $uri/ /index.html;` and immutable cache headers for Vite hashed assets (`/assets/*`) vs `Cache-Control: no-cache` for `sw.js` and `index.html`, PWA updates silently break.
2. **Missing `.dockerignore` Leaks Local Secrets & Slows Builds (`README.md:85`):**
   - `.gitignore` excludes `.env`, `.env.local`, and `node_modules/`, **but Docker ignores `.gitignore`**. Running `docker build .` executes `COPY . .` (`README.md:85`), copying local `.env` files, `.git` history, and host `node_modules` directly into the builder layer cache and potentially baking developer Firebase credentials into the compiled static bundle!
3. **Privileged Container Execution (`nginx:alpine` as `root`):**
   - `FROM nginx:alpine` runs master processes as UID `0` (`root`) on privileged port `80`. Best practice uses `nginxinc/nginx-unprivileged:alpine` running as UID `101` (`nginx`) on port `8080` with `read_only` root filesystem compatibility.
4. **Unpinned Base Image Tags:**
   - `node:22-alpine` and `nginx:alpine` float across minor/patch breaking changes; pin deterministic versions and pass `VITE_BACKEND` explicitly via Docker `ARG` rather than ambient filesystem `.env` files.

---

## Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

### P0 — Critical Blockers (Repository Bootstrap, Pure Domain Core & TDD Suite)

#### P0-1: Bootstrap `package.json` & Strict TypeScript/Vitest Toolchain
**Target File:** `package.json` (New File — resolves broken `README.md:53` & `CONTRIBUTING.md:27` commands)
```json
{
  "name": "one-more",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "license": "PolyForm-Noncommercial-1.0.0",
  "scripts": {
    "dev": "vite",
    "build": "tsc -b && vite build",
    "preview": "vite preview",
    "test": "vitest run",
    "test:watch": "vitest",
    "lint": "tsc --noEmit"
  },
  "dependencies": {
    "firebase": "^11.4.0",
    "idb": "^8.0.2",
    "lucide-react": "^0.477.0",
    "react": "^19.0.0",
    "react-dom": "^19.0.0"
  },
  "devDependencies": {
    "@types/react": "^19.0.10",
    "@types/react-dom": "^19.0.4",
    "@vitejs/plugin-react": "^4.3.4",
    "tailwindcss": "^4.0.9",
    "typescript": "^5.8.2",
    "vite": "^6.2.0",
    "vite-plugin-pwa": "^0.21.1",
    "vitest": "^3.0.7"
  }
}
```

#### P0-2: Implement Pure Deterministic Domain Engine (Zero Float Drift, DST-Safe Streak Math)
**Target File:** `src/domain/progression.ts` (New File — enforces `ONE_MORE_product_spec.md` §0.6 & §3)
```typescript
export type ExerciseType = 'pushup' | 'pullup';
export type FlameState = 'UNLIT' | 'LIT' | 'DIMMED';

/** YYYY-MM-DD in athlete's local civil timezone */
export type CivilDate = `${number}-${number}-${number}`;

export interface WorkoutSet {
  readonly id: string;
  readonly exercise: ExerciseType;
  readonly reps: number;
  readonly civilDate: CivilDate;
  readonly createdAtMs: number;
}

export interface ProgressSnapshot {
  readonly totalDaysTrained: number;
  readonly activeChain: number;
  readonly flameState: FlameState;
  readonly totalXp: number;
  readonly level: number;
  readonly lifetimePushups: number;
  readonly lifetimePullups: number;
}

export const DAILY_REP_XP_CAP = 100;
export const DAILY_SHOW_UP_BONUS_XP = 25;
export const MAX_SINGLE_SET_REPS = 1000;
export const XP_PER_LEVEL = 250;

const CIVIL_DATE_RE = /^(\d{4})-(\d{2})-(\d{2})$/;

/** Converts YYYY-MM-DD to UTC day index immune to local DST 23h/25h shifts */
export function toDayIndex(date: CivilDate): number {
  const match = CIVIL_DATE_RE.exec(date);
  if (!match) throw new RangeError(`Invalid CivilDate: ${date}`);
  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const utcMs = Date.UTC(year, month - 1, day);
  const check = new Date(utcMs);
  if (
    check.getUTCFullYear() !== year ||
    check.getUTCMonth() + 1 !== month ||
    check.getUTCDate() !== day
  ) {
    throw new RangeError(`Non-existent calendar date: ${date}`);
  }
  return Math.floor(utcMs / 86_400_000);
}

export function validateSet(set: WorkoutSet): void {
  if (!Number.isSafeInteger(set.reps) || set.reps < 1 || set.reps > MAX_SINGLE_SET_REPS) {
    throw new RangeError(`Invalid rep count: ${set.reps}`);
  }
  toDayIndex(set.civilDate);
}

/**
 * Pure event-sourced projection (G-Set CRDT fold).
 * Guarantees monotonic XP, level, and lifetime rep totals under any sync order.
 */
export function evaluateProgress(
  sets: readonly WorkoutSet[],
  plannedRestDates: ReadonlySet<CivilDate>,
  today: CivilDate
): ProgressSnapshot {
  const todayIdx = toDayIndex(today);
  const deduped = new Map<string, WorkoutSet>();
  for (const s of sets) {
    validateSet(s);
    if (!deduped.has(s.id)) deduped.set(s.id, s);
  }

  let lifetimePushups = 0;
  let lifetimePullups = 0;
  const rawRepXpByDay = new Map<number, number>();

  for (const s of deduped.values()) {
    if (s.exercise === 'pushup') lifetimePushups += s.reps;
    else lifetimePullups += s.reps;

    const weight = s.exercise === 'pullup' ? 3 : 1;
    const dayIdx = toDayIndex(s.civilDate);
    rawRepXpByDay.set(dayIdx, (rawRepXpByDay.get(dayIdx) ?? 0) + s.reps * weight);
  }

  let totalXp = 0;
  for (const rawXp of rawRepXpByDay.values()) {
    totalXp += DAILY_SHOW_UP_BONUS_XP + Math.min(DAILY_REP_XP_CAP, rawXp);
  }

  const restDayIndices = new Set<number>();
  for (const d of plannedRestDates) {
    restDayIndices.add(toDayIndex(d));
  }

  // Filter out clock-skewed future dates strictly for active streak evaluation
  const validTrainedDays = [...rawRepXpByDay.keys()]
    .filter((idx) => idx <= todayIdx)
    .sort((a, b) => a - b);

  if (validTrainedDays.length === 0) {
    return {
      totalDaysTrained: rawRepXpByDay.size,
      activeChain: 0,
      flameState: 'UNLIT',
      totalXp,
      level: 1 + Math.floor(totalXp / XP_PER_LEVEL),
      lifetimePushups,
      lifetimePullups,
    };
  }

  let chain = 0;
  let consecutiveMisses = 0;
  const trainedSet = new Set(validTrainedDays);

  for (let d = validTrainedDays[0]; d <= todayIdx; d++) {
    if (trainedSet.has(d)) {
      chain += 1;
      consecutiveMisses = 0;
    } else if (restDayIndices.has(d)) {
      // Planned rest preserves chain and existing miss count (prevents rest-miss-rest exploit)
      continue;
    } else {
      // If today isn't over yet and hasn't been logged, don't penalize today until tomorrow
      if (d === todayIdx) continue;

      if (consecutiveMisses === 0 && chain > 0) {
        consecutiveMisses = 1;
      } else {
        chain = 0;
        consecutiveMisses = 0;
      }
    }
  }

  const flameState: FlameState =
    chain === 0 ? 'UNLIT' : consecutiveMisses === 1 ? 'DIMMED' : 'LIT';

  return {
    totalDaysTrained: rawRepXpByDay.size,
    activeChain: chain,
    flameState,
    totalXp,
    level: 1 + Math.floor(totalXp / XP_PER_LEVEL),
    lifetimePushups,
    lifetimePullups,
  };
}
```

#### P0-3: TDD Verification Suite Covering Boundary, DST, Cap, and Clock-Skew Vectors
**Target File:** `src/domain/__tests__/progression.test.ts` (New File)
```typescript
import { describe, expect, it } from 'vitest';
import {
  DAILY_REP_XP_CAP,
  DAILY_SHOW_UP_BONUS_XP,
  evaluateProgress,
  type WorkoutSet,
} from '../progression';

const mkSet = (
  id: string,
  civilDate: `${number}-${number}-${number}`,
  reps = 1,
  exercise: 'pushup' | 'pullup' = 'pushup'
): WorkoutSet => ({ id, exercise, reps, civilDate, createdAtMs: 0 });

describe('ONE MORE Progression & Never-Miss-Twice TDD Suite', () => {
  it('counts 1 rep as showing up (Two-Minute Rule)', () => {
    const snap = evaluateProgress([mkSet('s1', '2026-03-01', 1)], new Set(), '2026-03-01');
    expect(snap.totalDaysTrained).toBe(1);
    expect(snap.activeChain).toBe(1);
    expect(snap.flameState).toBe('LIT');
    expect(snap.totalXp).toBe(DAILY_SHOW_UP_BONUS_XP + 1);
  });

  it('dims flame on 1 missed day and resets active chain on 2 consecutive missed days without reducing XP/level', () => {
    const sets = [mkSet('s1', '2026-03-01', 100), mkSet('s2', '2026-03-02', 100)];
    // 2026-03-03 missed; evaluated on 2026-03-04 (before logging today)
    const dimmed = evaluateProgress(sets, new Set(), '2026-03-04');
    expect(dimmed.activeChain).toBe(2);
    expect(dimmed.flameState).toBe('DIMMED');

    // 2026-03-03 and 2026-03-04 both missed; evaluated on 2026-03-05
    const reset = evaluateProgress(sets, new Set(), '2026-03-05');
    expect(reset.activeChain).toBe(0);
    expect(reset.flameState).toBe('UNLIT');
    // Ethics invariant: XP, level, and lifetime totals NEVER decrease
    expect(reset.totalXp).toBe(dimmed.totalXp);
    expect(reset.level).toBe(dimmed.level);
    expect(reset.lifetimePushups).toBe(200);
  });

  it('prevents alternating MISSED + PLANNED_REST infinite chain exploit', () => {
    const sets = [mkSet('s1', '2026-03-01', 5)];
    // Day 2: MISSED, Day 3: PLANNED_REST, Day 4: MISSED -> evaluated Day 5 must reset
    const snap = evaluateProgress(sets, new Set(['2026-03-03']), '2026-03-05');
    expect(snap.activeChain).toBe(0);
    expect(snap.flameState).toBe('UNLIT');
  });

  it('clamps daily rep XP to prevent overtraining incentives and deduplicates offline sync replays', () => {
    const duplicateSets = [
      mkSet('s1', '2026-03-01', 500),
      mkSet('s1', '2026-03-01', 500), // duplicate replay
    ];
    const snap = evaluateProgress(duplicateSets, new Set(), '2026-03-01');
    expect(snap.lifetimePushups).toBe(500);
    expect(snap.totalXp).toBe(DAILY_SHOW_UP_BONUS_XP + DAILY_REP_XP_CAP);
  });

  it('survives DST spring-forward (23-hour day) without false missed day', () => {
    const sets = [mkSet('s1', '2026-03-07', 1), mkSet('s2', '2026-03-08', 1), mkSet('s3', '2026-03-09', 1)];
    const snap = evaluateProgress(sets, new Set(), '2026-03-09');
    expect(snap.activeChain).toBe(3);
  });
});
```

---

### P1 — Architectural Ports, Dual-Mode Persistence & Spark Seat Guard

#### P1-1: Define Dual-Mode `TrainingStore` Port Interface
**Target File:** `src/ports/TrainingStore.ts` (New File — fulfills `ONE_MORE_product_spec.md` §0.3 / §9.0)
```typescript
import type { CivilDate, WorkoutSet } from '../domain/progression';

export interface StoreSnapshot {
  readonly sets: readonly WorkoutSet[];
  readonly plannedRestDates: readonly CivilDate[];
}

export interface TrainingStore {
  readonly mode: 'local' | 'firebase';
  /** Appends set locally immediately (offline-first); queues sync if in firebase mode */
  appendSet(set: WorkoutSet): Promise<void>;
  togglePlannedRest(date: CivilDate): Promise<void>;
  getSnapshot(): Promise<StoreSnapshot>;
  subscribe(listener: (snapshot: StoreSnapshot) => void): () => void;
}
```

#### P1-2: Enforce Atomic Seat Cap & Zero-Backend Quota Safety via `firestore.rules`
**Target File:** `firestore.rules` (New File — protects Firebase Spark Plan $0 constraint)
```protobuf
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isSignedIn() {
      return request.auth != null;
    }

    match /meta/capacity {
      allow get: if isSignedIn();
      // Only allow +1 increment when registering a brand-new user seat within maxSeats
      allow update: if isSignedIn()
        && !exists(/databases/$(database)/documents/users/$(request.auth.uid))
        && existsAfter(/databases/$(database)/documents/users/$(request.auth.uid))
        && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['count'])
        && request.resource.data.count == resource.data.count + 1
        && request.resource.data.count <= resource.data.maxSeats;
    }

    match /users/{uid} {
      allow read: if isSignedIn() && request.auth.uid == uid;
      allow create: if isSignedIn()
        && request.auth.uid == uid
        && getAfter(/databases/$(database)/documents/meta/capacity).data.count
           == get(/databases/$(database)/documents/meta/capacity).data.count + 1;
      allow update: if isSignedIn() && request.auth.uid == uid;
      allow delete: if false; // Monotonic history protection

      match /sets/{setId} {
        allow read: if isSignedIn() && request.auth.uid == uid;
        allow create: if isSignedIn()
          && request.auth.uid == uid
          && request.resource.data.keys().hasOnly(['id', 'exercise', 'reps', 'civilDate', 'createdAtMs'])
          && request.resource.data.id == setId
          && request.resource.data.reps is int
          && request.resource.data.reps >= 1
          && request.resource.data.reps <= 1000;
        allow update, delete: if false; // Append-only G-Set CRDT invariant
      }
    }
  }
}
```

---

### P2 — Infrastructure, Container Hardening & Build Hygiene

#### P2-1: Add `.dockerignore` to Prevent `.env` Credential Leakage into Image Layers
**Target File:** `.dockerignore` (New File)
```gitignore
.git
.github
node_modules
dist
coverage
.env
.env.*
!.env.example
*.pem
service-account*.json
.firebase
*.log
```

#### P2-2: Add Missing SPA + PWA Cache-Safe `nginx.conf`
**Target File:** `nginx.conf` (New File — fixes broken `COPY` in `README.md:90`)
```nginx
server {
    listen 8080;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    # Security headers
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # Never cache service worker, manifest, or HTML shell so offline updates propagate cleanly
    location ~* ^/(sw\.js|workbox-.*\.js|manifest\.webmanifest|index\.html)$ {
        add_header Cache-Control "no-store, no-cache, must-revalidate, proxy-revalidate, max-age=0";
        try_files $uri =404;
    }

    # Immutable cache for Vite content-hashed assets
    location /assets/ {
        add_header Cache-Control "public, max-age=31536000, immutable";
        try_files $uri =404;
    }

    # SPA fallback
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

#### P2-3: Harden Multi-Stage `Dockerfile` (Unprivileged Runtime + Explicit Build Args)
**Target File:** `Dockerfile` (New File & update `README.md:81–92`)
```diff
--- a/README.md
+++ b/README.md
@@ -80,15 +80,20 @@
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
-COPY --from=build /app/dist /usr/share/nginx/html
+COPY --chown=nginx:nginx --from=build /app/dist /usr/share/nginx/html
+USER nginx
+EXPOSE 8080
 ```
```

---

## Spec-Driven Execution Roadmap (Milestone Verification Gates)

To bring `aroucadi/one-more` from its current `15/100` Pre-Code state to a `95+/100` production PWA in strict accordance with `ONE_MORE_product_spec.md` §0.2 (*Build one milestone at a time. Stop after each and show it working*):

1. **Milestone 1 (Pure Core & Local Persistence):** Land **P0-1**, **P0-2**, **P0-3**, and `idbStore.ts` (`TrainingStore` local adapter with `BroadcastChannel` multi-tab sync + `navigator.storage.persist()`). Gate: `npm test` passes 100% deterministic progression/streak specs with zero network/Firebase imports.
2. **Milestone 2 (3-Tap Visual Logger & Onboarding Anchor):** Implement visual-first manga logger card (`1 rep` instant button + preset increments, medical disclaimer 1-liner, anchor habit selector). Gate: Cold-load to first logged rep in `< 90s`; returning set logged in `<= 3 taps` offline.
3. **Milestone 3 (Ren's Story & Non-Punitive Progression UI):** Wire pure `evaluateProgress()` snapshot to Ren's Greyhollow rooftop panels, impact animation, XP bar, and flame state indicator (`LIT` / `DIMMED` / `UNLIT`). Gate: Zero shaming copy verified; monotonicity regression tests pass.
4. **Milestone 4 (Optional Firebase Spark Sync & Hardened Self-Hosting):** Land **P1-2** (`firestore.rules`), dynamic `firebaseStore.ts` adapter, and **P2-1..P2-3** container artifacts. Gate: `VITE_BACKEND=local npm run build` contains `0 bytes` of Firebase SDK code; `firestore.rules` emulator tests reject seat-overflow writes atomically.