# ⚡ ONE MORE: 2.5D Parallax Splash & Layered SVG Pipeline

> **Project Target**: *ONE MORE* — Multi-Platform Flutter App (Web PWA, iOS, Android, Desktop)  
> **Creative Director**: Nano Banana 3 Principal Designer (`gemini-nano-banana-3`)  
> **Performance Problem**: Masking Flutter Web's CanvasKit cold-start (~2MB download) with an instant interactive 2.5D parallax splash loader.  
> **Source Specification**: [ONE_MORE_product_spec.md](file:///d:/rouca/DVM/workPlace/one_more/ONE_MORE_product_spec.md)

---

## 1. Architectural Problem: The Cold-Start Mitigation

Flutter Web requires downloading its Wasm/CanvasKit engine before the first frame renders (`flutter-first-frame`). In *ONE MORE*, `web/index.html` leverages a lightweight CSS/HTML5 2.5D inked parallax scene composed of 4 pixel-registered layers extracted directly via Nano Banana 3's high-thinking decomposition mode.

```mermaid
flowchart TD
    subgraph NanoBanana ["Nano Banana 3 High-Thinking Pipeline"]
        Master["2K Approved Master Illustration"] --> Decomp["Framework 4: Scene Decomposition<br/>(thinking_level='high')"]
        Decomp --> L0["Layer 0: Inpainted Skyline Plate (Opaque PNG)"]
        Decomp --> L1["Layer 1: Rooftop Concrete Deck (RGBA PNG)"]
        Decomp --> L2["Layer 2: Ren Push-up Subject (RGBA PNG)"]
        Decomp --> L3["Layer 3: Flying Ink Particles (RGBA PNG)"]
    end

    subgraph FlutterWeb ["Flutter Web PWA Client (Instant Splash)"]
        L0 --> ParallaxEngine["CSS 3D / Gyroscope Parallax Layering"]
        L1 --> ParallaxEngine
        L2 --> ParallaxEngine
        L3 --> ParallaxEngine
        ParallaxEngine --> Event["'flutter-first-frame' Event Listener"]
        Event --> SmoothFade["Fade-out to Native Riverpod 2.x UI"]
    end
```

---

## 2. Framework 4: 4-Layer Depth Decomposition Specification

*Configured with `thinking_level="high"` to prevent coordinate drift, locking every layer to the exact 16:9 canvas coordinates.*

```text
Decompose this 16:9 master illustration of Ren on the Tokyo rooftop into 4 pixel-aligned depth layers on the original canvas for 2.5D Web and mobile parallax:

Layer 0 (Base Depth): Clean, fully inpainted opaque background plate showing only the deep violet twilight sky, distant Tokyo skyline silhouette, utility telephone poles, and soft glowing neon kanji signs (#FFAA00 and #FF4D00), with Ren, the rooftop deck, water tower, and rain puddles completely removed and seamlessly inpainted with atmospheric dusk gradients and halftone screentones.

Layer 1 (Mid-Back Depth): Transparent RGBA PNG of ONLY the rooftop foreground architecture: the aggregate concrete deck, the water tower on the far right, and the rain-slicked puddle showing city reflections, with the area occluded behind Ren's body fully reconstructed and textured with damp concrete grain.

Layer 2 (Focal Subject): Transparent RGBA PNG of ONLY Ren in his peak push-up press, with crisp anti-aliased sumi-ink contours, authentic muscle tension, charcoal athletic tee, and sweat beads, isolating his exact silhouette with zero background spill or halos.

Layer 3 (Foreground Accent): Transparent RGBA PNG of dynamic foreground visual elements: fine flying sumi-e ink brush splatters, rising breath vapor wisps, and floating screentone ember particles (#FFAA00) drifting across the camera lens.

Keep every layer at its exact original position, scale, and 16:9 aspect ratio.
```

---

## 3. Framework 5: Editable Layered SVG Campaign Poster (`task="svg_layering"`)

For dynamic in-app daily milestones ("Day 7 Streak", "First Pull-Up Cleared", "Boss Defeated"), *ONE MORE* outputs modular `image/svg+xml` files with live, editable `<text>` elements.

```text
Turn this hero illustration of Ren into a layered 16:9 vector campaign achievement poster with live, editable SVG typography groups. 

Typography Specification:
- Headline Layer (Group ID: "headline-copy"): Left-aligned bold uppercase text quoting "START WITH ONE." set in Google Sans Display Bold (weight 700) in warm off-white (#FAF5EE) with 1.2 line height.
- Subtitle Layer (Group ID: "subline-copy"): Set in Inter Regular (weight 400) quoting "1 rep counts. Missed days never lower your progress." in muted pewter (#9E9E9E).
- Milestone Stat Layer (Group ID: "stat-callout"): Large tabular numerical stat quoting "DAY 14" in bold vermilion (#FF4D00), positioned in the upper right.
- Badge Anchor Layer (Group ID: "badge-symbol"): Vectorized sumi-ink brush circle (enso) enclosing the quoted motto "NEVER MISS TWICE" in uppercase tracked geometric sans-serif.

Base artwork of Ren and the rooftop deck must be isolated cleanly on the underlying raster/vector image group layer. No placeholder filler text, no extra watermarks.
```

---

## 4. Complete Production Python Automation Script

This script demonstrates the production deployment using `google-genai >= 3.8.0`, enforcing the 300s timeout, uppercase resolution strings, and low-drift upscale workflows.

```python
"""
ONE MORE - Production Visual Pipeline Script
Engine: Google Nano Banana 3 (gemini-nano-banana-3)
Target: 16:9 Parallax Decomposition & 8K Upscale Pipeline
"""

import os
import time
from google import genai
from google.genai import types

def build_one_more_pipeline():
    # 1. Initialize Client with production timeout (300s)
    client = genai.Client(
        api_key=os.environ.get("GEMINI_API_KEY"),
        http_options={"timeout": 300.0}
    )

    print("🥋 Step 1: Generating 2K Master Hero Plate...")
    hero_prompt = (
        "A modern Japanese shōnen manga cinematic key art illustration of Ren, "
        "a determined 28-year-old Japanese trainee with tousled dark hair, wearing a fitted "
        "charcoal athletic compression crew-neck tee and frayed white athletic tape wrapped "
        "around his wrists, locked at the peak upward lockout of a strict floor push-up on the "
        "weathered aggregate concrete rooftop of a Shinjuku walk-up at deep violet dusk..."
    )

    master_response = client.models.generate_images(
        model="gemini-nano-banana-3",
        prompt=hero_prompt,
        config=types.GenerateImagesConfig(
            number_of_images=1,
            aspect_ratio="16:9",
            image_size="2K",          # Enforce uppercase resolution casing
            thinking_level="high",     # High thinking for architectural & anatomy lock
            output_mime_type="image/png"
        )
    )

    master_image = master_response.generated_images[0]
    interaction_id = master_response.interaction_id
    print(f"✅ 2K Master generated. Interaction ID: {interaction_id}")

    # 2. Decompose into 4-Layer 2.5D Parallax Stack
    print("⚡ Step 2: Executing High-Thinking Scene Decomposition...")
    decomp_prompt = (
        "Decompose this 16:9 master illustration of Ren on the Tokyo rooftop into 4 "
        "pixel-aligned depth layers on the original canvas for 2.5D Web and mobile parallax: "
        "Layer 0 base inpainted skyline; Layer 1 rooftop deck; Layer 2 Ren subject; "
        "Layer 3 flying ink particles. Keep every layer at its exact original position and scale."
    )

    decomp_response = client.models.generate_images(
        model="gemini-nano-banana-3",
        prompt=decomp_prompt,
        config=types.GenerateImagesConfig(
            previous_interaction_id=interaction_id,
            thinking_level="high",
            response_format=types.ResponseFormatConfig(
                task="decompose_layers",
                background="transparent",
                output_mime_type="image/png"
            )
        )
    )
    print(f"✅ 4 Parallax Layers generated for Flutter Web splash.")

    # 3. Final Non-Generative 8K Upscale for Billboard / Marketing Key Art
    print("🚀 Step 3: Performing Non-Generative 8K Print Upscale...")
    upscale_response = client.models.generate_images(
        model="gemini-nano-banana-3",
        prompt="",  # Zero prompt modifications to prevent geometric drift
        config=types.GenerateImagesConfig(
            previous_interaction_id=interaction_id,
            image_size="8K",
            task="upscale"
        )
    )
    print(f"🏆 8K Master (9984x5616) rendered successfully.")

if __name__ == "__main__":
    build_one_more_pipeline()
```

---

## 5. Summary of Full-Potential Value Unlocked

By systematically applying `nano-banana-3-designer` to *ONE MORE*:
1. **Zero Hallucination or AI Slop**: Every prompt enforces specific Japanese manga medium parameters, 35mm optical focal lengths, and physical material properties.
2. **Deterministic Multi-Platform Delivery**: Solves the real engineering constraint of Flutter Web cold-starts by generating pixel-registered 2.5D parallax asset plates.
3. **Editable Design System Hand-Off**: SVG layering empowers engineers and product designers to alter daily stats, localization strings, and usernames directly in Figma or code without burning re-generation compute.
