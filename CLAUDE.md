# rpg2d (working title)

Single-player top-down **2D action RPG** built with **Godot 4 (GDScript)**: an open world
(twelve lands so far, joined by ships through the harbor city Midwater; a hero starts in Haven or Driftholm), instanced dungeons and bosses. (A side-view platformer mode existed and was removed on
2026-12-21; it is in git history.)

Original game. The feel is inspired by Shining Soul II (GBA), Realm of the Mad God, World of
Warcraft and RuneScape, with art inspired by Vagante and Terraria. **No names,
characters, art, music or levels from those games**: borrow mechanics and feel, never content.
Never recreate a specific existing game.

Read these before working on a feature:
- `docs/DEV_NOTES.md`: **start here.** History, design reasons, balance numbers, known issues,
  next ideas, and how the user likes to work. It is the hand-off from earlier sessions.
- `docs/ROADMAP.md`: milestones and what is done
- `docs/GDD.md`: game design (pillars, loop, classes, combat, loot, scope)
- `docs/ARCHITECTURE.md`: code structure, patterns, data model
- `docs/ART_PIPELINE.md`: pixel-art specs and asset rules
- `docs/RESEARCH.md`: research notes and sources behind these decisions
- `docs/AUDIO.md`: how sound and music are made and played, how to add one
- `docs/OPEN_WORLD.md`: the open-world plan (zones, instances, camps) and its phases

## Working with the user
- Build features end to end: code → tests → lint → bot run or recording → docs (ROADMAP,
  this file, DEV_NOTES) → **commit when the feature lands** (the user approves commits as
  features land; never push). Use the attribution lines the session gives you.
- Then report briefly: what changed, how to try it, balance numbers, anything that's still
  weak. Send a short gameplay video or screenshots when the change is visible (record with
  the bots; see Commands).
- Say honestly when something doesn't work or a number was wrong earlier.
- Refer to the user as they/them.

## Core decisions (change only on purpose, and update the docs when you do)
- Engine: Godot 4.7 (pinned by `flake.lock`), GDScript with **static typing everywhere**.
- Resolution: 480×270 internal viewport, integer-scaled. Stretch mode `canvas_items`, aspect
  `keep`, nearest filtering.
- Tile grid: **16×16**. All art is original: the atlas `assets/tilesets/world_atlas.png`
  (32×512 slots, 512×8192 px: **never taller**, browsers drop it; terrain only in columns 0–15) and the hero sheet `assets/sprites/characters.png` (24×24 native pixel
  frames), generated
  by `tools/build_art.gd` from `assets/_source/palette.gpl` and the pixel maps in
  `assets/_source/art/*.txt` and `assets/_source/heroes/*.txt`. Style rules and the slot map are in
  `docs/ART_PIPELINE.md`. Outdoor scenery has its own sheet, `assets/tilesets/scenery.png`
  (`tools/content/art_scenery.gd`, `scenery_sheet.gd`). Never hand-edit the PNGs.
- Architecture: composition first (component nodes), a finite state machine per actor, an
  EventBus autoload for cross-system signals, and custom `Resource`s for all game data.
- Data-driven: classes, items, enemies, bosses, patterns and loot tables are `.tres` files in
  `data/`. Gameplay code never hard-codes stats.
- Tests: GUT (`addons/gut`): unit tests for pure logic, integration tests that instance scenes.

## Layout
```
src/autoload/      EventBus, GameState, SaveManager, SceneRouter, Fx, Audio
src/debug/         DebugConsole (autoload) and DebugCommands: the cheat console
src/settings/      DisplayMode (window), KeyBindings (rebinding), Comfort (shake, flashes), in user://settings.cfg; InputNames
src/audio/         sound bank, buses and volumes, music and ambience (Soundscape), SoundCues
src/core/          components (Health, Hitbox, Hurtbox, Stats, Velocity, Knockback,
                   FrameAnimator…), StateMachine, interaction (Interactable)
src/entities/      player (+ states, ClassAbilities), enemies (+ states, boss/), minions, npcs,
                   appearance/ (Appearance, GearLooks, HeroSheet, HeroPieces, HeroMotion; PuppetParts
                   and PuppetRenderer for armor icons)
src/combat/        DamageInfo/DamageCalc, projectiles (pooled), BulletPattern + PatternEmitter
src/items/         ItemData/EquipmentData/LootTable classes, Inventory, ItemDB, bags/, echoes/,
                   pickups, shop, crafting/ (RecipeData, RecipeBook)
src/progression/   ClassData, Character (saved data), XpCurve, talents/ (TalentData, TalentWheel, TalentBook)
src/quests/        QuestData, QuestLog
src/home/          the hero's house: Homestead (saved), HomePlot outdoors, HomeInterior, furniture, fallen trees,
                   garden/ (beds, seeds)
src/world/         Level base, overworld/ (Overworld, Camp, Waystone, ZoneData), generated
                   dungeons, TravelGate, lighting, test room
src/ui/            HUD, title, book/ (the paper look and its pages), inventory, talents, skills, quests,
                   stash, shop, dialogue, UiTheme
data/              .tres instances (the actual content)
tools/             generators (content, maps, levels, input map) and the autoplay bots
tools/content/     content builders (talents, classes, crafting; audio/ = the synthesizer)
assets/_source/    palette.gpl + art/*.txt pixel maps (the atlas source)
tests/unit|integration/   GUT tests
```

## Conventions
- Files and folders use snake_case. Classes use PascalCase via `class_name`. Signals are past
  tense (`died`, `item_picked_up`).
- "Call down, signal up." EventBus only for events that cross systems (`enemy_killed` → quests,
  XP). No `get_node("../../..")`; use `@export` references or `%UniqueName`.
- Pure logic (damage, loot rolls, XP, talents, inventory sort) lives in static funcs or
  RefCounted classes so GUT can test it without scenes.
- Gameplay RNG goes through `GameState.rng` (seeded). Cosmetic randomness uses `randf()`.
- Timers count **game time** (`delta`), never `Time.get_ticks_msec()`.
- Toggle Area2D `monitoring`/`monitorable` with `set_deferred` (or `Hitbox.activate()`); add
  nodes from physics callbacks with `call_deferred`.
- Content generators OVERWRITE their outputs. Edit the generator or layout, then rebuild; don't
  hand-edit generated `.tscn` maps.

## Lint rules that bite (gdlint)
- Max line length 100 (counted in **bytes**: `·` and other non-ASCII count double), max 1000
  lines per file, max 20 public methods per class, max 6 returns per function, no unused args.
- Class order: consts → exports → public vars → private vars → onready vars.
- When a class hits the public-method limit, move logic into a helper (e.g. `TalentBook`,
  `ClassAbilities`, `BagSlots`) instead of making methods private just to pass.

## Godot gotchas learned the hard way
- `Input.action_press` sends **no input event**, so `_unhandled_input` states never see it.
  Bots and tests use `Input.parse_input_event(InputEventAction)`.
- Parsed input events apply a frame later. A bot that checks `Input.is_action_pressed` before
  sending a press can skip it. Track your own held state (keep it in the bot).
- `-s` tool scripts compile before autoloads exist. They must not reference classes that use
  `EventBus`/`GameState`/`Fx`; use groups + `get()`/`call()` instead.
- New `class_name` scripts need `godot --headless --import` before tool scripts can see them.
- A Control's size set before `add_child` gets overwritten by the theme; set it after
  (see `UiTheme.small_button`).
- Code-built `PatternEmitter`s have no owner: set `emitter.source` so hits give skill XP.
- `PatternEmitter.fire()` shoots on its **next** physics frame, from where it is then. Use a
  separate emitter node placed where the shots should start.
- Headless runs have no textures. Screenshots and recordings need `xvfb-run` +
  `--rendering-driver opengl3`.

## Collision layers
| Layer | Name | Who is on it | Who scans it |
|---|---|---|---|
| 1 (1) | world | wall/prop tiles | player, enemies, projectiles |
| 2 (2) | player | player body | pickups |
| 3 (4) | enemies | enemy bodies | (top-down) enemies |
| 4 (8) | player_hurtbox | player Hurtbox | enemy Hitboxes, enemy projectiles |
| 5 (16) | enemy_hurtbox | enemy Hurtboxes | player Hitboxes |
| 6 (32) | pickups | ItemPickup | – |

## Commands
Run everything inside `nix develop` (Godot, gdtoolkit, Aseprite, imagemagick), from the project
folder. One-off tools: `nix shell nixpkgs#xvfb-run`, `nix shell --inputs-from . nixpkgs#ffmpeg`.
- Play: `godot --path .` (title screen → New Game / Continue). In play, ` or F1 opens the debug
  console (`help`; give, gold, level, xp, skill, heal, god, spawn, npc, kill, quest, quests, tp,
  places, land, dungeon, time, flag; Tab completes ids). A new command goes in `DebugCommands`
  (`HELP` + a handler) and `tests/integration/test_debug_console.gd`.
- Format + lint: `gdformat src tests tools && gdlint src tests tools`
- Tests: `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/unit,res://tests/integration -gexit`
  (one file: `-gtest=res://tests/integration/test_hub.gd`; one test: add
  `-gunit_test_name=<part of name>`)
- Re-import after adding `class_name` scripts: `godot --headless --import`
- Input map: `godot --headless -s tools/setup_input_map.gd` (edit ACTIONS there, not
  project.godot)
- Art atlas: `godot --headless -s tools/build_art.gd`, then `godot --headless --import`
- Bosses (models in `tools/content/boss_models_*.gd`): `godot --headless -s tools/build_bosses.gd [-- <boss id>..]`,
  then `godot --headless --import`
- Fonts (letters in `assets/_source/fonts/*.txt`): `godot --headless -s tools/build_fonts.gd`,
  then `godot --headless --import`
- Sound and music: `godot --headless -s tools/build_audio.gd [-- sfx|ambience|music|<piece>..]`
  (needs ffmpeg; about a minute for all), then `godot --headless --import`
- Tileset + test room: `godot --headless -s tools/build_test_room.gd` (also defines the tile
  collision: SOLID, PROPS)
- Open world (layouts: `tools/content/world_layout.gd` with Haven, `amber_layout.gd`, `midwater_layout.gd`, `skerry_layout.gd`, `maw_layout.gd`, `marches_layout.gd`, `rime_layout.gd`, `tide_layout.gd`, `dusk_layout.gd`, `brass_layout.gd`, `giant_layout.gd`, `sky_layout.gd`):
  `godot --headless -s tools/build_world.gd [-- <hearthlands|amberlands|midwater|skerrows|greenmaw|russet_marches|rimelands|undertide|duskmere|brass_reach|giantsfall|skyfold>]` (writes the land's map,
  scene, `data/zones/` and map picture; then `godot --headless --import`)
  · Dungeons:
  `godot --headless -s tools/build_dungeons.gd [-- <burrows|hollow|heart|cistern|tombs|belfry|gullet|hive|vault|kiln|barrow|hall|breath|winter|liner|drain|chrysalis|noonfall|lantern|assembly|firebox|well|eye|dark|loft|nights|gyre>]`
- Content: `godot --headless -s tools/build_content.gd` (OVERWRITES `data/`; normally edit the
  .tres instead)
- Top-down bot: `godot --headless --path . -s tools/autoplay.gd -- <secs> <class> [hub|meadow|wood|mire|ridge|coast|palms|dunes|mesa|drift|kelp|bell|storm|fern|bloom|drum|thunder|apple|banner|crow|crown|pine|glass|stair|summit|coral|pearl|wreck|trench|lamp|moth|shard|hush|cog|smoke|works|boiler|rib|moor|skull|pit|kite|cloud|tempest|zenith|blue] [noecho] [noskills] [nointerrupt] [notalents] [build=<talent key>,..] [lv<N>] [gear=<0-4>] [gather] [fish] [night|dusk]`
  (hunts path with A* and get a zone weapon; it prints `xp_min` and `gold_min` (coins plus what the loot sells for) for balance checks;
  `gather` also picks herb patches, works veins and skins bodies and prints `harvests`, `veins` and `skins`; `fish` casts at ripples and prints `fish=`; `meal=<dish>` eats that dish first; `night` starts at
  22:00, `dusk` at 19:00; it casts class skills when they fit and prints `skills=`,
  `noskills` turns that off; hunters carry 500 arrows (`arrows=<N>`), melee
  classes shoot on the way in (`noshoot`: never); `gear=4` wears a full legendary set in hunt modes)
- Dungeon bot: `godot --headless --path . --fixed-fps 60 -s tools/autoplay_dungeon.gd -- <secs> <class> [burrows|hollow|heart|cistern|tombs|belfry|gullet|hive|vault|kiln|barrow|hall|breath|winter|liner|drain|chrysalis|noonfall|lantern|assembly|firebox|well|eye|dark|loft|nights|gyre] [route=<boss>,..] [at=<boss>] [lv<N>] [gear=<0-4>] [seed=<N>]`
  (walks from boss to boss; prints each fight's length, deaths and drops, where the fight's time went and what
  each skill dealt, and a `STATS` line; bots take no trade-off talents (", but") unless named in `build=`; `at` starts at one
  boss's door; level, gear and potions default to what fits the dungeon; a full clear takes
  100–350 game seconds, about 15 real ones)
- Prices against income: `godot --headless --path . -s tools/economy.gd [-- all]` (minutes of hunting for every
  shop item, recipe and house price; money loops; `INCOME` there comes from the hunt bot's `gold_min`)
- Record a bot run:
  `xvfb-run -a -s "-screen 0 1600x900x24" godot --path . --rendering-driver opengl3 -s tools/autoplay.gd --write-movie .tmp/rec/frame.png --fixed-fps 30 -- 40 warrior hub`
  then `ffmpeg -framerate 30 -i .tmp/rec/frame%08d.png -vf "scale=960:540:flags=neighbor" -c:v libx264 -pix_fmt yuv420p out.mp4`.
  Contact sheet: `magick montage <frames> -tile 3x3 -geometry 480x270+2+2 sheet.png`.
- Release builds: `tools/export.sh [linux|windows|web]` (all by default; presets in
  `export_presets.cfg`, output in `export/`, gitignored; templates from nixpkgs, matched to the
  engine). On NixOS the Linux build runs only inside an FHS env:
  `NIXPKGS_ALLOW_UNFREE=1 nix shell --impure --inputs-from . nixpkgs#steam-run -c steam-run ./export/linux/rpg2d.x86_64`.
  Web (`export/web/`, single-threaded, any static host): `python3 -m http.server -d export/web 8060`.
  **Keep every texture at most 8192 px on a side**, or browsers on many GPUs drop it.
- Scratch files go in a **fresh** `.tmp/<name>/` folder (gitignored). Never glob-delete
  (`rm .tmp/x/*`).
- Classes: warrior, ranger, mage, rogue, summoner, druid.

## Current state (see docs/ROADMAP.md for detail)
Milestones 0–2 are done. Milestone 3 (vertical slice) is mostly done:
- **Top-down:** an open world (phases 1–8 of `docs/OPEN_WORLD.md`): Haven (shop, stash,
  forge, Wren's cauldron, NPC dialogue, quests) inside Hearthmeadow (levels 1–3), Whisperwood (3–5,
  dimmer, Thornwatch outpost, the Hollow's mouth) north of it, Mirefen (5–7, foggy
  marsh, Mirestead, ambushing lurkers) east of it and Ashen Ridge (7–9, ash and lava,
  Emberwatch, the Obsidian Gate) north of the marsh: one seamless map with respawning
  enemy camps, waystones, landmarks and cave entrances, and a world map (M) with fast
  travel between found waystones (Z or the wheel zooms out to every land on the sea chart); twenty-seven open dungeons as instances, each with a village,
  camps and lieutenants in any order before a last boss (the Burrows, levels 2–4, three
  bosses; the Hollow, 4–6, four; the Warden's Heart raid, 8–9, four, one run per in-game
  day; in the Amberlands the Sunken Cistern, 11–12, three, and the Hourglass Tombs, 13–14, four, and the Kiln raid, 15–16, four, also one run a day; in the Skerrows the Drowned Belfry, 8–9, three, and the Gullet, 11–12, four; in the Greenmaw the Honeyed Door, 9–10, three, and the Rootvault, 15–16, four; in the Russet Marches the Muster Barrow, 18–19, three, and the Crownless Hall, 24–25, four; in the Rimelands the Breathing Hole, 20–21, three, and the Long Winter raid, 25–26, four, one run a day; in the Undertide the Unsinkable, 25–26, three, and the Drain, 28–29, four; in the Duskmere the Chrysalis, 26–27, three, Noonfall, 29–30, four, and the Last Lantern raid, 32–33, four, one run a day; in the Brass Reach the Assembly, 33–34, three, and the Firebox, 36–37, four; in Giantsfall the Marrow Well, 35–36, three, Behind the Eye, 38–39, four, and the Beating Dark raid, 39–40, four, one run a day; in the Skyfold the Stormloft, 42–43, three, the Hundred Nights, 46–47, four, and the Eye of the Storm raid, 49–50, four, one run a day). Melee swings cut enemy bullets; kiting enemies back off slower. Herb
  patches (one herb per zone, Herbalism) regrow after picking, ore veins (Mining) after three
  minutes, and each dungeon has rich veins, there once a run.
  Day and night on the world clock (20-minute days): darker nights with a lantern and
  lit torches, camps a level higher, night-only wisp/shade camps, moonpetals. Enemies
  show their level (colored by the gap to yours), patrols walk the roads, a corner
  minimap, and campfires to rest at until dawn or nightfall.
- **HUD:** a wooden bar (skills, Echo, potion) between two lanterns whose flames are life
  and mana, a round minimap with the clock, a boss plaque. The menus are an open book
  (bag, talents, skills, quests, map; shop, stash and crafting on the same paper).
- **Classes and progression:** six classes with data-driven charged attacks, three
  active skills each on keys 1–3 (unlocking at levels 1, 3 and 5), Echoes
  (equippable powers), talents, WoW-style bags, inventory sort, rarer drops, Mining and
  Blacksmithing (bars, a metal armor set per ore, better pickaxes, improving and rerolling gear),
  Skinning and Leatherworking (light armor, robes, bags, patches, a quiver, at workbenches),
  Fishing (ripples, a float to watch, big fish that fight), Cooking (40 dishes at the campfire pots, one bonus for ten minutes), your own camp (a campfire, tent or full camp almost anywhere outdoors), your own house (a plot in each
  land, five rooms, furniture, boss trophies), Farming (garden beds on your plots: vegetables, herbs, nine dishes), Herbalism and Alchemy (potions brewed from the zones' herbs). Materials have their own pouch.
- **Art:** an original style (dark caves, warm earth, chibi heroes, soft tinted outlines);
  blended dual-grid terrain, small hand-drawn heroes (~18 px, front/back/side
  views, idle/walk/attack/hurt/roll), animated doors, torches,
  waystones and enemies (`FrameAnimator`; three views for enemies, `EnemyAnimator`); paperdoll looks (body from a character creator +
  six armor slots that change how you look); dark caves lit by torches, a player lantern and
  glowing wisps (`src/world/lighting/`: `CaveLighting`, `FlickerLight`; anything you must
  read in the dark calls `CaveLighting.unshaded`); bosses drawn at native size.

- **The Amberlands** (levels 9–15): the second land, reached by the ferry east of Haven. Port
  Amber (shop, stash, forge, cauldron), Saltwind Coast, Palmshade, Gildsand and Redstep Mesa, nine
  enemies, 12 quests, four herbs, 117 pieces of tier 2 gear (50 only from its two dungeons).
  Its raid, the Kiln, has 45 more, with a legendary ranged weapon and two legendary armor pieces per class.
- **The Skerrows** (levels 1–12): the second starting land, four islands joined by bridges. Driftholm
  (shop, stash, forge, cauldron, workbench), Kelpmoor, Bellcliff and Stormshoal, ten enemies, 16 quests, four
  herbs, 46 pieces of tier 1 gear. Its dungeons, the Drowned Belfry and the Gullet, have 46 more (27 of tier 2).
- **The Greenmaw** (levels 4–16): a jungle over ruins, reached by ship. Vinewharf (shop, stash, forge, cauldron,
  workbench), Fernreach, Blossomdeep, Drumhollow and Thunderroot, twelve enemies, 17 quests, four herbs,
  46 pieces of gear (tier 1 south of the river, tier 2 north). Its dungeons, the Honeyed Door and the Rootvault, have 45 more (tier 2).
- **The Russet Marches** (levels 13–25): endless autumn and an old war, reached by ship. Windfall (shop, stash,
  forge, cauldron, workbench), Applemere, Bannerfield, Crowgate and the Broken Crown, twelve enemies, 17 quests,
  four herbs, wolfram and kingsilver, 79 pieces of tier 3 gear. Its dungeons, the Muster Barrow and the Crownless Hall, have 45 more.
- **The Rimelands** (levels 14–25): the frozen north, where Winter came to visit and never left, reached by ship. Thawmouth (shop,
  stash, forge, cauldron, workbench), Pinefall, Glasswater (a lake you walk on), the White Stair and Stormcrown, twelve enemies, 17 quests,
  four herbs, 79 pieces of tier 3 gear, falling snow (`ZoneData.snow`, `ZoneSnow`). Its dungeon, the Breathing Hole, and its raid, the Long Winter, have 70 more, 24 of them the tier 3 legendaries (two weapons and two armor pieces per class).
- **The Undertide** (levels 16–29): a sea floor you walk on, since the sea went up and stayed there; reached by ship. Hangwater (shop,
  stash, forge, cauldron, workbench), the Coral Steps, the Pearlfields, Wreckwall and the Long Trench, thirteen enemies, 17 quests,
  four herbs, tideiron and nadir, 27 pieces of tier 3 gear and the first 124 of tier 4, light nets and bubbles (`ZoneData.sea`, `ZoneSea`). Its dungeons, the Unsinkable (`liner`) and the Drain, have 45 more (tier 4).
- **The Duskmere** (levels 22–33): the land the sun left, reached by ship. Lampwick (shop, stash, forge, cauldron,
  workbench), the Lanternless Shore, the Mothwood, the Shatterfields and the Quiet, thirteen enemies, 16 quests, four
  herbs, four fish; dark even at noon (`ZoneData.dusk` → `DayNight.dusk`). Its dungeons, the Chrysalis and Noonfall, have 38 pieces of tier 4 gear; the open land drops tier 4's. Its raid, the Last Lantern (`lantern`), has 51 more, 24 of them the tier 4 legendaries.
- **The Brass Reach** (levels 25–37): a machine city that winds itself, reached by ship. Tinwhistle (shop, stash, forge,
  cauldron, workbench), Cogwater (canals and locks), the Smokeflats, the Idle Works and Boilerheart, thirteen automatons and
  beasts, 16 quests, four herbs, four fish, galvan and obdurite (and spinel), and the first 79 pieces of tier 5 gear
  (`brass_content.gd`, `brass_items.gd`, `GearLooksBrass`; town: `tinwhistle_painter.gd`). Its first dungeon, the Assembly (door: the
  `assembly_hall` house in the Idle Works), has 19 more (`assembly_items.gd`, looks in `GearLooksWorks`); the second, the Firebox (door: the Boiler itself, `the_boiler`), 19 more (`firebox_items.gd`).
- **Giantsfall** (levels 28–40): a land grown over a giant that fell from the sky, reached by ship. Knucklebay (shop, stash,
  forge, cauldron, workbench) in the curl of its fingers, Ribgate (ribs and turf), Marrowmoor (a pink moor where people sleep and
  dream its dreams), the Skullcap (the white brow, the Eye) and Heartpit (red ground, the Heart, which beats), fourteen enemies,
  16 quests, four herbs, four fish, skyiron (Mining 37), giant's bone and marrow, and 56 more pieces of tier 5 gear
  (`giant_content.gd`, `giant_items.gd`, `GearLooksGiant`, `giant_folk.gd`; town: `knucklebay_painter.gd`; scenery:
  `art_scenery_giant.gd`). Its first dungeon, the Marrow Well (`well`, door: the `marrow_well` house in Marrowmoor), has
  19 more (`well_items.gd`, looks in `GearLooksBone`); the second, Behind the Eye (`eye`, door: the Eye itself, `the_eye` on the
  Skullcap), 19 more (`eye_items.gd`); the raid, the Beating Dark (`dark`, door: the Heart in Heartpit, `the_heart`), 51 more, 24 of them the tier 5 legendaries (`dark_items.gd`, looks in `GearLooksDark`).
- **The Skyfold** (levels 32–50): islands held up in the sky, joined by rope bridges, reached by ship. Kitewharf (shop,
  stash, forge, cauldron, workbench) around the Tether, the Kite Isles, the Cloud Gardens, the Tempest Stair, Zenith and the
  Open Blue, sixteen enemies, 18 quests, five herbs, four fish, zephyrite (Mining 43), and the first 79 pieces of tier 6 gear
  (`sky_content.gd`, `sky_items.gd`, `GearLooksSky`, `sky_folk.gd`; town: `kitewharf_painter.gd`; scenery: `art_scenery_sky.gd`).
  The sky is water on its own atlas row (layout `SEA_ROW`); clouds drift over it (`ZoneData.clouds`, `ZoneClouds`). Its first
  dungeon, the Stormloft (`loft`, door: the rod, `storm_rod`, on the Tempest Stair), has 19 pieces of tier 6 gear (`loft_items.gd`, looks in `GearLooksLoft`);
  the second, the Hundred Nights (`nights`, door: the gate, `zenith_gate`, in Zenith), 19 more (`nights_items.gd`); the raid, the Eye of the Storm
  (`gyre`, door: the wheel of cloud at the Last Post, `last_post`, on the Open Blue), 51 more, 24 of them the tier 6 legendaries (`gyre_items.gd`, looks in `GearLooksGyre`).
- **Midwater:** the safe harbor island where all ships meet (shop, stash, forge, cauldron, inn,
  lighthouse, two quests). Level cap 50; the plan for the rest is in `docs/OPEN_WORLD.md`.

Key hooks:
- **Lands:** `Lands.ALL` (id → name, scene, picture); the hero's is `Character.land`. A land is a
  layout file with the constants of `world_layout.gd`, built by `LandBuilder`; its content extends
  `land_content.gd`. `Lands.HOMES`: where a new hero can start (the creator's Home row). Ships are
  `Ferry` gates that open the sea chart (`SeaChartScreen`; routes in `Lands`); waystones and fast travel stay inside a land. The Amberlands' enemies, herbs,
  shops and quests: `amber_content.gd`; gear: `amber_items.gd`, `GearLooksAmber`; town: `port_painter.gd`.
- **Gear tiers:** `EquipmentData.tier` (1 Hearthlands, 2 Amberlands, 3 Russet Marches and Rimelands, 4 the deep Undertide and the Duskmere, 5 the Brass Reach from the Idle Works and Giantsfall from Marrowmoor, 6 the Skyfold from Zenith). Drops, class swaps and
  quest rewards (`QuestData.reward_gear_tier`) stay inside one tier. Lands of the same
  levels share a tier; `GearTiers` maps enemy levels to tiers and lifts drops to it.
- **Quests:** `data/quests/*.tres` (`QuestData.giver` = the Npc's `display_name`). Progress is
  saved in `Character.quests`; story switches go in `Character.flags`.
- **Gates:** `TravelGate` can wait for a room (`unlock_room`) or a flag (`required_flag`), and
  has `unlock()`.
- **Open world:** `Overworld` (start scene) finds the zone (`ZoneData`), saves the position
  (`Character.world_position`, Continue resumes there) and picks the respawn waystone.
  `Camp`s spawn their enemies only near the player and respawn after 90 s; enemy levels
  scale stats/XP (`EnemyScaling`, `EnemyData.level`). Regions have no edges: `RegionField`
  gives every cell a weight per region (`ZoneData.hearts`), used by the builder and the light.
  Dungeons are instances: their
  `exit_spawn` is where you come out (and wake after dying inside). Zones (hearts, levels,
  tint, style), the coast, mountains and everything placed in them live in `tools/content/world_layout.gd`.
  `Landmark`s fire `EventBus.place_reached` for EXPLORE quest goals. Zone styles can
  swap terrains and add pools/fog; the build also writes the world map picture
  (`assets/sprites/world_map.png`) for `WorldMapScreen`. Its zoomed-out view and the
  ship's `SeaChartScreen` both draw through `ChartArt` (lands placed by `Lands.ALL` "chart").
  Dungeon and raid doors are marked on the map and the minimap (`InstanceMark`, hover for name, kind and levels):
  the land builder writes `TravelGate.instance_levels` and `raid` from the dungeon's layout (`LEVELS`, `DAILY`).
- **Open dungeons** (Burrows, Hollow, Heart, Cistern, Tombs, Belfry, Gullet, Hive, Vault, Kiln, Barrow, Hall, Breath, Winter, Liner, Drain, Chrysalis, Noonfall, Lantern, Assembly, Firebox, Well, Eye, Dark, Loft, Nights, Gyre): `OpenDungeon` + `BossLair`, `SealGate`, `DungeonProp`, `Nest`,
  `GroundHazard`. Everything placed is in `tools/content/<id>_layout.gd` (areas, ways, lairs,
  camps, folk, props; a prop that overlaps another or a wall fails the build), built by
  `open_dungeon_builder.gd` through build_dungeons. Enemies, bosses, shop and quests:
  `<id>_content.gd` (shared helpers: `dungeon_content.gd`); items, sets and who drops what:
  `<id>_items.gd` (`dungeon_gear.gd`); props: `dungeon_props.gd`. `DAILY` in a layout makes the
  run renew with the in-game day (the raids) instead of at the stone; `THEME` (cave, cistern, tomb, belfry, gullet, hive, vault, kiln, barrow, hall, breath, winter, liner, drain, chrysalis, noonfall, lantern, assembly, firebox, well, eye, loft, nights, gyre) picks
  the stone and floors (`THEMES` in the builder), `LIQUID` (water, lava, bile, honey, sap, wine, lake, sky, night) what fills the pools. A theme can sit in the right half of the atlas (a column in `THEMES`; tileset `WIDE` rows). A region with a fifth entry `"room"` is a straight-walled room; floor `rug` lays a carpet in it. What is dead is saved
  per run in `Character.dungeon_runs` (`DungeonRuns`). A boss's `LootTable.personal` drops exactly
  one listed item the class can use; `EquipmentData.dropped_by` keeps it out of every other
  drop. A new dungeon's content and items also need a row in `tools/content/dungeon_list.gd`. M shows `DungeonMapScreen` (bosses and their loot).
- **Scenery:** `tools/content/scenery_planner.gd` shapes the cliffs and places trees, props and
  plants by rules (nothing covers a cliff face, path, entrance or placed thing); don't move
  props by hand. `ENTRANCES` cells are the bottom row of a cliff (a hill is raised if needed)
  with a `cave` picture, or the door of one of the `HOUSES` (`"house"` instead of `cave`, no hill). New art → rebuild art, tileset (`build_test_room.gd`) and world.
- **Menus** that pause the game extend `MenuScreen` (one open at a time; it draws the open book
  and hides group `hud`). Pages with a tab extend `BookPage` (`page()`, `open_action()`,
  `turn_to()`): bag I, talents T, skills P, quests L, map M; PageUp/PageDown or LB/RB turn.
  Paper colors and theme: `Paper`; pieces: `BookSheet` (painted by `tools/content/art_book.gd`)
  through `BookArt`. **Levels** extend
  `Level` (spawn markers + camera limits).
- **Bosses:** `Boss` extends `Enemy` (phases, roar, telegraphs, HUD bar via group `boss`) and
  is tuned in `BossData` .tres. Lockouts: `BossData.lockout_id` + `WorldClock` (saved in
  `Character.clock`) give loot once per in-game day; dungeon rooms can set enemy
  `levels` and `hp_scale`. The AI is a `Fight` state: `boss_fight.gd`. Every boss then goes through
  `tools/content/boss_tuning.gd` (run by `EnemyRoles.apply`): attack by level, half armor, shorter pauses,
  chains (`BossData.combo`), strafing, a last stand and three signatures (wall, volley, sweep, bloom,
  mines, lines, leap) from `SIGNATURES` as `BossData.extra_patterns` + named casts. A new boss needs a
  row there (tested). The bullet-hell pieces are `BulletPattern`'s "Flight" fields and `Projectile.shape_flight`.
- **Crafting:** recipes are `data/crafting/recipes/*.tres`, listed by a `RecipeBook`
  (`haven_forge.tres` on Blacksmithing, `haven_cauldron.tres` on Alchemy; `RecipeData.skill`);
  rules in `RecipeData.check()/craft()`. Add recipes in `tools/content/craft_content.gd`
  (forge) or `alchemy_content.gd` (cauldron, herbs, gathering nodes, Wren's quests).
  Quest goals: KILL, COLLECT, EXPLORE, CRAFT.
- **Gathering:** `GatherData` (`data/gathering/*.tres`: item, skill and level, XP, regrow,
  sprites) + `GatherNode` in the world, placed by `world_layout.gd` GATHER. Skill ids stay as
  saved: `gathering` shows as Herbalism, `smithing` as Blacksmithing; `mining` is its own.
- **Mining:** nodes with a `work_time` are worked by holding interact (the player's `Work` state;
  a hit stops it). Everything is in `tools/content/mining_content.gd`: ores, gems, bars, pickaxes,
  outdoor `VEINS`, dungeon `RICH` veins, smelting, armor recipes, quests. A dungeon layout's
  `VEINS` lists cells against a wall; a mined one is `GatherNode.once`, saved in `DungeonRuns`.
- **Skinning and Leatherworking:** everything is in `tools/content/leather_content.gd` (hides, knives, which
  beast leaves which body, workbench recipes, quests); the armor in `armor_hide.gd` with looks in
  `GearLooksHide`. `EnemyData.carcass` makes a dead beast leave a `Carcass` (a `GatherNode` worked once,
  gone after a minute). A new beast needs a row in `BODIES`. Workbenches are `RecipeBook`s on
  `leatherworking`, placed by a layout's `WORKBENCH`; tabs per station: `CraftScreen.STATIONS`. Patches:
  `GearPatch` (rules, `ItemStack.patched`) and `PatchBench`.
- **Fishing:** fish, rods, waters and quests are in `tools/content/fishing_content.gd`. A layout's `FISHING`
  rows say which fish, which water (`fresh`, `sea`, `bog`, `lava`…), how many ripples and in which box;
  `fishing_spots.gd` finds water cells beside ground you can stand on. `FishingData` (rules) →
  `FishingWater` (keeps the `Ripple`s) → the player's `Fish` state (cast, bite, `FishFight`). Prompts are
  hidden while fishing. What else bites in a water (rare, night-only, fighters): `ALSO` there → `FishKind`s
  in `FishingData.others`; `bite()` picks one that fits the hero's Fishing and the hour.
- **Cooking:** everything is in `tools/content/cooking_content.gd` (`FOOD`, `BOUGHT` and the `SHOPS` that sell it,
  `DROPS` = `EnemyData.food`, `DISHES`, quests). `MealData` (item) → the player's `PlayerMeals` (only 5 s out of a
  fight; heals over 8 s) → `Meal` (`Character.meal`: one at a time, ten minutes, saved, gone at death). Every
  `RestSpot` puts up a `CookPot` with the book `campfire.tres`. A new land's or dungeon's trader goes in `SHOPS`.
- **Camping:** kits, firewood, the fallen branches, shops and quests are in `tools/content/camp_content.gd`, the kits'
  recipes with the other needlework (`leather_content.gd`, `skerry_content.gd`). `CampKitData` (item) → the player's
  `PlayerCamping` → `SitePlacer` (the green or red outline; knows nothing about camps, so use it for furniture and
  garden beds too) asks `CampGround` (where it may stand) → `HomeCamp` (`Character.camp`: one at a time, land and
  spot, chest, well rested; saved) → `CampSite` in the world (a `RestSpot` that burns firewood, tent, chest, rack).
  Enemies ignore a hero in camp until they fight (`is_sheltered`). `Deadwood` finds its spots beside stumps, logs
  and dead trees when a land loads; nothing places it. Resting anywhere needs six in-game hours awake
  (`WorldClock.AWAKE_HOURS`). Putting up a kit reaches the place `own_<kit id>` for EXPLORE goals.
- **Houses:** everything is in `tools/content/home_content.gd` (timber, stone, `PLOTS`, `ROOMS`, `FURNITURE`, prices, shops,
  quests → `HomeCatalog`, `data/homes/homes.tres`); the art in `art_home.gd` and `HomeSheet` (`home.png`). A layout's `PLOT`
  is the corner of its plot (12×9 cells, kept clear by `LandBuilder`; its gate is at the bottom, so lead a path there); a new land
  needs that and a row in `PLOTS`. `Homestead` (`Character.home`: plots, one house that can move, rooms, furniture,
  `TrophyWall`; saved) → `HomePlot` (sign, fence, house outdoors) and `HomeInterior` (`home.tscn`, one scene for
  every land; `HomePlan` works out floors, walls and doors from the rooms' `floor_area`). `HomeScreen` sells land, rooms and
  furniture. `FallenTree`s find their own spots when a land loads. Quest places: `own_plot`, `own_<room>`, `own_room`.
- **Farming:** everything is in `tools/content/farm_content.gd` (`CROPS`, `VEGETABLES`, `HERBS` = seeds that wild herbs drop and that
  grow only in their own land or Midwater, `DISHES`, `SHOPS`, bed prices, quests). `Garden` (`Homestead.garden`: up to six beds a plot,
  dug at the sign's Garden tab; saved) holds `GardenBed`s (pure: growth on the `WorldClock`, twice as fast in wet soil) →
  `GardenPatch` in the world (a `GatherNode`, so watering uses the `Work` state; not in group `gather_nodes`) and `GardenScreen`
  (which seeds, compost). A new land needs its herbs in `HERBS` and its merchant in `SHOPS`. Quest places: `own_bed`,
  `grown_<crop>`, `grown_herb`.
- **Tools and pouch:** `ToolData` items sit in `Character.belt` (`ToolBelt`: pickaxe, knife, rod, quiver; shown on
  the bag's Materials page). With the quiver on, arrows go to the pouch. Anything with `is_material()` goes to `Inventory.pouch` (24 slots, grows
  when full, counts in `count_of`/`remove`); action `pouch` (G, gamepad X) flips bag, shop and
  stash to it and turns the forge's tabs.
- **Improving gear:** `GearWork` (rules, metal and gem tables) and `GearBench` (the forge's Improve
  tab). `ItemStack.upgrade` 0–3, 4% per step and at least +0.25 on flat stats.
- **Day/night:** `WorldClock.hour()/daylight()/is_night()/set_hour()`; `DayNight` (made by
  the Overworld) tints the sky, lights the lantern and dims `FlickerLight`s by day.
  Camps read the clock (`Camp.night_only`, `NIGHT_LEVELS`; layout CAMPS `"night": true`,
  listed last so day camps keep their names); `GatherData.night_only` for moonpetals.
- **Living world:** `Camp.route` makes a patrol (leader point walks the route, members
  walk to `Enemy.wander_target` in `Idle`; `Camp.center()` is where it is now);
  the level on nameplates (`EnemyScaling.tag_color`); `Minimap`
  (`src/ui/hud/`, added by the Overworld); `RestSpot` (layout RESTS; `WorldClock.skip_to`,
  regrows `gather_nodes`, calls `rested()` on `camps`).
- **HUD:** `hud.gd` makes `HeroBar` (plank, slots, lanterns), `BossPlaque` and `LootFeed` (rows in `LootLog`,
  fed by `EventBus.loot_gained(ItemStack)` / `gold_gained`: emit them wherever loot enters the bags); art regions in
  `HudSheet` (painted by `tools/content/art_hud.gd`, part of build_art), drawn via `HudArt`;
  text via `PixelText` (our fonts Lantern and Lantern Sign; crisp only at the sizes set there).
- **Class skills:** `SkillData` (`data/skills/*.tres`, kinds BURST/DASH/BLINK/BUFF/HEAL/
  SUMMON) listed in `ClassData.skills` (key order); `ClassSkills` on the Player casts
  them (cooldowns, mana, buffs as `buff_<id>` stat modifiers); DASH runs in the
  `SkillDash` state. Add or tune skills in `tools/content/skill_content.gd` (icons in
  `assets/_source/art/skills.txt`), then rebuild art + content. HUD slots in `HeroBar`;
  the book has a Skills page (`SkillScreen`; key 1 flips between it and the talents).
- **Ranged weapons:** slot `RANGED`, action `shoot` (C). Everything in
  `tools/content/ranged_content.gd`: weapons (`shot` = damage of shots only), arrows (`AmmoData`),
  shops, recipes, which look each pattern has (`LOOKS`) and which spells home. `Quiver` (which
  arrow, how many, why not), `Shots.build` (class pattern + weapon + arrow). Arrows never drop;
  shops trade them by the sheaf (`ItemData.bundle`). Without arrows the ranger swings the spear:
  a test that clears the inventory must give arrows back to see shots.
- **Shots, things or magic:** `BulletPattern.look` → `ProjectileLooks` (physical: shadow, sticks;
  magic: glow, `homing`, half of defense). A new pattern needs a look (tested); draw it in
  `assets/_source/projectiles.txt`, then rebuild art.
- **Enemy roles, casts, interrupts:** all in `tools/content/enemy_roles.gd` (runs last in
  build_content): `ROLES`, quick `SHOTS`; `SPELLS` (`SpellData`, `data/spells/`) are in `enemy_spells.gd` beside it,
  `BOSS_CASTS` in `boss_casts.gd` and `VOICES` in `enemy_voices.gd`. A new enemy needs a row there; a CASTER must have an interruptible spell and
  nobody else may (the nameplate's violet promises it; tested). `EnemyCaster` runs casts, the
  `Cast` state is added by `Enemy`. Class interrupts: `ClassData.interrupt`, tuned in
  `skill_content.gd` (`_interrupt_defs`), used by `ClassInterrupt` (F, right mouse, left stick
  click); `SkillData.means`: hero, stun, spirit, or a living `Companion`
  (`src/entities/companions/`). `EnemyData.steady`: hits don't stop a
  lunge or shot it has started, a stun does. Enemy life: `TOUGHNESS` there (basic hits from a hero of its
  level; HP written in other builders is only the base for XP). Plates: `src/entities/enemies/nameplate/`.
- **Talents:** one circular wheel (528 spots) shared by all classes: `TalentWheel`
  (`data/talents/wheel.tres`: spots, links, wedges) and `TalentBook` (`Character.talents`: what
  is taken, points, `learn(spot)` buys the whole path, `refund(spot)`). 2 points per level
  after the first, plus 1 per 5 levels of the class's attack skill and of Defense. Effects live
  in `TalentData`: stat `modifiers` (`power` = the class's attack stat), `specials` read with
  `talents.value(&"name")`, and skill changes applied to a copy by `SkillTuner`. Text and
  numbers: `tools/content/talent_content.gd`; shape: `talent_wheel_layout.gd`; rebuild with
  build_content. Effects that depend on the moment (low HP, standing still, kills, the loyal
  shade) are in `TalentEffects`; about hits (far, unhurt, bosses, crits) in `HitBonuses`, shared
  by the hero's hitboxes and emitters (`Player.blows`). Heals go through `Player.effects.mend()`.
  A test fails if a special is read nowhere. Saves store spot keys, so never rename one. `finished = false` locks a talent.
- **Sound:** `Audio.play(&"id")` (hero, menus) or `Audio.play_at(&"id", position)`; ids by
  name: `attack_/charged_<class>`, `skill_<id>`, `alert_/die_<voice>`, `hit_<material>`,
  `step_<ground>`, `drop_<rarity>`. Recipes in `tools/content/audio/sfx_content.gd`, scores in
  `assets/_source/music/*.txt`. A new class, skill, enemy (`VOICES` in `enemy_voices.gd`) or
  place (`Soundscape.PLACES`; `SHARED` lets two regions share a piece) needs its sounds; tests fail without them. Volumes: `SoundMix`,
  set on `SettingsScreen` (Esc), saved in `user://settings.cfg` (with the window and keys). Tests read `Audio.heard`.
- **Key names:** never write a key into a prompt; use `InputNames.of(&"action")` (the bound key, or the gamepad
  button after the pad was used) and `InputNames.moves()`.
- **Readability:** fog drifts over a haze and clears around the hero (`zone_fog.gdshader`); actors get a pale rim
  in dim light (`HitFeedback.rim_for`/`set_rim`, from the Overworld); one name per enemy kind in a pack
  (`NameplateStack`); tall pictures in front of the hero fade (`SeeThroughProps`, on every land's Props layer).
- **Haven:** walled (`haven_painter.gd`, which also holds the town's `HOUSES`, `PLANTS` and `LIGHTS`, added to
  world_layout's); its art is `art_scenery_haven.gd`.
- **Saves:** three slots (`SaveManager.SLOTS`, `slot`, `peek`, `latest_slot`); the title picks one. Tests that save
  point `SaveManager.save_dir` (and `KeyBindings.path`, `DisplayMode.path`) at a scratch folder.
- **Level gap and XP:** `LevelGap` (in `Hurtbox.receive`): a hero hits an enemy N levels up ×0.9^N and is hit by it
  ×1.1^N (up to 10 levels; nothing below). Boss hits also scale by `BossData.hit_scale` (0.55 at level 0 → 1 at 30, boss_tuning). Levels cost `XpCurve.LEVEL_XP` (45) × level^1.6 × 1.03^(level-1); kills pay
  `EnemyScaling.KILL_XP` (30%, bosses in full), quests `QuestData.xp_reward()` (×2 of `reward_xp`): quests carry the levels.
- **Potions and crit:** every potion waits `PotionCooldown.SECONDS` (10) after the last (`Player.potions`); heals are about
  a life to level 16 and 60% of one from 22 (history 85). Crit chance stops at `DamageCalc.CRIT_CAP` (75%), the rest adds
  to the crit multiplier. The dungeon bot wears bags and a quiver and carries its dungeon trader's best potion.
- **Data:** `Character` (src/progression/) is pure data and is what gets saved; `Player`
  applies it (`refresh_stats`). Items are found by id through `ItemDB`.
- **Looks:** `src/entities/appearance/`: `Appearance` (body from the creator, saved in
  `Character.appearance`) + `GearLooks` (one look per armor item, `EquipmentData.look`) →
  `HeroSheet` draws the player's sheet at runtime from `HeroPieces`
  (`assets/_source/heroes/*.txt`) in `HeroMotion` poses. Every piece needs front, back and
  side views; `FrameAnimator.face()` picks the view. New armor: a look in
  `GearLooks` + its pieces in `heroes/gear.txt` + an entry in `tools/content/armor_content.gd`, then rebuild art + content.
  Armor found as loot has its own files: `GearLooksLoot`, `heroes/gear_loot.txt`
  (pieces can copy and recolor others), `tools/content/armor_loot.gd`.
- **Enemy art:** pieces in `assets/_source/enemies/*.txt`, rigs in `tools/content/enemy_rigs.gd` (the Duskmere's in `enemy_rigs_dusk.gd`),
  sheet layout in `EnemySheet`; build_art writes `enemies.png` and `companions.png`. States emit
  `Enemy.acted` (windup, strike, cast, hurt, idle) and `Enemy.face()` sets `facing`;
  `EnemyAnimator` picks frames and view. `EnemySheet.top_of(sprite)` = top of the drawing.
- **Boss art:** solid models (`tools/content/boss_models_*.gd`, `BossCanvas`, `BossPose`) drawn from
  three views into one sheet per boss (`assets/sprites/bosses/<id>.png`, `BossSheet.path`) by build_bosses; layout in `BossSheet`, played by `BossAnimator`
  (also `rear`, `charge`, `release`, `roar`). A new boss needs a model and a row in `BossSheet`.
- **Gear pool:** 1541 pieces, common to legendary (717 of them only from dungeon bosses, 269 of tier 2, 300 of tier 3, 213 of tier 4, 262 of tier 5, 168 of tier 6, 30 leather ones only from workbenches). Weapons and drop chances per rarity:
  `tools/content/weapon_content.gd` (`gear` table for early zones, `gear_fine` from level 5).
  Legendaries have a power: `EquipmentData.specials` (the same names talents use; worn gear is
  added into `TalentBook.value`) + `power_text`, and `made_for` a class (drops lean to it,
  anyone who can use it may). They only drop. Drops: `LootDropComponent.bias_to_class`.
- **Gear sets:** `GearSetData` (`data/sets/*.tres`: pieces + `SetBonus` steps: stats, specials,
  text), counted by `GearSets` and applied by `Character`. Define them in
  `tools/content/set_content.gd` (its header has the format; the class sets are in
  `legendary_sets.gd`); the build writes `EquipmentData.set_id`. Shown by `ItemTooltip.set_lines`.

Next (from the roadmap):
- The lands to 50 (the Everburn, the Unwritten) and an ending: see "Lands" in `docs/OPEN_WORLD.md`.
- Audio: tune by ear; art follow-ups.
- Talent wheel follow-ups: saved builds; the mage in the raid.
