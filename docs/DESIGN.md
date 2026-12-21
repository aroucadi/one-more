---
name: ONE MORE
colors:
  surface: '#12131a'
  surface-dim: '#12131a'
  surface-bright: '#383941'
  surface-container-lowest: '#0d0e15'
  surface-container-low: '#1a1b22'
  surface-container: '#1e1f26'
  surface-container-high: '#292931'
  surface-container-highest: '#34343c'
  on-surface: '#e3e1ec'
  on-surface-variant: '#dfc0b5'
  inverse-surface: '#e3e1ec'
  inverse-on-surface: '#2f3038'
  outline: '#a78b81'
  outline-variant: '#58423a'
  surface-tint: '#ffb59a'
  primary: '#ffb59a'
  on-primary: '#5b1b00'
  primary-container: '#ff7a45'
  on-primary-container: '#672000'
  inverse-primary: '#a73a05'
  secondary: '#4fdbcc'
  on-secondary: '#003732'
  secondary-container: '#00b1a3'
  on-secondary-container: '#003d37'
  tertiary: '#f4bf32'
  on-tertiary: '#3f2e00'
  tertiary-container: '#ca9a00'
  on-tertiary-container: '#483500'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#ffdbcf'
  primary-fixed-dim: '#ffb59a'
  on-primary-fixed: '#380d00'
  on-primary-fixed-variant: '#802900'
  secondary-fixed: '#70f8e8'
  secondary-fixed-dim: '#4fdbcc'
  on-secondary-fixed: '#00201d'
  on-secondary-fixed-variant: '#005049'
  tertiary-fixed: '#ffdf9a'
  tertiary-fixed-dim: '#f4bf32'
  on-tertiary-fixed: '#251a00'
  on-tertiary-fixed-variant: '#5a4300'
  background: '#12131a'
  on-background: '#e3e1ec'
  surface-variant: '#34343c'
typography:
  headline-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 40px
    fontWeight: '800'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Bricolage Grotesque
    fontSize: 32px
    fontWeight: '800'
    lineHeight: 36px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Bricolage Grotesque
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 30px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Bricolage Grotesque
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 24px
  title-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 22px
  body-lg:
    fontFamily: DM Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: DM Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  body-sm:
    fontFamily: DM Sans
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: JetBrains Mono
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 18px
    letterSpacing: 0.04em
  label-md:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
  label-sm:
    fontFamily: JetBrains Mono
    fontSize: 10px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.06em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  gutter: 0.75rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

**ONE MORE** is a shōnen manga habit engine built for athletes and everyday grinders tracking daily push-ups and pull-ups. The experience channels the kinetic energy, grit, and triumphant momentum of classic action manga—transforming every rep into a decisive panel in the user's training arc.

This design system blends **High-Contrast / Bold** visual impact with **Tactile** comic-craft sensibilities. Rather than relying on generic fitness gradients or sterile minimalism, the interface is anchored by inked panel framing, subtle halftone screentone textures, and sharp typographic hierarchy. Every interaction feels decisive and physical, evoking the snap of ink on paper and the adrenaline of pushing past fatigue for one more rep.

*(For the full Shōnen storytelling engine, habit psychology, and parasocial game design, see [docs/STAMINA_EXPERIENCE_BIBLE.md](./STAMINA_EXPERIENCE_BIBLE.md). For hero key art prompt architecture, 2.5D parallax splash pipelines, and habit badge vectors, see [docs/art_direction/](./art_direction/).)*

## Colors

The palette is built for high-contrast dark mode legibility under intense training conditions, pairing deep inked neutrals with electric, action-coded accents.

- **Canvas & Surfaces:** Deep Inked Black (`#12131A`) serves as the primary canvas, overlaid with subtle comic screentone halftone dots at low opacity to give the background tactile depth. Card and panel surfaces use Screentone Dark Slate (`#1E2030`) framed by solid ink borders (`#2E334D`).
- **Primary — Push Flame Orange (`#FF7A45`):** Dedicated to push-up tracking, primary CTAs, active timers, and high-energy kinetic states.
- **Secondary — Pull Teal (`#2EC4B6`):** Dedicated to pull-up tracking, secondary actions, recovery indicators, and comparative telemetry.
- **Tertiary — Mastery Star Gold (`#FFC93C`):** Reserved for personal records, streak milestones, rank-ups, and completed daily quests.
- **Text & Ink:** Chalk White (`#F5F3EE`) provides crisp, high-contrast headings and primary telemetry, while muted slate-gray tones handle secondary labels without sacrificing readability.

## Typography

The typographic system pairs expressive comic-grotesque display type with disciplined geometric body copy and technical monospace telemetry:

- **Headlines (`Bricolage Grotesque`):** Bold, characterful, and tightly tracked in Chalk White (`#F5F3EE`) to mirror hand-lettered manga chapter titles and impact sound effects. Use `headline-lg-mobile` (32px) on viewports under 640px to prevent wrapping on narrow screens.
- **Body (`DM Sans`):** Clean, low-contrast geometric sans-serif for workout instructions, habit notes, and modal copy.
- **Telemetry & Labels (`JetBrains Mono`):** Uppercase or tabular-numeral monospace for rep counters, set timers, streak counts, and stat deltas, reinforcing the precision of a training engine.

## Layout & Spacing

The design system uses a **fluid grid** modeled after dynamic manga page layouts, where content panels lock into crisp, predictable alignments while expanding to fill the viewport.

- **Mobile (< 640px):** 4-column fluid grid with `0.75rem` (12px) gutters and `1rem` (16px) outer margins. Primary workout cards span all 4 columns; dual-stat panels (Push-ups vs. Pull-ups) split cleanly into 2+2 columns.
- **Tablet (640px – 1023px):** 8-column fluid grid with `1rem` gutters and `1.5rem` margins, allowing side-by-side habit logging and streak telemetry.
- **Desktop (>= 1024px):** 12-column fluid grid constrained to a `1120px` max-width container with `1.5rem` gutters, keeping panel proportions tight and readable.
- **Spacing Rhythm:** Component internals rely on `space-xs` (4px) and `space-sm` (8px) for tight label-to-value groupings, while `space-md` (16px) and `space-lg` (24px) separate distinct comic panels and action zones.

## Elevation & Depth

Visual hierarchy is achieved through **bold borders** and **tonal layers**, avoiding soft, blurry drop shadows that dilute the crisp ink aesthetic.

- **Panel Framing:** All primary cards and containers sit on Screentone Dark Slate (`#1E2030`) over the Deep Inked Black (`#12131A`) halftone canvas, enclosed by `2px` solid ink borders (`#2E334D`).
- **Tactile Offset Shadows:** Interactive panels, active rep-logging buttons, and mastery badges use hard-edged, zero-blur offset ink shadows (`4px 4px 0px #090A0F`) to create physical comic-panel depth. On press, the element translates `2px` down and right to snap into its shadow.
- **Focus & Mastery Highlights:** Active or completed states swap the standard `#2E334D` border for Push Flame Orange (`#FF7A45`), Pull Teal (`#2EC4B6`), or Star Gold (`#FFC93C`) to signal immediate priority.

---

## Benchmark UI Reference: Chapter 1 Daily Stamina Engine

The visual design benchmark for all Flutter screens is the **Chapter 1 Daily Stamina Engine** interface (`stitch_one_more_chapter1_stamina.png`):

```
+-------------------------------------------------------------------+
| [Ren Avatar] ONE MORE                            [🔥 14D FLAME]   |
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

### Key UI Pillars to Implement in Flutter:
1. **Header & Flame Telemetry:** Top app bar displays the trainee avatar, bold "ONE MORE" brand, and the golden/orange streak flame pill (`14D`).
2. **Arc & Chapter Card:** Monospace metadata header (`ARC 01 // LIMITER BREAK | DAY 14`) above bold grotesque chapter title.
3. **Manga Narrative Hero Panel:** Inked panel border with halftone texture, showcasing the serialized training story panel (`PANEL 01 // SHATTER`). The canonical hero graphic anchored here is the **Limiter Break Split Panel** ([`assets/one_more_bald_hero_split.png`](../assets/one_more_bald_hero_split.png)), displaying the deadpan chibi 1-push-up tap on the left and the concrete-shattering LIMITER BREAK explosion on the right.
4. **Target Selector Grid:** High-contrast horizontal pill tabs for quick exercise switching, highlighting the active target in Flame Orange (`#FF7A45`).
5. **3-Tap Rep Dial Card:** Tabular rep readout with rapid increment buttons (`+1`, `+10`, `+25`), allowing instant logging with zero typing friction.
6. **Kinetic CTA Button:** Full-width high-impact button with diagonal orange stripes and manga onomatopoeia (`⚡ DOON! LOG STAMINA`) that depresses with a physical tactile 2px offset on tap.
7. **Psychological Boss Card:** Encounter card showing real-world friction monsters (e.g., *Scroll Serpent*, *Snooze Slime*) with teal mastery badges (`CRUSHED`).
8. **Persistent Bottom Bar:** Inked navigation container with crisp iconography and high-contrast active states.

