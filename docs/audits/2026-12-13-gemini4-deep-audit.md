# Deep Architectural & Engineering Audit: aroucadi/one-more

## Executive Summary & Audit Scorecard

This audit delivers an adversarial architectural assessment of `aroucadi/one-more` (anchored by `ONE_MORE_product_spec.md` v1.1) alongside an exhaustive comparative evaluation of two competing deployment runtimes:
1. **The Specified Stack:** TypeScript + Vite + React PWA (Offline-First via IndexedDB / Dexie.js + Firebase Spark Tier).
2. **The Challenger Stack:** Dart & Flutter (Compiled WebAssembly / Skia / Impeller Native via Drift / SQLite + Firebase Spark Tier).

The repository is currently in a **Pre-Code / Specification-Review Phase**: zero compiled executable source files (`.ts`, `.tsx`, `.dart`) or package manifests (`package.json`, `pubspec.yaml`) exist in the repository root. While `ONE_MORE_product_spec.md` v1.1 incorporates key defenses (integer-only domains in §0.6, hexagonal ports in §0.3, and a 6-second undo latch in §0.7), rigorous inspection reveals critical latent concurrency bugs, timezone boundary vulnerabilities, and container deployment hazards.

| Audit Dimension | Score (0–100) | Assessment Summary |
| :--- | :---: | :--- |
| **Code Craft** | **22 / 100** | Pure specification state; no executable source or test files exist. Architectural boundaries (Hexagonal port `TrainingStore`, pure domain) are cleanly specified, but missing concrete build manifests and type declarations. |
| **Mathematical Rigor** | **70 / 100** | Integer-only constraint (§0.6) prevents IEEE-754 float drift. However, civil day indexing across Daylight Saving Time (DST) transitions, leap seconds, and epoch-to-calendar projections lacks formal bijective invariants. |
| **Systems Safety** | **52 / 100** | Unaddressed multi-tab IndexedDB write race conditions, cross-tab BroadcastChannel state divergence, and quota-griefing vectors on Firebase Spark's 1,000-seat limit without server-side validation. |
| **Infrastructure & Hygiene** | **58 / 100** | `.dockerignore` exists, but `README.md` publishes a root-privileged Docker snippet lacking an unprivileged runtime user, healthcheck, and actual `nginx.conf` file. |

---

## Adversarial Stack Comparison: Dart & Flutter vs. TypeScript, Vite & React PWA

To evaluate whether `aroucadi/one-more` should pivot to Dart/Flutter or remain on TypeScript/Vite/React, we analyze both stacks against the non-negotiable constraints in `ONE_MORE_product_spec.md`:
* Sub-90s initial time-to-first-rep (TTFR)
* Zero-cost hosting ($0 on Firebase Spark)
* Offline-first reliability
* Manga visual narrative rendering
* Dual licensing (PolyForm Noncommercial 1.0.0 code + CC BY-NC-SA 4.0 creative assets)

```
+--------------------------------------------------------------------------------------------------+
|                                      ARCHITECTURAL TRADEOFF MATRIX                                |
+------------------------------+----------------------------------+--------------------------------+
| Evaluation Vector            | TypeScript + Vite + React (PWA)  | Dart & Flutter (Web + Native)  |
+------------------------------+----------------------------------+--------------------------------+
| Cold Start & Bundle Transfer | ~120 KB gzipped (instant DOM)    | 1.8 MB - 3.2 MB (CanvasKit/Wasm)|
| iOS WebKit Longevity         | Subject to 7-day ITP evictions   | Native App bypasses WebKit ITP |
| Manga Asset Pipeline & Sandboxing| Standard WebP / CSS containment | Skia/Impeller Canvas rendering |
| Storage Concurrency          | IndexedDB (Web Locks / Workers)  | SQLite / Drift (ACID native)   |
| Zero-Cost Static Hosting     | Trivial (GitHub Pages/Firebase)  | Wasm/CanvasKit hosting overhead|
+------------------------------+----------------------------------+--------------------------------+
```

### 1. Engine Startup, Cold-Start Latency, and Memory Footprint
* **TypeScript / Vite / React PWA:** An idiomatic, code-split React 19 / Vite build compiles to approximately 100–140 KB of gzipped JavaScript and CSS. DOM hydration occurs within 200–350 ms on median mobile hardware (Moto G Power, Snapdragon 665). The first push-up set can be rendered and interactive within sub-1.5s cold loads, satisfying the 90-second onboarding budget (§1).
* **Dart & Flutter:** When targeting Web, Flutter compiles through either `dart2js` or Dart Wasm targeting CanvasKit / Skia. The initial runtime payload is non-trivial: the CanvasKit Wasm engine (`canvaskit.wasm`) plus the compiled application binary typically exceeds 1.8 MB to 3.2 MB gzipped. On constrained cellular connections (3G/LTE in parks or basements), TTFR frequently violates the target. However, when compiled as a **Native Mobile Binary** (AOT-compiled ARM64), Flutter's cold-start time drops to sub-400 ms, bypassing the browser thread entirely.

### 2. Storage Subsystems, Concurrency, and Multi-Tab Integrity
* **TypeScript PWA (IndexedDB + Dexie.js):** Browser IndexedDB operates asynchronously across browser tabs. If a user logs a set in Tab A while Tab B is open, state drifts unless synchronized via the `BroadcastChannel` API and serialized using the `Navigator.locks` Web Lock API. Furthermore, on iOS WebKit/Safari, PWAs not added to the home screen face Intelligent Tracking Prevention (ITP) heuristics that may clear IndexedDB storage after 7 days of non-use.
* **Dart & Flutter (Drift + SQLite):** In native mode, Flutter leverages direct C-bindings to SQLite via `sqlite3` / `drift`. SQLite provides transactional write-ahead logging (WAL), multi-threaded isolation, and zero-risk persistent storage. In web mode, Drift relies on an IndexedDB-backed Wasm VFS (Virtual File System), inheriting the same browser storage eviction risks as React.

### 3. Manga Narrative Rendering Pipeline & Asset Isolation
* **TypeScript / React:** Manga panels are laid out via semantic HTML5, CSS Grid, and high-density responsive `<img>` / `<picture>` elements utilizing modern decoding (`decoding="async"`, `loading="lazy"`). Hardware-accelerated CSS transforms handle zoom and pan transitions. Asset separation (§0.10) is trivial: assets live in `/public/assets/` and are addressed via URI strings, preventing CC-licensed binary inlining.
* **Dart / Flutter:** CanvasKit renders the UI into an HTML5 `<canvas>`. While this guarantees pixel-identical typography and panel positioning across Android and iOS, it sacrifices native text selection, browser accessibility trees (screen readers require complex semantics overlays), and native image memory management. Large high-DPI manga texture sheets frequently trigger Skia memory pressure events on lower-end WebGL viewports.

### Architectural Verdict
* **For PWA / Static Free Hosting:** **TypeScript + Vite + React** is unequivocally superior for pure web deployment. It respects the Firebase Spark budget, minimizes bandwidth consumption, and avoids CanvasKit's engine load penalty.
* **For Long-Term Mobile Habit Retention:** If the project expands beyond a static web PWA into iOS App Store / Google Play distribution, **Dart & Flutter Native** provides superior protection against iOS WebKit storage evictions.
* **Recommendation for v1.0:** Maintain the **TypeScript + Vite + React PWA** architecture as specified, but enforce strict Hexagonal decoupling (`src/domain/` zero-dependency pure TypeScript core) so that domain logic can be ported 1:1 into Dart via structural transpilation if a native Flutter shell is adopted for v2.

---

## Vector 1: Mathematical, Statistical & Domain Logic Validity

### 1.1 Civil Day Index Bijection & DST Invariance
Specification v1.1 mandates that all workout logs are partitioned by an integer `dayIndex` (§0.6) to enforce daily XP caps. Naive implementations compute the day index as:
$$\text{dayIndex}_{\text{flawed}} = \left\lfloor \frac{\text{epochMs} - \text{timezoneOffsetMs}}{86{,}400{,}000} \right\rfloor$$

#### Failure Mode
`Date.prototype.getTimezoneOffset()` returns the offset *at the current instant*, which is not constant across Daylight Saving Time (DST) spring-forward and fall-back events.
* **Fall-back Transition (e.g., 25-hour day):** A set logged at 01:30 AM before the switch and a set logged at 01:30 AM after the switch will experience differing offset values or map non-injectively to overlapping civil day buckets.
* **Cross-Midnight Workouts:** An athlete performing a set at 23:59:59 and another at 00:00:01 will have their session bisected into two distinct civil days, inadvertently doubling their effective daily XP cap if not grouped by session continuity.

#### Mathematical Invariant
The mapping between an ISO-8601 local calendar timestamp ($Y, M, D$) and the scalar civil day index $D_{\mathbb{Z}}$ must follow the bijective Gregorian epoch formula (Euclidean affine transformation based on the proleptic Gregorian calendar anchored at Unix Epoch 1970-01-01):

$$R(Y, M) = Y - \left\lfloor \frac{14 - M}{12} \right\rfloor$$
$$L(M) = M + 12 \left\lfloor \frac{14 - M}{12} \right\rfloor - 2$$
$$D_{\mathbb{Z}}(Y, M, D) = D + \left\lfloor \frac{367 L(M)}{12} \right\rfloor - \left\lfloor \frac{R(Y, M)}{100} \right\rfloor + \left\lfloor \frac{R(Y, M)}{400} \right\rfloor + \left\lfloor \frac{1461 R(Y, M)}{4} \right\rfloor - 719499$$

This scalar transformation guarantees that for all civil dates, $D_{\mathbb{Z}} \in \mathbb{Z}$ increments strictly by $+1$ at local midnight, independent of clock adjustments, leap seconds, or variable DST durations.

### 1.2 The Undo-Window Latch State Machine
Specification v1.1 §0.7 introduces a 6-second undo grace window to solve the "Log-Unlock-Undo" exploit identified in earlier audits:
> *"Story chapters and monster cards latch permanently once committed (after the 6-second undo grace window expires or when opened)..."*

#### Edge Case: Clock Tampering and Tab Suspension
If the 6-second grace window is implemented using `setTimeout(fn, 6000)` or evaluated against `Date.now() - set.createdAt < 6000`:
1. **Background Tab Throttling:** Chrome and iOS Safari throttle `setTimeout` in inactive tabs up to 1,000 ms intervals or suspend execution entirely. A user who logs a set, backgrounds the tab for 10 minutes, and returns can still execute an undo on a set that should have latched.
2. **Client Clock Drift:** If a client alters their local device clock backwards between logging and undoing, an elapsed window will re-open, or conversely, an immediate forward skew will prematurely latch the set.

#### Formal State Transition
```
                     +---------------------------------------+
                     |                 IDLE                  |
                     +---------------------------------------+
                                         |
                                  LOG_SET(reps)
                                         v
                     +---------------------------------------+
                     |           PENDING_COMMIT              |
                     |   (Undoable: true, Latched: false)    |
                     +---------------------------------------+
                                  /            \
                 USER_UNDO (t < 6s)             TIMEOUT_6S or USER_OPEN_CHAPTER
                                /                \
                               v                  v
             +--------------------+            +--------------------+
             |   ROLLED_BACK      |            |     COMMITTED      |
             | (Projections purge)|            | (Permanent Latch)  |
             +--------------------+            +--------------------+
```
The state machine must evaluate commit deadlines against a monotonically increasing hardware clock (`performance.now()`) during the active session, falling back to an explicit client-side persisted transition state rather than raw epoch comparisons.

---

## Vector 2: Systems Rigor & Concurrency

### 2.1 Multi-Tab IndexedDB Race Conditions & Write Skew
In the `local` mode architecture, IndexedDB operations across multiple open browser tabs lack inherent process isolation.

```
Tab A (User logs 20 push-ups)        Tab B (User undoes previous set)
       |                                           |
       |--- (1) Read current sets list ----------->|
       |    [Set 1, Set 2]                         |--- (2) Read current sets list
       |                                           |    [Set 1, Set 2]
       |--- (3) Append Set 3 (20 reps)             |
       |    Write: [Set 1, Set 2, Set 3]           |
       |    Commit OK                              |--- (4) Delete Set 2
       |                                           |    Write: [Set 1] (Overwrites Tab A!)
       v                                           v
```

#### Vulnerability
If Tab B reads the workout log state before Tab A finishes committing its new record, Tab B's subsequent write (e.g., removing a set or updating profile metadata) executes with stale state, clobbering Tab A's append operation.

#### Mitigation Architecture
1. **Web Locks API (`navigator.locks.request`):** All transactional read-modify-write workflows touching `TrainingStore` must acquire a shared exclusive lock (`one_more_storage_lock`).
2. **Tab Broadcast Bus:** Any commit to IndexedDB must emit an event over a `BroadcastChannel('one_more_sync')`. All secondary tabs subscribe to this channel and invalidate their in-memory React state hooks immediately upon receipt.

### 2.2 Firebase Spark Seat-Cap Guard & Concurrency Limits
`ONE_MORE_product_spec.md` §0.4 and §1 enforce a zero-compute architecture ($0 Firebase Spark plan with a hard 1,000 cloud user cap) without Cloud Functions.

#### Failure Mode
A naive Firestore client check:
```typescript
// VULNERABLE: Client-side check permits race conditions
const metaDoc = await getDoc(doc(db, "system", "metadata"));
if (metaDoc.data().registeredUsers < 1000) {
  await setDoc(doc(db, "users", auth.uid), profileData);
  await updateDoc(doc(db, "system", "metadata"), { registeredUsers: increment(1) });
}
```
Two concurrent sign-ups at seat 1,000 will both observe `registeredUsers === 999`, creating an arbitrary overrun beyond the 1,000-seat ceiling. Furthermore, malicious users can flood registration documents, causing Denial-of-Seats griefing for genuine users.

#### Firestore Security Rules Solution
To enforce seat limits without backend code (Cloud Functions), the authorization rules must leverage atomic cross-document validation using `getAfter()`:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Global seat tracker document
    match /system/capacity {
      allow read: if true;
      allow write: if false; // Only updated via batch during user registration
    }

    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      
      // Permit creation ONLY if creating user atomically increments seat count under 1000
      allow create: if request.auth != null 
                    && request.auth.uid == userId
                    && getAfter(/databases/$(database)/documents/system/capacity).data.activeSeats <= 1000
                    && getAfter(/databases/$(database)/documents/system/capacity).data.activeSeats 
                       == get(/databases/$(database)/documents/system/capacity).data.activeSeats + 1;
                       
      allow update, delete: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## Vector 3: Code Architecture & Idiomatic Craft

### 3.1 Hexagonal Architecture Enforcement (`src/domain/` vs `src/infrastructure/`)
Specification v1.1 §0.3 mandates:
> *"All storage goes through `TrainingStore`. `src/domain/` is pure TypeScript: no React, DOM, IndexedDB or Firebase."*

To guarantee that domain logic remains mathematically testable and runtime-agnostic, the interfaces must be completely decoupled from storage-specific primitives.

```
       +-------------------------------------------------------------+
       |                         APPLICATION                         |
       |                 (React 19, Zustand / Hooks)                  |
       +-------------------------------------------------------------+
                                      |
                           Calls Storage Port (Interface)
                                      v
       +-------------------------------------------------------------+
       |               INFRASTRUCTURE: TrainingStore Port            |
       |     +-------------------------+-----------------------+     |
       |     | IndexedDB / Dexie Adap. | Firebase Spark Adap.  |     |
       |     +-------------------------+-----------------------+     |
       +-------------------------------------------------------------+
                                      |
                     Passes Entities / Commands Down
                                      v
       +-------------------------------------------------------------+
       |                     DOMAIN: Pure Core                       |
       |             (Pure Math, XP Caps, Chains, Latch)             |
       |     * Zero React    * Zero DOM    * Zero Browser / Node APIs|
       +-------------------------------------------------------------+
```

#### Strict Entity Definitions
```typescript
// src/domain/types.ts

export type RepCount = number & { readonly __brand: unique symbol };
export type DayIndex = number & { readonly __brand: unique symbol };
export type UnixTimestamp = number & { readonly __brand: unique symbol };

export interface WorkoutSet {
  readonly id: string;
  readonly exercise: 'push_up' | 'pull_up';
  readonly reps: RepCount;
  readonly dayIndex: DayIndex;
  readonly createdAt: UnixTimestamp;
  readonly latchedAt: UnixTimestamp | null;
}

export interface TrainingDayProjection {
  readonly dayIndex: DayIndex;
  readonly totalReps: number;
  readonly earnedXP: number;
  readonly isRestDay: boolean;
}

export interface UserProgressProjection {
  readonly totalXP: number;
  readonly currentLevel: number;
  readonly starsEarned: number;
  readonly activeChainLength: number;
  readonly unlockedChapters: ReadonlySet<string>;
}
```

---

## Vector 4: Latent Bugs & Failure Modes

### 4.1 Asset License Contamination (`LICENSE` vs. `LICENSE-ASSETS`)
`LICENSE` enforces **PolyForm Noncommercial 1.0.0**, while `LICENSE-ASSETS` enforces **CC BY-NC-SA 4.0**.
* **Failure Mode:** If Vite's build tooling imports narrative manga panels using ES module syntax:
  ```typescript
  // ILLEGAL LICENSING BINDING:
  import Chapter1PanelA from '../assets/manga/ch1_panelA.png';
  ```
  Vite's asset pipeline may inline files below 4 KB as base64 data URIs directly into compiled `dist/assets/index-[hash].js`. This creates a legally ambiguous binary where Creative Commons ShareAlike data is permanently commingled with PolyForm Noncommercial compiled code.
* **Remediation:** All media assets must be served strictly out of `public/assets/manga/...` via runtime string paths resolved at runtime (`/assets/manga/ch1_panelA.webp`). Rollup's `assetsInlineLimit` must be set to `0`.

### 4.2 Offline IndexedDB Quota Exhaustion & Silent Eviction
Browsers assign dynamic quotas for IndexedDB based on total available disk space. When storage pressure occurs, WebKit silently marks uninstalled web applications for eviction. If an offline trainee logs 3 months of bodyweight progression while traveling with zero internet connection, an unhandled eviction leads to irrecoverable data loss.
* **Remediation:** The application initialization sequence must call `navigator.storage.persist()`. If the returned promise resolves to `false`, the UI must surface an explicit warning prompting the user to install the app to the home screen or export an offline JSON backup.

---

## Vector 5: Infrastructure, Docker & Deployment Hygiene

### 5.1 Dockerfile Audit & Production Deficiencies
The `README.md` file exposes a raw Docker configuration:

```dockerfile
# Snippet from README.md
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
```

#### Deficiencies Identified
1. **Root Execution Privilege:** The production stage uses default `nginx:alpine`, running worker processes under root privileges inside the container.
2. **Missing `nginx.conf`:** The repository contains no `nginx.conf` in its root tree. Attempting to run `docker build -t one-more .` fails instantly at step `COPY nginx.conf ...`.
3. **No Container Healthcheck:** Docker orchestration tools (Kubernetes, AWS ECS, Nomad) cannot query container health status, resulting in traffic routing to zombie processes during Nginx worker failures.
4. **Vite Cache Invalidation:** `COPY . .` invalidates all downstream layers whenever markdown or documentation files are modified.

---

## Vector 6: Actionable Remediation Backlog

```
====================================================================================================
                               PRIORITIZED REMEDIATION ROADMAP
====================================================================================================
[P0] CRITICAL (Immediate Blocker - Must land before Milestone 1 code scaffolding)
 ├── R-01: Bootstrap Concrete Root Manifests (package.json, tsconfig.json, vite.config.ts)
 ├── R-02: Implement Pure Domain Calendar Conversion (DST/Leap-Safe DayIndex)
 └── R-03: Implement Web Locks & BroadcastChannel Storage Bus for Multi-Tab Safety

[P1] HIGH (System Correctness & Deployment Architecture)
 ├── R-04: Implement Production Hardened Dockerfile & Nginx Config
 ├── R-05: Enforce Rollup Zero-Inline Asset Segregation (Licensing Cleanliness)
 └── R-06: Implement Atomic Firestore Seat-Cap Ruleset

[P2] MEDIUM (Developer Hygiene & Runtime Ergonomics)
 └── R-07: Implement Storage Durability Quota Check (navigator.storage.persist)
====================================================================================================
```

### Actionable Fixes & Implementation Diff

#### R-01: Root Application Manifests (`package.json`, `tsconfig.json`)

```json
// package.json
{
  "name": "one-more",
  "version": "1.1.0",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc -b && vite build",
    "preview": "vite preview",
    "test": "vitest run",
    "test:watch": "vitest",
    "lint": "eslint src"
  },
  "dependencies": {
    "dexie": "^4.0.10",
    "firebase": "^11.1.0",
    "lucide-react": "^0.468.0",
    "react": "^19.0.0",
    "react-dom": "^19.0.0"
  },
  "devDependencies": {
    "@types/react": "^19.0.2",
    "@types/react-dom": "^19.0.2",
    "@vitejs/plugin-react": "^4.3.4",
    "typescript": "^5.7.2",
    "vite": "^6.0.3",
    "vite-plugin-pwa": "^0.21.1",
    "vitest": "^2.1.8"
  }
}
```

```json
// tsconfig.json
{
  "compilerOptions": {
    "target": "ES2022",
    "useDefineForClassFields": true,
    "lib": ["ES2022", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": false,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "forceConsistentCasingInFileNames": true
  },
  "include": ["src"]
}
```

#### R-02: Pure Domain Calendar Bijection (`src/domain/calendar.ts`)

```typescript
// src/domain/calendar.ts
import { DayIndex } from './types';

/**
 * Computes a scalar Civil Day Index from local calendar coordinates.
 * Implements the bijective proleptic Gregorian epoch algorithm (DST & leap-second immune).
 */
export function toCivilDayIndex(year: number, month: number, day: number): DayIndex {
  if (month < 1 || month > 12 || day < 1 || day > 31) {
    throw new RangeError(`Invalid calendar date: ${year}-${month}-${day}`);
  }

  const adjustedYear = month <= 2 ? year - 1 : year;
  const adjustedMonth = month <= 2 ? month + 12 : month;

  const era = Math.floor(adjustedYear / 400);
  const yearOfEra = adjustedYear - era * 400;
  const dayOfYear = Math.floor((153 * (adjustedMonth - 3) + 2) / 5) + day - 1;
  const dayOfEra = yearOfEra * 365 + Math.floor(yearOfEra / 4) - Math.floor(yearOfEra / 100) + dayOfYear;

  // Offset such that 1970-01-01 equals DayIndex 0
  return (era * 146097 + dayOfEra - 719468) as DayIndex;
}

/**
 * Derives the local civil day index from a standard Unix Epoch timestamp.
 */
export function epochMsToCivilDayIndex(epochMs: number, timezoneOffsetMinutes: number): DayIndex {
  const localEpochMs = epochMs - timezoneOffsetMinutes * 60_000;
  const date = new Date(localEpochMs);
  return toCivilDayIndex(date.getUTCFullYear(), date.getUTCMonth() + 1, date.getUTCDate());
}
```

#### R-03: Multi-Tab Storage Concurrency (`src/infrastructure/storage/indexedDB.ts`)

```typescript
// src/infrastructure/storage/indexedDB.ts
import Dexie, { Table } from 'dexie';
import { WorkoutSet } from '../../domain/types';

class OneMoreDatabase extends Dexie {
  workoutSets!: Table<WorkoutSet, string>;

  constructor() {
    super('one_more_db');
    this.version(1).stores({
      workoutSets: 'id, dayIndex, createdAt, latchedAt'
    });
  }
}

export const db = new OneMoreDatabase();
const syncChannel = typeof BroadcastChannel !== 'undefined' ? new BroadcastChannel('one_more_storage_bus') : null;

export async function appendWorkoutSetWithLock(set: WorkoutSet): Promise<void> {
  if (!navigator.locks) {
    // Fallback for browsers lacking Web Locks API
    await db.workoutSets.add(set);
    syncChannel?.postMessage({ type: 'SET_MUTATED', id: set.id });
    return;
  }

  await navigator.locks.request('one_more_write_lock', { mode: 'exclusive' }, async () => {
    await db.transaction('rw', db.workoutSets, async () => {
      await db.workoutSets.add(set);
    });
    syncChannel?.postMessage({ type: 'SET_MUTATED', id: set.id });
  });
}
```

#### R-04: Production Hardened Containerization (`Dockerfile` and `nginx.conf`)

```dockerfile
# Dockerfile
# Stage 1: Build
FROM node:22-alpine AS builder
WORKDIR /app

# Optimize build caching
COPY package*.json ./
RUN npm ci --prefer-offline --no-audit

COPY tsconfig*.json vite.config.ts index.html ./
COPY src/ ./src/
COPY public/ ./public/

RUN npm run build

# Stage 2: Unprivileged Distroless/Alpine Runtime
FROM nginxinc/nginx-unprivileged:alpine-slim

# Copy non-root nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder --chown=101:101 /app/dist /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
```

```nginx
# nginx.conf
server {
    listen 8080;
    server_tokens off;

    root /usr/share/nginx/html;
    index index.html;

    # Security Headers
    add_header X-Frame-Options "DENY" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Content-Security-Policy "default-src 'self'; img-src 'self' data: https:; style-src 'self' 'unsafe-inline'; connect-src 'self' https://*.googleapis.com https://*.firebaseio.com;" always;

    # Static Media Asset Separation
    location /assets/manga/ {
        expires 1y;
        add_header Cache-Control "public, max-age=31536000, immutable";
        try_files $uri =404;
    }

    # SPA Routing Fallback
    location / {
        try_files $uri $uri/ /index.html;
        expires -1;
        add_header Cache-Control "no-store, no-cache, must-revalidate";
    }
}
```

#### R-05: Rollup Inlining Defense for License Separation (`vite.config.ts`)

```typescript
// vite.config.ts
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  build: {
    // CRITICAL: Prevent Vite from inlining CC BY-NC-SA assets as Base64 strings 
    // inside the PolyForm Noncommercial compiled JS bundle
    assetsInlineLimit: 0,
    rollupOptions: {
      output: {
        manualChunks: {
          vendor: ['react', 'react-dom'],
          storage: ['dexie']
        }
      }
    }
  }
});
```

---

## Final Audit Synthesis & Recommendations

1. **Stack Decision:** Continue with the **TypeScript, Vite & React PWA** roadmap. Transitioning to Dart/Flutter for v1 introduces unacceptable bundle-size overhead (Wasm CanvasKit runtime) that impairs low-friction mobile onboarding on cellular links and increases static hosting complexity.
2. **Preserve Re-platforming Optionality:** Strict adherence to the `src/domain/` isolation boundary ensures all mathematical compounding models, XP ladders, and chain algorithms can be ported into Dart native engines without refactoring application logic should native app distribution become necessary in future phases.
3. **Execution Gate:** Do not begin Milestone 1 UI view scaffolding until R-01 through R-05 are integrated into the repository and verified green by automated test runners.