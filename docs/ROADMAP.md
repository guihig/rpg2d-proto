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
- Pixel font for HUD/damage numbers (the default font is a placeholder)
- Real sprite animations (current: single frames + procedural bob/squash)
- Stamina for dodge (GDD) and enemy wandering while idle
- Enemy bodies don't block the player (intentional for now; revisit with real level design)

## Milestone 2: RPG systems ✓ done
- [x] `ClassData` × 3: Warrior (melee slash/spin), Ranger (shots + charged piercing volley), Mage (magic bolts + charged nova, scales with `magic`)
- [x] Character XP/levels (`XpCurve`, cap 30, level-up = full heal + autosave), XP from `EventBus.enemy_killed`
- [x] Skill XP by use, RuneScape-style curve (Melee/Ranged/Magic from hits dealt, Defense from damage taken), small stat bonus per level
- [x] `EquipmentData` (weapon/off-hand, base modifiers, class weapon types) + affixes rolled on drop (`AffixPool`, count by rarity, named "Sharp Iron Sword of Vigor")
- [x] Loot class bias: ~70% of unusable gear is swapped for gear your class can use
- [x] Inventory/character screen (pauses; keyboard, gamepad, mouse): equip/unequip, use, drop, stats + skills panel; quick potion (Q)
- [x] Title screen + class select (new main scene), Continue
- [x] Save/load: versioned JSON via `SaveManager` (atomic write, migrations, ids not resources); autosave on level-up, inventory close, quit
- [x] 95 GUT tests; `tools/autoplay.gd -- <seconds> <class>` plays any class

Follow-ups noticed during M2 (not blocking):
- Mana: regenerates (1/s + 5% of max) and is spent by Echo powers; class active skills (1–3 keys) still to come
- Armor/accessory slots (only weapon + off-hand for now)
- Item tooltips compare with the equipped item; sort/stack buttons in the bag
- Balance pass: XP curve and drop rates are first guesses
- M3 note: the Mage is fragile against packed rooms; Echo + Warding talent help, re-check in playtests
- Next talent work: the other 2 branches per class (GDD: 3 × 5)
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
- [x] Boss: The Hollow Warden (`src/entities/enemies/boss/`, tuned by `BossData`), 3 phases at 66%/33% with roars (invulnerable, clears bullets); telegraphed slam + charge, fan/ring/spiral patterns, bat summons (capped), enrage speed; HUD boss bar; arena `heart.tscn` behind the Hollow's Heart door; quest "The Heart of the Hollow" (epic reward)
- [x] Crafting bench: Tovin's Forge (the anvil in Haven, `CraftScreen`). `RecipeData` + `RecipeBook` in `data/crafting/`, 16 recipes: a Smithing-1 weapon for every class, shield, bags, and rare weapons at Smithing 3 (need Shade Essence from the Hollow). New skill **Smithing** (levels by crafting, gates recipes, masterwork chance +10%/level above the recipe, max 50%, = one extra affix). New materials: Spider Silk (spiders), Shade Essence (shades, wisps); Brannoc sells Iron Ore
- [x] Echo system: Echo equipment slot (any class), `EchoData` (passive modifiers + active power: mana cost, cooldown, burst pattern, brief guard). Wisp Echo "Spirit Burst" from the Smith's quest "Bound in Shards" (3 spirit shards) or rarely from the Warden. R / RB to use; HUD mana bar + Echo cooldown icon
- [x] Bags (WoW style): 16-slot backpack + 4 bag slots (`BagSlots`, `BagData`): Linen Pouch 4 / Traveler's Satchel 6 / Delver's Pack 8 / Hollowsilk Bag 10. From rare drops, quests (Elder 1, Smith 1, Elder 3) and the merchant; full slots swap the smallest; removing a bag needs room. Inventory screen relaid out (gear + bags row, 14-column backpack); shop/stash grids scroll. Old 24-slot saves spill into the stash
- [x] Polish pass: walk at ~90% speed while attacking (65% during charged attacks, 75% while charging), attack presses mid-swing are queued, dodge cancels any attack; bag on **B**; Sort button + O / Y in bag and stash (`Inventory.sort`: merge stacks, own-class gear → other gear → consumables → materials); rarer drops (~25% of small kills drop an item, gear ~1 in 25; gold has a drop chance)
- [x] Three more classes: Rogue (Shadowstep dash strike), Summoner (spirit minions, `Minion`), Druid (Bloom heal + thorns). Charged attacks are data-driven (`ClassData.charged_action`, mana cost; `ClassAbilities` on the Player). New weapon types: rod, totem (+ daggers for the Rogue). Class select is a 3×2 grid
- [x] Talents: `TalentData` + `TalentBook` (1 point per level, nodes unlock in order, ranks, refundable). One 5-node branch per class (Juggernaut / Marksman / Arcanist) with stat ranks and specials (double spin, heal on kill, dodge cooldown, extra shots, mana regen, Echo efficiency). Talent screen on T / L3
- [x] Side-view prototype (Title → "Side-view (prototype)", own save `side_1`): same characters, classes, gear, bags, talents and Echoes in a side-scrolling platformer. `SidePlayer` (extends `Player`; scene inherits `player.tscn`): gravity, run, jump with coyote time / buffer / variable height, one air dash with i-frames, attacks aimed ahead / up / down, a down-slash hit bounces you (pogo). One level, The Sunken Caverns (ASCII layout in `tools/content/side_caverns.txt`, built by `tools/build_sideview.gd`): one-way ledges, spike pits (hurt + back to safe ground), checkpoint shrines (heal, save, respawn point), a walking spider (`side_walk.gd`: patrols, turns at ledges, chases at its height) and the existing bat/wisp/shade as fliers. Bot: `tools/autoplay_side.gd`
- [x] Side view, part 2: wall slide + wall jump (hold into a wall in the air to slide slowly; jump kicks you off it; the air dash comes back). Second level, The Matron's Den (`tools/content/side_den.txt`): a wall-jump chimney, a shrine, then the boss arena; the Caverns door leads there and Continue starts there once reached. Boss: **The Brood Matron** (`brood_matron.tscn`, `Boss` + `side_boss_fight.gd`, tuning in `data/enemies/brood_matron.tres`): leap with floor shockwaves, wall-stunning charge, spit fan, high-jump bullet ring, spider summons; 2 phases (50%). The Den's exit stays sealed until she dies (`SideLevel.boss_flag`); she stays dead. Ideas: more levels, a map screen, item drops that bounce, background parallax
- [x] Original art pass: own palette (38 colors) and atlas `world_atlas.png`, generated by `tools/build_art.gd` from pixel maps in `assets/_source/art/`. Style: Vagante-dark caves, Terraria-crisp tiles and outlines, Shining Soul-style chibi heroes. New sprites for every hero, NPC (the elder has her own now), enemy, prop, tile and item (8 items got their own icons); bosses at native size (Warden 32×32, Matron 48×32, no more scaled tiles). Kenney placeholder pack removed
- [ ] Audio pass
- [ ] Art follow-ups: animation frames, pixel font, side-view parallax

## Milestone 4+
More classes, gathering/crafting skills, more content, balancing, export builds.
