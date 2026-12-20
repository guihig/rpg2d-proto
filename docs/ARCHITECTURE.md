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
| `EventBus` | Global signals: `enemy_killed(enemy_data, position)`, `item_picked_up(item)`, `player_leveled(level)`, `skill_xp_gained(skill_id, amount)`, `quest_updated(id)` |
| `GameState` | Current character, inventory, run state, the seeded `rng`, hardcore flag |
| `SaveManager` | Serialize GameState to `user://saves/slot_N.json` (versioned schema, with migration per version) |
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

## Bullet patterns
`BulletPattern` Resource (count, spread, speed, rotation per wave, waves, delay) is spawned by a `PatternEmitter` node. Projectiles are pooled (keep ~200 alive) and use `Area2D`, not physics bodies.

## Data model (Resources)
```
ClassData:  id, name, base_stats, growth, allowed_weapon_types, skills[], talent_tree
ItemData:   id, name, icon, rarity, item_type, stack_size, value
  └ EquipmentData: slot, weapon_type, base_stats, affix_pool
EnemyData:  id, name, scene, base_stats, xp, loot_table, behaviors
SkillData:  id, name, cooldown, cost, scaling, effect scene
LootTable:  entries[{item|sub_table, weight, min,max}], rolls, guaranteed[]
```
Runtime item instances (rolled affixes) are `ItemInstance` RefCounted objects, and only those get serialized.

## Save format
JSON with `"version"`, the character, inventory (item ids + rolled affixes), skill XP, quest flags and stash. Never serialize node paths or resources directly. Save ids.
