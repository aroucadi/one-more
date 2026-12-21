# 🎨 ONE MORE: Nano Banana 3 Art Direction & Brand Architecture

> **Companion System**: Originating from conversation `28dec817-1282-41eb-a67f-2e35f23d115c` (*"Nano Banana 3 Brand System And Prompt Architecture"*).  
> **Creative Engine**: Google Nano Banana 3 (`gemini-nano-banana-3`)  
> **Target Product**: *ONE MORE* — Shōnen Manga Habit Engine for Bodyweight Restarters

---

## 📚 Document Index & Production Pipelines

### 1. 🏆 [The Champion Hero Key Visual: The Bald Hero Split Panel](./one_more_bald_hero_split.png)
> **The Definitive Visual Anchor of ONE MORE**: [`one_more_bald_hero_split.png`](./one_more_bald_hero_split.png) (also in [`assets/one_more_bald_hero_split.png`](../../assets/one_more_bald_hero_split.png)).
- **The Core Duality (Meme & Shōnen Reality)**: Captures the exact psychological soul of the app—the hilarious, relatable contrast between showing up for 1 tiny atomic rep and the internal god-tier feeling of breaking your limiter.
  - **Left Panel (Atomic Habit Reality)**: Chibi, deadpan Saitama in yellow tee & red gloves sitting cross-legged on a training mat, casually tapping `1 PUSH-UP` on his smartphone (`ポクッ / POKU` sound effect, nervous sweat beads).
  - **The Split Boundary**: Dynamic, high-voltage jagged black manga lightning slash splitting reality in two.
  - **Right Panel (The LIMITER BREAK Feeling)**: Berserk, hyper-muscular inked Saitama locking out an earth-shattering push-up, concrete exploding beneath his fists, violent speed lines, and thunderous block typography: **LIMITER BREAK**.
- **Companion / Atmospheric Lore Variant**: [`one_more_hero_key_art.png`](./one_more_hero_key_art.png) (Ren on the Shinjuku dusk rooftop).
- **Architecture & Prompts**: [`ONE_MORE_hero_key_art_direction.md`](./ONE_MORE_hero_key_art_direction.md).

### 2. ⚡ [2.5D Parallax Splash & Layered SVG Pipeline](./ONE_MORE_2_5D_splash_and_svg_pipeline.md)
- **Flutter Web Cold-Start Solution**: Instant interactive 2.5D CSS parallax splash masking CanvasKit/Wasm initial load (`flutter-first-frame`).
- **4-Layer Scene Decomposition**:
  - *Layer 0 (Base Depth)*: Inpainted Tokyo skyline plate with twilight gradient and neon signage.
  - *Layer 1 (Mid-Back Depth)*: Transparent RGBA concrete rooftop deck, puddles, and water tower.
  - *Layer 2 (Focal Subject)*: Transparent RGBA silhouette of Ren in peak lockout push-up press.
  - *Layer 3 (Foreground Accent)*: Dynamic flying sumi-ink brush splatters, vapor wisps, and glowing amber embers.
- **Live SVG Achievement Layering**: Modular `image/svg+xml` posters with live editable `<text>` elements for streaks and daily boss victories.

### 3. 🔥 ["Never Miss Twice" Habit Badge & Merch Cutouts](./ONE_MORE_habit_badge_cutout_stickers.md)
- **Behavioral Psychology**: The Habit Flame burns bright on normal days, dims to embers on missed days, and roars back on any comeback rep (Two-Minute Rule).
- **Emblem Formula**: Sumi-e Enso circle + Rising Vermilion Flame (`#FF4D00`/`#FFAA00`) + Athlete pull-up lockout silhouette + Circular tracked sans-serif arc text.
- **True Alpha Die-Cut Stickers**: RGBA PNG with 4mm white vinyl contour border, zero cast shadows, pure transparent voids.
- **Physical Merchandise**: Ghost-mannequin studio cutouts for 240 GSM charcoal heavyweight training tees and trainee herringbone wrist wraps.

---

## 🖥️ Interactive Showcase
- **Visual Studio Showcase**: Open [`one_more_visual_showcase.html`](./one_more_visual_showcase.html) in your browser to test:
  1. Interactive habit flame state transitions (`ACTIVE`, `EMBER`, `ROARING`, `FROZEN`).
  2. 2.5D layered parallax perspective slider.
  3. Official CMF color token swatches and contrast audit.
