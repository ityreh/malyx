# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Malyx** is a rogue-lite autobattler-platformer game in the design/pre-production phase. There is no engine code yet — the repository currently holds only game design documents. The project will be built with **Godot 4 (GDScript)**.

Design documents live in `docs/`:
- `malyx_GDD.md` — Full Game Design Document (vision, mechanics, classes, bosses, audio-visual concept, monetization)
- `malyx_loot_und_prototyp.md` — Loot tables, affix/synergy tables, and the 5–6 week prototype roadmap

## Core Design Concepts

Understanding these is essential for any implementation work:

**The central tension:** the player controls *where* the character stands, not how they fight. Combat is fully automatic; positioning is the skill expression.

### Movement
- Momentum-based horizontal movement with acceleration cap
- Wall slide / wall jump, ground + air dash (cooldown)
- Platform crash-through (down + jump)
- A combo multiplier tracks consecutive jumps — higher combo = better loot on kill

### Auto-Combat
- One equipped weapon fires automatically on its own timer — no manual attack input
- The weapon's base type sets its attack pattern (range, targeting mode, attack rate)
- The **only manual combat input** is the Ultimate (Space), which charges via kills
- Positioning determines reach and line-of-sight, making it the primary tactical lever

### Loot & Equipment
- Nine equipment slots: one weapon + helmet, body armor, gloves, boots, belt, amulet, two rings
- All non-weapon slots enhance the character purely through **affixes** — there are no separate passive items
- Weapon affixes modify attack behavior (on-hit effects, targeting, damage); equipment affixes enhance stats or trigger secondary effects (e.g. boots: dash leaves damage zone, gloves: on-kill attack speed burst)
- Item progression comes from finding higher-rarity drops deeper in the tower — rarity gates how many affix slots an item has
- Rarity tiers: Common (1 affix) → Rare → Epic → Legendary → Mythic → Divine (6 affixes + soul slots)

### Stage Structure
- Procedurally generated vertical stages with platform layouts and enemy waves
- Every 10 floors a **curse** activates (reduced vision, decaying platforms, health-cost kills, etc.) — persists until next boss
- Special stage types: boss (5%), secret (3%); remainder is standard and elite floors

### Death Loop & Persistence
- On death the player keeps all equipped items and crafting materials — nothing is lost
- The player returns to **Floor 0**, a persistent hub with a crafting bench
- The crafting bench lets players reroll or modify affixes using collected materials (common materials from floors, rarer materials from bosses)
- At the start of the next run the player picks any floor from 1 up to their personal highest reached — skipping cleared content to push their frontier

### Starting Classes
| Class | Style |
|---|---|
| Blade Runner (starter) | Melee swarm, speed-focused |
| Rubble Warden | Heavy, slow AoE hits |
| Aether Huntress | Ranged projectiles with ricochet |

## Prototype Roadmap (from `malyx_loot_und_prototyp.md`)

When development begins, follow the 5-phase plan:
1. **Week 1–2:** Movement core — momentum, wall jump, dash, platform crash
2. **Week 2–3:** Auto-combat basics — one weapon type, enemy waves, health/death
3. **Week 3–4:** Procedural stage generation — vertical layout, floor progression
4. **Week 4–5:** Loot system — drops, upgrades, affixes, synergies
5. **Week 5–6:** Polish + playtesting — feel tuning, UI, external feedback session
