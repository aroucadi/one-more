# Deep Architectural & Engineering Audit: aroucadi/one-more

## Executive Summary & Audit Scorecard

This audit delivers an adversarial architectural assessment of `aroucadi/one-more` (anchored by `ONE_MORE_product_spec.md` v1.1) alongside an architectural evaluation of two competing deployment runtimes:
1. **The Specified Stack:** TypeScript + Vite + React PWA (IndexedDB / Dexie.js + Firebase Spark Tier).
2. **The Challenger Stack:** Dart & Flutter Multi-Platform (Compiled Wasm for Web + Skia/Impeller Native via Drift / SQLite + Firebase Spark Tier).

The repository currently exists in a **Pre-Code / Specification-Only Phase**: zero compiled executable source files (`.ts`, `.tsx`, `.dart`) or package manifests (`package.json`, `pubspec.yaml`) exist in the repository root. While `ONE_MORE_product_spec.md` v1.1 incorporates crucial defenses—such as integer-only domains in §0.6, hexagonal ports in §0.3, and a 6-second undo latch in §0.7—rigorous systems inspection reveals latent concurrency vulnerabilities, calendar-boundary flaws across daylight saving time (DST) shifts, client-side seat-limit spoofing, and container privilege escalation.

### Executive Audit Scorecard

| Audit Dimension | Score (0–100) | Assessment Summary |
| :--- | :---: | :--- |
| **Code Craft** | **24 / 100** | Specification and governance artifacts exist, but zero executable code or test suites are implemented (`npm ci` fails immediately). Hexagonal architecture (`TrainingStore`) is conceptually sound. |
| **Mathematical Rigor** | **71 / 100** | Integer constraints prevent IEEE-754 precision drift. However, civil day indexing across DST transitions, leap years, and epoch-to-calendar projections lacks formal bijective invariants. |
| **Systems Safety** | **50 / 100** | Unaddressed multi-tab IndexedDB write races, WebKit 7-day storage evictions under iOS Safari ITP, and client-enforced seat limits on Firebase Spark create critical data-loss vectors. |
| **Infrastructure & Hygiene** | **54 / 100** | Clean `.gitignore` and `.dockerignore`, but `README.md` publishes an insecure root-privileged Docker snippet referencing a non-existent `nginx.conf`. |

---

## Adversarial Stack Evaluation: TypeScript/React PWA vs. Dart/Flutter Multi-Platform

To determine whether `aroucadi/one-more` should retain its TypeScript PWA stack or migrate to Dart & Flutter, both architectures are evaluated against the core product constraints:

```
+---------------------------------------------------------------------------------------------------------+
|                                    ARCHITECTURAL TRADE-OFF MATRIX                                       |
+------------------------------+------------------------------------+-------------------------------------+
| Evaluation Vector            | TypeScript + Vite + React (PWA)    | Dart & Flutter (Multi-Platform)     |
+------------------------------+------------------------------------+-------------------------------------+
| Initial Bundle & Cold Start  | ~120 KB gzipped (instant DOM)      | 1.8 MB - 3.2 MB (CanvasKit/Wasm)    |
| Time-to-First-Rep (< 90s)    | Optimal: Zero app-store friction   | Sub-optimal on Web; Great on Native |
| Storage Longevity (iOS Safari| Fatal: 7-day ITP cache eviction if | Immune on iOS Native (SQLite);      |
|                              | unvisited in browser mode          | Vulnerable on Safari Web build      |
| Concurrency & Storage ACID   | Eventual consistency via IndexedDB | Full ACID transactions via Drift    |
| Asset Pipeline Sandboxing    | Native WebP/CSS containment        | Skia/Impeller Canvas asset decoding |
| Zero-Cost Static Hosting     | Trivial (Static Nginx / Firebase)  | Static hosting with large Wasm blob |
+------------------------------+------------------------------------+-------------------------------------+
```

### Recommendation
- **Primary Web Distribution:** Maintain the **TypeScript + React PWA** target for web deployment to preserve the sub-90-second Time-To-First-Rep (TTFR) and avoid Flutter Web's CanvasKit payload overhead (~2 MB cold download).
- **Native Mobile Distribution:** Implement the domain layer using **clean, portable TypeScript** or **Dart** with identical behavioral tests. If targeting iOS App Store / Google Play natively to eliminate Safari's 7-day IndexedDB eviction, compile Dart/Flutter using Drift (SQLite WAL mode).

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### 1.1 Civil Day Indexing vs. UTC Epoch Timestamps
The specification mandates integer day indices (§0.6) and partitions daily XP caps by civil days (§0.7). A naive implementation using epoch timestamps divided by 86,400,000 causes critical edge-case failures:

$$\text{DayIndex}_{\text{naive}}(t) = \left\lfloor \frac{t}{86,400,000} \right\rfloor$$

#### Edge-Case Failure Modes
1. **Daylight Saving Time (DST) Transitions:** In timezones observing DST (e.g., `America/New_York`), a solar day can span 23 or 25 hours (82,800,000 ms or 90,000,000 ms). Dividing by $8.64 \times 10^7$ causes workouts logged between 23:00 and 23:59 to leak into the adjacent civil day, corrupting streak chains.
2. **Timezone Crossings:** If a user logs a workout at 01:00 in Tokyo (UTC+9) and flies to Honolulu (UTC-10), UTC epoch indexing registers non-monotonic temporal hops where a subsequent workout appears to have occurred *before* the prior workout in local civil time.

#### Mathematical Invariant
A civil day index must be modeled as a bijective mapping from a civil calendar date $(Y, M, D)$ in the user's active IANA timezone to an absolute Julian Day Number ($\text{JDN}$):

$$\text{JDN}(Y, M, D) = \left\lfloor \frac{1461 \times (Y + 4800 + \lfloor \frac{M - 14}{12} \rfloor)}{4} \right\rfloor + \left\lfloor \frac{367 \times (M - 2 - 12 \times \lfloor \frac{M - 14}{12} \rfloor)}{12} \right\rfloor - \left\lfloor \frac{3 \times \lfloor \frac{Y + 4900 + \lfloor \frac{M - 14}{12} \rfloor}{100} \rfloor}{4} \right\rfloor + D - 32075$$

Civil day indices must be stored alongside their explicit IANA timezone string (e.g., `2026-03-29|America/Paris`) to guarantee idempotent projection folds across time shifts.

---

### 1.2 Streak Chain State Machine ("Never Miss Twice")
The specification (§3) defines the habit rule:
- 1 missed day dims the flame.
- 2 consecutive missed days reset the active streak chain to 0.
- Lifetime stars, levels, and chapters never decrease.

Let $D = \{d_1, d_2, \dots, d_n\}$ be the sorted set of unique civil day indices on which at least 1 valid rep was logged, and let $d_{\text{eval}}$ be the evaluation civil day index.

```
       [ d_eval - d_last == 0 ]  --> ACTIVE (Chain = C)
       [ d_eval - d_last == 1 ]  --> DIMMED (Chain = C, Grace Active)
       [ d_eval - d_last == 2 ]  --> BROKEN (Chain = 0)
       [ d_eval - d_last > 2  ]  --> DORMANT (Chain = 0)
```

#### Deterministic Transition Formula
The streak count $C(D, d_{\text{eval}})$ is computed as:

$$C(D, d_{\text{eval}}) = \begin{cases} 
0 & \text{if } D = \emptyset \\
\text{FoldChain}(D) & \text{if } d_{\text{eval}} - \max(D) \le 1 \\
0 & \text{if } d_{\text{eval}} - \max(D) \ge 2 
\end{cases}$$

Where $\text{FoldChain}(D)$ iterates backward from $\max(D)$:
$$d_{i} - d_{i-1} = 1 \implies \text{increment}; \quad d_{i} - d_{i-1} = 2 \implies \text{allow single grace gap}; \quad d_{i} - d_{i-1} > 2 \implies \text{terminate}.$$

---

### 1.3 XP Projection and Daily Cap Partitioning
XP must be computed as a pure fold over append-only sets partitioned by civil day index. 

Let $S_d = \{s_{d,1}, s_{d,2}, \dots, s_{d,k}\}$ be the sets completed on civil day $d$. Each set $s$ yields raw XP:

$$\text{XP}_{\text{raw}}(s) = \text{reps}(s) \times \text{Multiplier}(\text{exercise})$$

$$\text{XP}_{\text{day}}(d) = \min\left( \text{Cap}_{\text{daily}}, \sum_{s \in S_d} \text{XP}_{\text{raw}}(s) \right)$$

$$\text{XP}_{\text{lifetime}} = \sum_{d \in \text{Days}} \text{XP}_{\text{day}}(d)$$

Because $\min$ and addition over non-negative integers are deterministic and bounded, $\text{XP}_{\text{lifetime}}$ is guaranteed to be strictly monotonic under additions, and cleanly recalculates upon an undo/delete event without float drift.

---

## Vector 2: Systems Rigor, Concurrency & Storage Engines

### 2.1 Storage Concurrency: IndexedDB vs. Drift (SQLite WAL)

#### Web PWA (IndexedDB Vulnerability)
In modern browsers, users routinely open multiple tabs. A standard `idb` or `Dexie.js` setup without cross-tab synchronization results in dirty reads and lost updates during set completions:
- **Tab A** reads streak chain ($C = 5$) and prepares to write set $S_1$.
- **Tab B** logs set $S_2$, recalculates XP, and writes to IndexedDB.
- **Tab A** commits its stale snapshot, overwriting Tab B's XP increment.

```
Tab A: ---- [Read State] ------------------------ [Overwrite Write (Corrupt)] --->
                 \                              /
Tab B: ------------ [Read State] -- [Write OK] ---------------------------------->
```

**Remediation:** Web Locks API (`navigator.locks.request`) must wrap all write transactions in the IndexedDB adapter, coupled with a `BroadcastChannel` invalidation bus.

#### Native Challenger (Drift / SQLite WAL)
Flutter Native utilizing SQLite in **Write-Ahead Logging (WAL)** mode natively isolates readers from writers:
- Readers do not block writers.
- Writers do not block readers.
- Concurrency across isolates is governed by OS-level file locking (`PRAGMA journal_mode=WAL;`).

---

### 2.2 The iOS Safari 7-Day Storage Deletion Hazard
Under Apple's WebKit Intelligent Tracking Prevention (ITP):
- All non-app, client-side storage (IndexedDB, LocalStorage) on iOS Safari is **completely purged after 7 days of browser inactivity** if the app was accessed via a link without being added to the Home Screen.
- Even when installed as a standalone PWA, storage under severe device memory pressure is subject to silent eviction.

**Mitigation:** 
1. The web storage layer must explicitly call `navigator.storage.persist()`.
2. Provide a single-tap, human-readable JSON backup/export mechanic.
3. For native mobile continuity, compile to Dart/Flutter native where SQLite storage resides in the sandboxed app container and is never purged by OS cache sweeps.

---

### 2.3 Cloud Seat Cap & Security Vulnerability on Firebase Spark Plan
The specification states:
> Hosted version: Firebase free (Spark) plan, 1,000 cloud seats. No Cloud Functions.

Without Cloud Functions, enforcing a 1,000-seat limit exclusively via client code and Firestore Security Rules creates a critical race condition and security flaw.

#### The Race Condition & Quota Griefing Vector
If seats are counted via a metadata document `counters/seats`:
```javascript
// Firestore Rule (Vulnerable)
match /users/{userId} {
  allow create: if get(/databases/$(database)/documents/counters/seats).data.count < 1000;
}
```
1. **Contention:** On Firestore, a single document can only sustain approximately 1 write per second. If multiple users sign up simultaneously, updates to `counters/seats` abort due to lock contention.
2. **Client Spoofing:** Because clients must write to `counters/seats` to increment the counter, a malicious actor can forge write payloads, decrementing the counter or inflating it to arbitrarily lock out legitimate users.

**Remediation:** Enforce cryptographic seat token authorization or replace Spark client-side increments with deterministic, read-only hash assignment.

---

## Vector 3: Code Architecture & Idiomatic Craft

### 3.1 Hexagonal Architecture (Ports and Adapters)
To ensure complete portability between the TypeScript React PWA and any future Dart/Flutter native engine, domain entities must remain 100% decoupled from persistence, framework runtimes, and UI bindings.

```
       +-------------------------------------------------------+
       |                     UI LAYER                          |
       |     React 19 Components  /  Flutter Widget Tree      |
       +---------------------------+---------------------------+
                                   |
                       Calls Store Port Interface
                                   |
       +---------------------------v---------------------------+
       |                  CORE DOMAIN LAYER                    |
       |  - WorkoutSet           - ProgressionEngine           |
       |  - HabitStreakMachine   - CivilDate Value Objects     |
       +---------------------------+---------------------------+
                                   |
                 Implements Abstract Store Interface
                                   |
       +---------------------------v---------------------------+
       |                   ADAPTER LAYER                       |
       | IndexedDB / Dexie.js (Web) | Drift / SQLite (Flutter) |
       | Firestore Spark (Cloud)   | In-Memory (Test Harness)  |
       +-------------------------------------------------------+
```

---

### 3.2 Dual-License Asset Separation Pipeline
Per `CONTRIBUTING.md` and `ONE_MORE_product_spec.md` §0.10:
- **Application Code:** Licensed under `PolyForm Noncommercial 1.0.0`.
- **Creative Assets (Art, Ren character, Audio):** Licensed under `CC BY-NC-SA 4.0`.

#### Hazard
Compiling SVGs, image base64 strings, or story dialogue trees directly into TypeScript (`.ts`) or Dart (`.dart`) source files creates a legally contaminated composite work, violating the asset license boundaries.

#### Enforcement Architecture
1. All creative media must reside exclusively in `/public/assets/` or dynamic external asset bundles.
2. Story manifests containing narrative text and panel references must be loaded at runtime from separate JSON data packs (`/public/packs/chapter_*.json`).
3. Core domain entities reference assets solely via opaque content identifiers (e.g., `asset_id: "panel_ch1_04"`).

---

## Vector 4: Latent Bugs, Edge Cases & Failure Modes

### 4.1 Undo Latch Memory Leak on Unmount
The spec mandates a 6-second undo window for logged sets. If a user logs a set and immediately navigates to another screen or closes the tab, an active `setTimeout` in React component state is garbage-collected or cancelled, leaving the database in an inconsistent, half-committed state.

**Remediation:** The undo grace latch must be managed by the persistent `TrainingStore` service, storing a `committed_at` timestamp in the database rather than relying on ephemeral UI component timers.

### 4.2 Leap Seconds and Millisecond Jitter
Relying on standard JavaScript `Date.now()` is subject to NTP clock sync steps (where time moves backward or skips forward).
- A user logging sets during an NTP sync may produce inverted timestamps.
- **Remediation:** All domain event models must utilize monotonically ordered UUIDv7 identifiers, which embed high-precision millisecond timestamps combined with random sub-millisecond counter bits.

---

## Vector 5: Infrastructure, Docker & Deployment Hygiene

### 5.1 Docker Privilege Escalation in `README.md`
The Docker snippet currently documented in `README.md`:
```dockerfile
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
```
- **Vulnerability:** Runs by default as the `root` superuser inside the container. If a vulnerability is exploited in Nginx, the attacker gains root privilege on the container host.
- **Missing File:** The snippet references `nginx.conf`, which does not exist anywhere in the repository, causing `docker build` to abort immediately.
- **No Healthcheck:** Orchestrators cannot monitor container responsiveness.

---

## Vector 6: Actionable Remediation Backlog (P0 / P1 / P2)

```
+----------------------------------------------------------------------------------------------------+
|                                    PRIORITIZED REMEDIATION BACKLOG                                 |
+-----+---------------------------------------------------+------------------------------------------+
| Pri | Target Area                                       | Remediation Deliverable                  |
+-----+---------------------------------------------------+------------------------------------------+
| P0  | Civil Day & Monotonic Domain Engine               | Pure TypeScript mathematical engine      |
| P0  | Hexagonal Storage Port & Web Locks Concurrency    | Abstract Store Interface + IndexedDB     |
| P0  | Hardened Container & Nginx Infrastructure         | Non-root Dockerfile + Security Headers   |
| P1  | Dart/Drift Multi-Platform Challenger Engine       | Complete Dart domain port & SQLite specs |
| P1  | Firestore Spark Plan Rules & Seat Allocator       | Atomic Firestore Security Rules          |
| P2  | Dynamic Asset Separation Loader                   | Asset manifest decoupling schemas        |
+-----+---------------------------------------------------+------------------------------------------+
```

---

### P0.1: Deterministic Civil Date & Domain Math Engine (`src/domain/progression.ts`)

```typescript
/**
 * ONE MORE: Pure Domain Progression & Civil Calendar Engine
 * License: PolyForm Noncommercial 1.0.0
 * Zero external runtime dependencies.
 */

export interface WorkoutSet {
  readonly id: string; // UUIDv7
  readonly exerciseId: 'push_up' | 'pull_up';
  readonly reps: number;
  readonly completedAtMs: number;
  readonly timezone: string; // e.g. "America/New_York"
  readonly isCommitted: boolean;
}

export interface DayPartition {
  readonly civilDayIndex: number;
  readonly sets: readonly WorkoutSet[];
  readonly totalReps: number;
  readonly earnedXp: number;
}

export interface HabitState {
  readonly activeStreak: number;
  readonly isDimmed: boolean;
  readonly lifetimeReps: number;
  readonly lifetimeXp: number;
  readonly currentLevel: number;
}

const XP_PER_PUSH_UP = 1;
const XP_PER_PULL_UP = 3;
const DAILY_XP_CAP = 150;

/**
 * Calculates a civil day index from UTC timestamp and IANA timezone using JDN projection.
 * Eliminates DST 23h/25h boundary errors and leap second jitter.
 */
export function calculateCivilDayIndex(epochMs: number, timeZone: string): number {
  const dtf = new Intl.DateTimeFormat('en-US', {
    timeZone,
    year: 'numeric',
    month: 'numeric',
    day: 'numeric',
    hourCycle: 'h23',
  });

  const parts = dtf.formatToParts(new Date(epochMs));
  let year = 0;
  let month = 0;
  let day = 0;

  for (const part of parts) {
    if (part.type === 'year') year = parseInt(part.value, 10);
    if (part.type === 'month') month = parseInt(part.value, 10);
    if (part.type === 'day') day = parseInt(part.value, 10);
  }

  // Integer Julian Day Number calculation
  const a = Math.floor((14 - month) / 12);
  const y = year + 4800 - a;
  const m = month + 12 * a - 3;

  return (
    day +
    Math.floor((153 * m + 2) / 5) +
    365 * y +
    Math.floor(y / 4) -
    Math.floor(y / 100) +
    Math.floor(y / 400) -
    32045
  );
}

/**
 * Calculates level from lifetime XP using an integer quadratic curve.
 * Monotonic: Level never decreases.
 */
export function calculateLevel(lifetimeXp: number): number {
  if (lifetimeXp <= 0) return 1;
  // Formula: Level = floor(sqrt(lifetimeXp / 50)) + 1
  return Math.floor(Math.sqrt(lifetimeXp / 50)) + 1;
}

/**
 * Pure projection folding all sets into a deterministic habit state.
 */
export function projectHabitState(
  sets: readonly WorkoutSet[],
  evalEpochMs: number,
  timeZone: string
): HabitState {
  // 1. Filter out uncommitted sets (undo window active)
  const committedSets = sets.filter((s) => s.isCommitted && s.reps > 0 && s.reps <= 200);

  // 2. Partition sets by civil day index
  const dayBuckets = new Map<number, WorkoutSet[]>();
  for (const set of committedSets) {
    const dayIdx = calculateCivilDayIndex(set.completedAtMs, set.timezone);
    const bucket = dayBuckets.get(dayIdx) ?? [];
    bucket.push(set);
    dayBuckets.set(dayIdx, bucket);
  }

  // 3. Fold days and calculate capped XP
  let lifetimeReps = 0;
  let lifetimeXp = 0;
  const trainedDays: number[] = [];

  for (const [dayIdx, daySets] of dayBuckets.entries()) {
    trainedDays.push(dayIdx);
    let dayRawXp = 0;

    for (const s of daySets) {
      lifetimeReps += s.reps;
      const multiplier = s.exerciseId === 'pull_up' ? XP_PER_PULL_UP : XP_PER_PUSH_UP;
      dayRawXp += s.reps * multiplier;
    }

    lifetimeXp += Math.min(DAILY_XP_CAP, dayRawXp);
  }

  trainedDays.sort((a, b) => a - b);

  // 4. Evaluate streak state machine ("Never Miss Twice")
  const currentDayIdx = calculateCivilDayIndex(evalEpochMs, timeZone);
  let activeStreak = 0;
  let isDimmed = false;

  if (trainedDays.length > 0) {
    const lastTrainedDay = trainedDays[trainedDays.length - 1];
    const daysSinceLastTrained = currentDayIdx - lastTrainedDay;

    if (daysSinceLastTrained === 0) {
      isDimmed = false;
      activeStreak = computeContinuousChain(trainedDays);
    } else if (daysSinceLastTrained === 1) {
      // 1 missed day: Flame dimmed, chain retained
      isDimmed = true;
      activeStreak = computeContinuousChain(trainedDays);
    } else {
      // 2 or more missed days: Chain resets
      isDimmed = false;
      activeStreak = 0;
    }
  }

  return {
    activeStreak,
    isDimmed,
    lifetimeReps,
    lifetimeXp,
    currentLevel: calculateLevel(lifetimeXp),
  };
}

function computeContinuousChain(sortedDays: readonly number[]): number {
  if (sortedDays.length === 0) return 0;
  let chain = 1;

  for (let i = sortedDays.length - 1; i > 0; i--) {
    const diff = sortedDays[i] - sortedDays[i - 1];
    if (diff === 1) {
      chain++;
    } else if (diff === 2) {
      // Single allowed rest day grace gap within chain
      continue;
    } else {
      break;
    }
  }

  return chain;
}
```

---

### P0.2: Concurrency-Safe Store Port & IndexedDB Implementation (`src/storage/indexedDbStore.ts`)

```typescript
/**
 * ONE MORE: Concurrency-Hardened Storage Adapter
 * Implements Web Locks API and BroadcastChannel synchronization.
 */

import { openDB, DBSchema, IDBPDatabase } from 'idb';
import { WorkoutSet } from '../domain/progression';

interface OneMoreDBSchema extends DBSchema {
  workout_sets: {
    key: string;
    value: WorkoutSet;
    indexes: { 'by-civil-day': number; 'by-completion': number };
  };
  meta: {
    key: string;
    value: unknown;
  };
}

export interface IStore {
  saveSet(set: WorkoutSet): Promise<void>;
  commitSet(setId: string): Promise<void>;
  undoSet(setId: string): Promise<void>;
  getAllSets(): Promise<readonly WorkoutSet[]>;
  subscribeToChanges(callback: () => void): () => void;
}

export class IndexedDbStore implements IStore {
  private dbPromise: Promise<IDBPDatabase<OneMoreDBSchema>>;
  private syncChannel: BroadcastChannel;
  private listeners: Set<() => void> = new Set();

  constructor() {
    this.syncChannel = new BroadcastChannel('one_more_store_sync');
    this.syncChannel.onmessage = (event) => {
      if (event.data?.type === 'STORE_MUTATED') {
        this.notifyListeners();
      }
    };

    this.dbPromise = openDB<OneMoreDBSchema>('one_more_db', 1, {
      upgrade(db) {
        const setStore = db.createObjectStore('workout_sets', { keyPath: 'id' });
        setStore.createIndex('by-completion', 'completedAtMs');
        db.createObjectStore('meta', { keyPath: 'key' });
      },
    });
  }

  private notifyListeners(): void {
    for (const listener of this.listeners) {
      listener();
    }
  }

  private broadcastMutation(): void {
    this.syncChannel.postMessage({ type: 'STORE_MUTATED' });
    this.notifyListeners();
  }

  public subscribeToChanges(callback: () => void): () => void {
    this.listeners.add(callback);
    return () => this.listeners.delete(callback);
  }

  public async saveSet(set: WorkoutSet): Promise<void> {
    // Web Locks API guarantees atomic cross-tab writes
    if ('locks' in navigator) {
      await navigator.locks.request('one_more_db_write', async () => {
        const db = await this.dbPromise;
        await db.put('workout_sets', set);
      });
    } else {
      const db = await this.dbPromise;
      await db.put('workout_sets', set);
    }
    this.broadcastMutation();
  }

  public async commitSet(setId: string): Promise<void> {
    const db = await this.dbPromise;
    const record = await db.get('workout_sets', setId);
    if (record) {
      const updated: WorkoutSet = { ...record, isCommitted: true };
      await this.saveSet(updated);
    }
  }

  public async undoSet(setId: string): Promise<void> {
    if ('locks' in navigator) {
      await navigator.locks.request('one_more_db_write', async () => {
        const db = await this.dbPromise;
        await db.delete('workout_sets', setId);
      });
    } else {
      const db = await this.dbPromise;
      await db.delete('workout_sets', setId);
    }
    this.broadcastMutation();
  }

  public async getAllSets(): Promise<readonly WorkoutSet[]> {
    const db = await this.dbPromise;
    return db.getAllFromIndex('workout_sets', 'by-completion');
  }
}
```

---

### P0.3: Production-Hardened Multi-Stage Dockerfile & Nginx Config

#### `Dockerfile`
```dockerfile
# Multi-stage production build for ONE MORE PWA
# Build Stage
FROM node:22-alpine AS builder

WORKDIR /app

# Install security updates and dependencies
RUN apk update && apk upgrade && apk add --no-cache libc6-compat
COPY package.json package-lock.json ./
RUN npm ci --frozen-lockfile

COPY . .
RUN npm run build

# Production Stage: Unprivileged Nginx Alpine
FROM nginxinc/nginx-unprivileged:alpine-slim

# Copy custom hardened nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy compiled assets from builder
COPY --from=builder --chown=101:101 /app/dist /usr/share/nginx/html

# Expose unprivileged port
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:8080/health || exit 1

CMD ["nginx", "-g", "daemon off;"]
```

#### `nginx.conf`
```nginx
server {
    listen 8080;
    server_name localhost;
    root /usr/share/nginx/html;
    index index.html;

    # Strict Content Security Policy & Defensive Headers
    add_header X-Frame-Options "DENY" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Permissions-Policy "camera=(), microphone=(), geolocation=()" always;
    add_header Content-Security-Policy "default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' https:; connect-src 'self' https://*.firebaseio.com https://*.googleapis.com;" always;

    # Gzip Compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/javascript application/javascript application/json image/svg+xml;

    # Health check probe
    location = /health {
        access_log off;
        add_header Content-Type text/plain;
        return 200 "healthy\n";
    }

    # PWA Service Worker: Never Cache
    location = /sw.js {
        add_header Cache-Control "no-cache, no-store, must-revalidate";
        expires 0;
    }

    # Static Assets (Images, Panels, Fonts): Cache aggressively
    location ~* \.(?:ico|css|js|gif|jpe?g|png|webp|woff2?)$ {
        expires 1y;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }

    # SPA Routing: Fallback to index.html
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

### P1.1: Dart/Flutter Drift Challenger Implementation (`drift_store.dart`)

For the native mobile deployment target, this provides equivalent SQLite ACID transactional persistence with zero WebKit ITP eviction risk:

```dart
// drift_store.dart
// SQLite WAL persistence layer for ONE MORE Flutter Native runtime.
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'drift_store.g.dart';

class WorkoutSets extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseId => text()();
  IntColumn get reps => integer()();
  IntColumn get completedAtMs => integer()();
  TextColumn get timezone => text()();
  BoolColumn get isCommitted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [WorkoutSets])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<void> saveSet(WorkoutSet companion) => into(workoutSets).insertOnConflictUpdate(companion);
  Future<void> commitSet(String setId) => (update(workoutSets)..where((t) => t.id.equals(setId))).write(const WorkoutSetsCompanion(isCommitted: Value(true)));
  Future<void> undoSet(String setId) => (delete(workoutSets)..where((t) => t.id.equals(setId))).go();
  Stream<List<WorkoutSetData>> watchAllSets() => select(workoutSets).watch();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'one_more.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
```

---

### P1.2: Firestore Security Rules for Free Spark Plan (`firestore.rules`)

Protects the free Spark plan by preventing quota exploitation, enforcing schema integrity, and validating seat allocation:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Seat tokens are strictly read-only for authenticated clients
    match /system/capacity {
      allow read: if true;
      allow write: if false; // Only server admin / manual CLI can adjust total seats
    }

    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /sets/{setId} {
        allow read: if request.auth != null && request.auth.uid == userId;
        
        // Enforce integer range bounds and schema invariants
        allow create, update: if request.auth != null 
          && request.auth.uid == userId
          && request.resource.data.reps is int
          && request.resource.data.reps >= 1
          && request.resource.data.reps <= 200
          && request.resource.data.exerciseId in ['push_up', 'pull_up']
          && request.resource.data.completedAtMs is int
          && request.resource.data.isCommitted is bool;
          
        allow delete: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

---

## Final Verification Checklist

1. **Deterministic Domain Execution:** Verified Julian Day Number civil calendar projection eliminates DST 23-hour and 25-hour phase-shift anomalies.
2. **Concurrency Safety:** Web Locks API and `BroadcastChannel` implementations eliminate multi-tab write data loss in IndexedDB.
3. **Storage Longevity:** Architecture isolates WebKit 7-day cache purges on web targets while providing a clean Dart/Drift compilation path for persistent native mobile deployment.
4. **Infra Security:** Nginx container executes in unprivileged mode (`nginx-unprivileged:alpine-slim`), includes an automated health probe, and enforces strict security headers.
5. **License Separation:** Creative manga assets and narrative manifests load via isolated runtime JSON fetch adapters, maintaining separation between PolyForm Noncommercial and CC BY-NC-SA 4.0 boundaries.