# Malyx — Loot Tables & Prototype Concept
**Version:** 0.2
**Document Type:** Loot Design + Technical Prototype Concept
**Engine:** Godot 4 (GDScript)

---

# Part 1: Loot System

## 1.1 Rarity Tiers

| Tier | Name | Color | Drop Chance | Implicit | Prefixes | Suffixes |
|---|---|---|---|---|---|---|
| 1 | Common | #ffffff | 55% | 1 | 0 | 0 |
| 2 | Uncommon | #1eff00 | 27% | 1 | 1 | 0 |
| 3 | Rare | #0070dd | 12% | 1 | 1 | 1 |
| 4 | Epic | #a335ee | 5% | 1 | 2 | 2 |
| 5 | Legendary | #ff8000 | 1% | 1 | 3 | 3 |
| 6 | Unique | #e6cc80 | Boss drops only | 1 | 3 | 3 |

**Implicit** modifiers are fixed per item base type and always present. **Prefixes** and **suffixes** are randomly rolled from the affix pool at drop time and can be modified at the crafting bench. Common items have no prefix or suffix slots — only the implicit.

---

## 1.2 Equipment Slots

The player has nine equipment slots. The weapon is the only active combat element; all other slots enhance the character exclusively through their affixes.

| Slot | Base Stat | Affix Focus |
|---|---|---|
| Weapon | — | Attack behavior, on-hit effects, targeting |
| Helmet | HP, Crit Chance | HP, crit chance, vision range |
| Armor | Armor, Resistance | Damage reduction, HP, status resistances |
| Gloves | — | Attack speed, crit damage, on-hit procs |
| Boots | Movement Speed | Movement speed, dash, jump force, combo multiplier |
| Belt | HP | HP, loot quality, on-kill heals |
| Amulet | — | Ultimate charge rate, tower-scaling effects |
| Ring ×2 | — | Damage bonuses, status effect chance, scaling |

---

## 1.3 Weapon Base Types

One weapon is equipped at a time. Its base type defines the fundamental attack pattern; affixes then shape behavior on top.

| Weapon Type | Range | Targeting Mode | Attack Rate | Base Damage |
|---|---|---|---|---|
| Short Blades | Very short | Nearest enemy | Very fast | Low |
| War Hammer | Short | All in melee range (AoE) | Slow | Very high |
| Aether Bow | Long | Nearest enemy, pierces | Medium | Medium |
| Bone Thrower | Medium | Random enemy | Fast | Low-medium |
| Lightning Staff | Very long | Farthest enemy | Medium | Medium |
| Plague Orb | Medium | All enemies simultaneously (DoT) | Very slow | Low/tick |
| Chain Scourge | Short-medium | Chains 3 enemies | Medium | Medium |
| Shadow Daggers | Short | 3 random enemies simultaneously | Fast | Low |

---

## 1.4 Affix Tables

Affixes are split by item type. Weapon affixes modify attack behavior directly; equipment affixes enhance the character or trigger secondary effects.

### Weapon Affixes

#### Basic (Common and above)

| Affix Name | Effect | Min | Max |
|---|---|---|---|
| Sharp | +X attack power | +5 | +80 |
| Swift | +X% attack speed | +3% | +30% |
| Crit Blade | +X% critical hit chance | +1% | +12% |
| Crit Force | +X% critical damage multiplier | +10% | +80% |
| Long-Reaching | +X% attack range | +5% | +40% |
| Piercing | Attacks ignore X% armor | 5% | 35% |

#### Advanced (Uncommon and above)

| Affix Name | Effect |
|---|---|
| Burning | Hits set enemies on fire (X damage/s for 3s) |
| Freezing | Hits slow enemies by X% |
| Poisoning | Hits poison (X damage/s for 5s, stacks) |
| Lightning-Charged | Every 5th hit unleashes chain lightning (hits up to 3 enemies) |
| Lifesteal | X% of damage returned as HP |
| Knockback | Hits push enemies back |
| Double Strike | X% chance to immediately repeat the attack |
| Area Explosion | Kills create a small explosion (25% of last hit as AoE) |

#### Superior (Rare and above)

| Affix Name | Effect |
|---|---|
| Soul Hunger | Every kill charges the weapon — next hit deals ×3 damage |
| Mirror Strike | 15% chance to mirror the attack onto a random enemy |
| Platform Breaker | Kills on fragile platforms trigger an immediate explosion |
| Blood Price | -15% max HP, but this weapon deals +50% damage |
| Slow Motion | Hits briefly slow ALL enemies (0.3s, 20% chance) |
| Chain Lightning | Kills send a lightning bolt to the nearest enemy (max. 3 chains) |
| Abyss Echo | Fires a second, weaker shot after a 0.5s delay |
| Warden's Curse | Enemies hit take more damage from all sources |

#### Exceptional (Epic and above)

| Affix Name | Effect |
|---|---|
| Tower Tyrant | Per floor above 30: +2% weapon damage permanently |
| Divine Punishment | Ultimate use doubles this weapon's damage for 5s |
| Abyssal Hunger | +8% damage per other item slot filled |
| Eternal Fire | Burning from this weapon never expires (until enemy dies) |
| Platform Thief | Elite kill: permanently steal the elite's modifier for the run |

#### Pinnacle (Legendary and Unique only)

| Affix Name | Effect |
|---|---|
| Tower Echo | Weapon always fires twice (no damage bonus) |
| Soul Eater | Weapon can carry up to 3 boss souls simultaneously |
| The Undying | Damage scales with current floor number ×5 |
| Time Thief | Every kill: -0.5s on weapon cooldown |
| Blood Moon | Every 13th floor: all enemies die instantly on first hit (no loot) |

---

### Equipment Affixes

These appear on non-weapon slots. The same rarity gates apply.

| Affix Name | Slot(s) | Effect |
|---|---|---|
| Fortified | Armor, Belt, Helmet | +X max HP |
| Armored | Armor | +X% damage reduction |
| Resistant | Armor, Helmet | +X% resistance to status effects |
| Eagle-Eyed | Helmet | +X% vision range |
| Focused | Helmet | +X% crit chance |
| Quick Hands | Gloves | +X% attack speed |
| Lethal Precision | Gloves | +X% crit damage |
| Trigger Fingers | Gloves | X% chance on hit: trigger an immediate second shot |
| On-Kill Burst | Gloves | On kill: +X% attack speed for 3s |
| Swift Feet | Boots | +X% movement speed |
| High Jumper | Boots | +X jump force |
| Momentum Trail | Boots | Dash leaves a damage zone for 2s |
| Combo Rush | Boots | +X% combo multiplier gain |
| Vital Strike | Belt | Kills restore X HP |
| Scavenger | Belt | +X% loot drop quality |
| Tower Sense | Amulet | +X% ultimate charge rate |
| Ascendant | Amulet | +X% damage per 10 floors climbed |
| Volatile Touch | Ring | X% of damage dealt as bonus elemental damage |
| Marked Prey | Ring | Enemies you hit take X% increased damage from all sources for 3s |
| Soul Ring | Ring | +X% boss soul drop chance |

---

## 1.5 Notable Affix Interactions

Certain affix combinations create emergent power spikes. These are not enforced mechanically — they arise naturally from stacking specific affixes across equipment.

| Interaction | Affixes Involved | Result |
|---|---|---|
| Burning Cascade | Weapon: Burning + Eternal Fire; Gloves: On-Kill Burst | Permanent burning stacks combined with rapid attack speed after each kill |
| Lightning Storm | Weapon: Lightning-Charged + Chain Lightning; Ring: Volatile Touch | Chains bounce repeatedly with bonus elemental damage on each jump |
| Dash Assassin | Boots: Momentum Trail; Weapon: Burning | Dashes create damage zones that the weapon then ignites |
| Crit Spiral | Helmet: Focused; Gloves: Lethal Precision; Weapon: Crit Blade | Stacked crit stats produce frequent devastating hits |
| Tower Scaling | Weapon: Tower Tyrant; Amulet: Ascendant | Both bonuses compound — significantly stronger in the late tower |

---

# Part 2: Prototype Concept

## 2.1 Prototype Goal

The prototype should be playable within **4–6 weeks** and answer the following core questions:
1. Does the movement feel right?
2. Is the autobattler combat satisfying without much loot complexity?
3. Is positioning as a tactical element noticeable?
4. Does the equipment affix system create meaningful upgrade moments?
5. Does the death loop (keep items → craft → re-enter) feel rewarding rather than punishing?

**Scope:** 10 playable floors, 1 class (Blade Runner), 3 weapon base types, subset of affixes, basic Floor 0 hub with placeholder crafting, no boss (placeholder at the end).

---

## 2.2 Tech Stack

| Component | Choice | Reason |
|---|---|---|
| Engine | **Godot 4** | Free, fast 2D prototyping, GDScript is easy to iterate |
| Language | GDScript | Native to Godot 4, no external dependencies |
| Version Control | Git + GitHub | Standard |
| Art (Prototype) | Kenney.nl Free Assets | No artist needed for prototype |
| Audio (Prototype) | Freesound.org | Free SFX |

---

## 2.3 Prototype Phases

### Phase 1 — Movement Core (Week 1–2)

**Goal:** The movement system is in place and feels good.

**Tasks:**
- [ ] Set up character controller with physics engine
- [ ] Implement running with momentum (acceleration + deceleration)
- [ ] Jump + double jump
- [ ] Wall slide + wall jump
- [ ] Dash (ground + air, 1 charge)
- [ ] Camera: follows player vertically, slight screen shake on landing
- [ ] Platform types: normal, fragile (breaks after 1s), sinking

**Acceptance Criteria:**
- Player can smoothly jump across 5 platforms without feeling "heavy"
- Dash feels snappy and precise
- No getting stuck on wall edges

---

### Phase 2 — Autobattler Combat (Week 2–3)

**Goal:** Automatic combat feels satisfying — the player feels that positioning matters.

**Tasks:**
- [ ] Weapon component: data structure (range, attack rate, targeting logic, damage)
- [ ] Auto-attack loop: weapon finds targets in radius itself, fires on timer
- [ ] Implement targeting logic: Nearest / Random / Farthest enemy
- [ ] Hitbox system for auto-projectiles and melee strikes
- [ ] Enemy Type 1: Jumper (follows player vertically)
- [ ] Enemy Type 2: Ranged (stationary, fires projectiles)
- [ ] Enemy HP bar (above enemy, small)
- [ ] Enemy AI: state machine (Idle → Move to Player → Attack → Death)
- [ ] Hit feedback: screen shake, particles (placeholder), hit sound
- [ ] Player HP + damage numbers (floating above enemies)
- [ ] 3 starter weapons: Short Blade (melee), Aether Bow (ranged), Plague Orb (AoE)
- [ ] Ultimate (Spacebar): manually activatable, charges through kills
- [ ] Weapon range visualization (debug mode toggle)

**Acceptance Criteria:**
- Player can simply stand around and watch the character fight automatically
- Positioning on an elevated platform provides a visible advantage (more enemies in range)
- Different weapons feel distinctly different (speed, sound, range)

---

### Phase 3 — Floor Generator & Hub (Week 3–4)

**Goal:** Procedural floors work and feel varied; Floor 0 hub exists as the death landing point.

**Tasks:**
- [ ] Floor template system: 5–8 pre-made room layouts as building blocks
- [ ] Random selection + rotation of templates per floor
- [ ] Enemy wave system: enemies spawn on entering the floor
- [ ] Floor completion: all enemies dead → exit (door/portal) opens
- [ ] Floor counter (UI)
- [ ] Transition between floors (brief fade animation)
- [ ] Floor 0 hub scene: static room with crafting bench (placeholder) and floor-select UI
- [ ] Death → Floor 0 transition: player retains all items and materials
- [ ] Floor selection UI: show floors 1–N where N = highest floor reached this save; player picks entry point
- [ ] Persist highest-floor-reached across deaths (save to disk)

**Acceptance Criteria:**
- No identical floor layout twice in a row
- Transitions don't feel abrupt
- Dying returns the player to Floor 0 with items intact
- Player can restart from any previously reached floor

---

### Phase 4 — Equipment & Affix System (Week 4–5)

**Goal:** Equipment slots, item drops, and affixes work — gear progression is noticeable within a run.

**Tasks:**
- [ ] Equipment slot UI: 9 slots visible (weapon + 8 armor slots)
- [ ] Item pickup: show affix comparison between dropped item and equipped item; prompt swap decision
- [ ] Affix generation: items roll affixes based on rarity at drop time
- [ ] Rarity-gated drop system: floor depth increases average item rarity
- [ ] Implement 5 weapon affixes: Burning, Lifesteal, Double Strike, Lightning-Charged, Chain Lightning
- [ ] Implement 5 equipment affixes: Quick Hands (gloves), Momentum Trail (boots), Fortified (armor), Focused (helmet), Tower Sense (amulet)
- [ ] Stat display: DPS, HP, Speed — currently visible
- [ ] Item tooltip on hover (base type, affixes, stat comparison to equipped)
- [ ] Loot drop animation (item falls with rarity color glow from enemy)

**Acceptance Criteria:**
- Player feels a visible power increase when equipping a higher-rarity item
- Affix effects are visually recognizable (particles, numbers)
- Item comparison UI leads to meaningful decisions

---

### Phase 5 — Polishing & Playtesting (Week 5–6)

**Goal:** Prototype is stable enough for external playtesting.

**Tasks:**
- [ ] Main menu (Start, Quit, class selection placeholder)
- [ ] Pause menu
- [ ] Death: brief death screen → auto-transition to Floor 0 hub
- [ ] Floor 0 hub: display retained items and materials; crafting bench placeholder (reroll one affix for X common materials)
- [ ] Floor selection screen: grid/list of floors 1–N, locked beyond personal best
- [ ] Basic sound effects (running, jump, attack, death, loot)
- [ ] Performance check: 60 FPS with 20+ enemies simultaneously
- [ ] 5 external playtesters, written feedback form
- [ ] Maintain bug list and fix top 10 bugs

**Playtest Feedback Questions:**
1. How does the movement feel? (1–10)
2. Did you notice the character fights automatically — or did that confuse you?
3. Did positioning on platforms play a role for you?
4. Which weapon base type was your favorite and why?
5. Did losing feel fair? Did keeping your items make you want to try again?
6. When did you stop having fun — and why?

---

## 2.4 Prototype Scope (Intentionally Excluded)

| Feature | Reason |
|---|---|
| Bosses | Too complex for movement/combat validation |
| Full weapon table | Only 3 weapon base types for testing |
| Full affix table | Only 10 affixes implemented for validation |
| Full crafting system | Placeholder bench only — full material economy in beta |
| Curse system | Belongs in beta, not prototype |
| Multiple classes | One class is sufficient for validation |
| Storyline/Lore | No content needed for prototype |
| Co-op multiplayer | Massively increases complexity |
| Music soundtrack | Placeholder loops are sufficient |
| Manual basic attack | Not present — combat is fully automatic |

---

## 2.5 Milestone Overview

| Week | Milestone | Deliverable |
|---|---|---|
| 1 | Movement Alpha | Playable character on test level |
| 2 | Combat Alpha | Combat against 2 enemy types |
| 3 | Dungeon Alpha | 5 procedural floors playable |
| 4 | Loot Alpha | Items drop with affixes, equippable |
| 5 | Prototype Beta | 10 floors, fully playable |
| 6 | Playtesting | Feedback report + priority list |

---

## 2.6 Risks & Mitigation

| Risk | Probability | Mitigation |
|---|---|---|
| Movement doesn't feel good | Medium | Test early, expose physics parameters as tweakables |
| Procedural floors become boring | Medium | Build more templates, use rotation/mirroring |
| Affix complexity blows timeline | High | Scope capped at 10 affixes, enforce strictly |
| Performance issues | Low | Profile early, use object pooling for enemies |
| Lack of artist capacity | High | Kenney Assets + geometric placeholder art |
