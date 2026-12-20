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
- Seed RNG through one place (`GameState.rng`) so loot and runs are reproducible in tests.

## Commands
- Dev shell: `nix develop` (Godot, gdtoolkit, Aseprite, sfxr, imagemagick)
- Run the game: `godot --path .` (or open the folder in the editor)
- Format/lint: `gdformat src tests tools && gdlint src tests tools`
- Regenerate input map: `godot --headless -s tools/setup_input_map.gd` (edit ACTIONS there, not by hand)
- Rebuild tileset + test room: `godot --headless -s tools/build_test_room.gd` (overwrites `src/world/test_room.tscn`)
- Run tests: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Editor setup: Neovim with the GDScript LSP (Godot editor open, port 6005)

## Next steps
Milestone 0 is done. See `docs/ROADMAP.md` → **Milestone 1** (combat prototype):
1. Player scene (`src/entities/player/`): CharacterBody2D + components + StateMachine (Idle, Move, Attack, Charge, Dodge, Hurt, Dead), placed in the test room.
2. Juice: damage numbers, hitstop, hit flash shader.
3. Enemies: a chaser, then a shooter with `BulletPattern` + pooled projectiles.
4. Death → `LootTable` drop → pickup → inventory.
