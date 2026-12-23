# 🥋 The Stamina Engine & Manga Experience Guide: ONE MORE

> **"Yeah buddy! Lightweight baby! Ain't nothin' to it but to do it!"** — Ronnie Coleman  
> **"Just one. That counted. Help Ren stand up."** — Greyhollow Chapter 1  
> **Brand Identity:** Shōnen Manga Habit Engine for Bodyweight Restarters  
> **Companion Specs:** [`ONE_MORE_product_spec.md`](../ONE_MORE_product_spec.md) | [`docs/DESIGN.md`](./DESIGN.md) | [`docs/notes/positioning-strategy.md`](./notes/positioning-strategy.md) | [`docs/art_direction/`](./art_direction/)

---

## 1. Executive Manifesto: Heavy Weight, Unstoppable Discipline

Traditional fitness trackers treat your body like an accounting spreadsheet: cold calendars, clinical blue progress bars, and punishing streak counters that humiliate you the second life gets in the way.

**ONE MORE destroys that paradigm.**

We channel the raw, visceral grit of high-stakes Shōnen action manga and legendary gym discipline. Every single rep logged in this app is not data entry—it is a **decisive panel drawn in your training arc**. 

When Sam (the Restarter) is exhausted after a 10-hour shift and drops to the carpet to do **one single push-up**, the app doesn't hit him with a generic "Goal 1/20". It hits him with the weight of an epic comeback: Ren dropping onto the wet asphalt of Greyhollow under a flashing neon streetlamp, grinding his teeth, and pushing up with the caption:
> *"Just one. That counted."*

That single micro-moment transforms a perceived failure into an act of heroic willpower.

### 1.1 The Visual Anchor: The "1 Push-Up" Limiter Break Duality

The ultimate mascot and visual North Star of this psychology is embodied in [`one_more_bald_hero_split.png`](../assets/one_more_bald_hero_split.png):

```
+─────────────────────────────────────────┳─────────────────────────────────────────+
│       ATOMIC HABIT REALITY (LEFT)       ┃     SHŌNEN TRANSMUTATION (RIGHT)        │
│                                         ┃                                         │
│   Casual deadpan Saitama on mat         ┃   Earth-shattering push-up lockout,     │
│   Tapping "1 PUSH-UP" on phone (ポクッ)  ┃   concrete exploding, veins bulging:    │
│   Zero friction, 10 seconds, low bar    ┃   "LIMITER BREAK!"                      │
+─────────────────────────────────────────┻─────────────────────────────────────────+
```

This split panel is the core engine of the app:
- **Left Side:** Makes starting trivial. 1 push-up. Deadpan, funny, zero intimidation.
- **Right Side:** Rewards the effort with mythic, raw power. You broke your mental limiter.

---

## 2. The Manga Narrative Engine: "Mirroring" as Core Gameplay

The central game mechanic of *ONE MORE* is **parasocial mirroring**: the trainee is not an observer reading about Ren; **the trainee is co-authoring Ren's journey with their own sweat**.

```
+-------------------------------------------------------------------------+
|                          THE PARASOCIAL MIRROR                          |
|                                                                         |
|   TRAINEE'S ACTION                          REN'S NARRATIVE (GREYHOLLOW)|
|   ----------------                          ----------------------------|
|   Drops to floor for 1 rep          ----->  Ren rises from wet asphalt  |
|   Logs push variant W=1 (Wall)      ----->  Ren struggling, grimacing   |
|   Logs pull variant W=5 (Towel)     ----->  Dynamic speed lines, grit   |
|   Logs set after a missed day       ----->  Embers reignite; Comeback   |
|   Hits 4 goal days in a week        ----->  Weekly Beast SHATTERED      |
+-------------------------------------------------------------------------+
```

### 2.1 Narrative Scaling with Exercise Weight ($W \in [1, 8]$)
Lore strictly matches labor:
- **$W = 1$ (Wall push-up / Bar hang):** Ren in his worn grey hoodie, exhausted, shaking, but refusing to stay down. Minimalist ink, heavy cross-hatching.
- **$W = 4$ (Standard push-up / Strict pull-up):** Clean, crisp lines, athletic form, determined gaze. Ren has found his rhythm at Auntie Mo’s rusty park bar.
- **$W = 8$ (Muscle-up / One-arm push-up):** Explosive screentones, speed lines, double-page impact composition, visual shockwaves.

### 2.2 Psychological Monsters: The Real-World Friction Beasts
The bosses of *ONE MORE* are not generic fantasy dragons; they are direct physical manifestations of the mental resistance trainees battle every day:

| Beast Name | Real-World Friction It Manifests | Defeat Condition in App | Aesthetic |
| :--- | :--- | :--- | :--- |
| **Snooze Slime** | Hitting snooze, morning friction, lethargy | Logging any set before 10:00 AM | Amorphous sludge dissolving under a bright white punch |
| **Scroll Serpent** | Doomscrolling on social media instead of training | Opening the app and logging 1 set | Coiling digital wire serpent severed by ink slash |
| **Guilt Hound** | The shame and spiral after missing a workout day | Defeated by the **Never Miss Twice** comeback rep | A shadowy beast that retreats into smoke when embers flare |
| **Couch Golem** | Inertia, heavy legs, evening exhaustion | Completing 1 set after 7:00 PM | Cracking stone titan shattering under a single palm strike |

### 2.3 The Serialized "To Be Continued" Hook (Zeigarnik Effect)
The narrative is never dumped all at once. Pacing is strictly serialized:
1. **Per Logged Set:** Trainee unlocks **one impact micro-panel** (visual confirmation of effort).
2. **Daily Goal Met:** Trainee unlocks the **Chapter Title Card** and milestone panel.
3. **Weekly Monster Defeated (400 HP):** Trainee earns the **Beast Card** (added permanently to their `earnedCards` G-Set collection with unique lore).

---

## 3. Atomic Habits Embodied in Every Flutter Widget

James Clear's Four Laws of Behavior Change form the architectural foundation of the user interface:

### Law 1: Make It Obvious
- **The Zero-Friction Anchor:** The Home Screen opens directly onto the **Flame** and the **Rings**. Zero nested menus, zero onboarding walls.
- **Contextual Chapter Alerts:** Notifications (when enabled) never say *"Time to work out!"* They read like serialized manga drops:
  > *"Ren is standing by the rusty bar under the rain. Are you?"*

### Law 2: Make It Attractive (Temptation Bundling)
- **Temptation Bundling:** The *only* way to turn the page and reveal the next inked chapter panel is to log physical reps. The visual art is the immediate dopamine reward.
- **Tactile Ink Transitions:** Page transitions use a swift ink-splash or dynamic page-turn wipe that feels like opening a fresh volume of Shōnen Jump.

### Law 3: Make It Easy (The Two-Minute Rule)
- **The Two-Minute Rule is Absolute:** 1 rep preserves identity. Trainees are explicitly taught that doing 1 rep keeps the chain alive and defeats the day's friction.
- **3-Tap Rapid Rep Dial:** No soft keyboards. No typing numbers. Trainees tap `+1`, `+10`, `+25` or custom increments, tap **GO**, and put the phone down.
- **The 6-Second Ink-Smear Undo Grace Window:** If a trainee mistaps, a 6-second ink-smear countdown toast lets them reverse it instantly. *Mistakes are just drafts; we can redraw.*

### Law 4: Make It Satisfying
- **High-Visceral Kinetic Pops:** When logging a set, the screen responds with:
  - A stylized comic onomatopoeia (**`DOON!`** for push, **`HUP!`** for pull, **`BAM!`** for PRs) flashing for 0.5s with a white slash.
  - Sub-bass audio thud (low resonant taiko drum hit, off by default).
  - Subtle physical haptic pulse mimicking the impact of hands hitting the floor.

---

## 4. Gamification Without Toxicity

Most fitness apps weaponize fear, guilt, and streak-shaming. *ONE MORE* enforces **psychological safety and compounding momentum**.

```
+-------------------------------------------------------------------------+
|                  THE "NEVER MISS TWICE" FLAME AUTOMATON                 |
|                                                                         |
|        [LIT]                    [DIMMED]                  [UNLIT]       |
|    Roaring Fire            Smoldering Embers             Quiet Ash      |
|  "Flow & Momentum"       "Embers still hot.         "A spark is all     |
|                          One rep reignites it."      you need to start" |
|                                                                         |
|   Day 1-13: Trained ----> Day 14: Missed       ----> Day 15: Missed     |
|   (Chain: 14, LIT)        (Chain: 14, DIMMED)        (Chain: 0, UNLIT)  |
|                                                                         |
|                           [RECOVERY ACTION]                             |
|                           Day 15: Log 1 Rep                             |
|                           ----------------> Chain: 15, FLAME REIGNITES! |
+-------------------------------------------------------------------------+
```

### 4.1 The Smoldering Embers Mechanic
When a trainee misses a day, **the streak number does NOT drop to zero**.
- The flame dims to glowing charcoal embers.
- The copy reassures: *"You stumbled. The embers are hot. One rep reignites it."*
- This completely destroys the psychological **"What-the-Hell Effect"** (where a broken streak causes 80% of trainees to delete the app).

### 4.2 The $2 \times \text{goalXP}$ Daily Cap (Anti-Grind Invariant)
- If your goal is 20 push-ups, doing 200 push-ups on Sunday gives you at most **$2 \times \text{goalXP} + 20 = 100\text{ XP}$**.
- **Why this is genius:** It mathematically proves that **showing up every day** is the only way to level up. It prevents weekend-warrior burnout, overtraining injuries, and binge logging.

### 4.3 Tactical Collectibles for Lina (The Collector)
`earnedCards` are tactical badges with narrative flavor text:
- **"The Comeback Kid" Card:** Unlocked after successfully reigniting a dimmed flame via the Never Miss Twice rule.
  > *Flavor Text:* *"The ground is just a place to push off from. +5 XP on your first log after a miss."*
- **"Greyhollow Rainmaker" Card:** Unlocked after logging 10 consecutive training days in bad weather or after dark.

### 4.4 Ranks & Auras (Visual Identity Evolution)
As the user compounds total XP ($L = \lfloor\sqrt{\text{totalXP}/50}\rfloor + 1$):
- **Spark (Lv 1–4):** Tiny white spark.
- **Ember (Lv 5–9):** Warm orange glow.
- **Flame (Lv 10–14):** Rising orange fire.
- **Blaze (Lv 15–19):** Intense cyan/blue fire.
- **Comet (Lv 20–29):** Kinetic streak trail.
- **Star (Lv 30+):** Radiating gold aura field.

---

## 5. Visual & Sensory Design Language (The Flutter Blueprint)

The Flutter presentation layer must feel like an interactive manga artifact:

```
+-------------------------------------------------------------------+
| [Avatar] ONE MORE                                  [🔥 14D FLAME] |
+-------------------------------------------------------------------+
| ARC 01 // LIMITER BREAK                                    DAY 14 |
| CHAPTER 01: DAILY STAMINA ENGINE                                  |
+-------------------------------------------------------------------+
| +---------------------------------------------------------------+ |
| | [DYNAMIC SHŌNEN MANGA IMPACT PANEL]                           | |
| |                                                               | |
| | PANEL 01 // SHATTER                                           | |
| +---------------------------------------------------------------+ |
+-------------------------------------------------------------------+
| [ PUSH 100 (active) ] [ SIT 100 ] [ SQUAT 100 ] [ RUN 10K ]       |
+-------------------------------------------------------------------+
| PUSH 100 // TARGET                                       SET 04   |
|                             100 REPS                              |
|          [ +1 ]              [ +10 ]              [ +25 ]         |
+-------------------------------------------------------------------+
|                                                                   |
|             ⚡ DOON! LOG STAMINA  (Diagonal Hatch CTA)            |
|                                                                   |
+-------------------------------------------------------------------+
| [⚔️] DAILY BOSS: Scroll Serpent                      [ CRUSHED ]  |
+-------------------------------------------------------------------+
|   [🏠 Home]          [📊 Stats]          [📖 Story]      [👤 Me]  |
+-------------------------------------------------------------------+
```

### 5.1 Palette & Surface Invariants
- **Canvas:** Deep Inked Black (`#12131A`) with subtle CSS/Canvas halftone screentone dots.
- **Cards & Panels:** Dark Slate (`#1E2030`) framed by crisp `2px` solid ink borders (`#2E334D`).
- **Push Accent:** Flame Orange (`#FF7A45`).
- **Pull Accent:** Pull Teal (`#2EC4B6`).
- **Mastery Accent:** Star Gold (`#FFC93C`).
- **Ink Text:** Chalk White (`#F5F3EE`) for high-contrast legibility in sun or gym lighting.

### 5.2 Tactile Offset Shadows
Zero-blur, physical comic depth:
```dart
BoxDecoration(
  color: Color(0xFF1E2030),
  border: Border.all(color: Color(0xFF2E334D), width: 2),
  boxShadow: const [
    BoxShadow(
      color: Color(0xFF090A0F),
      offset: Offset(4, 4),
      blurRadius: 0,
    ),
  ],
)
```
On press, interactive buttons translate `Offset(2, 2)` to physically snap into their shadow.

---

## 6. Day 1 "Empty State" Parasocial Contract (First 90 Seconds)

When a trainee first opens *ONE MORE*, they have `0 XP`, `0 Cards`, and a dim flame. This is the highest churn risk in mobile apps.

**Our Day 1 Magic:**
1. Do not show an empty graph or a "You haven't worked out yet" placeholder.
2. Pre-load **Chapter 1, Panel 1** immediately on launch:
   > *Ren is kneeling on wet gravel under the Greyhollow rain. A delivery parcel sits beside him. His arms shake.*  
   > *Text:* *"Ren is tired. The city is loud. He drops to the floor. One."*
3. The primary CTA does NOT say "Start Workout" or "Enter Data".
4. It reads in massive inked letters:
   > **"Help Ren stand up. Tap once."**
5. Trainee taps once $\rightarrow$ `+1 push_std` logs $\rightarrow$ **`DOON!`** flashes $\rightarrow$ Ren stands up on screen $\rightarrow$ Flame lights up to **1D LIT** $\rightarrow$ Trainee is now officially on the journey.

---

## 7. Multi-Channel Asset Matrix

The *Stamina Engine* extends beyond mobile screens into a unified distribution flywheel:

| Asset Type | File Path / Location | Purpose |
| :--- | :--- | :--- |
| **Hero UI Screen (PNG)** | `assets/stitch/stitch_one_more_chapter1_stamina.png` | Primary Flutter frontend design benchmark |
| **Web Stitch Screen (HTML)** | `assets/stitch/stitch_one_more_chapter1_stamina_local.html` | In-browser prototype and visual reference |
| **Companion Stamina Engine** | `assets/stitch/stitch_saitama_stamina_engine.png` | High-density logging and telemetry variant |
| **Editorial Print Broadsides** | `editorial_print/one_more_master_broadside.pdf` | High-DPI physical wall posters for offline gym cues |
| **Unified Showcase Hub** | `experience_hub.html` | Browser-based interactive hub demonstrating all panels |
| **Viral Carousel Deck** | `carousel_deck.html` | 6-slide Instagram/social education & conversion deck |
| **Viral Launch Architecture** | `docs/notes/viral-campaign-launch.md` | Strategic script and timing for TikTok/IG/Snap launches |

---

## 8. Summary: The Golden Rule of Implementation

> *"When building widgets in Flutter, if a screen feels like software, delete it. If it feels like an ink brush hitting parchment and a warrior standing up from the floor, ship it."*
