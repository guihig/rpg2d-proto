# Architecture

## Principles
- **Composition over inheritance.** An actor is a `CharacterBody2D` plus component child nodes. Shallow inheritance (`Actor` → `Player`/`Enemy`) is fine, but behavior lives in components.
- **Call down, signal up.** Parents call methods on children, and children emit signals. Siblings are wired by the parent.
- **EventBus for cross-system events only.**
- **Data in Resources, logic in scripts.** `ItemData`, `ClassData`, `EnemyData`, `SkillData` and `LootTable` are `class_name … extends Resource` with `@export` fields, and their instances live in `data/*.tres`.
- **Pure logic is testable.** Formulas live in static functions with no scene dependency.

## Autoloads (`src/autoload/`)
| Autoload | Responsibility |
|---|---|
| `EventBus` | Global signals: `enemy_killed`, `enemy_damaged(info)`, `item_picked_up(item)`, `player_leveled(level)`, `xp_gained`, `skill_xp_gained(skill_id, amount)`, `skill_leveled`, `item_crafted(id)`, `quest_updated(id)` |
| `GameState` | Current `Character` (`ensure_character()`), `CLASSES` registry, the seeded `rng`, hardcore flag |
| `SaveManager` | `Character` ⇄ `user://saves/<slot>.json` (`slot_1` top-down, `side_1` side view) (versioned, atomic temp-file write, `migrate()` per version); autosaves on quit |
| `SceneRouter` | Scene transitions (hub ↔ dungeon), loading screen, fade |
| `Fx` | Game feel: hitstop (game-time based), screen shake (via `ShakeCamera`), floating text |

## Components (`src/core/components/`)
`HealthComponent` (hp, max_hp, `damaged`, `died`) · `StatsComponent` (base from ClassData/EnemyData + equipment modifiers) · `Hitbox` (Area2D, deals `DamageInfo`) · `Hurtbox` (Area2D, receives it and forwards to Health) · `VelocityComponent` · `KnockbackComponent` · `LootDropComponent` (rolls a LootTable on `died`) · `SkillCasterComponent`

## State machine (`src/core/state_machine/`)
A node-based FSM: a `StateMachine` node with `State` children (`enter`, `exit`, `update`, `physics_update`, `handle_input`). States request transitions by name.
- Player: Idle, Move, Attack, Charge, Dodge, Cast, Hurt, Dead
- Enemy: Idle, Patrol, Chase, Attack (pattern), Flee, Dead
Add a second parallel FSM (e.g. for upper-body actions) only when you need one.

## Combat data flow
```
Hitbox(DamageInfo) ─area_entered─▶ Hurtbox ─▶ DamageCalc.resolve(info, target_stats) ─▶ HealthComponent.apply()
                                                                            └▶ EventBus / damage number / hitstop
```
`DamageInfo` (RefCounted): amount, type (physical/fire/…), source, knockback, crit flag.

## Implemented layout (M1)
- Player: `src/entities/player/player.tscn` + `states/` (Idle, Move, Charge, Attack, Dodge, Hurt, Dead). Attack input → Charge; release decides slash vs spin.
- Enemies: shared `enemy.gd` + `EnemyData`; per-type scenes (`cave_spider.tscn`, `wisp.tscn`) pick their attack state (`lunge.gd` / `shoot.gd`).
- `HitFeedback` component = flash + damage number + hitstop + shake on `Hurtbox.hurt`.
- `LootDropComponent` rolls on `Health.died`, spawns `ItemPickup`s in the actor's parent; pickups add to `GameState.inventory`.

## RPG layer (M2)
- `src/progression/`: `ClassData` (stats, growth, attack style/stat, patterns, allowed weapon types, starting items), `XpCurve` (level + skill curves), `Character` (pure data: level, xp, skill_xp, `Inventory`, equipment; `to_dict`/`from_dict`).
- `Player._ready` reads `GameState.ensure_character()`, sets sprite/patterns, and `refresh_stats()` = `stats.set_base(character.stat_block())` + `replace_modifiers([equipment, skills], character.modifiers())`.
- Hits carry `DamageInfo.skill` + `source`; `Enemy` re-emits `EventBus.enemy_damaged`, and the Player awards skill XP only for its own hits. Ranged classes fire through the Player's `PatternEmitter`, whose projectiles get the shooter's stats, attack stat (`attack`/`magic`), skill and pierce.
- Items: `ItemStack` (item + count + rolled `AffixRoll`s); equipment never stacks. `ItemDB` resolves ids. `LootDropComponent` biases gear to the class and rolls affixes.
- UI: `UiTheme` (colors + code-built Theme), HUD, `InventoryScreen` (CanvasLayer, pauses, invisible focus Buttons over drawn slots), `title_screen`.

## Bullet patterns
`BulletPattern` Resource (count, spread, speed, rotation per wave, waves, delay) is spawned by a `PatternEmitter` node. Projectiles are pooled (keep ~200 alive) and use `Area2D`, not physics bodies.

## Data model (Resources)
```
ClassData:  id, name, sprite, base_stats, growth, attack_style, attack_stat, main_skill,
            basic/charged_pattern, allowed_weapon_types, starting_items  (talents: M3)
ItemData:   id, name, icon, rarity, stack_size, value, heal_amount
  └ EquipmentData: slot, weapon_type, modifiers[], affix_pool
AffixPool:  affixes[AffixData{label, prefix?, stat, min..max, percent, weight}]
EnemyData:  id, name, scene, base_stats, xp, loot_table, behaviors
SkillData:  id, name, cooldown, cost, scaling, effect scene
LootTable:  entries[{item|sub_table, weight, min,max}], rolls, guaranteed[]
```
Runtime item instances are `ItemStack` RefCounted objects (item + count + rolled affixes), and only those get serialized.

## Save format
JSON `{version, saved_at, hardcore, character: {class_id, level, xp, skills, equipment, inventory}}` with item ids + rolled affixes (quest flags and stash come in M3). Never serialize node paths or resources directly. Save ids.

## M3 systems
- **Bosses:** `Boss` (extends `Enemy`, `src/entities/enemies/boss/`) holds the phase, roar,
  telegraph drawing and summons, and joins group `boss` (the HUD draws its bar). Tuning lives
  in `BossData` (phase thresholds, per-phase attack lists, cooldowns, patterns, slam/charge
  numbers, summon scene). The AI is the `Fight` state: `boss_fight.gd` (top-down Warden),
  `src/sideview/enemies/side_boss_fight.gd` (Brood Matron, with gravity).
- **Classes:** `ClassData.charged_action` (`""` spin/volley, `shadowstep`, `summon`, `bloom`)
  is dispatched by the player's Attack state, with costs and minions in `ClassAbilities`.
  `Minion` orbits the player and shoots.
- **Echoes and talents:** `EchoData` extends `EquipmentData` (ECHO slot; `Player.use_echo`).
  `TalentBook` (`Character.talents`) has points, ranks, `modifiers()` and
  `value(&"special")`. Content is in `tools/content/talent_content.gd`.
- **Bags:** `BagSlots` (`Character.bags`): 4 slots, and the backpack is 16 + bag sizes
  (`Inventory.resize`). Equip, swap and unequip rules live there; `Inventory.sort` merges
  stacks and orders items.
- **Crafting** (`src/items/crafting/`): `RecipeData` (output, `RecipeIngredient`s, gold,
  Smithing level, xp) holds the rules: `check()` returns a `Result`, `craft(character, rng)`
  takes the inputs, rolls affixes (+1 on a masterwork) and gives Smithing XP. A `RecipeBook`
  (`data/crafting/haven_forge.tres`) lists one station's recipes (`sorted_for(class)`).
  `CraftScreen` (a `MenuScreen`) shows it; the hub's Forge npc opens it. Content is in
  `tools/content/craft_content.gd`. Smithing is a `Character.SKILLS` entry with no stat bonus.
- **Quests and flags:** `QuestData` / `QuestLog` (`Character.quests`). `Character.flags`
  gates doors (`TravelGate.required_flag`), bosses (`SideLevel.boss_flag`) and where
  Continue starts (`GameState.start_scene()`).

## Side-view mode (`src/sideview/`)
- `GameState.side_view` / `set_side_view()` switches the save slot (`side_1`) and the start
  scene. Everything else (Character, items, HUD, menus) is shared.
- `SidePlayer` extends `Player`; `side_player.tscn` inherits `player.tscn` and swaps the
  state scripts (Idle/Move = run + jump, Charge, Attack (aimed up/down/ahead), Dodge = dash,
  Hurt, Dead → reload the level). Movement helpers: `step()`, `run()`, `apply_gravity()`,
  `try_jump()` (ground, coyote, wall), `is_wall_sliding()`, `aim_direction()`.
- Ground enemies use `side_walk.gd` (patrol, turn at walls and ledges, chase at the same
  height, contact damage by pulsing a Hitbox). Fliers reuse the top-down scenes.
- `SideLevel` extends `Level`: checkpoint respawn per level, level-enter flag, boss flag +
  exit unlock, title banner. `SideCheckpoint` (shrine) and `SideHazard` (spikes) are
  Area2Ds on mask 2.
- Levels are generated by `tools/build_sideview.gd` from `tools/content/<id>.txt`. One-way
  ledges are tiles whose collision polygon is one-way (`build_test_room.gd` ONE_WAY).
