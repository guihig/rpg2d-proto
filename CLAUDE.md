# rpg2d (working title)

Single-player, top-down 2D **action RPG** built with **Godot 4 (GDScript)**.
Original game. Its feel is inspired by Shining Soul II (GBA), Realm of the Mad God,
World of Warcraft and RuneScape. **No names, characters, art, music or levels from those
games**: borrow mechanics and feel, never content.

Read these before working on a feature:
- `docs/GDD.md`: game design (pillars, loop, classes, combat, loot, scope)
- `docs/ARCHITECTURE.md`: code structure, patterns, data model
- `docs/ART_PIPELINE.md`: pixel-art specs and asset rules
- `docs/ROADMAP.md`: milestones and current status
- `docs/RESEARCH.md`: research notes and sources behind these decisions

## Core decisions (change only on purpose, and update the docs when you do)
- Engine: Godot 4.7 (pinned by `flake.lock`), GDScript with **static typing everywhere**.
- Resolution: 480×270 internal viewport, integer-scaled (×4 = 1080p). Stretch mode `canvas_items`, aspect `keep`, nearest filtering.
- Tile grid: **16×16**. Characters are 16×24 or 24×24.
- Architecture: composition first (component nodes), with a finite state machine per actor, an EventBus autoload for cross-system signals, and Godot custom `Resource`s for all game data.
- Data-driven: classes, items, enemies, skills and loot tables are `.tres` files in `data/`. Gameplay code never hard-codes stats.
- Tests: GUT (`addons/gut`) for pure logic such as stats, damage, loot rolls and leveling.

## Layout
```
src/autoload/      EventBus, GameState, SaveManager (registered as autoloads)
src/core/          reusable components (Health, Hitbox, Hurtbox, Stats…) and the StateMachine
src/entities/      player, enemies, npcs: scenes plus scripts, each scene next to its script
src/combat/        damage calc, projectiles, bullet patterns, status effects
src/items/         ItemData / EquipmentData / LootTable resource *classes* (scripts)
src/skills/        SkillData resources and skill runtime
src/world/         hub town and dungeon scenes, spawners, transitions
src/ui/            HUD, menus, inventory
data/              .tres *instances* (the actual content)
assets/            exported art/audio; assets/_source holds .aseprite/.wav sources
tests/             GUT tests
tools/             editor scripts and import helpers
```

## Conventions
- Files and folders use snake_case. Classes use PascalCase via `class_name`. Signals are past tense (`died`, `item_picked_up`).
- One scene = one responsibility. Parents call children directly; children talk upward only through signals ("call down, signal up").
- Use EventBus only for events that cross systems (e.g. `enemy_killed` → quests, XP, achievements). Don't route local wiring through it.
- No `get_node("../../..")`. Use `@export` references or `%UniqueName`.
- Use `const` and preloads for scenes and resources, and avoid string paths scattered through the code.
- Keep pure logic (damage formula, loot roll, XP curve) in static funcs or RefCounted classes so GUT can test them without scenes.
- Seed RNG through one place (`GameState.rng`) so loot and runs are reproducible in tests. Cosmetic randomness (shake, text jitter) uses `randf()` so it never shifts gameplay rolls.
- Timers/cooldowns count **game time** (`delta` in `_physics_process`), never `Time.get_ticks_msec()`: wall-clock breaks under hitstop and slow frames.
- Toggle Area2D `monitoring`/`monitorable` with `set_deferred` (or `Hitbox.activate()`), and add nodes from physics callbacks with `call_deferred`.
- `-s` tool scripts compile before autoloads exist: they must not reference classes that use `EventBus`/`GameState`/`Fx` (use groups + `get()`/`call()`).

## Collision layers
| Layer | Name | Who is on it | Who scans it |
|---|---|---|---|
| 1 | world | wall/prop tiles | player, enemies, projectiles |
| 2 | player | player body | pickups |
| 3 | enemies | enemy bodies | enemies |
| 4 | player_hurtbox | player Hurtbox | enemy Hitboxes, enemy projectiles |
| 5 | enemy_hurtbox | enemy Hurtboxes | player Hitboxes |
| 6 | pickups | ItemPickup | – |

## Commands
- Dev shell: `nix develop` (Godot, gdtoolkit, Aseprite, sfxr, imagemagick)
- Run the game: `godot --path .` (or open the folder in the editor)
- Format/lint: `gdformat src tests tools && gdlint src tests tools`
- Regenerate input map: `godot --headless -s tools/setup_input_map.gd` (edit ACTIONS there, not by hand)
- Rebuild tileset + test room map: `godot --headless -s tools/build_test_room.gd` (overwrites `src/world/test_room_map.tscn`)
- Regenerate placeholder content: `godot --headless -s tools/build_content.gd` (OVERWRITES `data/`; normally edit the .tres instead)
- Bot smoke test: `godot --headless --path . -s tools/autoplay.gd -- 15` (prints kills/hits/items)
- Record gameplay: `xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/autoplay.gd --write-movie .tmp/rec/frame.png --fixed-fps 30 -- 20` (`.tmp/` is gitignored)
- Run tests: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Editor setup: Neovim with the GDScript LSP (Godot editor open, port 6005)

## Next steps
Milestones 0–1 are done (playable combat sandbox in `src/world/test_room.tscn`).
See `docs/ROADMAP.md` → **Milestone 2** (RPG systems):
1. `ClassData` resource (Warrior/Ranger/Mage) wrapping StatBlock + growth + allowed weapons; character XP/levels driven by `EventBus.enemy_killed`.
2. Skill XP by use (weapon skills), RuneScape-style curve, with tests.
3. `EquipmentData` (slots, base stats, affix pool) → `StatModifier`s on equip; inventory UI panel.
4. Save/load: versioned JSON via `SaveManager` autoload (ids, not resources).
