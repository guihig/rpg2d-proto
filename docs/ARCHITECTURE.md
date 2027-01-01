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
| `SaveManager` | `Character` ⇄ `user://saves/<slot>.json` (`slot_1`) (versioned, atomic temp-file write, `migrate()` per version); autosaves on quit |
| `SceneRouter` | Scene transitions (hub ↔ dungeon), loading screen, fade |
| `Audio` | All sound: `play(id)`, `play_at(id, position)`, the volumes (`mix`), and the music and ambience that choose themselves (`scape`). See `AUDIO.md` |
| `Fx` | Game feel: hitstop (game-time based), screen shake (via `ShakeCamera`), floating text |
| `DebugConsole` | The cheat console (` or F1; `src/debug/`): pauses, runs `DebugCommands` (give, level, spawn, npc, quest, tp, land, dungeon, god…), Tab completion and history |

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
- Hits carry `DamageInfo.skill` + `source`; `Enemy` re-emits `EventBus.enemy_damaged`, and the Player awards skill XP only for its own hits. Ranged classes fire through the Player's `PatternEmitter`, whose projectiles get the shooter's stats, attack stat (`attack`/`magic`), skill and pierce. `Shots.build` adds the ranged weapon (`EquipmentData.shot_*`) and the arrow (`AmmoData`) to the class's `basic_pattern`; `Quiver` says which arrow is next and why a hero can't shoot. `BulletPattern.look` picks the drawing in `ProjectileLooks`, which also decides thing or magic: things cast a shadow and stick (`ShotMark`), magic glows, may home and meets half of the target's defense (`DamageCalc`).
- Items: `ItemStack` (item + count + rolled `AffixRoll`s); equipment never stacks. `ItemDB` resolves ids. `LootDropComponent` biases gear to the class and rolls affixes.
- UI: `UiTheme` (colors + code-built Theme), `PixelText` (pixel fonts), the HUD (`hud.gd` makes `HeroBar`, the wooden bar with the life and mana lanterns, and `BossPlaque`; pieces come from `HudSheet` through `HudArt`), the menus (`MenuScreen`, a pausing CanvasLayer drawn as an open book; `BookPage` adds the tabs and page turning for `InventoryScreen`, `TalentScreen`, `SkillScreen`, `QuestScreen` and `WorldMapScreen`, which zooms out to the sea chart drawn by `ChartArt`; `BookSheet`/`BookArt`/`Paper` hold the look), `InventoryScreen` (a scrolling 8×4 grid, invisible focus Buttons over drawn slots), `title_screen`.

## Bullet patterns
`BulletPattern` Resource (count, spread, speed, rotation per wave, waves, delay) is spawned by a `PatternEmitter` node. Projectiles are pooled (keep ~200 alive) and use `Area2D`, not physics bodies.

## Data model (Resources)
```
ClassData:  id, name, sprite, base_stats, growth, attack_style, attack_stat, main_skill,
            basic/charged_pattern, allowed_weapon_types, starting_items
ItemData:   id, name, icon, rarity, stack_size, value, heal_amount
  └ EquipmentData: slot, weapon_type, modifiers[], affix_pool
AffixPool:  affixes[AffixData{label, prefix?, stat, min..max, percent, weight}]
EnemyData:  id, name, roles (melee|ranged|caster), stats, xp, level, loot_table, ranges, patterns, spells[SpellData]
  └ BossData: phases, attacks, casts{attack -> SpellData}
SpellData:  id, name, kind, cast_time, cooldown, interruptible, reach, pattern, power, ground fields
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
  numbers, summon scene). The AI is the `Fight` state: `boss_fight.gd`.
- **Classes:** `ClassData.charged_action` (`""` spin/volley, `shadowstep`, `summon`, `bloom`)
  is dispatched by the player's Attack state, with costs and minions in `ClassAbilities`.
  `Minion` orbits the player and shoots.
- **Echoes and talents:** `EchoData` extends `EquipmentData` (ECHO slot; `Player.use_echo`).
  `TalentBook` (`Character.talents`) holds the taken spots of the shared
  `TalentWheel`, the points, `path_to()`, `modifiers()`, `value(&"special")` and
  `tuned_skill()` (a changed copy of a `SkillData`, made by `SkillTuner`). Content is in
  `tools/content/talent_content.gd`, the wheel's shape in `talent_wheel_layout.gd`. The screen
  is `TalentScreen` (rules, card, input) around `WheelView` (drawing, selecting).
- **Bags:** `BagSlots` (`Character.bags`): 4 slots, and the backpack is 16 + bag sizes
  (`Inventory.resize`). Equip, swap and unequip rules live there; `Inventory.sort` merges
  stacks and orders items.
- **Crafting** (`src/items/crafting/`): `RecipeData` (output, `RecipeIngredient`s, gold,
  skill + level, xp) holds the rules: `check()` returns a `Result`, `craft(character, rng)`
  takes the inputs, rolls affixes (+1 on a masterwork) and gives XP in the recipe's skill.
  A `RecipeBook` (`data/crafting/haven_forge.tres` on Blacksmithing, `haven_cauldron.tres` on
  Alchemy) lists one station's recipes (`sorted_for(class)`). `CraftScreen` (a
  `MenuScreen`) shows either; the Forge and Cauldron npcs open them. Content is in
  `tools/content/craft_content.gd` and `alchemy_content.gd`. Mining, Blacksmithing
  (`smithing`), Herbalism (`gathering`) and Alchemy are `Character.SKILLS` entries with no stat bonus.
  `GearWork` holds the rules for improving a piece (`ItemStack.upgrade`) and rerolling a bonus;
  `GearBench` is its page, the last of the forge's four tabs. A `RecipeBook` on `leatherworking` is a
  workbench: `CraftScreen.STATIONS` says which tabs a skill's station has. `GearPatch` holds the rules
  for patches (`ItemStack.patched`), `PatchBench` (extends `GearBench`) is their page.
- **Materials pouch** (`Inventory.pouch`): a second `Inventory` that takes every `is_material()` item
  and grows when full; `count_of` and `remove` look in both. Old saves are sorted into it on load.
- **Tools** (`src/items/tools/`): `ToolData` (speed, extra yield) worn in `Character.belt`, one per
  kind: pickaxe, knife (its `luck` finds fine hides), rod (`heatproof` for lava), quiver (`Inventory.quiver_worn` sends arrows to the pouch).
- **Bodies:** `EnemyData.carcass` (a `GatherData` on `skinning`) makes the `Dead` state leave a `Carcass`, a
  `GatherNode` that can be worked once and fades after its `respawn_time`.
- **Fishing** (`src/items/fishing/`, `src/world/fishing/`): `FishingData` extends `GatherData` (fights, big
  ones, finds, `land()`); `FishFight` is the pull as pure logic (`step(delta, held)`). A `FishingWater` keeps
  `Ripple`s (`GatherNode`s) on its spots; the player's `Fish` state runs the cast and `FishingLine` draws it.
  `others` (`FishKind`) also bite there; `bite()` picks who, `land()` gives it.
- **Cooking** (`src/items/cooking/`, `src/world/cooking/`): `MealData` is an item with `StatModifier`s; `Meal`
  (pure, saved in `Character.meal`) holds the one being digested; `PlayerMeals` on the Player checks for calm, heals
  and puts its modifiers on the stats under `Meal.SOURCE`. `CookPot` (made by `RestSpot`) opens a `CraftScreen` on
  `campfire.tres`. `LootDropComponent` drops `EnemyData.food` apart from the loot table.
- **Camping** (`src/items/camping/`, `src/world/camping/`): `HomeCamp` (pure, saved in `Character.camp`) holds which
  `CampKitData` stands where, its chest and the well-rested time; `pitch()` and `pack_up()` move the items.
  `CampGround.problem(ground, at)` says why a spot won't do. `SitePlacer` shows any outline and asks a `judge`
  callable, `CampSite` builds the camp, `Deadwood` (a `GatherNode`) finds its own spots on a land's Props layer.
- **Houses** (`src/home/`, `src/ui/home/`): `Homestead` (pure, saved in `Character.home`) has a `check_…` and a
  doing method for each purchase and emits `changed`; `HomePlan` (pure) turns the rooms into floors, walls and
  doorways and says where furniture may stand (`problem()`). `HomePlot` and `HomeInterior` only show what the
  Homestead says. `HomeInterior` places furniture with the same `SitePlacer` as camps.
- **Garden** (`src/home/garden/`): `SeedData` (an item) says what grows, how long and where. `GardenBed` (pure) stores
  hours grown at a moment and until when it is wet, and works out the rest from `WorldClock.time`, so nothing ticks
  while you are away and sleeping counts. `Garden` has the rules and rolls the harvest. `GardenPatch` shows one bed.
- **Gathering** (`src/items/gathering/GatherData`, `src/world/overworld/GatherNode`): the
  data says what a node gives (1–2 of an item), the skill and level it needs, its XP and
  regrow time and its sprite regions; `check()` / `gather(character, rng)` are pure. A
  `GatherNode` (group `gather_nodes`) adds an `Interactable` in code and shows the spent
  look until it regrows (game time, not saved). `night_only` nodes (moonpetals) return
  `CLOSED` by day (`check(character, night)`) and show `closed_region`. Nodes with a
  `work_time` (veins) start the player's `Work` state instead of giving at once: three swings while
  interact is held. `once` nodes (dungeon veins) emit `harvested`, which `OpenDungeon` saves for the run.
- **Day and night** (`WorldClock` + `src/world/lighting/DayNight`): the saved world clock
  (20 minutes a day, starting 06:00) gives `hour()`, `daylight()` (1 from 07:00 to 18:00,
  0 from 21:00 to 04:00, ramps between) and `is_night()` (daylight under 0.35, about
  20:00–05:00). The Overworld adds a `DayNight` node: its `sky()` multiplies the zone tint,
  it lights the player's lantern, sets `FlickerLight.dim` on every light and emits
  `night_changed` (the zone banner then says so). Camps (`spawn_level()`: +1 at night;
  `night_only` camps sleep by day and leave at dawn), moonpetals and the HUD clock read the
  clock themselves. Dungeons ignore the time of day.
- **Open dungeons** (`src/world/dungeons/`): `OpenDungeon` (a `Dungeon`) reads
  `Character.dungeon_runs` (`DungeonRuns`: boss and camp keys per dungeon) on load and removes
  what is dead. `BossLair` (an `EncounterRoom`) holds its `Boss` (`held`) until the player is
  inside, `SealGate` counts dead lieutenants, `Camp.once` stays cleared.
  `daily` (the raid) starts a new run when you enter on a later in-game day; the others
  renew at the stone or after the last boss. `Boss` attacks gained
  `hazard` (`GroundHazard`: warning, strike, lingering) and `blink`. `Level.respawn_scene()` and
  `respawn_point()` decide where you wake.
- **Living world** (phase 8): a `Camp` with a `route` is a patrol. Its leader point
  (`center()`) walks the route back and forth at `PATROL_PACE` while nobody fights, waiting
  up to `PATROL_WAIT` s for members more than `PATROL_SLACK` px from their spot; members
  get `Enemy.wander_target`/`wandering` and the `Idle` state walks them there at half
  speed. The `Nameplate` draws the level in
  `EnemyScaling.tag_color` (red 3+ above you, orange 1–2, yellow, green while XP
  shrinks, grey 5+ below). `Minimap` (a CanvasLayer the Overworld adds; hidden while
  paused) draws the world map picture at 2 px per cell around you with dots from the
  groups `gather_nodes`, `rest_spots`, `waystones` and `enemies`. `RestSpot` pauses,
  fades out, `WorldClock.skip_to(dawn or 20:00)`, heals, and calls `regrow_now()` /
  `rested()` on the `gather_nodes` and `camps` groups.
- **Class skills** (phase 9): `SkillData` (src/progression/skills/) is one active skill:
  a `kind` (BURST fires `pattern`; DASH rushes `distance` px with the spin hitbox at
  `power`; BLINK teleports via `move_and_collide`, so walls stop it; BUFF adds `buffs`
  (stat -> Vector2(flat, percent)) for `duration`; HEAL; SUMMON reuses
  `ClassAbilities.summon`), `unlock_level`, `mana_cost`, `cooldown`, `guard_time`.
  `ClassData.skills` lists three in key order. `ClassSkills` (a Player child, like
  `ClassAbilities`) holds the cooldowns and buff timers, owns a `SkillEmitter`, and
  `SkillData.block_reason()` (pure) says why a cast fails. Buffs are stat modifiers with
  source `buff_<id>`, outside `Player.MOD_SOURCES`, so `refresh_stats` keeps them. Keys
  1–3 are read in `Player.handle_action_input` (Idle/Move); DASH moves through the
  `SkillDash` state. `EventBus.skill_used` / `skill_unlocked`.
- **Enemy roles and casts:** `EnemyData.roles` (flags MELEE, RANGED, CASTER). `Chase` picks
  what to do: a spell that is ready, else a lunge or a quick shot, by role. `Enemy` adds the
  `Cast` state (and `Shoot` for melee fighters that throw) in `_enter_tree`, so scenes don't
  list them. `EnemyCaster` (a child of every enemy) holds the running `SpellData`, cooldowns
  and the lock. A hit makes an enemy flinch, but never while it casts. `Enemy.interrupt(lock)`
  breaks the cast; `_on_interrupted()` is what follows: reel (enemies), start over (`Nest`),
  stagger (`Boss` → `boss_fight.gd`). Bosses cast the attacks listed in `BossData.casts`.
- **Interrupts:** `ClassData.interrupt` is a `SkillData` of kind INTERRUPT; `ClassInterrupt`
  (a Player child) reads the action itself, so it works in any state. `target()` is the enemy
  it would hit. `EventBus.cast_interrupted`. `SkillData.means` says who does it: the hero, a
  stun (`Enemy.stun()`), a bound `Minion` that is spent (`snare`), or a `Companion`
  (`src/entities/companions/`: `Hound`, `Treant`), which emits `struck` on arrival and `fell`.
  Without one, `has_agent()` is false and `wait_left()` (HUD, cast bars) says how long.
- **Nameplates** (`src/entities/enemies/nameplate/`): `Nameplate` is added to every enemy, sits
  on `Enemy.head_y()` and redraws only when something it shows changes. `NameplateStack` moves
  overlapping plates up, once per frame.
- **Quests and flags:** `QuestData` / `QuestLog` (`Character.quests`). `Character.flags`
  gates doors (`TravelGate.required_flag`), and where
  Continue starts (`GameState.start_scene()`).
