# Dev notes (hand-off between sessions)

This file carries the working context of earlier development sessions: what was built and in
what order, why things are the way they are, balance numbers measured with the bots, known
weak spots, and ideas not yet done. Update it when you finish a feature (alongside
`ROADMAP.md`). `CLAUDE.md` has the rules, commands and gotchas.

## How the user works
- They describe features in a sentence or two ("add wall jump and a side-view boss") and expect
  them built end to end, tested, recorded and committed, then a short report.
- They approve commits as features land. Commit after tests + lint pass; never push.
- They like seeing results: send a short video (bot recording) or screenshots with each
  visible feature.
- Original content only. Use genre-standard mechanics, never another game's names, art,
  levels or characters.
- Refer to the user as they/them. Keep personal details (email etc.) out of the repo and out
  of any outside requests.

## History (oldest first; see `git log`)
1. **Foundation, M1 combat, M2 RPG systems:** components, FSM, bullet patterns, loot,
   classes (Warrior/Ranger/Mage), XP + RuneScape-style skills, affixes, inventory, saves,
   title screen.
2. **M3: hub town, shop, stash, gold**; travel gates.
3. **M3: quests + two generated dungeons** (The Burrows, The Hollow) with rooms that lock
   until cleared.
4. **M3: the Hollow Warden** boss (3 phases, roars, telegraphed slam/charge, bullet
   patterns, bat summons, HUD boss bar).
5. **M3: Echoes and talents:**
   - Echo slot: any class can equip one. Active power on R, costs mana. The Wisp Echo comes
     from the Smith's quest.
   - Talent book: 1 point per level, a 5-node branch per class, screen on T.
6. **M3: Rogue, Summoner, Druid:**
   - Charged attacks are data-driven (`ClassData.charged_action`: shadowstep / summon /
     bloom).
   - Minions orbit the player and shoot.
   - Class select is a 3×2 grid.
7. **Polish** (user request):
   - Moving and attacking no longer block each other: walk at ~90% while attacking, 75% while
     charging, 65% during charged attacks.
   - An attack pressed mid-swing is queued.
   - Bag moved to **B**.
   - Sort button (O / gamepad Y).
   - Rarer drops (≈25% of small kills drop an item, gear ~1 in 25; gold has a drop chance).
8. **Bags (WoW style):**
   - A 16-slot backpack plus 4 bag slots.
   - Bags: Linen Pouch 4, Traveler's Satchel 6, Delver's Pack 8, Hollowsilk Bag 10 slots
     (max 56 slots total).
   - Sources: drops, quests, the merchant.
   - Equipping into full slots swaps out the smallest bag. Removing a bag needs free room.
   - Old 24-slot saves spill extra items into the stash.
9. **Side-view prototype** (user asked for "a 2D not top-down version, like Hollow Knight or
   Vagante"). It is a second mode in the same project, not a fork:
   - Same Character, classes, gear, bags, talents and Echoes; own save slot `side_1`.
   - `SidePlayer` extends `Player`, and `side_player.tscn` inherits `player.tscn`, swapping
     in side-view states.
   - The Sunken Caverns level is built from an ASCII layout.
10. **Wall jump, the Matron's Den, the Brood Matron boss.**
11. **Crafting bench** (2026-12-21): Tovin's Forge at the Haven anvil, a Smithing skill,
    Spider Silk and Shade Essence. Hardcore was taken off the roadmap the same day.
12. **Original art pass** (2026-12-21, user asked for "a new art style… like Vagante,
    Terraria, Shining Soul"): the Kenney atlas was replaced by a generated one.

## Design decisions and why
- **Side view reuses the top-down code** (inheritance for the player, shared Enemy/Boss
  classes, shared HUD and menus). One RPG layer, two movement layers. When adding systems,
  keep them mode-agnostic and put movement-specific code in `src/sideview/`.
- **Side-view physics** (constants in `side_player.gd`):
  - Gravity 900, jump speed 320, so a full jump rises **~3.5 tiles** and a tapped jump keeps
    35% of the rise.
  - Coyote time 0.1 s, jump buffer 0.12 s.
  - Running is 1.3× the top-down move speed (~120 px/s), so a running jump crosses
    **~5 tiles**. At 1.0× some gaps were impossible.
  - Wall slide caps falling at 55 px/s. A wall jump kicks you 170 px/s away and ignores
    steering for 0.15 s.
  - Dash: 260 px/s for 0.17 s with i-frames; one dash per jump, given back on landing, wall
    contact or a pogo.
  - A down-slash hit bounces you up (pogo, 270 px/s).
- **Level-design rules that follow from that:**
  - Ledges at most 3 rows apart vertically.
  - Gaps up to ~4 tiles with a run-up.
  - One-way ledges can be jumped through from below, so stack them (overlapping columns) to
    make climbs. Zig-zags 3 rows up and 6 tiles across were too hard.
  - Wall-jump shafts are 3 tiles wide.
  - Put the exit-side opening of a shaft high enough that the player's **feet** clear the
    wall top.
- **Spikes** cost 2 + 12% of max HP and put you back on the last safe ground. "Safe" means
  you stood there 0.25 s, with solid ground under your center and no spikes touching. The
  center check matters: without it the player respawned half off a ledge and fell straight
  back in.
- **Shrines** (side-view checkpoints) heal fully, refill mana, save, and become the respawn
  point for *that level*. Death reloads the level, so enemies and the boss reset (standard
  for the genre).
- **The Brood Matron** (`data/enemies/brood_matron.tres`):
  - 320 HP, defense 3; second phase at 50%.
  - Attacks: leap + floor shockwave (5 damage), charge (5, stunned 1.1 s on wall hit), spit
    fan (3), high-jump ring (3, phase 2 only), two spider summons (max 2).
  - The exit is sealed until she dies; `side_matron_defeated` keeps her dead.
- **Crafting** (`tools/content/craft_content.gd`):
  - Recipes make items that also drop, so crafting is a reliable path to gear, not the only
    one. Crafted gear rolls affixes like a drop; merchant gear has none.
  - Tier 1 (Smithing 1): one weapon per class (~4 ore + 0–3 silk + 10 g, 40 xp), the shield,
    the Linen Pouch. Tier 2: Traveler's Satchel (Smithing 2), rare weapons (Smithing 3, ~6 ore
    + 3–4 Shade Essence + 40 g, 90 xp), Delver's Pack (Smithing 4).
  - Smithing 3 = 174 xp = about 4–5 tier-1 crafts.
  - Masterwork: +10% per Smithing level above the recipe (max 50%) for one extra affix.
  - Smithing gives no stats (it isn't in `SKILL_BONUS`), so it can't be farmed for combat
    power.
  - Brannoc sells Iron Ore (9 g) as a gold sink and fallback. Silk and essence only drop.
  - The new drops had to fit the "< 0.5 items per kill" test: shades and wisps got a higher
    nothing weight (12 and 10), so they now drop a bit less of everything else. Spiders drop
    silk on top (~0.36 items per kill, was ~0.28).
- **Drop rates** were lowered on purpose (user request). Potions are now scarcer, so the
  potion economy is the main thing to watch.

- **Art is generated from text** (`tools/build_art.gd` + `assets/_source/`), like the levels:
  reproducible, diffable, and editable without a paint program. Aseprite is in the dev shell
  if hand-painting is ever wanted; export into the same slots.
- **The new atlas keeps the old slot roles** (floor at (0,4), warrior at (0,8)…), so the swap
  only changed one texture path in 66 files and no map moved. New art goes in free slots
  (see the slot map in `ART_PIPELINE.md`).
- **Readability rules that came out of the first in-game look:** keep floors quiet (the first
  floor had a pebble in every tile and showed a grid); the old grey stone slab tile read as
  random blocks where dungeons scatter it, so it became warm cobblestones.

## Balance measured with the bots
The bots aren't players: they don't dodge bullets well, and they don't aim the mouse. Use
the numbers to compare classes and catch regressions, not as absolute difficulty.
- **Top-down Warden (level 4, no Echo):**
  - Rogue, Summoner, Druid: ~20 s.
  - Warrior: ~29 s.
  - Ranger and Mage lose. The top-down bot can't aim; ranged classes face where they walk.
- **Side view, full run from level 1** (Caverns → Den → Matron → exit):
  - Warrior, Rogue, Druid: 0 deaths. Exit at ~44–56 s; the Matron fight takes ~15–25 s.
  - Ranger: wins once the bot keeps 60–110 px away and dashes through charges (0 deaths,
    ~60 s fight at level 4).
  - Mage and Summoner (28–30 HP at level 4): ~1 death to bullets, then winning the second
    attempt when the bot run's time limit hit. They need dodging a person does better than
    the bot.
- **Hub bot after the rarer drops:** the Warrior and Mage sometimes die in the dungeons
  (fewer potions).

## Known issues / weak spots
- Art is original but single-frame: no walk/attack animations yet (procedural bob, squash and
  flash only). The HUD still uses Godot's default font.
- No audio yet.
- The top-down bot can't aim ranged attacks (should fake mouse input).
- Side view:
  - Enemies other than the walking spider are top-down fliers dropped in as-is.
  - Loot pickups don't bounce or fall.
  - No map screen, no parallax background.
  - The HUD hint line is long.
- The Den reuses the Hollow Warden's loot table for the Matron. Give her her own table.
- Mage is fragile in packed rooms (top-down) and against bullets (side view).
- XP curve and drop rates are first guesses; they need human playtests.

## Ideas not done yet
- Audio pass, original art pass (see `ART_PIPELINE.md`).
- Talents: the other two branches per class (GDD: 3 × 5). Class active skills on keys 1–3
  (the input actions exist).
- Crafting, next steps: Alchemy (potions from herbs; the potion economy is tight), a
  "craft X" quest objective (`EventBus.item_crafted` exists), a mining/gathering skill
  (GDD), upgrading an item's affixes at the forge.
- Side view:
  - More levels: add to `LEVELS` in `tools/build_sideview.gd` plus a layout in
    `tools/content/<id>.txt`.
  - Abilities that open new paths (double jump, cling) to make it more Metroidvania-like.
  - A map screen, bouncing loot, parallax, side-view versions of the flying enemies.
- Armor/accessory equipment slots; item tooltips that compare with what's equipped.

## Parked on purpose
- **Hardcore mode** (delete the save on death): taken off the roadmap for now (user
  decision, 2026-12-21). `GameState.hardcore` and its save field still exist but nothing
  uses them. Don't build it unless the user brings it back.

## Testing tips
- Integration tests instance real scenes (`add_child_autofree`) and drive input with
  `Input.parse_input_event`. See `tests/integration/test_sideview*.gd` for platformer tests:
  - jump heights
  - wall-jump climbing, written as a per-frame controller: hold toward a wall, jump when
    `is_on_wall_only()`, then switch sides
  - boss steps checked through the `Fight` state's `step` value.
- Side-view tests switch `GameState.set_side_view(true)` and point
  `SaveManager.save_dir` at a test folder. Restore both in `after_each`.
- When a bot or test misbehaves, trace positions per frame before changing game code. Several
  "game bugs" were bot bugs (input timing, route steps), and one bot "success" (the Caverns
  exit) was false until the bot checked that the scene actually changed.
