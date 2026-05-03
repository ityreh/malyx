# Malyx

A rogue-lite autobattler-platformer. You control where the character stands — combat is fully automatic. Ascend a procedurally generated vertical tower, collect loot, and die trying.

**Status:** Pre-production. Design documents complete, main menu implemented, movement prototype in progress.

## Running the project

```
godot --path .
```

The current entry point is the test level (`scenes/test_level.tscn`). To open the main menu instead, change `run/main_scene` in `project.godot` to `res://scenes/menu/MainMenu.tscn`.

## Structure

```
autoloads/
  Colors.gd             # Design token color constants (Bone palette)
docs/
  malyx_GDD.md          # Full game design document
  malyx_loot_and_prototype.md  # Loot tables and 5-week prototype roadmap
  design_handoff_main_menu/   # Main menu design reference (HTML prototype + spec)
scenes/
  menu/
    MainMenu.tscn / .gd # Main menu (V1 "Vigil")
    MenuItem.tscn / .gd # Menu button with hover animations
  test_level.tscn       # Movement prototype test scene
scripts/
  player.gd             # Player movement (momentum, wall jump, dash)
  input_manager.gd      # Input action registration
  camera_controller.gd
  platform_fragile.gd
  platform_sinking.gd
shaders/
  background.gdshader   # Multi-layer gradient background
  vignette.gdshader     # Edge vignette + ember bloom
  scanline.gdshader     # Subtle scanline grain overlay
fonts/                  # Add font files here (see below)
```

## Fonts

The main menu references three fonts that are not bundled. Add them to `res://fonts/` and the menu will pick them up automatically:

| File | Use |
|---|---|
| `Cinzel-SemiBold.ttf` | Game title, menu items, card headings |
| `JetBrainsMono-Regular.ttf` | Eyebrow labels, stats, input hints |
| `Inter-Regular.ttf` | Body text (reserved for future UI) |

The menu falls back to Godot's default font if any file is missing.

## Target platform

Steam Deck (1280x800, 16:10). The project is configured for GL Compatibility rendering at that base resolution with `canvas_items` stretch.
