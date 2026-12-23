# 🥋 ONE MORE

> *A manga-style push-up and pull-up app, built with Flutter, where small, repeated effort becomes a superpower. Source-available, free for noncommercial use, self-hostable.*

[![Status: GO for M1](https://img.shields.io/badge/Status-Spec_v1.3_(GO_for_M1)-brightgreen.svg)](./ONE_MORE_product_spec.md)
[![Code License: PolyForm Noncommercial](https://img.shields.io/badge/Code_License-PolyForm_Noncommercial-blue.svg)](LICENSE)
[![Assets: CC BY-NC-SA 4.0](https://img.shields.io/badge/Assets_License-CC_BY--NC--SA_4.0-lightgrey.svg)](LICENSE-ASSETS)
[![Flutter](https://img.shields.io/badge/Flutter-Multi--Platform-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)

> 📖 **Authoritative Specification:** [`ONE_MORE_product_spec.md`](./ONE_MORE_product_spec.md) (**v1.3** — Single Source of Truth).  
> 🥋 **Stamina Engine & Manga Guide:** [`docs/STAMINA_EXPERIENCE_GUIDE.md`](./docs/STAMINA_EXPERIENCE_GUIDE.md) (Creative Direction & Habit Psychology).  
> 🎨 **Design System & UI Benchmark:** [`docs/DESIGN.md`](./docs/DESIGN.md) (Tokens & Flutter Presentation Spec).  
> 🏛️ **Architecture Blueprint:** [Product & Build Specification v1.3](./ONE_MORE_product_spec.md).  
> 🔍 **Audits History:** [`docs/audits/`](./docs/audits/README.md) (Latest: `2026-12-17` deep audit).

---

## 📖 The Vision

Anyone can build real physical capability through daily discipline. Most fitness applications fail users by front-loading complexity, guilt-tripping missed sessions, or demanding 45-minute daily commitments that quickly burn out beginners.

**ONE MORE** turns bodyweight progression into an unfolding manga narrative:
* **The Secret is Showing Up**: Inspired by the pure compounding of daily repetition. 1% better every day multiplies into 37x over a year ($1.01^{365} \approx 37.8$).
* **Two-Minute Rule**: Exactly **1 rep counts as showing up**.
* **Never Miss Twice**: One missed day dims your training flame; missing two consecutive days resets the active chain, but time and missed days **never lower your earned level, stars, or story progress** (only your own undo or delete can correct logged sets).
* **Zero Guilt, Zero Shame**: Rest days are part of the training cycle. No crying mascots, no negative reinforcement.

---

## 🎯 Strategic Positioning (*Obviously Awesome*)

```
Alternatives -> Unique Attributes -> Value Themes -> Target Market -> Market Category -> Trends
```

| Component | Strategic Definition for ONE MORE |
|---|---|
| **Market Category** | **"A Shōnen Manga Habit Engine for Bodyweight Restarters."** |
| **Competitive Alternatives** | 1. Heavy gym apps with 45-minute daily burdens (user quits after 4 days from overwhelm).<br>2. Apple Notes / paper logs (friction too high).<br>3. Doing nothing / doom-scrolling excuses. |
| **Unique Attributes** | • **Two-Minute Rule:** Exactly 1 rep preserves the habit and counts as showing up.<br>• **Never Miss Twice:** 1 miss dims the flame; zero guilt copy; missed days never lower earned progress (undo allows correcting typos).<br>• **Mirror Manga Story:** An original 12-chapter manga story where Ren's training mirrors your real reps.<br>• **Zero Account Friction:** 100% offline-first via Drift SQLite; no mandatory sign-up gates. |
| **Core Value Themes** | **Zero-Guilt Consistency** (shame-free restart), **Visceral Shōnen Dopamine** (screentone impact panels & level progression), and **Extreme Low Friction** (<90s to first rep, 3 taps to log). |
| **Target Trainees** | Beginners and casual trainees who repeatedly quit traditional fitness trackers. |
| **Macro Trends** | Cultural resonance of manga discipline aesthetics combined with behavioral micro-habit compounding (*Atomic Habits*). |

---

## ✨ Features

- ⚡ **Lightning Fast Logging**: Returning athletes log a completed set in **3 taps or fewer**; first rep logged in under 90 seconds from install.
- 📱 **Multi-Platform Native Experience**: 95%+ shared codebase across Web PWA, Android, iOS, and Desktop powered by Dart & Flutter.
- 📖 **Original Story Progression**: Follow Ren's journey from an exhausted rooftop beginner in Greyhollow to elite mastery across illustrated manga panels.
- 🛡️ **Dual-Mode Architecture**:
  - `local`: 100% offline and device-contained via Drift SQLite (WAL mode on native; Wasm on web). Zero cloud account, zero tracking.
  - `firebase`: Multi-device sync powered strictly by Firebase's free Spark plan ($0/month) with a 1,000-seat capacity guard.
- 🧪 **Pure Deterministic Game Core**: `packages/domain/` is a pure Dart package with zero Flutter/Firebase dependencies, enforcing safe integer arithmetic and DST-safe UTC calendar indexing.

---

## 🚀 Quick Start

### Prerequisites
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
* [Dart SDK](https://dart.dev) 3.x+

### Local Development
```bash
# 1. Clone the repository
git clone https://github.com/aroucadi/one-more.git
cd one-more

# 2. Get packages
flutter pub get

# 3. Run pure domain unit tests
cd packages/domain
dart test
cd ../..

# 4. Start local development (runs in 'local' guest mode by default)
flutter run -d chrome    # or an Android, iOS, or desktop device
```

---

## 🛠️ Self-Hosting Guide

ONE MORE is engineered to run anywhere static files or Flutter apps can be served.

### Environment Configuration
Copy `env.example.json` to `env.json`:

```json
{
  "BACKEND": "local",
  "FIREBASE_API_KEY": "",
  "FIREBASE_AUTH_DOMAIN": "",
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_SENDER_ID": ""
}
```

### Option A: Hardened Docker Container (Nginx Unprivileged)
A production-grade, non-root multi-stage Docker build is provided:
```bash
docker build -t one-more:latest \
  --build-arg BACKEND=local .

docker run -p 8080:8080 one-more:latest
```
Access at `http://localhost:8080` (healthcheck at `/healthz`).

### Option B: Static Web Build & Workbox Service Worker
```bash
flutter build web --release --no-web-resources-cdn --dart-define-from-file=env.json
npx workbox-cli generateSW workbox-config.js
```

---

## ⚖️ License & Originality

### Legal & Intellectual Property
* **Source-Available**: The codebase is licensed under the **[PolyForm Noncommercial License 1.0.0](LICENSE)**. Free for personal use, noncommercial study, community fitness groups, charities, and educational institutions.
* **Creative Assets**: Manga illustrations, story chapters, character lore, and sound designs are licensed under **[CC BY-NC-SA 4.0](LICENSE-ASSETS)**.
* **Dual-License Annotations**: Defined in machine-readable format via **[`REUSE.toml`](REUSE.toml)**.
* **Name & Trademark**: "ONE MORE" and associated logos are reserved.

### Attribution Notice
*ONE MORE* is an independent original project created by Alaaeddine Roucadi.  
**Unofficial.** Not affiliated with, endorsed by, or authorized by the creators or publishers of *One Punch Man*. All characters (including Ren), story chapters, visual artworks, and dialogue are strictly original creations.

---

## 🤝 Contributing
Contributions that respect the product spec and offline-first ethos are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for architecture guidelines, code conventions, and pull request workflows.
