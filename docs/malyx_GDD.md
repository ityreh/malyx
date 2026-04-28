# Malyx — Game Design Document
**Version:** 0.2 (Concept Phase)
**Genre:** Rogue-Lite Autobattler-Platformer
**Target Platform:** PC (Steam), later console
**Engine:** Godot 4 (GDScript)
**Tagline:** *"The tower never ends. Neither does greed."*

---

## 1. Vision & Elevator Pitch

**Malyx** is a vertical rogue-lite platformer with fast, momentum-based platforming, a deep loot system, and fully automatic combat. The player **moves manually** through a procedurally generated tower — but once enemies are in range, the **character fights fully automatically** using their equipped weapons and abilities. The real depth lies in **loot combinations** and **platform positioning**, not manual aiming.

**Core Fantasy:** An overpowered, fully-equipped character that automatically destroys everything around it — while the player only needs to control *where* they stand. The loot completely determines *how* the fighting happens.

---

## 2. Gameplay Pillars

| Pillar | Description |
|---|---|
| **Vertical Flow** | Movement feels fluid, fast, and satisfying — momentum is rewarded |
| **Auto-Combat, Manual Positioning** | The character fights on its own; the player decides *where* to stand and *when* to retreat |
| **Meaningful Loot** | Every item changes what, how, and how often attacks fire automatically |
| **Synergy Hunting** | Weapons, passives, and affixes combine into escalating builds |
| **One More Run** | Short sessions (~10–20 min), but high replayability |

---

## 3. Core Mechanics

### 3.1 Movement System

Controls are based on a momentum model:

- **Running & Accelerating:** The longer you run, the faster the character becomes — up to a cap
- **Wall Slide & Wall Jump:** Slowly slide down walls; jumping off gives a directional boost
- **Dash:** Short impulse-dash (ground and air); brief cooldown; can be modified by items
- **Jump Combos:** Double jump, stomping attack, and "Platform Crash" (downward through fragile floors)
- **Combo Multiplier:** Movement without ground contact or kill streaks increase the loot drop multiplier

### 3.2 Combat System — Autobattler

Combat runs **fully automatically** once enemies are in range. The player makes no manual attack decisions — all combat power comes from equipped gear.

#### Equipment & Auto-Attack
- The player equips **one weapon** that attacks automatically on its own timer
- The weapon's base type determines its fundamental attack pattern: range, targeting mode, and attack rate
- All other equipment slots — helmet, body armor, gloves, boots, belt, amulet, and two rings — enhance the character through **affixes only**; there are no separate passive items
- Every combat modifier (on-hit effects, attack speed, status procs, damage scaling) comes from affixes rolled on equipped gear

#### Positioning as Core Mechanic
Since combat runs automatically, **where the player stands** becomes the tactical decision:
- Close to enemies = faster targeting for melee weapons
- Elevated position = more enemies in line of sight for ranged weapons
- Moving through enemy groups can trigger on-contact affixes (e.g. boots with Momentum Trail leave a damage zone on dash)
- Platform choice affects which enemy types are reachable

#### Status Effects (via item affixes)
Burning, Freezing, Poisoning, Stunning, Vulnerability — applied automatically through weapon and gear affixes, never manually.

### 3.3 Floor System

Each floor consists of:

1. **Entry Platform:** Player lands/appears, brief orientation phase
2. **Combat Area:** Procedural platform layouts with enemy waves
3. **Reward Phase:** Loot drop
4. **Ascent:** Door / portal to the next floor (or optional secret passage)

**Floor Types:**

| Type | Frequency | Special Feature |
|---|---|---|
| Standard | 72% | Normal combat floor |
| Elite | 20% | One elite enemy with modifiers, better loot |
| Boss | 5% | Floor boss with unique moveset |
| Secret | 3% | Hidden floor with special reward |

### 3.5 Floor 0 — The Base

Floor 0 is a persistent hub that exists outside the tower. The player always returns here on death. It contains no combat.

**On Death:**
- All equipped items and crafting materials are kept
- The player is returned to Floor 0
- From Floor 0, the next run begins at any floor from 1 up to the highest floor previously reached

**Crafting Bench:**
- Available permanently at Floor 0
- Allows affixes on kept items to be rerolled or modified using crafting materials
- Enables targeted preparation before diving back into the tower

This creates a loop where each failed run advances the character's gear, and the floor selection system lets players skip past already-mastered content to push their personal frontier.

### 3.4 Curse System

Every 10 floors a **tower curse** activates, remaining active until the next boss kill:

- *"Eternal Night"* — Field of vision severely reduced
- *"Decaying Floors"* — Platforms dissolve 4s after being stepped on
- *"Blood Pact"* — Every kill costs 5% HP but grants a loot bonus
- *"Mirror Tower"* — Enemies copy the last player skill used
- *"Time Pressure"* — Each floor only allows 45 seconds before all platforms collapse

---

## 4. Character Classes

Classes define **starting weapons, passive bonuses, and the ultimate** — not the manual playstyle. All classes fight automatically, but with different focuses.

### 4.1 The Blade Runner (Starter Class)
**Playstyle:** Melee swarm, speed-focused
**Starts with:** 2× Short Blades (melee, high speed)
**Class Passive:** Every kill increases movement speed by 2% (stacks up to ×20, resets on hit)
**Weapon Affinity:** Blades scale with movement speed — the faster you move, the more damage
**Ultimate:** Blade Storm — all weapons fire for 3s at 5× speed, invulnerability during

### 4.2 The Rubble Warden
**Playstyle:** Few, slow hits, massive damage per hit
**Starts with:** 1× War Hammer (slow strike, area damage)
**Class Passive:** Every 5th automatic attack hits all enemies on the current platform simultaneously
**Weapon Affinity:** Heavy weapons scale with max HP — building tanky pays off doubly
**Ultimate:** Earthquake — destroys the current platform, all enemies on it take massive damage and fall

### 4.3 The Aether Huntress
**Playstyle:** Ranged, many projectiles, chain effects
**Starts with:** 1× Aether Bow (medium range, pierces one enemy)
**Class Passive:** Projectiles that kill an enemy bounce on to the next (max. 3 bounces)
**Weapon Affinity:** Ranged weapons scale with floor height — the higher in the tower, the more damage
**Ultimate:** Star Rain — 12 projectiles rain down on the entire floor for 4s, hitting randomly

---

## 5. Progression & Meta-Progression

### 5.1 Within a Run

- **Loot Drops:** Enemies drop equipment items with random bases and affixes; equipping better items is the core progression loop
- **Equipment Slots:** One weapon + eight armor slots (helmet, body armor, gloves, boots, belt, amulet, two rings) — nine slots total
- **Item Rarity:** Higher rarity items carry more affixes, enabling deeper combinations; finding a high-rarity item mid-run is a meaningful power moment
- **Persistence:** All items and crafting materials are kept on death; progress is never fully lost

### 5.2 Item Progression

Items improve through discovery and crafting. Higher floors drop higher rarity items with more affix slots. Finding a better item and choosing to equip it is the core progression moment. It combines with a crafting system where affixes can be rolled with special crafting materials.

| Rarity | Color | Rarety | Implicit | Prefix | Suffix |
|---|---|---|---|---|---|
| Common | #ffffff | 1 | 1 | 0 | 0 |
| Uncommon | #1eff00 | 2 | 1 | 1 | 0 |
| Rare | #0070dd | 3 | 1 | 1 | 1 |
| Epic | #a335ee | 5 | 1 | 2 | 2 |
| Legendary | #ff8000 | 13 | 1 | 3 | 3 |
| Unique | #e6cc80 | Boss only | 1 | 3 | 3 |

### 5.3 Persistence Between Runs

- **Items:** All equipped items persist through death and carry into the next run
- **Common Crafting Materials:** Collected from floor loot; used at the crafting bench for basic affix rerolls and modifications; persist after death
- **Boss Materials:** Rare currency from boss kills; used for advanced crafting at the bench; persist after death
- **Floor Selection:** At the start of each run, the player chooses any floor from 1 up to their personal highest reached floor — allowing them to skip already-cleared content and push directly toward their frontier

---

## 6. Enemy Design

### 6.1 Enemy Types

| Type | Behavior | Example |
|---|---|---|
| Jumper | Follows the player vertically, leaps up platforms | Shadow Runner |
| Ranged | Stays at distance, fires projectiles | Tower Archer |
| Tank | Slow, high HP, blocks platforms | Stone Colossus |
| Swarm | Many small, fast enemies with low HP | Ash Plague |
| Elite | Random modifier combination from a pool | Ember Guardian |

### 6.2 Elite Modifiers (randomly combined)

- *Mirrored* — reflects 20% of received damage back
- *Regenerating* — heals 2% HP/s as long as no damage taken in last 3s
- *Exploding* — leaves a damage zone on death
- *Accelerated* — moves 50% faster than base version
- *Shielded* — spawns two minion enemies as a shield

---

## 7. Bosses

Every tower section (every 15 floors) ends with a boss. Bosses are not fully procedural — they have fixed movesets, but random **boss modifiers** (2 from a pool of 8).

### Boss Examples

**Boss 1 — The Chain Keeper (Floor 15)**
Throws a chain whip, pulls the player toward itself, can block platforms with chains.
Soul: *"Chain Soul"* → Item Affix: Attacks can briefly bind enemies

**Boss 2 — The Ash Queen (Floor 30)**
Flies through the floor, spawns fire circles, Phase 2 at 50% HP: crashes down and shakes all platforms.
Soul: *"Ember Soul"* → Item Affix: Kills leave burning areas

**Boss 3 — The Mirror Warden (Floor 50)**
Copies exactly one of the last player skills used and deploys it against the player.
Soul: *"Mirror Soul"* → Item Affix: 10% chance to double a copy of the deployed skill

---

## 8. Audio-Visual Concept

### 8.1 Art Style
- **Perspective:** 2.5D side-scroller (slight depth through parallax layers)
- **Style:** Dark fantasy with neon-like highlight effects on loot and skills
- **Color palette per tower section:** Catacombs (blue-gray), Boughs (green-ochre), Forge (red-orange), Abyss (purple-black), The Summit (white-gold)

### 8.2 Audio
- **Soundtrack:** Electronic-orchestral hybrids; tempo rises with the combo multiplier
- **Sound Design:** Each loot rarity has its own drop sound (common: thud → mythic: epic choir sting)
- **Dynamic Music:** Music density increases per floor — more layers activate as more enemies are active

---

## 9. Monetization (optional, for later planning)

- **Purchase Model:** One-time purchase (Buy-to-Play), no pay-to-win
- **Cosmetic DLCs:** Character skins, weapon trails, floor themes
- **Expansions:** New tower sections, classes, storyline extensions

---

## 10. Open Design Questions

- [ ] Should there be a storyline/lore that reveals itself through loot descriptions and environmental details?
- [ ] How many classes at launch (recommendation: 3 starter + 2 unlockable)?
- [ ] Multiplayer mode: co-op tower (2 players) or PvP race (who climbs faster)?
- [ ] Controller support from the start?
