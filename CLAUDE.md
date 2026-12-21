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
src/sideview/      side-view prototype mode: SidePlayer + states, ground enemy states, levels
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
- Rebuild the hub map: `godot --headless -s tools/build_hub.gd` (overwrites `src/world/hub/hub_map.tscn`; NPCs/gates live in `hub.tscn`)
- Regenerate dungeons: `godot --headless -s tools/build_dungeons.gd` (layouts live in that file; OVERWRITES `src/world/dungeons/<id>.tscn` + `<id>_map.tscn`)
- Regenerate placeholder content: `godot --headless -s tools/build_content.gd` (OVERWRITES `data/`; normally edit the .tres instead)
- Bot smoke test: `godot --headless --path . -s tools/autoplay.gd -- 15 [warrior|ranger|mage|rogue|summoner|druid] [hub|boss]` (`boss` = level 4 + Wisp Echo in the Warden's arena, prints the fight time; add `noecho` to compare) (`hub` = town tour, then clears the dungeons room by room) (prints kills/hits/items/level/skills; saves to `user://autoplay_saves/`)
- Side-view levels: `godot --headless -s tools/build_sideview.gd` (LEVELS list in that file; layouts in `tools/content/<id>.txt`; OVERWRITES `src/sideview/levels/<id>*.tscn`). Bot: `godot --headless --path . -s tools/autoplay_side.gd -- 110 [class] [den]` (Caverns → Den → boss → exit; prints exited_at/boss_dead_at/kills/deaths; `SIDE_TRACE=1` prints position every 2 s)
- Record gameplay: `xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/autoplay.gd --write-movie .tmp/rec/frame.png --fixed-fps 30 -- 20 mage` (`.tmp/` is gitignored)
- Play from the title screen: `godot --path .` (main scene `src/ui/title/title_screen.tscn`); the test room can still be run directly (it creates a default Warrior)
- Run tests: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Editor setup: Neovim with the GDScript LSP (Godot editor open, port 6005)

## Next steps
Milestones 0–2 are done: title → class select → town → dungeon, with leveling, skills, gear with affixes, inventory, shop, stash and saves.
Quests: `data/quests/*.tres` (`QuestData.giver` = the Npc's `display_name`), progress in `Character.quests`; story switches in `Character.flags`. Dungeon rooms are `EncounterRoom`s; gates can wait for a room (`unlock_room`) or a flag (`required_flag`).
Menus that pause the game extend `MenuScreen` (one open at a time: `open()` refuses while the tree is paused). Levels extend `Level` (spawn markers + camera limits).
See `docs/ROADMAP.md` → **Milestone 3** (vertical slice). Done so far: hub town (shop, stash, dialogue, gold), quests, two generated dungeons with locking rooms, the Hollow Warden boss (`Boss` extends `Enemy`; AI in its `Fight` state; tuning in `data/enemies/hollow_warden.tres`), six classes (charged attacks driven by `ClassData.charged_action`: default spin/volley, `shadowstep`, `summon` → `Minion`, `bloom`; handled in the Attack state + `ClassAbilities`; Rogue/Summoner/Druid content in `tools/content/class_content.gd`), Echoes (`EchoData`, used by `Player.use_echo`) and talents (`Character.talents: TalentBook`; effects read via `talents.value(&"special")`; branch content in `tools/content/talent_content.gd`). Next:
Side-view mode: `GameState.set_side_view(true)` switches the save slot (`side_1`) and `GameState.start_scene()`; one-way ledge tiles are atlas (0..3, 3); grounded bodies (`motion_mode` 0) get vertical speed zeroed on floor/ceiling by `VelocityComponent.move`.
1. Hardcore toggle (`GameState.hardcore`: delete save on death), audio pass, original art.

Data notes: `Character` (src/progression/) is pure data (class, level, skills, bag, gear) and is what gets saved; `Player` applies it to its components (`refresh_stats`). Content lives in `data/` (generated once by `tools/build_content.gd`, then edited as .tres). Items are found by id through `ItemDB` (scans `data/items/`).
