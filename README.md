# 🥋 ONE MORE

> *A manga-style push-up and pull-up PWA where small, repeated effort becomes a superpower. Source-available, free for noncommercial use, self-hostable.*

[![Status: In Development](https://img.shields.io/badge/Status-In_Development_(Spec_v1.1_Review)-orange.svg)](#)
[![License: PolyForm Noncommercial](https://img.shields.io/badge/Code_License-PolyForm_Noncommercial-blue.svg)](LICENSE)
[![Assets: CC BY-NC-SA 4.0](https://img.shields.io/badge/Assets_License-CC_BY--NC--SA_4.0-lightgrey.svg)](LICENSE-ASSETS)
[![PWA Ready](https://img.shields.io/badge/PWA-Offline_First-success.svg)](#)
[![TypeScript](https://img.shields.io/badge/TypeScript-Strict-blue.svg)](#)

> 🚧 **Work in Progress**: This repository is currently in the active specification review and pre-code phase. Core application scaffolding begins in Milestone 1.

---

## 📖 The Vision

Anyone can build real physical capability through daily discipline. Most fitness applications fail users by front-loading complexity, guilt-tripping missed sessions, or demanding 45-minute daily commitments that quickly burn out beginners.

**ONE MORE** turns bodyweight progression into an unfolding manga narrative:
* **The Secret is Showing Up**: Inspired by the pure compounding of daily repetition. 1% better every day multiplies into 37x over a year ($1.01^{365} \approx 37.8$).
* **Two-Minute Rule**: Exactly **1 rep counts as showing up**.
* **Never Miss Twice**: One missed day dims your training flame; missing two consecutive days resets the active chain, but your earned stars, levels, and story progress **never decrease**.
* **Zero Guilt, Zero Shame**: Rest days are part of the training cycle. No crying mascots, no negative reinforcement.

---

## ✨ Features

- ⚡ **Lightning Fast Logging**: Returning athletes log a completed set in **3 taps or fewer**; first rep logged in under 90 seconds from install.
- 📱 **Installable Offline-First PWA**: Trains with you in the park, on a rooftop, or deep underground. Local changes queue instantly and sync seamlessly when reconnected.
- 📖 **Original Story Progression**: Follow Ren's journey from an exhausted rooftop beginner in Greyhollow to elite mastery across illustrated manga panels.
- 🛡️ **Dual-Mode Architecture**:
  - `local`: 100% offline and browser-contained via IndexedDB. Zero cloud account, zero tracking.
  - `firebase`: Multi-device sync powered strictly by Firebase's free Spark plan with a fixed public capacity guard.
- 🧪 **Pure Deterministic Game Logic**: Progression math, streaks, and XP formulas reside in decoupled, test-driven TypeScript libraries.

---

## 🚀 Quick Start

### Prerequisites
* [Node.js](https://nodejs.org/) v20+ or v22 LTS
* `npm` v10+

### Local Setup
```bash
# 1. Clone the repository
git clone https://github.com/aroucadi/one-more.git
cd one-more

# 2. Install dependencies
npm ci

# 3. Start local development (Runs in 'local' guest mode by default)
npm run dev

# 4. Open in browser
# http://localhost:5173
```

---

## 🛠️ Self-Hosting Guide

ONE MORE is engineered to run anywhere static files can be served.

### Mode Selection
Configure `.env` prior to building:

```env
# Mode: 'local' (static guest mode) or 'firebase' (cross-device sync)
VITE_BACKEND=local

# Firebase credentials (only required if VITE_BACKEND=firebase)
VITE_FIREBASE_API_KEY=
VITE_FIREBASE_AUTH_DOMAIN=
VITE_FIREBASE_PROJECT_ID=
VITE_FIREBASE_APP_ID=
```

### Option A: Docker (Self-Hosted VPS / Nginx)
```dockerfile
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
Run behind a reverse proxy providing HTTPS (e.g. Caddy, Traefik, or Nginx with Let's Encrypt).

### Option B: Cloud Hosting
Build command: `npm ci && npm run build`  
Publish directory: `dist`

| Provider | Configuration Note |
|---|---|
| **Google Firebase Hosting** | Single-page app rewrite in `firebase.json` (`firebase deploy`) |
| **Vercel** | Single-page rewrite in `vercel.json` |
| **Cloudflare Pages** | Automated single-page fallback |
| **AWS Amplify / S3** | 200 rewrite rule to `/index.html` |

---

## ⚖️ License & Originality

### Legal & Intellectual Property
* **Source-Available**: The codebase is licensed under the **[PolyForm Noncommercial License 1.0.0](LICENSE)**. Free for personal use, noncommercial study, community fitness groups, charities, and educational institutions.
* **Creative Assets**: Manga illustrations, story chapters, character lore, and sound designs are licensed under **[CC BY-NC-SA 4.0](LICENSE-ASSETS)**.
* **Name & Trademark**: "ONE MORE" and associated logos are reserved.

### Attribution Notice
*ONE MORE* is an independent original project created by Alaaeddine Roucadi.  
**Unofficial.** Not affiliated with, endorsed by, or authorized by the creators or publishers of *One Punch Man*. All characters (including Ren), story chapters, visual artworks, and dialogue are strictly original creations.

---

## 🤝 Contributing
Contributions that respect the product spec and offline-first ethos are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for architecture guidelines, code conventions, and pull request workflows.
