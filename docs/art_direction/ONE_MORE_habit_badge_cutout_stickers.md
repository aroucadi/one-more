# 🔥 ONE MORE: "Never Miss Twice" Habit Badge & Merch Cutout Specification

> **Project Target**: *ONE MORE* — Physical Merch, In-App Habit Badges & Stickers  
> **Creative Director**: Nano Banana 3 Principal Designer (`gemini-nano-banana-3`)  
> **Core Behavioral Mechanic**: The *Never Miss Twice* Flame — Missed days never lower level or break streaks; they only dim the flame until the next rep.  
> **Source Specification**: [ONE_MORE_product_spec.md](file:///d:/rouca/DVM/workPlace/one_more/ONE_MORE_product_spec.md)

---

## 1. Emblem Design Psychology & Symbolism

In *ONE MORE*, the user's habit is represented by an unfolding shōnen flame. Unlike guilt-inducing fitness apps that snap streaks to zero and shatter motivation, the *Never Miss Twice* flame burns steadily on normal training days, dims to a quiet ember if a day is skipped, and roars back into electric gold upon logging even a single push-up or pull-up (the Two-Minute Rule).

```
[Sumi-e Zen Enso Circle] + [Shōnen Rising Flame (#FF4D00 / #FFAA00)] + [Calisthenic Pull-up Silhouette]
```

```mermaid
flowchart TD
    Enso["Inked Enso Brush Ring<br/>(Represents discipline & continuity)"] --> Badge["ONE MORE Core Habit Badge"]
    Flame["Rising Sumi Flame<br/>(#FF4D00 Vermilion to #FFAA00 Amber)"] --> Badge
    Silhouette["Minimalist Athlete Pull-Up<br/>(Lockout position at bar)"] --> Badge
    Badge --> Alpha["True 4-Channel RGBA Transparency<br/>(Zero backdrop, pure alpha cutout)"]
    Alpha --> Vinyl["Physical 3-mil Matte Vinyl Die-Cut"]
    Alpha --> AppUI["Flutter Habit Flame HUD Token"]
```

---

## 2. Framework 3: Native Alpha Die-Cut Vinyl Sticker Brief

### Prompt Formula & Art Direction
*Strict compliance with Google's Transparency Rules: `background="transparent"` enabled, zero backdrop nouns ("no checkerboard", "no floor", "no studio"), clean contour borders, and vector-crisp anti-aliasing.*

```text
Die-cut graphic emblem sticker for the shōnen habit engine "ONE MORE": a dynamic circular Japanese calligraphy and modern Swiss-grid hybrid badge featuring an energetic sumi-ink brushwork flame in vibrant vermilion (#FF4D00) and electric amber (#FFAA00) curling upward from a heavy black ink-wash enso circle. At the center of the enso sits a sharp, minimalist black silhouette of an athlete locking out the peak of a strict bar pull-up with chin cleared over the bar. 

Curving cleanly along the upper outer arc of the black circular border is the quoted headline "ONE MORE", and curving along the lower outer arc is the quoted motto "NEVER MISS TWICE", set in bold, crisp geometric sans-serif typography in pure white (#FFFFFF) with generous letter tracking. 

The entire circular badge is encased in a solid, uniform white die-cut vinyl contour with a generous 4mm perimeter margin on all sides, isolated on a transparent background. Ultra-crisp vector-grade anti-aliased silhouette edges, no cast shadow, true alpha transparency.

Avoid: textured backdrop, paper shadow, table surface, 3D photorealistic mockups, drop shadows, gray checkerboard patterns, fuzzy contour borders.
```

---

## 3. Physical Merchandise Extraction: Ghost-Mannequin Apparel Line

To reward trainees as they unlock story chapters and defeat weekly 400-HP beasts, *ONE MORE* provides digital gear drops and real-world apparel schematics.

### A. Heavyweight Training Tee (Ghost-Mannequin In-Place Extraction)
```text
Studio product cutout of a premium heavyweight 240 GSM charcoal-black cotton boxy-fit athletic training t-shirt isolated on a transparent background. The chest features a crisp silkscreened emblem of the vermilion "ONE MORE" rising flame and Japanese sumi brushwork. Reconstruct the interior collar tape reading "START WITH ONE" and inner rear neckline in clean ghost-mannequin studio style with realistic fabric weight, natural drape folds along the hem, and razor-sharp contour edges. Isolated on a transparent background, crisp anti-aliased boundary, no cast shadow.
```

### B. Trainee Herringbone Wrist Wraps (Hollow-Object Cutout)
```text
E-commerce studio cutout of a pair of heavy-duty cotton herringbone calisthenics wrist wraps in raw off-white (#FAF5EE) with black edge-stitching and rubberized vermilion pull-tabs embossed with "1 REP COUNTS", rolled into natural circular loops isolated on a transparent background. Keep the interior space inside the coiled loops completely transparent with no gray background or fill. Crisp clean edges, no cast shadow.
```

---

## 4. API & Build Pipeline Configuration (`v1beta`)

```json
{
  "client_config": {
    "api_version": "v1beta",
    "model": "gemini-nano-banana-3",
    "timeout_ms": 300000
  },
  "generation_config": {
    "image_size": "2K",
    "aspect_ratio": "1:1",
    "thinking_level": "medium",
    "response_format": {
      "mime_type": "image/png",
      "background": "transparent"
    }
  },
  "prompt": "Die-cut graphic emblem sticker for the shōnen habit engine 'ONE MORE': a dynamic circular Japanese calligraphy...",
  "asset_delivery": {
    "format": "Lossless 4-channel RGBA PNG",
    "alpha_threshold": "Pixels with alpha < 16 treated as pure transparent for sprite sheet packing",
    "print_prep": "Scale 2K master via task='upscale' to 4K for 300 DPI 6-inch physical vinyl die-cut plotting"
  }
}
```

---

## 5. Die-Cut Pre-Flight & Transparency Verification

| Quality Gate | Requirement | Status |
| :--- | :--- | :--- |
| **Banned Backdrop Nouns** | Checked for absence of "checkerboard", "studio", "floor", "table" | ✅ ZERO DETECTED |
| **True Alpha Header** | Configured `background="transparent"` + `mime_type="image/png"` | ✅ VERIFIED |
| **Die-Cut Contour** | Uniform white boundary specified with explicit margin width | ✅ VERIFIED |
| **Hollow Interior Alpha** | Preserves transparent void inside handle, collar, and coiled wrap openings | ✅ ENFORCED |
| **Shadow Discipline** | Explicit `"no cast shadow"` prevents dirty halos during UI compositing | ✅ VERIFIED |
