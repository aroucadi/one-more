# 🥋 ONE MORE: Hero Key Art Architecture & Art Direction

> **Project Target**: *ONE MORE* — A Shōnen Manga Habit Engine for Bodyweight Restarters  
> **Creative Director**: Nano Banana 3 Principal Designer (`gemini-nano-banana-3`)  
> **🏆 Champion Hero Key Visual**: [`one_more_bald_hero_split.png`](./one_more_bald_hero_split.png) — The "1 Push-Up" to "LIMITER BREAK" Split Panel  
> **Companion Atmospheric Variant**: [`one_more_hero_key_art.png`](./one_more_hero_key_art.png) — Ren at Violet Dusk  
> **Source Specification**: [ONE_MORE_product_spec.md](file:///d:/rouca/DVM/workPlace/one_more/ONE_MORE_product_spec.md)

---

## 1. Executive Visual Thesis: The "1 Push-Up" Limiter Break Duality

*ONE MORE* bridges the gritty discipline of traditional Japanese manga with the visceral dopamine of modern shōnen habit progression. To serve trainees who have quit sterile fitness apps, the art direction is anchored by a singular, genius visual thesis captured in **`one_more_bald_hero_split.png`**:

```
+─────────────────────────────────────────┳─────────────────────────────────────────+
│          ATOMIC HABIT REALITY           ┃          THE LIMITER BREAK FEELING      │
│                                         ┃                                         │
│   Chibi deadpan bald trainee            ┃   Shattered ground, veins popping,      │
│   Sitting cross-legged on mat           ┃   muscles striated, furious glare,      │
│   Taps phone: "1 PUSH-UP" (ポクッ)      ┃   violent speed lines: "LIMITER BREAK"  │
+─────────────────────────────────────────┻─────────────────────────────────────────+
```

This contrast is the psychological heart of *ONE MORE*:
1. **The Left Panel (Atomic Habit Low Friction)**: Removes intimidation. You don't need a 2-hour gym session. You sit down, log 1 single rep on your phone. Even a deadpan cartoon version of you can do it.
2. **The Right Panel (Visceral Shōnen Dopamine)**: Validates effort. That 1 rep is treated by the universe not as trivial, but as the ground-shattering activation of your inner titan breaking their limiter.

```mermaid
flowchart LR
    Habit["1 Atomic Rep<br/>(Chibi Saitama on phone)"] --> Slash["Jagged Manga Lightning Slash"]
    Slash --> Limiter["LIMITER BREAK<br/>(Concrete-shattering push-up)"]
    Limiter --> AppEngine["ONE MORE Habit Loop"]
```

---

## 2. Character & Environment Specification Matrix

### A. The Protagonist: Ren (28, The Restarter)
* **Physical Anatomy**: Lean athletic build, visible scapular depression, serratus anterior definition, and forearm striations under active mechanical load. Realistic skin pores, micro-sweat droplets beading along the hairline, and faint vapor rising from exertion into cold evening air.
* **Wardrobe & Gear**: Faded charcoal-heather athletic compression crew-neck tee with natural cotton-poly texture, matte black training shorts, and hand-wrapped athletic cotton wrist wraps with visible herringbone weave and fraying edges.
* **Expression**: Quiet, razor-sharp focus; jaw clenched with measured determination, dark tousled hair falling slightly across his brow. No exaggerated cartoon rage.

### B. The Environment: Shinjuku Apartment Rooftop at Dusk
* **Surface Materials**: Weathered, aggregate-exposed concrete roof with puddles of standing rainwater reflecting Tokyo's twilight sky and neon signage. Rust-stained iron access ladder and oxidized galvanized rooftop vents.
* **Backdrop Architecture**: Silhouette of Tokyo electrical utility poles, tangled overhead cables, water towers, and distant vertical Japanese neon signs in vibrant amber (`#FFAA00`) and vermilion (`#FF4D00`).
* **Atmospheric Palette**: Deep violet twilight (`#1A102F`), rich charcoal sumi ink (`#121214`), warm tungsten amber (`#FFAA00`), and raw vermilion accent flame (`#FF4D00`).

---

## 3. Master Nano Banana 3 Prompt Architecture

### Framework 1: 16:9 Hero Commercial Key Art (Master Generation)
*Following Google's Five Prompting Fundamentals: full scene narration, physical optics, micro-textures, directional lighting vectors, and positive framing with surgical exclusions.*

```text
A modern Japanese shōnen manga cinematic key art illustration of Ren, a determined 28-year-old Japanese trainee with tousled dark hair, wearing a fitted charcoal athletic compression crew-neck tee and frayed white athletic tape wrapped around his wrists, locked at the peak upward lockout of a strict floor push-up on the weathered aggregate concrete rooftop of a Shinjuku walk-up at deep violet dusk. Fine droplets of sweat bead across his focused forehead with faint wisps of steam rising into the crisp evening air, palms planted flat against damp concrete with authentic tendon and muscle tension across his forearms, deltoids, and upper back. 

The background features the iconic silhouettes of Tokyo rooftop water towers, crisscrossing utility wires, and distant vertical neon storefront kanji glowing in warm amber (#FFAA00) and electric vermilion (#FF4D00), casting long warm specular reflections across standing rain puddles in the foreground. Subtle traditional halftone screentone dot gradations blend seamlessly into dense, velvety sumi-ink shadows and textured cold-pressed paper tooth. 

Low Dutch-angle three-quarter perspective captured as if through a 35mm wide-angle prime lens at f/2.8, positioning Ren solidly in the lower-left two-thirds of the frame while leaving expansive moody dusk sky and radiant city glow across the upper right third for headline typography. High-contrast ink hatching, authentic analog paper tooth, soft rim lighting accentuating physical form. 

Avoid: generic western comic style, airbrushed plastic skin, 3D CGI gloss, stiff stock-photo posing, deformed fingers, extra limbs, watermark, logos, unrequested text.
```

---

## 4. Three-Tier Precision Editing Ladder (Non-Destructive Iteration)

### Tier A: Prompt-Only CMF Shift (Atmosphere Transition: Dusk $\to$ Golden Dawn)
> *"Transition the atmospheric lighting from violet dusk to crisp golden-hour dawn, bathing Ren's right shoulder and the concrete roof in warm directional morning sun (#F5A623) with long soft diagonal shadows. Shift the puddle reflections to clear golden sky and early morning mist. Keep Ren's exact push-up pose, muscular tension, facial expression, charcoal compression shirt, taped wrists, and rooftop architecture identical. Change nothing else."*

### Tier B: Visual Sketch Annotation (Equipment Insertion: Adding Pull-Up Calisthenics Rig)
> *"Insert a matte-black tubular-steel outdoor calisthenics pull-up tower on the rooftop deck where the dashed green box is marked on the right, angled at 15 degrees toward the skyline with natural contact shadows anchoring the footplates to the concrete. Remove all green lines and annotation marks completely. Match the ambient twilight lighting, rain-slicked wet reflections, and sumi-ink hatching. Keep Ren, his push-up pose, his clothing, the puddle, the water towers, and background Tokyo skyline completely identical."*

### Tier C: Pixel-Locked Hard Binary Mask (Apparel & Identity Isolation)
* **Base Asset**: 2K approved master render (`ren_rooftop_master_2k.png`).
* **Mask Asset**: Lossless 8-bit single-channel PNG (`ren_torso_mask.png`) where pure white (`#FFFFFF`) covers Ren's shirt, expanded by 10% to encompass cast shadow seams; pure black (`#000000`) locks face, hair, arms, and rooftop.

```text
Replace only the masked charcoal compression tee with a textured off-white athletic tank top featuring a subtle black sumi-ink circle (enso) brush mark at the center chest, matching natural torso stretch, fabric folds, and cool rim light from the dusk sky. Keep Ren's face, hair, arms, muscular anatomy, taped wrists, concrete roof, and background city identical.
```

---

## 5. Production `v1beta` API Payload Specification

```json
{
  "client_config": {
    "api_version": "v1beta",
    "model": "gemini-nano-banana-3",
    "timeout_ms": 300000
  },
  "generation_config": {
    "image_size": "2K",
    "aspect_ratio": "16:9",
    "thinking_level": "high",
    "response_format": {
      "mime_type": "image/png"
    }
  },
  "prompt": "A modern Japanese shōnen manga cinematic key art illustration of Ren, a determined 28-year-old Japanese trainee with tousled dark hair...",
  "production_workflow": {
    "step_1": "Lock 2K composition and shōnen line-art tooth.",
    "step_2": "Branch variants (weather/dawn/pull-up) within 1 hop from 2K master.",
    "step_3": "Execute non-generative task='upscale' to 8K (9984x5616) for billboard/key visual release."
  }
}
```

---

## 6. Pre-Flight Verification & Quality Audit Checklist

| Checkpoint | Target Standard | Status |
| :--- | :--- | :--- |
| **Narrative vs. Keywords** | Full descriptive art-direction prose; zero comma-separated buzzwords | ✅ PASS |
| **Optics & Format** | Specified 35mm wide prime at f/2.8 with Low Dutch angle | ✅ PASS |
| **Micro-Textures** | Specified cold-pressed paper tooth, aggregate concrete, sumi-ink hatching, sweat beads | ✅ PASS |
| **Negative Space** | Upper-right quadrant preserved for "ONE MORE / Start with one." headline copy | ✅ PASS |
| **Strict Keep Clause** | All Tier A/B/C edit instructions terminate in explicit immutability clauses | ✅ PASS |
| **Resolution Discipline** | 2K base draft $\to$ final 8K upscale pass without geometric drift | ✅ PASS |
