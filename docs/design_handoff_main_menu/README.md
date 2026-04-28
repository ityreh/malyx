# Handoff: Malyx — Main Menu (V1 "Vigil")

## Overview
This bundle contains the design reference for the **main menu / start screen** of **Malyx**, a vertical rogue-lite platformer with deep loot/affixes and fully automatic combat. The story setup: a mythic presence destroyed a town and built a tall tower from its ashes. The player ascends to find out more.

The chosen direction is **V1 "Vigil"** — restrained, Souls-like, gothic. Title and menu stack on the left, fragile leaning tower silhouette in the distance, a character preview card on the right with last-run progress, animated ash + ember particles drifting across the scene, and Steam Deck input hints at the bottom.

## About the Design Files
The files in this bundle are **design references created in HTML/CSS/JSX** — a prototype showing intended look, layout, motion, and interactivity. **They are not production code to copy directly.**

The task is to **recreate this design in Godot 4** using its scene/node system, GDScript, and shader/particle pipelines — applying the project's established patterns where they exist, or setting them up cleanly where they don't.

## Fidelity
**High-fidelity.** Final colors, typography, spacing, particle behavior, hover states, and animation timings are all defined. Recreate pixel-perfectly at 1280×800 (Steam Deck native), and let the layout scale to higher resolutions via Godot's `canvas_items` stretch mode.

---

## Target Environment
- **Engine:** Godot 4.x (4.2+ recommended)
- **Renderer:** Forward+ or Mobile (either is fine — no 3D in this scene)
- **Resolution:** 1280×800 base; aspect 16:10; stretch mode `canvas_items`, aspect `keep`
- **Input:** Keyboard + gamepad (Steam Deck primary). All menu nav must work on stick + A/B.
- **Assets:** No external assets are bundled — the HTML uses procedural SVG silhouettes as placeholders. Replace with real art later; the silhouettes here define **shape and rhythm**, not final art.

---

## Scene Structure (suggested)

```
res://scenes/menu/MainMenu.tscn               (Control, full-rect)
├── Background                                (Control, full-rect)
│   ├── BackgroundGradient                    (ColorRect with gradient shader, or TextureRect with baked gradient)
│   ├── MountainRidgeFar                      (TextureRect or Polygon2D — distant ridge)
│   ├── MountainRidgeNear                     (Polygon2D — nearer ridge, darker)
│   └── TowerSilhouette                       (Node2D or Sprite2D — fragile leaning tower)
│       ├── TowerBody                         (Polygon2D)
│       ├── TowerCracks                       (Line2D × 2)
│       ├── EmberWindowSlits                  (PointLight2D × 2 with flicker animation)
│       └── DebrisStones                      (Polygon2D × 3)
├── ParticleLayer                             (Node2D)
│   ├── AshParticles                          (GPUParticles2D — grey, count ≈ 150, lifetime 18s)
│   └── EmberParticles                        (GPUParticles2D — orange-ember, count ≈ 30, lifetime 12s, additive blend)
├── Vignette                                  (ColorRect with vignette shader)
├── ScanlineGrain                             (ColorRect with subtle scanline shader, blend overlay)
├── ForegroundRubble                          (Polygon2D — black silhouette across bottom)
├── UI                                        (Control, full-rect)
│   ├── TitleBlock                            (VBoxContainer, top-left, margin 64,64)
│   │   ├── EyebrowLabel                      ("⌁ THE TOWER REMEMBERS ⌁")
│   │   ├── GameTitle                         ("MALYX")
│   │   ├── TitleRule                         (Line2D / ColorRect, 180×1, ember→transparent)
│   │   └── Subtitle                          ("A ROGUE-LITE ASCENT")
│   ├── MenuStack                             (VBoxContainer, left edge x=92, top y=320, gap=4)
│   │   ├── MenuItem_NewRun                   (custom Button scene, primary=true)
│   │   ├── MenuItem_Character
│   │   ├── MenuItem_Bestiary
│   │   ├── MenuItem_Achievements
│   │   ├── MenuItem_Settings
│   │   └── MenuItem_Quit
│   ├── CharacterCard                         (PanelContainer, right edge x=-32, top y=96, w=280)
│   │   ├── HeaderRow                         ("VESSEL" / "◆ ACTIVE")
│   │   ├── NameLabel                         ("ASHKEEPER")
│   │   ├── SubLabel                          ("ECHO · LV 17")
│   │   ├── PortraitFrame                     (TextureRect with diagonal hatched bg + hooded figure sprite)
│   │   ├── LastAscentHeader                  ("LAST ASCENT")
│   │   ├── FloorRow                          ("FLOOR 23" / "/ 100")
│   │   ├── ProgressBar                       (ProgressBar with ember gradient + glow)
│   │   └── StatsGrid                         (GridContainer 2×2, dashed bottom borders)
│   ├── InputHints                            (HBoxContainer, bottom-left x=32, y=-18)
│   └── VersionStamp                          (Label, bottom-right x=-32, y=-18)
```

Use `MarginContainer` + anchors over hard pixel offsets where reasonable so the menu reflows at higher resolutions.

---

## Design Tokens

### Colors (use OKLCH values; sRGB fallbacks shown)

The design uses **OKLCH** color values. Godot 4 doesn't natively parse OKLCH strings, so convert to sRGB and store as `Color` constants. Approximate sRGB equivalents:

| Token | OKLCH | Approx sRGB hex | Use |
|---|---|---|---|
| `bg_0` | `oklch(0.08 0.008 250)` | `#0b0c10` | Deepest background |
| `bg_1` | `oklch(0.12 0.01 250)` | `#15171c` | Mid background |
| `bg_2` | `oklch(0.18 0.012 250)` | `#22252c` | Card surface, raised plates |
| `ink_0` | `oklch(0.94 0.005 80)` | `#ecebe5` | Primary text, hover |
| `ink_1` | `oklch(0.78 0.008 80)` | `#c2c1bb` | Idle menu text |
| `ink_2` | `oklch(0.55 0.01 250)` | `#7d808a` | Secondary labels |
| `ink_3` | `oklch(0.38 0.012 250)` | `#525560` | Tertiary, eyebrows, version |
| `rule` | `oklch(0.28 0.012 250)` | `#3a3d47` | Dividers, card borders |
| `ember` | `oklch(0.78 0.10 85)` | `#d6c282` | **Bone palette** accent (chosen direction) |
| `ember_glow` | `oklch(0.85 0.12 85)` | `#ecd391` | Hover glow |
| `ember_deep` | `oklch(0.55 0.12 75)` | `#9c7e3a` | Deep ember, particle core |

**Note:** the user selected the **"Bone"** palette (warm pale gold), not the default warm orange ember. Keep these values exact. A simple `colors.gd` autoload is recommended.

### Typography

| Role | Font | Weight | Size | Letter-spacing | Transform |
|---|---|---|---|---|---|
| Game title `MALYX` | **Cinzel** | 600 | 92 px | 0.12em (tracking ≈ 11) | uppercase |
| Menu item (primary `New Run`) | Cinzel | 600 | 30 px | 0.22em | uppercase |
| Menu item (secondary) | Cinzel | 500 | 22 px | 0.22em | uppercase |
| Card title (`ASHKEEPER`) | Cinzel | 600 | 22 px | 0.10em | uppercase |
| Body | **Inter** | 400 | 14 px | normal | — |
| Eyebrow / micro labels | **JetBrains Mono** | 400 | 9–11 px | 0.28–0.42em | uppercase |
| Floor counter (`FLOOR 23`) | Cinzel | 600 | 28 px | normal | uppercase |

Add Cinzel, Inter, and JetBrains Mono as `FontFile` resources in `res://fonts/` and wire through a single `Theme` resource so any future menus inherit consistently.

### Spacing
- Stage: 1280 × 800
- Title block: top 64, left 64
- Menu stack: top 320, left 92, item vertical padding 10, gap 4
- Character card: top 96, right 32, width 280, padding 18,20
- Input hints / version: bottom 18, left/right 32
- Card inner gaps: 4–14 px scale

### Borders / Shadows
- Card border: 1 px solid `rule` (#3a3d47)
- Card backdrop: linear-gradient `bg_1 0.85α → bg_0 0.85α` (180°)
- Menu hover text-shadow: `0 0 24px ember_glow @ 0.5α`
- Title text-shadow: `0 0 40px ember_deep @ 0.25α`
- Progress bar fill: `linear-gradient(90deg, ember_deep, ember)` + `box-shadow: 0 0 8px ember_glow`

In Godot, simulate text glow with a `CanvasItemMaterial` + light shader, or stack a slightly-blurred duplicate Label behind the main one with the ember color and 50% alpha.

---

## Screens & Components

### Screen: Main Menu
**Purpose:** Entry point. Player picks New Run / Character / Bestiary / Achievements / Settings / Quit. The active vessel and last-run progress are shown on the right.

**Layout (1280×800):**
- Vertical halves visually: left third for title + menu, right third for character card, center reserved for the tower silhouette + atmosphere.
- Bottom 18 px reserved for input hints + version.

### Component: Game Title
- Eyebrow `⌁ THE TOWER REMEMBERS ⌁` — 10 px JetBrains Mono, `ink_3`, tracking 0.42em, margin-bottom 14
- Title `MALYX` — 92 px Cinzel 600, `ink_0`, glow shadow as above
- Rule — 180×1, gradient ember → rule → transparent, margin-top 18
- Subtitle `A ROGUE-LITE ASCENT` — 11 px Cinzel 400, `ink_2`, tracking 0.4em, uppercase

### Component: Menu Item (custom Button scene)
States:
- **Idle:** text `ink_1`, no transform, no glow.
- **Hover/focused:** text `ink_0`; entire item slides right by 8 px (transition 180 ms ease); selection indicator fades in (opacity 0→1, 200 ms); ember spark trail rises from the left edge; text glow.
- **Pressed:** translate +2 px, scale 0.98.
- **Primary (`New Run`):** font-size 30 px (vs 22 px), tag `▸ ASCEND` in 10 px JetBrains Mono ember-colored next to label.

Selection indicator (left side of hovered item):
- 8×8 px diamond (rotated 45°), filled `ember`, with `box-shadow: 0 0 12px ember_glow, 0 0 24px ember_deep`
- Followed by 16×1 px ember bar
- 6 px gap between diamond and bar; total marker block sits at item's left padding (38 px reserved)

Ember spark trail on hover:
- 8 small particles, 2×2 px each, rising 30 px and fading out
- Stagger by 0.08s, durations 1.2–2.0 s, slight horizontal drift ±5 px
- Implement as a tiny `GPUParticles2D` per item, emitted on focus_entered, stopped on focus_exited

**Keyboard/gamepad:** focus moves with Up/Down or D-pad/L-stick; A or Enter activates; B or Esc returns / quits from the top level. Wrap focus.

### Component: Character Card
- Width 280, top 96, right 32. Backdrop blur 2 px (use Godot `BackBufferCopy` + blur shader, or skip — it's subtle).
- Background gradient `bg_1 0.85α → bg_0 0.85α` (180°), 1 px `rule` border.
- **Header row:** "VESSEL" left, "◆ ACTIVE" right (ember). 9 px mono, tracking 0.32em.
- **Name:** "ASHKEEPER" — 22 px Cinzel.
- **Sub:** "ECHO · LV 17" — 10 px mono, `ink_2`.
- **Portrait frame:** 240 × 110, repeating 45° hatch bg (`bg_0` ↔ `bg_1`, 6 px stripes) + radial ember glow at 50% 70%, 1 px `bg_2` border. Hooded-figure sprite centered. Bottom-left micro-label "PORTRAIT" in 8 px mono `ink_3`, tracking 0.2em.
- **Last Ascent:** label "LAST ASCENT" 9 px mono `ink_3`. Then row: `FLOOR 23` (28 px Cinzel ember) / `/ 100` (10 px mono `ink_2`).
- **Progress bar:** 4 px tall, 1 px `rule` border, fill at 23%, ember gradient + glow.
- **Stats grid:** 2 columns × 2 rows, 10 px mono, tracking 0.12em, dashed bottom border per cell.
  - DEATHS 47
  - RELICS 12
  - RUN TIME 1:42:08
  - ECHOES 3,841

### Component: Tower Silhouette (fragile, leaning)
Place at bottom-center, 480 × 720 design size, opacity ≈ 0.75 (user-tweakable later).

Build as a `Polygon2D` with the path documented in `atmosphere.jsx` (search for `M 200 720`). Key features to preserve:
- **Tilt:** rotate the whole tower group by -2.4° around its base (240, 720).
- **Uneven, narrowing shaft** — the polygon vertices intentionally jitter inward as it rises.
- **Diagonal cracks** — two `Line2D` cracks across the mid-section (around y=360 and y=480 in design space), 1.2–1.5 px stroke, near-black with 0.85–0.9 alpha.
- **Missing chunk** — small triangle bite out of the left side (around y=250–280).
- **Jagged broken top** — a couple of small dark triangles floating just above (y= -10 to 16) suggesting falling debris.
- **Two ember window slits** — one tiny slit high up (y≈180), one mid (y≈320). Animate opacity 0.3↔0.85 with periods 4.2 s and 5.6 s respectively. In Godot use `AnimationPlayer` or shader `time` modulation, plus an attached `PointLight2D` with a warm color (`ember_deep`) for the bloom.
- **Pockmarks** — 4 small dark circles down the side suggesting erosion.
- **Falling debris** — 3 tiny stones at the base.
- **Ground rubble** — jagged horizontal silhouette across the bottom 22 px, 0.75 α near-black.

The full SVG path is reproduced verbatim in `design/atmosphere.jsx` — copy the vertex list directly into the Godot `Polygon2D.polygon` array (convert `M/L/Z` commands to a flat `Vector2[]`). The path is hand-tuned to look broken; do not regenerate it.

**Important:** the player character is **not shown** in the foreground of this scene. (Earlier prototypes had a hooded figure at the tower's base — that was removed at the user's request.) The hooded figure sprite is used **only inside the character card portrait**.

### Component: Atmosphere

**Background gradient (full-bleed):**
```
radial-gradient(ellipse 80% 60% at 50% 110%, oklch(0.22 0.09 30 / 0.55), transparent 60%)
+ radial-gradient(ellipse 60% 50% at 50% 30%, oklch(0.14 0.012 250), transparent 70%)
+ linear-gradient(180deg, oklch(0.06 0.008 250) 0%, oklch(0.10 0.012 250) 60%, oklch(0.14 0.04 30) 100%)
```
A bottom warm ember glow + a top cool desaturated wash. Implement as a single fragment shader on a full-screen `ColorRect`, or bake a 1920×1080 PNG and stretch.

**Mountain ridges:** two layered ridge silhouettes, near-black, faint. Use `Polygon2D`. Vertex lists are in `design/menu-vigil.jsx` (search for `Distant mountain ridge`).

**Foreground rubble:** single jagged silhouette ribbon, 140 px tall, across the bottom, 0.92 α black. Vertex list in `menu-vigil.jsx` (search for `Foreground rubble`).

**Ash particles (`GPUParticles2D`):**
- Count: 150 (was 60 base × 2.5 density per user tweak)
- Lifetime: 18 s
- Spawn: top edge, x distributed across width
- Velocity: down at 40–80 px/s with horizontal drift ±40 px/s, gentle rotation
- Color: `ink_1` (#c2c1bb), alpha 0.3–0.8 (random per particle), 0.4 px blur (use a soft sphere texture)
- Size: 1–3 px

**Ember particles:** ~18% of particles are embers
- Color: `ember` (#d6c282), additive blend
- Glow: outer halo via shader or 2-pass with bloom (12 px radius `ember_glow`, 6 px `ember_deep`)
- Slightly smaller (1–2.5 px) than ash

User selected `ashIntensity = 0.7` and `particleDensity = 2.5` — bake these in as defaults.

**Vignette:** dark elliptical fade at edges, alpha 0.55 → 0.92 toward corners, plus a subtle warm ember bloom at bottom-center. Single shader on a full-screen `ColorRect`.

**Scanline / grain:** very faint horizontal scanlines (1 px on, 2 px off, alpha 0.012, blend overlay). Optional — drop if performance suffers on Steam Deck.

### Component: Input Hints (footer)
HBoxContainer, bottom-left, 22 px gap between hints. Each hint is `[icon] [action label]`.

| Icon | Type | Label | Action |
|---|---|---|---|
| Round badge, green | `pad.a` | A | Select |
| Round badge, red | `pad.b` | B | Back |
| Square badge | `stick` | L | Navigate |
| Key badge | key | Enter | Select |
| Key badge | key | Esc | Quit |

Badge specs:
- 22 px circle (gamepad) or 4 px-radius rect (keyboard)
- 1 px border, `ink_3` color (gamepad accent colors per button)
- Background `rgba(0,0,0,0.4)`
- Inside text: 10 px JetBrains Mono, weight 700 for gamepad, 400 for keyboard
- Action label: 11 px Inter, `ink_2`, uppercase, tracking 0.14em

Gamepad accent colors:
- A green: `oklch(0.78 0.16 145)` border `oklch(0.55 0.12 145 / 0.6)`
- B red: `oklch(0.7 0.18 25)` border `oklch(0.5 0.14 25 / 0.6)`

### Component: Version Stamp
- Bottom-right, 10 px JetBrains Mono, `ink_3`, tracking 0.16em
- Text: `v 0.4.2 · BUILD 1147 · ALPHA` — wire to a real `ProjectSettings`/build constant later.

---

## Interactions & Behavior

### Navigation
- Initial focus: `New Run` button.
- Up/Down arrow, W/S, D-pad, L-stick: move focus through menu items (wrap).
- Enter / A: activate focused item.
- Escape / B: from top-level menu, focus `Quit`; from sub-screens, return.
- Mouse hover should also drive focus (so the visual hover state and the focus state are unified).

### Animations
- Menu item hover: `translate-x: 0 → 8 px`, `color: ink_1 → ink_0`, indicator opacity 0 → 1, all 180–200 ms ease (cubic-bezier 0.2, 0.8, 0.2, 1). Use `Tween` in Godot.
- Menu item press: `translate-x: 8 → 10 px`, `scale: 1 → 0.98`, 80 ms ease, then snap back on release.
- Character idle (in card portrait): subtle vertical breathe, ±1.5 px, period 4.5 s (sine ease).
- Character ember-eye twinkle: opacity flicker 0.4 ↔ 1.0, period 3.2 s.
- Tower window-slit flicker: as documented above.
- Ash/ember particles: continuous loop, no-op on focus.

### Activation Targets (developer to wire)
| Item | Action |
|---|---|
| New Run | `change_scene_to_file("res://scenes/run/Run.tscn")` (or transition to character/loadout pre-run, depending on game flow) |
| Character | open Character/Loadout sub-scene |
| Bestiary | open Bestiary sub-scene |
| Achievements | open Achievements sub-scene |
| Settings | open Settings sub-scene |
| Quit | `get_tree().quit()` (with confirmation modal recommended) |

### Save Slot / Run State
The character card displays the active vessel + last run progress. Pull from the existing save system. Fields needed:
- vessel name (`ASHKEEPER`)
- vessel class (`ECHO`)
- vessel level (`17`)
- deepest floor reached (`23`) / max floor (`100`)
- death count (`47`)
- relic count (`12`)
- last run time (`1:42:08`, format `H:MM:SS`)
- echo currency (`3,841`, locale-formatted thousands)

If no save exists yet, show the card in an "empty vessel" state — name `—`, all stats `0`, progress 0%, eyebrow tag `◇ AWAITING` in `ink_3` instead of `◆ ACTIVE` in ember.

---

## State Management

A single `MainMenu` controller node (GDScript) holds:
- `var focused_index: int` — which menu item is focused
- `var menu_items: Array[Button]` — references to the buttons
- `var save_data: SaveData` — bound from autoload

On `_ready`:
- Wire button `focus_entered` / `focus_exited` to drive hover visuals.
- Wire button `pressed` to per-item handlers.
- Pull save data into the character card.

Avoid putting visual logic on the controller — let each menu item button be a self-contained scene that handles its own hover animation in response to focus signals.

---

## Files in this bundle

```
design_handoff_main_menu/
├── README.md                          # this file
└── design/
    ├── Malyx Main Menu.html           # the prototype — open in a browser to view
    ├── styles.css                     # design tokens + atmosphere CSS
    ├── atmosphere.jsx                 # tower SVG path, ash particle logic, hooded figure sprite
    ├── menu-vigil.jsx                 # the V1 layout — title, menu items, character card
    ├── tweaks-panel.jsx               # ignore — design-tool plumbing
    └── design-canvas.jsx              # ignore — design-tool plumbing
```

To view the prototype, open `design/Malyx Main Menu.html` in any modern browser. The menu is interactive — hover items to see the spark trail, glow, and slide.

**What to lift directly:**
- Color hex values (this README's tokens table)
- Typography sizes / tracking
- Tower polygon vertices (from `atmosphere.jsx`)
- Mountain ridge polygons (from `menu-vigil.jsx`)
- Particle counts / lifetimes / colors (above)
- Animation durations + easing
- Copy / labels / layout offsets

**What to redo Godot-native:**
- Particles → `GPUParticles2D` with a `ParticleProcessMaterial`
- Glow / shadows → `CanvasItemMaterial` shaders or layered Labels
- Hover transitions → `Tween` on `position.x` / `modulate`
- Background gradient → fragment shader on `ColorRect`
- Card backdrop blur → optional `BackBufferCopy` + blur shader, or skip

---

## Notes for the implementer
- Steam Deck is the primary platform — 1280×800 native, 60 fps target. Keep the particle count modest and the shaders simple. The current 150 ash + ~30 ember particles render fine on Deck-class hardware in Godot 4.
- The user is comfortable with the **Bone palette** (warm pale gold) — not the original orange ember. Don't drift back to orange when you see "ember" in the source — use the sRGB hex values in this README as authoritative.
- The **fragile, leaning** tower is the thematic anchor of this menu. Don't replace it with a clean upright tower; the cracks, missing chunk, lean, and broken top are intentional and tied to the story (the tower is built from the ashes of a destroyed town).
- No emoji, no hand-drawn ornamental SVG beyond what's already there. If you need additional imagery (sigils, runes, real character art), treat it as **future work** and leave hatched placeholders.
