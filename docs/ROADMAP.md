# Roadmap

## Milestone 0: Foundation ✓ done
- [x] Planning docs, folder structure and `project.godot` with pixel-art display settings
- [x] Nix dev shell (`flake.nix`): Godot 4.7.2, gdtoolkit, Aseprite, sfxr, imagemagick
- [x] Open the project in the editor once and verify the display settings (test room: `src/world/test_room.tscn`)
- [x] First git commit
- [x] GUT 9.7.1 installed (aseprite-wizard: optional, not added)
- [x] `EventBus`, `GameState` (with seeded rng) and `SceneRouter` autoloads
- [x] `StateMachine` + `State` base classes, with GUT tests
- [x] Components: Health, Stats, Hitbox, Hurtbox, Velocity, Knockback (+ `DamageCalc`/`DamageInfo`, 32 tests)
- [x] Input map: move, attack (hold = charge), dodge, interact, skill_1-3, pause; keyboard, mouse, gamepad (`tools/setup_input_map.gd`)
- [x] Placeholder 16×16 tileset (Kenney Tiny Dungeon, CC0) with wall/prop collisions, and a test room (`tools/build_test_room.gd`)

## Milestone 1: Combat prototype ✓ done
- [x] Player: move, dodge (i-frames + cooldown), slash, hold-to-charge spin attack, hurt, death → restart
- [x] Juice: damage numbers (crits in yellow), hitstop, hit flash shader, screen shake, walk bob, telegraphs
- [x] Enemies: Cave Spider (chaser, telegraphed lunge) + Wisp (ranged, keeps distance, `BulletPattern` spread + ring), pooled projectiles
- [x] Death → loot drop (`LootTable` with weights, sub-tables, validation) → pickup with magnet → inventory → HUD
- [x] 64 GUT tests (unit + integration on real scenes) and `tools/autoplay.gd` bot for smoke tests/recordings

Follow-ups noticed during M1 (not blocking):
- ~~Pixel font for HUD/damage numbers~~ (done)
- Real sprite animations (current: single frames + procedural bob/squash)
- Stamina for dodge (GDD) and enemy wandering while idle
- Enemy bodies don't block the player (intentional for now; revisit with real level design)

## Milestone 2: RPG systems ✓ done
- [x] `ClassData` × 3: Warrior (melee slash/spin), Ranger (shots + charged piercing volley), Mage (magic bolts + charged nova, scales with `magic`)
- [x] Character XP/levels (`XpCurve`, cap 50, level-up = full heal + autosave), XP from `EventBus.enemy_killed`
- [x] Skill XP by use, RuneScape-style curve (Melee/Ranged/Magic from hits dealt, Defense from damage taken), small stat bonus per level
- [x] `EquipmentData` (weapon/off-hand, base modifiers, class weapon types) + affixes rolled on drop (`AffixPool`, count by rarity, named "Sharp Iron Sword of Vigor")
- [x] Loot class bias: ~70% of unusable gear is swapped for gear your class can use
- [x] Inventory/character screen (pauses; keyboard, gamepad, mouse): equip/unequip, use, drop, stats + skills panel; quick potion (Q)
- [x] Title screen + class select (new main scene), Continue
- [x] Save/load: versioned JSON via `SaveManager` (atomic write, migrations, ids not resources); autosave on level-up, inventory close, quit
- [x] 95 GUT tests; `tools/autoplay.gd -- <seconds> <class>` plays any class

Follow-ups noticed during M2 (not blocking):
- Mana: regenerates (1/s + 5% of max) and is spent by Echo powers and class skills (keys 1–3, phase 9)
- Armor/accessory slots (only weapon + off-hand for now)
- Item tooltips compare with the equipped item; sort/stack buttons in the bag
- Balance pass: XP curve and drop rates are first guesses
- M3 note: the Mage is fragile against packed rooms; Echo + Warding talent help, re-check in playtests
- Next talent work: saved builds; the Mage still loses to the Warden more often than not
- Bot: ranged classes can't aim (they face their movement), so they lose locked rooms and the boss; teach `tools/autoplay.gd` to aim via fake mouse input
- Fewer potion drops since the polish pass: the Warrior bot now sometimes dies in the Burrows; watch potion economy in playtests
- Bot fixed: it "held" attack with `Input.action_press`, which sends no input event, so it never used charged attacks before the six-class update
- Boss tuning (450 HP, def 5): bot Warrior at level 4 wins in ~30 s; re-tune with real playtests

## Milestone 3: Vertical slice ← current
- [x] Hub town "Haven" (`src/world/hub/`): `Interactable` + `Npc` + dialogue box, merchant shop (`ShopData`, buy ×3 / sell, affixes sell higher), 48-slot stash, gold drops + purse (saved)
- [x] Travel: `TravelGate` (hub gate ↔ dungeon waystone) with named spawns (`Level` base class); death wakes you in town
- [x] Quests: `QuestData`/`QuestObjective` (kill/collect), `QuestLog` (saved), givers with !/? markers, HUD tracker, rewards (gold, XP, items, class-appropriate rolled gear). 3 quests (Elder ×2 chained, Smith ×1)
- [x] 2 generated dungeons (`tools/build_dungeons.gd`): The Burrows and The Hollow, 4 rooms each, rooms lock with barriers until cleared, exits wait for the last room; Hollow gate in town unlocks once reached
- [x] New enemies: Cave Bat (fast chaser), Hollow Shade (spiral/burst bullet patterns); Iron Ore material
- [x] Boss: The Hollow Warden (`src/entities/enemies/boss/`, tuned by `BossData`), 3 phases at 66%/33% with roars (invulnerable, clears bullets); telegraphed slam + charge, fan/ring/spiral patterns, bat summons (capped), enrage speed; HUD boss bar; arena `heart.tscn` (now the raid through the Obsidian Gate on Ashen Ridge); quest "The Warden's Heart" (epic reward)
- [x] Crafting bench: Tovin's Forge (the anvil in Haven, `CraftScreen`). `RecipeData` + `RecipeBook` in `data/crafting/`, 16 recipes: a Smithing-1 weapon for every class, shield, bags, and rare weapons at Smithing 3 (need Shade Essence from the Hollow). New skill **Smithing** (levels by crafting, gates recipes, masterwork chance +10%/level above the recipe, max 50%, = one extra affix). New materials: Spider Silk (spiders), Shade Essence (shades, wisps); Brannoc sells Iron Ore
- [x] Echo system: Echo equipment slot (any class), `EchoData` (passive modifiers + active power: mana cost, cooldown, burst pattern, brief guard). Wisp Echo "Spirit Burst" from the Smith's quest "Bound in Shards" (3 spirit shards) or rarely from the Warden. R / RB to use; HUD mana bar + Echo cooldown icon
- [x] Bags (WoW style): 16-slot backpack + 4 bag slots (`BagSlots`, `BagData`): Linen Pouch 4 / Traveler's Satchel 6 / Delver's Pack 8 / Hollowsilk Bag 10. From rare drops, quests (Elder 1, Smith 1, Elder 3) and the merchant; full slots swap the smallest; removing a bag needs room. Inventory screen relaid out (gear + bags row, 14-column backpack); shop/stash grids scroll. Old 24-slot saves spill into the stash
- [x] Polish pass: walk at ~90% speed while attacking (65% during charged attacks, 75% while charging), attack presses mid-swing are queued, dodge cancels any attack; bag on **B**; Sort button + O / Y in bag and stash (`Inventory.sort`: merge stacks, own-class gear → other gear → consumables → materials); rarer drops (~25% of small kills drop an item, gear ~1 in 25; gold has a drop chance)
- [x] Three more classes: Rogue (Shadowstep dash strike), Summoner (spirit minions, `Minion`), Druid (Bloom heal + thorns). Charged attacks are data-driven (`ClassData.charged_action`, mana cost; `ClassAbilities` on the Player). New weapon types: rod, totem (+ daggers for the Rogue). Class select is a 3×2 grid
- [x] Talents: `TalentData` + `TalentBook` (1 point per level, nodes unlock in order, ranks, refundable). One 5-node branch per class (Juggernaut / Marksman / Arcanist) with stat ranks and specials (double spin, heal on kill, dodge cooldown, extra shots, mana regen, Echo efficiency). Talent screen on T / L3
- [~] ~~Side-view prototype mode~~ (platformer with the same RPG systems, two levels, the Brood Matron): Removed on 2026-12-21 (user decision); restore from commits 187839a and 730f5df if wanted.
- [x] Original art pass: own palette (38 colors) and atlas `world_atlas.png`, generated by `tools/build_art.gd` from pixel maps in `assets/_source/art/`. Style: Vagante-dark caves, Terraria-crisp tiles and outlines, Shining Soul-style chibi heroes. New sprites for every hero, NPC (the elder has her own now), enemy, prop, tile and item (8 items got their own icons); bosses at native size (Warden 32×32, no more scaled tiles). Kenney placeholder pack removed
- [x] Audio pass: everything synthesized from text sources by `tools/build_audio.gd` (see `docs/AUDIO.md`): 119 sound effects (every class, skill, interrupt, enemy voice, boss, pickup, menu), 12 pieces of music (title, Haven, four zones, night, three dungeons, boss, last boss), ambience per place and time of day; cave echo; the Esc page with Music, Effects and Ambience volumes
- [x] Art v2 (smoother): selective tinted outlines and dithered soft shading; blended "dual grid" terrains (rock with cliff faces and shadows, cobbles, grass/moss) with no tile seams; heroes and townsfolk at 16×24 with idle + walk frames (`assets/sprites/characters.png`); doors that swing open as you approach, pulsing waystones, flickering wall torches, 2-frame enemies (`FrameAnimator`)
- [x] Cave lighting: dark dungeons (`CaveLighting`), flickering torch lights, a player lantern, glowing wisps and waystones; bullets, text, prompts, loot and boss telegraphs stay unshaded; rock occludes light (hard shadows), so light no longer leaks through walls; the boss arena is much darker and the Warden glows violet. Fixed: the town wall's banner tiles had no collision, and gate doors drew over a player standing at the wall
- [x] Character art v3: shape-built chibi "puppets" (idle/walk/attack); first at 2× detail,
  then (user feedback) native pixel art ~18 px tall with flat tones, Archvale/Vagante-like
- [x] Character art v4: hand-drawn pieces with front, back and side views; smoother idle,
  walk, attack, hurt and roll
- [x] Enemy art v2: every regular enemy with three views and walk, wind-up, strike, cast and
  hurt frames
- [x] Boss art v2: all 11 with three views and drawn attacks (slam, charge, shot, cast, roar)
- [x] Paperdoll looks: the player's look = body (chosen in a character creator after the class
  card: skin, hairstyle, hair color, eyes, face; saved) + the armor worn. Six armor slots
  (head, shoulders, chest, cloak, legs, feet), 22 armor items with generated icons; each
  class starts in its own outfit; 6 pieces at the merchant, 3 forge recipes. Armor is mostly
  cosmetic (chest +1 defense or magic) for now
- [x] One land (2026-12-23): the zone rectangles became one continent whose regions fade into
  each other (`RegionField`; see "One land" in `docs/OPEN_WORLD.md`)
- [ ] Open world (plan: `docs/OPEN_WORLD.md`): seamless map with Haven + 4 zones, respawning
  camps with zone levels, dungeons/raid as instances that reset on leave, waystones
  - [x] Phase 1: framework + Hearthmeadow (Burrows instance): seamless world map built by
    `tools/build_world.gd` from a layout; Haven with gates onto the meadow; forested
    highlands, a pond and creek, a farm; zone banners; camps that sleep when far and respawn
    (9 camps, levels 1–3); enemy levels (stats/XP, grey enemies); Thornback Boar + Dewling;
    waystones (found by touch, death respawn at the nearest); Burrows/Hollow as instances
    with cave entrances; Continue resumes where you stood
  - [x] Phase 2: Whisperwood (levels 3–5) through the north pass: forest art (dark oak,
    dead tree, ferns, mushrooms, logs, campfire), zone tint, the Barkling, 10 camps,
    Thornwatch outpost (Scout Fenna, waystone), the Moonpool, the Hollow's mouth (open
    entrance); EXPLORE quest goals via `Landmark`s; 3 new quests; "wood" bot mode
  - [x] Phase 3: Mirefen (levels 5–7) east over the causeway: marsh terrains, pools,
    willows, reeds, fog (`ZoneFog`); Bog Lurker (ambush from the mud) and Marsh Shade;
    10 camps; Mirestead (Bogwarden Hale), the Sunken Shrine, the Old Ferry; 3 quests;
    world map on M (generated picture, zones, waystones, landmarks) with fast travel
    between found waystones; "mire" bot mode
  - [x] Phase 4: Ashen Ridge (levels 7–9) up the Cinder Steps: ash/lava terrains, ash
    plateau, burnt trees; Cinder Imp and Stone Sentinel (32×32 elite); 10 camps;
    Emberwatch (Ashkeeper Corin) and the Obsidian Gate; the Warden's Heart as a raid
    (level 9, 8× HP after phase 5, loot once per in-game day via `WorldClock` lockouts, clock and
    raid status on the map); 2 ridge quests; "ridge" bot mode, boss bot at level 8
  - [x] Phase 5: balance pass with the bots in every zone and the raid (all six
    classes): hunting bots path around walls/water/lava (A*), dodge like a person
    (once per 0.8 s), carry zone weapons; melee swings cut bullets, kiting enemies back
    off slower; warrior and rogue tuned; the raid Warden at 8× HP
  - [x] Phase 6: gathering and Alchemy: herb patches (Sunleaf, Glowcap, Bogbloom,
    Emberroot; one per zone, Gathering 1/3/5/7) and iron veins (`GatherNode`,
    `GatherData`), regrowing after 2–3 minutes; Wren the Herbalist and her cauldron in
    Haven (Alchemy skill, 4 potion recipes, Superior Potion and Ember Elixir); recipes
    name their skill; CRAFT quest goal; 3 herbalist quests; Q drinks the best-fitting
    potion; "gather" bot mode
  - [x] Phase 7: day and night on the world clock (20-minute days): a darker blue
    night outdoors with the player's lantern, Haven's torches and glowing lava; camps
    one level higher at night; 8 night-only wisp/shade camps; Moonpetals (night-only
    herb, Gathering 2) and the Moonlit Draught; Wren's 4th quest; HUD clock; "night" and
    "dusk" bot flags
  - [x] Phase 8: a living world: enemy level tags (colored by the gap to your level),
    6 patrols walking the roads, a corner minimap (waystones, rest spots, herbs, enemies),
    campfires to rest at (Haven, Thornwatch, Mirestead, Emberwatch: skip to dawn or
    nightfall, heal, regrow herbs, refill camps); the hub bot rests
  - [x] Phase 9: class skills: three active skills per class on keys 1–3 (unlocking at
    levels 1, 3 and 5; bursts, dashes, a blink, buffs, a heal, a double summon) with
    cooldowns and mana, a HUD skill bar beside the Echo, a Skills page in the talent
    screen, 18 new icons; the bots cast them (`noskills` to compare)
  - [x] Scenery redraw: cartoon-like trees, bushes, rocks and plants with variants (their own
    sheet), two-tile cliffs, cave mouths built into them, placement rules against overlaps
- [x] Talent wheel, first part: one circular tree of 528 spots shared by the six classes (it
  replaces the branches above): all small talents, ten talents per class that change its
  skills, and the Might and Arcane major talents and capstones; full-screen wheel with find,
  zoom and refunds by mouse, keyboard and gamepad; skills 1 and 3 on the triggers
- [x] Bigger loot pool: 139 pieces of gear (was 42), every weapon kind and armor slot from
  common to epic, 9 legendary weapons and 12 legendary armor pieces with powers, drop
  tables by rarity and zone, more shop stock and forge recipes
- [x] Gear sets: bonuses for wearing 2 and 3 of a class's legendaries, shown in the bag and stash
- [x] The Hollow as an open instance: a village (shop, stash, two quests), seven other areas
  joined in loops, camps, patrols and nests, four bosses (any two of three lieutenants open the
  last one's gate), one item per boss per run from a fixed list, three five-piece sets, saved
  runs, a map page with loot lists
- [x] The Burrows and the Warden's Heart reworked the same way: the Burrows (Propside village,
  two lieutenants in any order, the Overburden, 2 four-piece sets) and the raid (war camp, three
  lieutenants, the Hollow Warden redrawn at 48×48, 3 five-piece epic sets, one run per in-game
  day). The old locked rooms are gone
- [x] Enemy types, nameplates and interrupts: every enemy and boss is melee, ranged, a caster or
  a mix; 17 spells with cast bars, 22 named boss attacks, nameplates colored
  by type, and an interrupt for each class on F, each in its own way (stun, hound, spirit,
  treant)
- [x] Enemy life counted in hits: nobody of your level falls in two
- [x] Talent wheel, second part: the Wild, Spirit, Hunt and Shadow major talents and capstones
  (36 talents: thorns, a healing shield, a spirit for any class, far and close damage, crits
  or nothing…), so every spot can be taken; balance pass against the tougher enemies
- [x] New UI (wooden bar and book):
  - [x] HUD: plank with skills between the life and mana lanterns, round minimap, quest list,
    boss plaque, pixel fonts
  - [x] Menus as an open book: bag (compares with worn gear), talents, skills, quests, map,
    shop, stash, crafting; dialogue, title and character creator in the same look
- [x] Pixel font everywhere at its own size on whole pixels, and since 2026-12-24 an original one:
  Lantern (small text) and Lantern Sign (names and headings)
- [x] Ranged weapons and arrows: a ranged slot (bows and crossbows for ranger, warrior and rogue,
  wands for the casters), arrows to buy or craft, C to shoot, 13 new weapons, and magic shots
  that look, sound and act differently from thrown and shot things
- [x] Bows and crossbows on the dungeon bosses' loot lists: one of each per dungeon
- [ ] Art follow-ups: attack frames, particles

## Milestone 4: More lands ← also current
Plan: "Lands" in `docs/OPEN_WORLD.md`.
- [x] Several lands with ships between them; the Amberlands (9–15): Port Amber, four regions, nine
  enemies, 12 quests, four herbs, three potions, 67 pieces of gear, music
- [x] The Sunken Cistern (11–12) and the Hourglass Tombs (13–14): two villages, seven bosses, seven
  enemies, six quests, 50 pieces of gear, five sets, six legendary weapons
- [x] The Kiln (raid, 15–16) and the Amberlands' legendary armor and ranged weapons: a village, four
  bosses, five enemies, three quests, 45 pieces of gear, three sets, music
- [x] Level 50, Midwater (the harbor city where all ships meet), the sea chart, and gear that follows
  the enemy's level
- [x] The Skerrows (1–12), a second place to start: Driftholm, four islands, ten enemies, 16 quests,
  four herbs, two potions, 46 pieces of gear, music, and the choice of a home
- [x] The Skerrows' dungeons: the Drowned Belfry (8–9) and the Gullet (11–12): two villages, seven
  bosses, eight enemies, six quests, 46 pieces of gear, five sets
- [x] The Greenmaw (4–16), a jungle over ruins: Vinewharf, four regions, twelve enemies, 17 quests,
  four herbs, four fish, five dishes, 46 pieces of gear, music
- [x] The Greenmaw's dungeons: the Honeyed Door (9–10) and the Rootvault (15–16): two villages, seven
  bosses, eight enemies, six quests, 45 pieces of gear, five sets, music
- [x] The Russet Marches (13–25), endless autumn and an old war: Windfall, four regions, twelve enemies,
  17 quests, four herbs, four fish, five dishes, two metals, 79 pieces of the first tier 3 gear, music
- [x] The Russet Marches' dungeons: the Muster Barrow (18–19) and the Crownless Hall (24–25): two villages, seven
  bosses, eight enemies, six quests, 45 pieces of tier 3 gear, five sets, music
- [x] The Rimelands (14–25), the frozen north: Thawmouth, four regions, twelve enemies, 17 quests, four herbs,
  four fish, five dishes, 79 pieces of tier 3 gear, falling snow, music
- [x] The Rimelands' dungeon, the Breathing Hole (20–21), and raid, the Long Winter (25–26): two villages, seven
  bosses, eight enemies, six quests, 70 pieces of tier 3 gear with the first tier 3 legendaries, five sets, music
- [x] The Undertide (16–29), a walkable sea floor: Hangwater, four regions, thirteen enemies, 17 quests, four
  herbs, four fish, five dishes, two metals, 106 pieces of gear (79 of them the first of tier 4), light from above, music
- [x] The Undertide's dungeons: the Unsinkable (25–26) and the Drain (28–29): two villages, seven bosses, eight
  enemies, six quests, 45 pieces of tier 4 gear, five sets, music
- [x] The Duskmere (22–32), a land the sun left: Lampwick, four regions, thirteen enemies, 16 quests, four
  herbs, four fish, four dishes, darkness at noon (`ZoneData.dusk`), lamps and sun-glass to see by, music
- [x] Harder bosses: every dungeon and raid boss fought like a bullet hell (walls with doors, volleys,
  sweeps, blooms, mines, lines, leaps), three signatures each, chains, strafing, a last stand, hits by level
- [x] A loot feed (lower left), shots that follow the mouse, bag news on the key line
- [x] Out of your league: enemies above you take less and hit harder; levels three times dearer, kills pay
  30%, quests twice as much
- [x] The Chrysalis (26–27), the Duskmere's first dungeon: Lampblack, three bosses (Dame Dustwing, the Candle
  Thief, the Unhatched), five enemies, three quests, 19 pieces of tier 4 gear, two sets, music
- [x] Noonfall (29–30), the Duskmere's second dungeon: Shardrest, four bosses (the Gaffer, Lady Facet, the Last
  Spark, High Noon), five enemies, three quests, 19 pieces of tier 4 gear, two sets, a map of its own, music
- [x] Dungeon and raid entrances marked on the world map and the minimap, with a tooltip (name, kind, levels)
- [x] The Last Lantern (32–33), the Duskmere's raid (one run a day): the Keepers' Hall, four bosses (the
  Shutter, the Night Watch, the Unlit, the Last Flame), five enemies, three quests, three sets of five, a
  cloak, eleven weapons and the tier 4 legendaries (two weapons and two armor pieces per class), music
- [x] The Brass Reach (25–37), a machine city: Tinwhistle, four regions (Cogwater, the Smokeflats, the Idle
  Works, Boilerheart), thirteen enemies (automatons, soot hounds, smog), 16 quests, four herbs, four fish, four
  dishes, galvan, obdurite and spinel with their tools, a garden plot, music, and the first tier 5 gear: 36
  weapons and 43 armor pieces (eight suits and three cloaks) at the forge, the workbench and in the drops
- [x] The Assembly (33–34), the Brass Reach's first dungeon: the Canteen, three bosses (Mother Press, the
  Timekeeper, the Prototype), five enemies, three quests, 19 pieces of tier 5 gear, two sets, its own floor
  (riveted plates), a house of its own for a door in the Idle Works, music
- [x] The Firebox (36–37), the Brass Reach's second dungeon, inside the Boiler: the Ashpan (the stokers who
  went in to bank the fire forty years ago), four bosses (the Bellows, Sister Valve, the Flue Wyrm; the
  Mainspring behind the damper, which two of them open), five enemies and the Reach's scaldling, three quests,
  19 pieces of tier 5 gear, two sets, a fire-brick floor, lava, music; its door is the Boiler's own
- [x] Giantsfall (28–40), a land grown over a fallen giant: Knucklebay (in the curl of its fingers), four
  regions (Ribgate, Marrowmoor, the Skullcap, Heartpit), fourteen enemies, 16 quests, four herbs, four fish,
  four dishes, skyiron, giant's bone and marrow, a garden plot, music, and 56 more pieces of tier 5 gear (24
  weapons, eight suits and two capes) at the forge, the workbench and in the drops
- [x] The Marrow Well (35–36), Giantsfall's first dungeon, down the split thighbone into the marrow: the Lull
  (the dreamers), three bosses (the Marrow Mother, the Old Nightmare; the Long Fall behind the Soft Door, which
  either opens), four enemies and their bud, three quests, 19 pieces of tier 5 gear, two sets, a floor of spongy
  bone, pools of marrow, music; its door is the well house in Marrowmoor
- [x] Behind the Eye (38–39), Giantsfall's second dungeon: swim down through the Eye on the Skullcap and come up
  inside the skull. The Listening Room (the listeners), four bosses (the Iris, the Old Grudge, the Forgotten; the
  Last Thought behind the Last Fold, which any two open), four enemies and their nest, three quests, 19 pieces of
  tier 5 gear, two sets, a floor of skull plates and sutures, music
- [x] Giantsfall's raid, the Beating Dark (39–40, one run a day): inside the giant's heart, still beating. The
  Right Atrium (the Pulsehold), four bosses (the Valve, the Murmur, the Clot King; the Stowaway at the Top of
  the Heart behind the Heartstrings, which any two slacken), four enemies and their nest, three quests, 51
  pieces of tier 5 gear (three sets, a cloak, 11 epic weapons and the 24 tier 5 legendaries), music; its door
  is the Heart in Heartpit
- [x] The Skyfold (32–50), islands held up in the sky and joined by rope bridges: Kitewharf (around the Tether),
  five regions (the Kite Isles, the Cloud Gardens, the Tempest Stair, Zenith, the Open Blue), sixteen enemies,
  18 quests, five herbs, four fish, four dishes, zephyrite, a garden plot, drifting cloud shadows, music, and the
  first 79 pieces of tier 6 gear
- [x] The Stormloft (42–43), the Skyfold's first dungeon, inside the great lightning rod: the Coilhouse (the
  rodkeepers), three bosses (the Jarred Gale, the Thunder Ram; the Bolt That Stayed behind the Copper Door,
  which either opens), four enemies and their storm jar, three quests, 19 pieces of tier 6 gear, two sets, a
  board floor with gaps onto the sky, music; its door is the rod on the Tempest Stair
- [x] The Hundred Nights (46–47), the Skyfold's second dungeon, behind the gate in Zenith: the Eyepiece (the
  stargazers), four bosses (the Unrisen Moon, the Nine-Star Heron, the Late Comet; the Hundredth Night behind
  the Evening Door, which any two open), four enemies and their tied-up night, three quests, 19 pieces of
  tier 6 gear, two sets, a star-tiled floor with pools of night, music
- [x] The Eye of the Storm (49–50), the Skyfold's raid, behind the Last Post on the Open Blue: a pinwheel map
  around the Lull (the people the wind took), four bosses (Number Nine, the Thunderhead, the Runaway Kite; the
  Long Wind behind the Eyewall, which any two open), four enemies and their heap of lost things, three quests,
  51 pieces of tier 6 gear with the 24 tier 6 legendaries, three sets, music
- [ ] The Everburn and the Unwritten (to 50), and an ending

## Professions and camps ← also current
Plan: https://claude.ai/artifact/9ix7coUXuYZKDUQtVZ4WjW (in the user's Claude Docs)
- [x] Mining and Blacksmithing: own Mining skill, veins you work by holding E (48 more outdoors, 26
  rich ones in the dungeons), coal, obsidian and red gold, gems, bars, four better pickaxes, a six-piece
  metal set per ore, improving gear and rerolling a bonus, a materials pouch
- [x] Skinning and Leatherworking: beasts leave a body you skin by holding E, duskfangs and ashscales,
  seven hides and two fine ones, four better knives, workbenches in Haven, Port Amber and Midwater, five
  six-piece leather sets, armor patches, a quiver, three quests
- [x] Fishing: ripples in the water of every land and the Cistern, ten fish (one at night, one in lava),
  a float to watch, big ones that fight back, five rods, an angler in Haven, five quests
- [x] More fish and Cooking: 15 more kinds of fish, 30 dishes with one bonus for ten minutes, a pot at every
  campfire, food from eleven beasts and plants and from nine traders, four quests
- [x] Camps: a campfire, a tent or a full camp almost anywhere outdoors, one at a time, on the map until you
  pack it up; well rested (+10% XP), waking there after dying, a drying rack and a chest; firewood from
  fallen branches; six hours awake between rests at every fire; three quests
- [x] House plots: land for sale in all five lands, one house that can move between them, five rooms (cabin,
  kitchen, storeroom, workshop, trophy hall), twelve pieces of furniture you place yourself, timber from
  fallen trees and stone from veins, three quests
- [x] Farming: up to six garden beds on every plot, a Farming skill, eleven vegetables and seventeen herbs that grow
  on the world clock (twice as fast if watered), compost, prize harvests, nine dishes, four quests

## Milestone 5+
More classes, gathering/crafting skills, more content, balancing.
- [x] Export builds: `tools/export.sh` makes one-file release builds for Linux and Windows, and a web build (2026-12-28).
