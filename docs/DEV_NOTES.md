# Dev notes (hand-off between sessions)

This file carries the working context of earlier development sessions: what was built and in
what order, why things are the way they are, balance numbers measured with the bots, known
weak spots, and ideas not yet done. Update it when you finish a feature (alongside
`ROADMAP.md`). `CLAUDE.md` has the rules, commands and gotchas.

## How the user works
- They describe features in a sentence or two ("add a crafting bench") and expect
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
9. **Side-view prototype** (a platformer mode with the same RPG systems), then
10. **wall jump, the Matron's Den and the Brood Matron.** Both removed on 2026-12-21 (user decision); restore from commits 187839a and 730f5df if wanted.
11. **Crafting bench** (2026-12-21): Tovin's Forge at the Haven anvil, a Smithing skill,
    Spider Silk and Shade Essence. Hardcore was taken off the roadmap the same day.
12. **Original art pass** (2026-12-21, user asked for "a new art style… like Vagante,
    Terraria, Shining Soul"): the Kenney atlas was replaced by a generated one.
13. **Art v2** (2026-12-21, user asked for "more smoother art with scenery that blends well,
    doors with animations"; picked all of: softer shading, blended transitions, animated
    scenery, bigger heroes with walk frames).
14. **Cave lighting** (2026-12-21): dark dungeons lit by torches, a lantern, wisps.
    The user also spotted that the player could walk into the town wall at the banners and
    seemed to stand inside gate doors: the banner tile was never solid (since art v1), and
    the door sprite tied with the player in the y-sort. Both fixed, with hub tests.
    Then light occluders on the rock (user request): a full-tile occluder on rock, a
    top-half one on the "cliff rock" above floors, so cliff faces stay lit. Occluder
    interiors are in shadow in Godot 2D, which is why the cliff row needs the half shape.
    Then a much darker boss arena (user request), with a violet glow on the Warden.
15. **Character art v3** (2026-12-21): user asked for characters "more like Archvale mixed
    with Zelda Echoes of Wisdom, not too pixel art". Chose (via question) hi-res sprites:
    shape-built puppets at 2× detail. Mid-pass the user added: characters should be
    customizable and change look only through equipment, and the game should become an
    open world with instanced dungeons/raids on fixed maps (WoW style). Both are next.
16. **Paperdoll + character creator** (2026-12-21): user choices (via questions): slots head,
    shoulders, chest, cloak, legs, feet; creator options skin, hair style, hair color, eyes,
    face; class starter outfits; build this before the open world. The player's sprite is
    rendered at runtime by `PuppetRenderer.texture_for(appearance, looks)` (cache of 32
    sheets, ~a frame to draw) and redrawn only when `Character.looks()` changes. Icons
    are drawn by masking the look's own pixels on a default body (so hoods keep their face
    hole); cloaks/scarves set `icon_alone`. Armor stats are tiny on purpose (looks first);
    armor recipes sort after your own weapons at the forge.
17. **Open world, phase 1** (2026-12-21): plan in `docs/OPEN_WORLD.md` (user chose: seamless
    map, Haven + 3–4 zones, instances reset on leave with a raid lockout, respawning camps).
    `build_hub.gd` became `build_world.gd` + `world_layout.gd` + `haven_painter.gd`; the
    whole `overworld.tscn` is written as text like the dungeons (tool scripts can't load
    scripts that use autoloads, e.g. Waystone). Haven kept its coordinates (0,0)–(29,19), so
    NPC positions, tests and the bot's town tour still work. Trees are 2×3 atlas tiles
    (texture_origin puts the foot on the cell); their collision is an invisible trunk tile
    on a Blockers layer, as is water. Camps cost nothing until you're within 360 px.
18. **Smaller pixel heroes** (2026-12-21): user: the characters "feel wrong a bit, they
    should be smaller", back to the Archvale / Vagante idea. Kept the paperdoll (shapes +
    gear looks) but render natively: 20×24 frames at scale 0.42, 3 flat tones, 1 px
    outline, no inner contours, min eye size; pose offsets count in frame pixels. About
    25% smaller on screen than the 2× detail version. Props (trees) keep contours.
19. **Open world, phase 2** (2026-12-21): Whisperwood north of Hearthmeadow (same size,
    96×72 cells). Zones in `world_layout.gd` carry a style (trees, density, clutter,
    decor) and a tint; the rock between two zones is just both zones' noisy edges, and a
    path through it is the pass. EXPLORE objectives are a third `QuestObjective.Kind`,
    progressed by `EventBus.place_reached` (Landmarks on arrival, zones on entry); only
    arrivals after accepting count. The Hollow's mouth is open now (the `reached_hollow`
    flag is still set inside but no gate waits for it). Bot "wood" mode (level 4 at
    Thornwatch, 90 s): warrior 26 kills, mage 20, ranger 20, no deaths, but the bot
    dodges almost perfectly, so the zone is surely harder for people.
20. **Open world, phase 3** (2026-12-21): Mirefen east of the meadow. Zone styles can
    swap terrains (`grass_row`/`water_row`; the builder splits each terrain into one
    layer per row) and scatter pools by noise; dry ground is kept around everything
    placed. Atlas grew to 16×38 (marsh rows 32–37). Fog is a CanvasLayer (layer 1,
    under the banner and HUD) with a shader; it anchors to the camera's view so it
    drifts with the world. The map picture is generated with the world. Fast travel
    only from a found waystone (WoW-style): it reloads the overworld at the other
    waystone's spawn marker. Bot "mire" (level 6 at Mirestead, 90 s): warrior 10 kills,
    ranger 10, rogue 6, mage 5, no deaths; the kill rate is low because the bot walks
    straight lines and the pools make a maze (it sidesteps; people won't have that
    problem). First try had the moss terrain striped and the fog too white/thick
    (0.42 → 0.3, greener), and pools too dense (threshold 0.16 → 0.21).
21. **Open world, phase 4** (2026-12-22): Ashen Ridge + the raid. The Warden at level 9
    alone died in 6–13 s to level 8 bots (level scaling only adds ~60% HP, and the
    boss's bullet/slam damage is fixed in BossData), so raids get `hp_scale` (6×): now
    warrior 43 s and ranger 46 s wins, while mage and rogue each died once and didn't
    finish in 150 s. That's a raid on a first try; revisit after a real playtest.
    Lockout: loot is stripped when a locked boss wakes; the lock is set on the kill
    (after LootDrop has dropped, since it connects to `died` first). Ridge hunts
    (level 8, 90 s): warrior 12 kills / 1 death, rogue 10, mage 6, ranger 3 (it keeps
    range on enemies across lava; a bot limit). Bug found: `TravelGate` sprites at
    z -1 lost the y-sort against the map layers north of y 0, so the Hollow's mouth
    (phase 2) was invisible; outdoor entrances now set `behind = false`.
22. **Open world, phase 5: balance pass** (2026-12-22). The first matrix (6 classes × 4
    zones) said Mirefen was slow and deadly and the rogue was hopeless in the meadow.
    Both were bot bugs: it walked straight at enemies behind Haven's wall, water and
    lava. Fixed in this order, each found by tracing a bad run:
    - **A\* pathing** in hunts (`AStarGrid2D` from every tile with collision); plus an
      "ignore an enemy you haven't hurt in 4 s" rule. Meadow rogue 9 → 39 kills.
    - **Weapons by zone** (`_gear_up`: rarest the class can use, rarity 0/1/2/2).
    - **Dodge at most once per 0.8 s.** The warrior bot dodged 1008 times in 150 s
      (Unstoppable halves the cooldown; every bullet in a spiral triggered it) and never
      attacked.
    - **Reads boss telegraphs** (walks out of the slam circle / charge line); raid
      deaths were mostly 10–11 damage slams a person would have stepped out of.
    - **Raid kit:** 4 extra potions (the bot had only the starting one).
    With an honest bot, zones pace evenly (table in OPEN_WORLD.md) and casters/ranged
    are within ~15% of each other. Melee lagged: warrior 50–80% of the median XP/min,
    rogue 3–5 deaths per 3 min in Mirefen/Ridge. Hit tracing showed melee bots take most
    hits **while walking**, chasing kiters that back off at full speed. Changes: kiting
    enemies retreat at 60% speed (`Chase.RETREAT_FACTOR`), melee swings cut bullets
    (`ProjectilePool.cut`; only 3–13 cuts a run for the bot, a person timing swings
    will get more), warrior attack speed 1.15 / growth +5 HP +2 def / speed 96, rogue
    growth +4 HP +1 def. After: warrior ~85–90% of the median in wood/mire (ridge
    131–207 vs 283: stone sentinels are slow to chew through), rogue at the median with
    0–1 deaths. Raid: 6× HP was too easy for the fixed bot (11/12 won in 31–44 s);
    9× with harder slam/charge/shorter rests went too far (5/12); 8× with the original
    attacks + the potion kit: 12/12 win in 34–70 s, mostly drinking 3–5 potions.
    Raid bot runs are noisy (one death ends the attempt): run each class twice.
23. **Heroes face the right way, tiny legs** (2026-12-22): user: the characters "feel like
    they're backwards" and asked for tiny legs. Cause: in the strike frame the front arm
    pointed forward at shoulder height, hidden behind the body, while the back arm swung
    back and was the biggest skin shape: every hit read as hitting behind. And the
    top-left light shaded the front of the face and lit the back of the head. Not mirrored
    (that would turn the face away instead); fixed the poses (front arm thrusts forward
    and down, back arm tucked), lit heroes from their front, and cut the legs to stubs
    (`PuppetRenderer.chibi`). Tests: legs shorter with feet in place, strike reaches
    forward.
24. **Walking still looked backwards; the sealed Heart door** (2026-12-22): the face
    looked right but the body was turned left: the right arm was drawn over the body (a
    near-side arm) and the right eye was the wider "near" one. Now the right (weapon)
    arm is the far one behind the body, the left eye is the wider one, and both eyes
    sit on the right half of the head. Also the Hollow's old Heart door was never
    locked (its `unlock_room` pointed at a missing node): it showed "Open", opened,
    and did nothing. A `TravelGate` with no target is now always sealed and says the
    raid is through the Obsidian Gate; the raid and its quest are named "The Warden's
    Heart" everywhere (no more "Heart of the Hollow").
25. **Open world phase 6: gathering and Alchemy** (2026-12-22): the user picked it as
    phase 6 (the plan ended at 5; other candidates were day/night and faster travel).
    Herb patches and ore veins (`GatherNode` / `GatherData`), one herb per zone gated by
    Gathering 1/3/5/7, Wren the Herbalist + cauldron in Haven, Alchemy, two stronger
    potions, a CRAFT quest goal (`QuestLog.record_craft`), Q drinks the best-fitting
    potion (`Inventory.best_heal_slot`). `RecipeData.skill` replaced the old
    `RecipeData.SKILL` constant, so one `CraftScreen` serves both stations.
26. **Open world phase 7: day and night** (2026-12-22): the user picked it from four
    candidates (day/night, a "living world" with patrols and a minimap, class skills on
    1–3, Alchemy depth). The existing `WorldClock` (20-minute days) now drives the outdoor
    light (`DayNight`), the lantern and torches, camps (+1 level at night, 8 night-only
    wisp/shade camps listed last in CAMPS), moonpetals (night-only herb) and a HUD clock.
    While placing things, the build learned to warn about camps on rock: the meadow's
    cave-spider camp at (30, 44) had sat on top of the south cliff since phase 1 (its
    spiders spawned in the rock); it moved to (30, 40).
27. **Open world phase 8: a living world** (2026-12-22): picked from four candidates
    (living world, class skills, Alchemy depth, faster travel). Level tags on enemies,
    6 road patrols (`Camp.route`), a corner minimap, and rest spots at the four
    campfires (Haven got one by its south benches). Recording note: several `xvfb-run -a`
    recordings started at the same moment can share a display and kill each other ("X
    connection broken"); record one at a time or give each its own `-n`.
28. **Phase 9: class skills** (2026-12-22): picked from four candidates (class skills,
    map fog + world polish, talent branches, audio). Three active skills per class on
    keys 1–3 (`SkillData`, `ClassSkills`, `SkillDash` state), unlocking at levels 1/3/5,
    a HUD skill bar beside the Echo, a Skills page in the talent screen (key 1 flips it),
    18 icons. The bots cast skills when they fit (`noskills` turns that off). Skills
    are kinds, not code per skill, so new ones are data in `skill_content.gd`.
29. **Character art v4: three views** (2026-12-23): user: smoother little models close to
    Archvale's feel, and "walking forward the model looks like is with its back to the
    front". The two earlier fixes (23, 24) tuned a single 3/4 drawing, but that drawing was
    used for all directions: walking up showed the face, walking down showed a side. Now
    there are front, back and side views, tested by where the eyes are. The shapes also
    broke up at 18 px (squashed eyes), so heroes are hand-drawn pixel pieces now
    (`assets/_source/heroes/`, `HeroPieces`, `HeroSheet`, `HeroMotion`); 25 frames per view
    instead of 8. `PuppetParts`/`PuppetRenderer` stay for the armor icons.

- **Scenery redraw** (2026-12-23): user: the trees "look like made by a child", props and
  scenery mix "in a junk way", the dungeon entrance overlaps the background; wanted pixel art
  mixed with cartoon in the spirit of Archvale and Shining Soul II. New scenery sheet and
  generator, quieter ground, two-tile cliffs, and placement rules in `scenery_planner.gd`.
  The old cave picture was 32 px tall on an 8 px cliff, so it could only ever overlap: now
  faces are 32 px and the builder raises a hill where an entrance has none (the raid gate used
  to stand in an open field). Grass runs up to the water, which removed the brown rings around
  every pool. Bots (60 s, wood/mire/ridge; 110 s hub): no deaths, the hub bot still reaches
  the Burrows.
- **Talent wheel, first part** (2026-12-23, user request: "a massive circular talent tree"):
  one wheel for all six classes replaces the branches (the user picked shared over one wheel
  per class). Built: 408 small talents, 60 class talents, and the Might and Arcane major
  talents and capstones. The other four wedges show their major talents and capstones as "Not
  made yet" until the user has played this part. Two skill bugs went with it: bursts shared
  one emitter, so a second cast cut off the first one's waves, and leaving a dodge ended Smoke
  Veil's protection. Version 1 saves get all their points back.

- **New UI, part 1: the HUD** (2026-12-23): user picked a "wooden bar and book" UI, then "two
  lanterns" for life and mana, because orbs were "too close to path of exile". Life is a hearth
  flame and mana a spirit flame, one at each end of a plank with skills 1–3, the Echo (R) and
  the potion (Q). The minimap is round in the top right with the clock on a sign, quests are
  under it, the boss plaque is at the top. Dropped from the screen: the bag strip (a "Bag full"
  sign replaces it), gold (now on the bag screen), the class name, and the key line (shown only
  at level 1). The bar and the plaque fade while the hero is behind them.
  A blackletter title font was tried and dropped: "Warden" read as "Marden".
- **New UI, part 2: the book** (2026-12-24): every menu is an open paper book in a leather
  cover. Bag (I), talents (T), skills (P), quests (L, new) and map (M) are pages with tabs;
  a page's key opens it, turns to it, or closes it, and PageUp/PageDown (LB/RB) turn pages.
  Shop, stash and crafting use the same paper without tabs. The wheel keeps the whole screen
  in a wooden frame: a page is too small for 528 spots. The bag says what changes against
  the gear you wear. The HUD hides while a menu or dialogue is open. Tiny5 is the project's
  default font, so world text (level tags, damage, names) uses it too. Later that day the last
  strays joined `PixelText`: quest marks were drawn at size 9, names had no outline, and
  damage numbers slid between pixels (`FloatingText` now moves in whole pixels).
- **Our own fonts** (2026-12-24): user: "can you draw an original font?" Lantern and Lantern
  Sign replaced the free Tiny5 and Jersey 10. Digits stay 5 px tall, one less than capitals,
  because the HUD slots and cast bars were laid out for that. Small text runs about 6% wider
  than before; the longest talent, item and quest texts were measured and still fit.
30. **Bigger loot pool** (2026-12-24): user: "we need to make this loot pool bigger… 1 or 2
    legendary weapons and armors for each class". 42 pieces became 139: 38 weapons, 3
    shields and 56 armor pieces added. "Armor for each class" was read as class-themed: any
    class can still wear any armor, but a legendary drop leans to the class it is made for.
    Legendary powers reuse the talents' specials, so a new one needs no code if a talent
    already does it. A drop picks its rarity first, then weapon or armor half and half, so
    adding items never changes how rare rarities are. Class bias now swaps weapon for weapon
    and armor for armor. Fixed on the way: "of Ruin" affixes always rolled 0 crit damage.
31. **Gear sets** (2026-12-24): user: "Same thing with the legendaries items, they should have
    tier set bonuses." Each class's legendaries are one set of three slots (either legendary
    weapon counts), so bonuses come at 2 and 3 pieces. The first is survival, because
    legendaries hit harder than epics but weren't tougher (speed for the warrior, who was).
    The bag shows the chosen piece's set in place of the skill levels, the stash under its
    grid: the item text was already as long as the page.
32. **The Hollow, reworked** (2026-12-24): user: "an instanced environment, villages, monsters
    camps, spawns, multiple bosses in diferents areas… A nom linear progress", and per boss "a
    fixed loot table, that only drop 1 of the items per run". The four locked rooms became a
    128×104 map (see GDD, Dungeons). The Burrows and the raid are unchanged. Reading chosen: a
    run lasts until you reset it or beat the last boss, with no daily lockout, so it can be
    farmed; boss HP gives a quarter of the usual skill XP (`EnemyData.skill_xp_scale`), or one
    clear would have given 53k (skill level 44).
33. **The Burrows and the raid, reworked** (2026-12-24): user: "do the same rework for the rest".
    Both use the Hollow's builder, which is now driven only by the layout file. Readings chosen:
    the raid keeps its once-per-in-game-day rule, but for the whole run instead of the Warden's
    loot; the Burrows have three bosses and lighter four-piece sets, since people outgrow them
    in a few levels. The locked-room dungeons and their bot modes (`boss`, `burrows` in
    `autoplay.gd`) were removed. Each boss's list shows on the map page (M); long lists hide
    other classes' items.
34. **Enemies redrawn** (2026-12-24): user: "rework the enemies", after the heroes got three
    views. All 16 regular enemies have front, back and side views and walk, wind-up, strike,
    cast and hurt frames; the 11 bosses keep their drawings but now breathe, step, wind up,
    strike and cast. The poses are the heroes' (`HeroMotion`), so everyone shares one rhythm.
    States only emit `Enemy.acted(action, seconds)`; `EnemyAnimator` does the rest. The idle
    bob and the swell before a shot are gone (the drawings do that). The Cinder Maw was drawn
    facing left and so moved backwards; `DRAWN_LEFT` mirrors it. Fights are unchanged.
35. **Roles, casts, nameplates, interrupts** (2026-12-24): user: every enemy is "a melee, a caster,
    a ranged enemie" or a mix, with "nameplates anove their heads", a health bar color that
    shows casters, and an interrupt for each class. Rule: CASTER means "has a spell you can
    interrupt", so a violet plate always promises something to break. Casts don't flinch; only
    an interrupt or death stops them, and the spells are then locked for 3-6 s. An interrupt is
    only spent when there is a cast to break. Bosses stagger for 1.2 s, nests start over. Cast
    bar: gold = your interrupt is ready, rust = on cooldown, grey with a shield = can't be
    interrupted. The left stick click was Talents; on a gamepad, turn there from the bag.
36. **Interrupts with a theme, tougher enemies** (2026-12-24): user: "each class interrupt should have
    their own theme": hunter and summoner need a living pet, the warrior stuns, mage and rogue
    keep normal ones, the druid needs a summoned treant; "make the casted abilities more
    dangerous"; and "2/hitting an enemy of your level isnt supposed to happen". Readings
    chosen: the Ranger is the hunter and always has the hound; the summoner's spirits can't
    be hurt, so a snare spends one; F raises the treant when none is up.
37. **Talent wheel, second part** (2026-12-24, user: "yes start on that"): the other four wedges.
    Readings chosen: "elites" don't exist, so Marked Prey is about bosses; Guardian Shade also
    counts the hound and the treant; "far" is 5 tiles (80 px), written on the talents; the loyal
    shade takes no summoner slot and comes back 10 s after an interrupt spends it. The bullet pool
    ran dry at 200 with the bigger enemy casts, so it is 320 now.

38. **Audio pass** (2026-12-24, user: "yes, start on that", to sound effects, music and
    ambience). How it works and how to add a sound: `docs/AUDIO.md`.
    - Made like the art: generated from text sources in the repo, no samples. The files are
      about 18 MB, most of it music.
    - Nobody has judged it by ear yet: it was made in a cloud session without speakers and
      checked with numbers only (tuning, clashing notes, loudness, clipping).
    - At the starting volumes (7 of 10) the bots measured about -21 LUFS in the woods and
      -17 in the Warden's fight, with peaks under 0 dB.
    - Esc now opens a pause page (volumes and keys); nothing used it in the world before.

39. **Bosses redrawn** (2026-12-24, user: "you can rework the bosses as well"): all 11 have front,
    back and side views and their own frames for walk, wind-up, slam, charge, shot, cast, roar
    and hit. They are small solid models drawn as pixels (`docs/ART_PIPELINE.md`), because
    hand-drawing 111 matching frames per boss would drift between views. `boss_fight.gd` only
    emits more `acted` names (`rear`, `charge`, `release`, `roar`) and faces the target when it
    winds up; damage and timing are unchanged. Weak spot: left is the side view mirrored, so
    its light flips.
    - Fixed right after: a boss stands in its own glow and next to the lantern, and lights add
      up (about 1.8 times its colors), so pale ones turned white. `HitFeedback.light_share`
      (set per boss scene) lowers what it takes. The Overburden and the Hollow Warden turn a
      little toward the viewer from the side (`BossCanvas.turn`), so both arms show.

40. **Bows, arrows, wands; magic against things** (2026-12-24), user: "hunters, warriors, and rogues
    should have a bow/crossbow", with arrows "you have to buy or craft", casters "a wand", and
    "rework the magic projectiles versus the physical one".
    - Chosen, not asked for: ranged weapons get their own slot (nobody gives up a sword or staff);
      out of arrows the ranger fights with the spear and the melee classes just can't shoot; the
      charged spells come from the staff, so a caster without a wand still has them.
    - Wands used to be main weapons. Old saves: worn gear moves to its item's own slot, and a save
      without `nocked` gets the class's starting ranged weapon and arrows once.
    - A ranged weapon's damage (`shot_damage`) counts for shots only, or two weapons would add up.
    - Enemy bullets have a red rim, since a hero's and an enemy's magic can share a color.

41. **Bow drops from dungeon bosses** (2026-12-24, user: "go for the fixes"): each dungeon has a bow
    and a crossbow of its own (`RANGED` in `<id>_items.gd`), one item per boss, themed to it. They
    went to bosses that had little for the ranger, warrior and rogue. The Warden's list also got
    the five legendary ranged weapons. An archer's chance of a ranged weapon is 17-33% per listed
    boss, 12% from the Warden (6 of 11 bosses); a legendary from him is 7-10% (was 7-8%).
    His list was already too long for the map page; long lists now have one line per item.

42. **The Amberlands** (2026-12-24), user: "we to expand, more zones, more dungeons, more continents,
    more enemies, many more". The plan is four lands up to level 30 (`OPEN_WORLD.md`, "Lands");
    this is the first new one, without its dungeons.
    - Two maps with a ship between, not one bigger map: each stays quick to load and build.
    - Gear got tiers. Without them a level 12 drop could be a level 3 sword, and the desert's gear
      would have leaked into the Hollow's drops.
    - The first bot runs were too easy: heroes interrupted every lunge by hitting first. Heavy
      enemies are now `steady` (hits don't stop a started attack, a stun does), live 8–12 hits
      (colossus 18) and strike faster.
43. **The Sunken Cistern and the Hourglass Tombs** (2026-12-24), user, about the plan: "liked the plan
    for now, can you start on it?". Built like the Hollow: a village, camps, lieutenants in any order,
    a last boss behind a gate. Names and themes are Claude's.
    - Each dungeon has its own stone, floors, props and bullets (`THEME` in the layout), so they
      don't read as recolored caves.
    - Tier 2 got its first sets and legendaries. The six legendary weapons drop only from the King of
      Hours (weight 1 against 6) and count as pieces of the six old class sets, so level 9 sets
      stay worth finishing. Legendary armor and ranged weapons wait for the raid.
    - A dungeon's `EXIT` must also be in its land's `SPAWNS`, or you come out at the harbor; it was
      forgotten once, and `test_dungeon_doors_lead_in_and_back_out` now checks it.
    - The bot used to shake in place for minutes when two goals took turns: every new path sent it back
      to the middle of its own cell. Fixed in `_steer`.

44. **Mining and Blacksmithing** (2026-12-24), user: "gathering other than herbalism, mining (ore
    veins) inside dungeons or in the open world", then "add blacksmithing, skinning, leatherworking
    to the plan" and "start on mining and blacksmithing". First of five planned updates (ROADMAP).
    - Gathering split in two. The old skill keeps its saved id (`gathering`) and shows as Herbalism;
      Mining starts at its level in old saves (save version 3). Smithing only changed its name.
    - Veins take about 1.5 s of holding E and a hit stops you; herbs stay instant. Working is the
      risk that makes a vein in a dungeon camp a choice.
    - Bars stand between ore and gear, so every forge recipe that took ore was changed. A bar is two
      ore, and recipes ask for about half as many bars as they asked for ore.
    - Materials left the bag for a pouch that never fills: four new ores, bars and gems would have
      taken the whole backpack.
    - Improving is small on purpose (4% a step, three steps): it keeps a liked piece useful for a
      level or two and never beats the next rarity. Plain pieces without numbers can't be improved.
45. **Level 50 and Midwater** (2026-12-24), user: "the player has to have multiple choices of leveling
    zones of same levels [...] and a harbor to connect these islands or continents", then "yes, go
    ahead with this" to the plan in `OPEN_WORLD.md` ("Lands").
    - The XP curve did not change, only its end: level 30 takes 38,000 XP in all, 50 takes 147,000.
      Today's enemies stop at 15, so nobody gets near 50 before the later lands exist.
    - `EnemyRoles.hero_hit` guesses 6% more damage a level past 15. Measure it with each land's gear.
    - All ships meet in one city, plus a few direct ones between neighbors, so a dozen lands need
      no web of routes and the next land only adds itself to `Lands.ALL`.
46. **Skinning and Leatherworking** (2026-12-24), user: "add blacksmithing, skinning, leatherworking to
    the plan", then "merge both, and start the next point". Second of the five planned updates.
    - Beasts leave a body for a minute (a boss ten). Skinning is the vein's work: hold E, a hit stops you.
      The body is a `GatherNode`, so the prompt, the bar, the XP and the tool rules came for free.
    - Whisperwood and Ashen Ridge had no beasts, so they got the duskfang and the ashscale.
    - Leatherworking starts at the old Smithing XP in old saves (save version 4): bags, leather and robes
      moved from the forges to the workbenches, and nobody should lose a recipe they had.
    - Leather leans to attack, crits and speed where metal leans to defense; Lurkerskin is the one
      for staying alive. A patch is flat defense, once per piece, so it helps old and cheap gear most.
    - The quiver sends arrows to the materials pouch. It is a tool, not a seventh armor slot.
47. **The Skerrows** (2026-12-24), user: "merge both, and start the next point". The second land a hero
    can start in (levels 1–12), four islands joined by plank bridges on one map.
    - The creator got a Home row (`Lands.HOMES`); everything else follows from `Character.land`. Both
      homes have work, a shop, a forge, a cauldron and a workbench for a level 1 hero. Burrhorns
      and galehounds have hides; Inga's workbench turns the fleece into the saltwool set and bags.
    - Its levels overlap the Hearthlands and the first Amberlands zones on purpose, so gear is tier 1
      with the same numbers: a second road, not a better one.
    - The enemies differ by how they fight, not by their numbers: hops, dives, long charges, nets, a
      healer, a hook, rings, packs, a storm caller and a slow elite.
    - `land_content.gd` holds the helpers every later land's content needs. `MORE_COASTS` in a layout
      makes more islands; an island cut by region hearts needs extra hearts at its far corners, or
      patches of a neighbor's ground show up.
48. **Fishing** (2026-12-24), user: "yes, merge it and continue with the work". Third of the five
    planned updates.
    - E at a ripple casts, E when the float dips hooks. A big one fights: hold E to pull, let go when
      the line strains. It is a player state (`Fish`), so walking off or a hit ends it like any other.
    - A ripple is a `GatherNode` that moves after 3–5 catches: you follow the water, not a timer.
    - The builders find the spots: a layout only says which fish, which water and in which box.
    - While you fish no prompt shows. The first clip had a second ripple's prompt over the line's bars.
    - Ripples of different fish in one pond keep apart too, or you'd cast at the wrong one.
49. **More fish and Cooking** (2026-12-25), user: "yes, merge it, add more fish and start cooking".
    Fourth of the five planned updates.
    - 15 more fish share the ripples that are there (`ALSO`), so no map changed: rare ones that always
      fight, some that only bite at night or once your Fishing is high enough.
    - The plan said 14 dishes; there are 30, so that every fish and every food has a use.
    - Quests come from Old Tarn, Shepherd Ylva and Harbormaster Ilse, not Bram the Cook as planned: he is a
      trader, and a trader's talk opens the shop, so he can't hand out quests.
    - Dish bonuses were shares at first; +5% of a new hero's 4 attack is nothing, so they are flat now.
    - The pot stands right of the fire at every `RestSpot`, so camps will get it for free.
50. **The Drowned Belfry and the Gullet** (2026-12-25), user: "yes, merge it and continue with the
    work". The Skerrows' two dungeons, levels 8–9 (tier 1) and 11–12 (tier 2).
    - The Belfry is a bell tower that slid into the sea, so you go down through it: Old Clapperclaw and
      the Drowned Organist, then the Thirteenth Bell. The Gullet is the sea cave that eats ships, from
      the inside: the Long Moray, the Maiden Prow and the Ninth Mate, two of them for Old Hunger.
    - Each boss asks one thing of you: bait the crab into a wall, stop the organist's casts, watch for
      falling bells; the eel comes again from where it stopped, the maiden's song slows, the mate
      brings hands and powder, and Old Hunger does all of it with bile on the floor.
    - The Belfry overlaps the raid's levels on purpose: a Skerrows hero needs epic tier 1 gear without
      crossing to the Hearthlands. Its bosses pay a bit less and there is no daily lockout.
    - A dungeon can have a liquid of its own (`LIQUID`: water, lava, bile); the ones in `POOL_LIGHTS`
      glow. `dungeon_content.gd` rows take a gear tier now, so a dungeon of any land can use them.
51. **Camps** (2026-12-25), user: "merge it and start on camps". Last of the five planned updates.
    - The first ground rules allowed a tent on 1 in 1000 spots of Whisperwood. Smaller ground, shorter
      distances, crowns that may lean over the edge and bushes that get cleared away (they are back when
      the camp is gone) brought that to 3–6 tiles from most places for a tent, 4–11 for a full camp.
    - Firewood lies beside stumps, logs and a third of the dead trees that are there already, found when
      a land loads (0.2 s), so no map changed. A pile must have 400 open tiles around it: the walking
      tests found two in closed-off gaps.
    - The rest limit holds at every fire, not only your own: resting twice in a row used to regrow all
      veins and renew the raid at once.
    - Quests: Ansel (tent), Bogwarden Hale (full camp), Shepherd Ylva (tent, in the Skerrows).
52. **The Greenmaw** (2026-12-25), user: "yes, merge it too" and "stay with green mae for naow". The
    third road through the middle levels (4–16): a jungle that grew over a drowned city.
    - It crosses from tier 1 to tier 2 gear, so a hero can go from level 4 to 16 without leaving. The
      river marks the border: everything north of it is level 10 or more.
    - Each region is one idea for the eyes and the hands: ferns with things that charge out of them,
      flowers taller than the hero with slow traps and moths that cast, fog with drums that call, and
      storm ground where the fights are about not standing still.
    - Two new bullet looks, `dart` and `spark` (`ProjectileLooks`).
    - The bot's hunts, levels and scenes moved to `tools/autoplay_hunts.gd`; a new region is a row there.
    - A new ground layer must be listed in `CampGround.COVERS`, or no tent fits on it.
    - A taller atlas needs `--import` between build_art and build_test_room; without it the tileset
      stops at "tile is outside the texture".
53. **House plots** (2026-12-25), user: "merge it and start on house plota". Farming spots come after it.
    - One house, not one per land: it moves for 100 gold (500 since history 104) with everything in it, so a hero never leaves rooms behind
      when they outgrow a land. Plots stay yours.
    - The inside is one scene built from the rooms you own. New rooms may put a door where furniture
      stood; that goes back into storage.
    - Things built before a quest asks for them count (`HomePlot._tell_quests`).
    - Boss kills hang in the trophy hall; old saves get theirs from the dungeon runs they still remember.
    - Each plot needed a clear 12×9 and a path, so two night camps and a signpost moved, and trees of all lands
      shifted a little with the rebuild.
    - Quests: Elder Maribel (plot and cabin, then a room), Reeve Osk (the same in the Skerrows).
54. **Farming** (2026-12-25), user: "yes, merge both and start on farming".
    - Beds belong to a plot, not to the house, so land in several places is worth owning: herbs grow only in the
      land they come from, vegetables give one more in lands they like. Midwater takes everything, its niche.
    - Nothing withers and nothing must be watered: a break of a week in play costs nothing.
    - Growth is worked out from the world clock when you look, so it runs while you are in a dungeon, at sea or asleep.
    - Wheat gives flour and peppers give spices, the items the shops already sold.
    - The soil is sorted by its far edge: at z -1 the grass layers covered beds north of y 0.
    - Quests: Elder Maribel (a bed and potatoes), Wren (a herb of your own), Reeve Osk (turnips, against Ylva's hotpot),
      Mother Quill (melons).

55. **The Honeyed Door and the Rootvault** (2026-12-25), the Greenmaw's two dungeons, levels 9–10 and
    15–16, both tier 2.
    - The Honeyed Door is a buried palace whose household turned to wax and bees: the village of Waxwick,
      the Waxwright and Sugarpaw (either opens the gate), then the Humming Queen. It hands out the first
      tier 2 sets, a little weaker than the Sunken Cistern's.
    - The Rootvault is where the drowned city kept its storms: the village of Earthing, the Lockkeeper,
      Mother Static and Ashlar the Twice-Struck (any two open the vault door), then the Taproot.
    - Two glowing liquids, honey and sap, and one new bullet look, `honey`.
    - `build_content.gd` sits at the 1000 line limit: dungeon contents are listed in `tools/content/dungeon_list.gd`, the
      lands' weapons `LAND_ITEMS`. Move something out before adding more.
    - `test_every_quest_giver_lives_somewhere` kept all scenes' text in every assert and ran out of
      memory with the new maps; it collects the names first now.

56. **The Kiln** (2026-12-26), the Amberlands' raid, levels 15–16, tier 2, one run per in-game day.
    - Someone is firing a second sun under Redstep Mesa. The village of Shardrest hides those who ran from
      the ovens; Old Bellows, Sister Vitrine and the Twelfth Attempt come in any order, any two open the
      firing chamber, and there waits the Caught Noon, with four phases.
    - Loot: three epic sets (Kilnforged, Cinderglass, Noonglaze), eleven epic weapons, and the legendaries
      the Amberlands lacked: a ranged weapon and two armor pieces per class. The armor joins the class's
      legendary set. In a boss's list a legendary armor piece weighs less than an epic one.
    - Contents of dungeons are listed in `tools/content/dungeon_list.gd` now; `build_content.gd` was full.

57. **The Russet Marches** (2026-12-26), user: "yes, merge it, and start next land after". Levels 13–25:
    it is always autumn, and two armies hold a line for a king nobody has seen in ninety years.
    - A choice of roads: Bannerfield (packs of soldiers whose bannermen mend them) or Crowgate (things that
      stand still or fly), then the Broken Crown for both.
    - The first land past tier 2, so everything that knew two tiers learned a third: drops (`gear_marches`,
      `potions_marches`), improving (wolfram and kingsilver bars), rerolling (jacinth), patches, mining,
      tools, rods. A fourth tier needs a row in the same places: `weapon_content.gd` `_build_tier`,
      `land_content.gd`, `GearWork`, `GearPatch`, `PatchBench.LANDS`, `dungeon_content.gd` `TIER_LOOT`.
    - `HERO_HIT` (`enemy_roles.gd`) is filled in to level 24 from the gear itself. A weapon's main stat had
      to go up more than planned (14/18/23): with 12/15/19 a level 19 hero in new rare gear hit no harder
      than a level 15 one in crafted palmcat leather.
    - Four new bullet looks: `apple`, `feather`, `crow`, `regalia`.
58. **The Muster Barrow and the Crownless Hall** (2026-12-26), the Russet Marches' two dungeons, levels 18–19
    and 24–25, tier 3.
    - The Barrow holds the dead of both armies, who muster again every night: the village of Evenstead,
      Sergeant Tally and Both Sides (either one opens the big door), then the Unburied War.
    - The Hall answers the Marches' riddle, "nobody may sit in the chair": Nobody did. The village of
      Belowstairs is the staff; Master Sippet, the Herald and the Family Portrait (any two open the great
      doors), then Nobody the First.
    - The first dungeon that was built, not dug: regions can be straight rooms (`"room"`), with a carpet
      (`rug`). The Hall's lairs get a carpet by themselves.
    - Its entrance is the castle's own door: an `ENTRANCES` row with `"house"` raises no hill.
    - `enemy_roles.gd` was full: spells and boss casts are in `enemy_spells.gd` now.
    - A new boss or enemy row makes the sheets taller: `vframes` in every enemy and boss scene must follow
      (`test_every_scene_uses_its_rows`), or bosses show another one's picture.
    - Two new bullet looks: `plate`, `wine`.
59. **The Rimelands** (2026-12-26), user: "merge it, and what are the next steps?". Levels 14–25: Winter came to
    visit forty years ago, was given the good chair, and nobody dares ask it to leave.
    - A second choice for the Marches' levels, so it shares their tier, metals, tools and drop table
      (`gear_marches` now holds both lands' gear). No new tier work was needed.
    - It is lit by snow: the base snow is a pale blue, not white, so white shots, hats and roofs still show.
      The owls were white at first and vanished on the Stair.
    - `ZoneSnow` is the fog's twin: a shader with three layers of flakes in world pixels, harder the higher
      you climb.
    - The sea chart was rearranged: Midwater moved down to make room for a land in the north.
    - Five new bullet looks: `snowball`, `icicle`, `lamplight`, `bellwave`, `aurora`; harpooners throw `harpoon`.
60. **The Breathing Hole and the Long Winter** (2026-12-27), the Rimelands' dungeon and raid, levels 20–21 and
    25–26, tier 3. User: "merge it", to "shall I start on the dungeon and the Long Winter raid?".
    - The Breathing Hole goes down under the frozen lake: the village of Airpocket lives on the air that comes and
      goes. The Skipper Below and the One That Got Away (either one breaks the ice plug), then the Slow Breather.
    - The Long Winter is the house where Winter was given the good chair. The family still lives in the warm kitchen;
      Heel, the Kind Host (their father) and Quarter to Spring (any two open the parlor), then Winter, the Guest.
      One run per in-game day, like the other raids.
    - The first tier 3 legendaries: 24 pieces, two weapons and two armor pieces per class, added to the class sets.
    - The dungeon bot no longer starts in loot of bosses that come later (`_barred`). It did before, so the
      older balance numbers of the Barrow and the Hall are too kind.
    - Pools stay off carpets: a lake hole in a rug looked like a mistake. New liquid: `lake`.
    - Three new bullet looks: `bubble`, `hook`, `teacup`.
61. **The Undertide** (2026-12-27), user: "merge it", to "shall I start on the Undertide?". Levels 16–29: the sea
    went up one morning and never came down, and people moved in under it. Something under the Grate answers.
    - The first land over two tiers: the Coral Steps and the Pearlfields drop tier 3 (27 new pieces), Wreckwall's
      deep end and the Trench tier 4 (79 pieces, `gear_tide`, `potions_tide`, metals tideiron and nadir).
      Tier 4 has no legendaries yet: they belong to the Duskmere's raid.
    - `ZoneSea` is the third of the sky shaders beside fog and snow: nets of light and bubbles, fainter with depth
      and at night. The deep has its own light (glowkelp, lantern jellies).
    - Camps are placed by a script that asks `RegionField` which region a cell is in. Guessing by the nearest
      heart put six camps on the wrong side of a border.
    - `HERO_HIT` goes to level 29 now, from the gear. It came out within 2% of the planned 6% a level.
    - Bots, 240 s, one run per class and region: 3 deaths in 24 runs (all the mage, in the first two
      regions), XP per minute 990–1950 (Coral), 1100–1710 (Pearl), 1320–2390 (Wreck), 990–1920 (Trench).
    - The Undertide sits close to the edge of the sea chart. Five more lands need smaller pictures or pages.
62. **The Unsinkable and the Drain** (2026-12-27), the Undertide's two dungeons, levels 25–26 and 28–29, tier 4.
    User: "merge it", to "shall I merge it and start on its two dungeons?".
    - The Unsinkable is the liner in Wreckwall, and nobody aboard admits she sank. The village is Steerage. Old
      Clinker and Madame Encore (either one opens the bridge), then the Captain Who Stayed.
    - The Drain is what the sea ran away from, under the Grate in the Trench. The village of Overflow is a plumbers'
      camp. The Stopper, Mother Limescale and the Tangle (any two open the last door), then the Long Thirst.
    - 45 pieces: sets Boilerplate and Encore; Stopcock, Pipecrawler and Clearwater. No legendaries: those belong to
      the Duskmere's raid.
    - Boss pictures are one file per boss now. The shared sheet was about to pass the largest texture a graphics card
      takes (16384 px), and one boss can be redrawn without touching the others.
    - Pools stay off carpets here too; the first map had them in the ballrooms.
    - Three camps moved: they stood on the doorsteps of the two entrances, which had been empty hillside before.
63. **The world map zooms out** (2026-12-27), user: "the world map needs to be able to zoom out to see all the
    continents". Z (pad Y) or the mouse wheel flips the M page between the land you're in and every land on the
    sea chart, the same drawing as the ship's chart (`ChartArt`), with a blinking dot where you are and each
    land's levels colored against yours. The Undertide stuck 3 px out of the chart's right edge; it moved left.
64. **A readable Lantern** (2026-12-27), user: "we need to improve the font, is unreadable". The small font's
    lowercase was 3 px wide and 4 tall, so a, e, o and s ran together. It is drawn again on a classic 5×7 grid:
    capitals 7 px, lowercase 5 px tall and 4 wide (m, v, w, x 5) with real ascenders and descenders, digits 6
    px tall and 4 wide, a 3 px space. Lines grew from 9 to 10 px. What moved because of it:
    - The bag's skill rows show progress as a fill behind the row: the bar under the words cut the g's.
    - Small buttons grow to fit their word (`UiTheme.small_button`); the forge's tabs are "Bars" and "Bags" now.
    - Key lines narrow their gaps when they are wider than the page (`MenuScreen.fit_hint`); a test checks
      every fixed key line. The shop says "Enter: trade one".
    - Chart names drop "The" and are drawn after every land picture.
    Not checked by eye yet: the character creator, long talent tooltips, the dungeon map, home screens.
65. **Epics and legendaries are rare** (2026-12-27), user: "dim the loot chance of legendary/epic items, ive
    dropped 3 already in 30min playtime, it should be bellow 1%". A kill dropped one 2–3% of the time (elites
    about 5%). The gear tables now give epic and legendary together about 2.5% of gear drops (`GEAR_TABLES`,
    `TIER_TABLE` in weapon_content.gd, one table for every later tier): a regular kill 0.3–0.45%, an elite at
    most 0.83%, a legendary about 1 kill in 2,000. Bosses keep their fixed lists.
66. **The Duskmere** (2026-12-27), user: "push it and continue with the Duskmere". Levels 22–32: the sun went
    down one evening and did not come back, and the people who stayed live by lamplight. Lampwick (shop, stash,
    forge, cauldron, workbench), the Lanternless Shore, the Mothwood, the Shatterfields, the Quiet.
    - Darkness by region: `ZoneData.dusk` is mixed like the fog and takes that share of the daylight away in
      `DayNight` (noon in the Quiet is midnight; the Shore is a little lighter). `WorldClock.is_night()` still
      follows the hour, so night camps and moonpetals keep their times. Lamps, sun-glass, wickgrass and the
      great lantern carry the light.
    - Thirteen enemies (the sunfall golem the elite), eight with spells or shots; four herbs, a hide, silk, sun
      glass and sunstone; two potions (`potions_dusk` from 28); four fish and four dishes; 16 quests.
    - The layout is written by a script that reads the game's own `RegionField` (exported per cell). Guessing
      regions put camps and herbs on the wrong side of borders again, as in the Undertide.
    - It stops at 32, not 33: level 33 is tier 5.
    - No Duskmere gear yet: drops come from tier 4's table. Its gear, two dungeons and the raid (the Last
      Lantern, with the tier 4 legendaries) are next.
    - Its last herb is the Mutecap: it was first called Hushcap, which overwrote the Greenmaw's herb of that
      name (no test caught it; two lands must not share an id).
    - Weak: the shardling and sunfall golem are recolors (of the chimney crab and the deepwarden); the hush is
      a plain dark shape with eyes. The fog over this dark land is thin on purpose: thicker, it looked blotchy.
    - Bots, 180 s, warrior, mage and ranger: no deaths in 12 runs (maybe too easy; the Undertide had 3 in 24).
      XP per minute: Shore 1910–2810, Mothwood 1980–2990, Shatterfields 2300–3830, the Quiet 2510–4130 (the
      Long Trench, same run: 1310–2260). The bot hung at level 31: it raised skills past their cap of 50.
67. **Skinning says why, dungeons lose "The"** (2026-12-27), user: "take another look in skinning that is not
    showing why i cant skin certain mobs. And Remove the "The" prefix from all dungeons and raids".
    - The reason a body, herb, vein or ripple can't be taken ("Needs Skinning 26 (you: 12)", bag full, only at
      night) now shows in red under the prompt as soon as you stand by it (`Interactable.warning`, filled by
      `GatherNode.why_not` on `focus_changed`). Before, it was a grey float for 0.6 s after pressing.
    - Only beasts leave bodies: birds, bugs, spirits, stone things and people never did. The floetusk (snowmaw
      pelts, Skinning 17) and the White Hound (a boss, Skinning 20) were beasts without one; idolcats are stone.
    - Dungeon and raid titles (gates, plaques, map, lockouts, quest goals) drop "The": Burrows, Kiln, Long Winter.
      Prose still says "the Kiln".
    - The dungeon builder read `layout.THEME` directly; the Burrows, Hollow and Heart have none, so their rebuild
      stopped halfway (lair floors). It uses `theme_id` now.
68. **Bosses fought like a bullet hell** (2026-12-27), user: "dungeon/raid bosses should be way more difficult,
    take a look in Enter the Gungeon boss designs, and try to improve every single boss in the game". Only
    mechanics were borrowed: dense patterns with a readable way through, speeds layered, streams that sweep or
    follow, shots that change in flight, a signature per boss, a last phase that escalates.
    - `BulletPattern` "Flight": `gap_degrees`/`gap_drift_degrees` (a wall's door), `aim_each_wave`,
      `aim_offset_degrees`, `layers`/`layer_speed`, `accel`, `retarget_after` (stop, then turn on you),
      `burst_count` (a ring when its life ends), `sturdy` (swings can't cut it; a dark ring says so).
    - `Boss`/`boss_fight.gd`: the `leap` (a marked spot, a slam and a ring where it lands), chains
      (`combo`: 1/2/3 attacks by phase, 2/3/3 in raids from level 15), strafing while it shoots (`strafe`),
      a last stand (`last_stand_below` 15%: pauses ×0.6), any `extra_patterns` name as a bullet attack.
    - `tools/content/boss_tuning.gd` gives all 57 bosses three named signatures (171 patterns, `sig_*`),
      pauses ×0.72, attack 0.6 × level and `armor_share` 0.5 (new: `DamageInfo.armor_share`).
    - Why the attack: every boss had attack 2 at every level. A tier 4 warrior took under 1% of its life a hit.
      Steeper attack past level 12 made a mage lose 17% a hit in the Drain; a 0.2 armor share 17–25% everywhere.
    - Dungeon bot, all 16 dungeons, one run each, boss fights lost (before → after): warrior 1 → 3, mage
      18 → 118 before the bot learned to leave leap marks, then the worst three fell from 19–30 to 1–7. A hit
      costs the mage 9–13% of its life, the warrior 4–9% (1–2% in tier 4: its armor outgrows everything; that is a
      class balance issue, not a boss one). The bot reports both now (`took N hits, X% of life`).
    - Still to judge by hand: the Gullet for a mage (Ninth Mate, Old Hunger: 25 lost runs), and the Warden's
      Heart, whose mage runs swing from 0 to 35 lost fights with the same seed.
69. **Loot feed, mouse aim** (2026-12-27), user: "i need a loot feed when a loot something, take a peak in world
    of warcraft loot feed addons, and the bow shoot needs to be the mouse direction". From the addons
    (ScrollingLoot, XLoot Monitor, Loot Toasts): icon, name in its rarity's color, a count, the same item adds
    up on its row and starts its time over, gold on one row, fade out. `LootFeed` in the lower left above the
    bar, at most six rows for five seconds (`LootLog`). Sources: pickups, herbs, veins, skinning, fish, garden,
    quest rewards (`EventBus.loot_gained`, `gold_gained`). Not shop buys or the stash.
    - Shots: `Player.mouse_aims` is on once the mouse moves or clicks, off on a gamepad; then every shot
      (C, the ranger's and casters' attack, charged shots) goes to the pointer. Bots never move the mouse.
    - The bag's "Equipped ..." news sat on the skills list: it now takes the key line for three seconds.
70. **Level gap and slower levels** (2026-12-27), user: "a low level player shouldnt be able to finish
    dungeons/raids above its level with ease ... scale down monster XP, players should level the character
    through quest and it should take longer".
    - Before: nothing in a hit knew levels; enemy stats grow with level but a hero five levels under a dungeon
      with good gear walked through it. `LevelGap` now scales every hit by the gap between the source's level
      and the target's: the hero's hits ×0.9 per level the enemy is above (5 → 59%), the enemy's hits on the
      hero ×1.1 per level (5 → 161%), capped at 10. Enemies below are not touched. Minions, companions and
      shots count as the hero (their `source`).
    - Breathing Hole (20–21), warrior, 900 s: at 20 a clear in 287 s, no deaths; at 15, 13 deaths and no clear.
    - XP: grinding gave about a level a minute in the Duskmere (2000–4000 XP a minute, 2585 a level) and all
      quests together were twice the whole curve. Now a level costs 45 × level^1.6 (×3), kills pay 30%
      (bosses in full), quests twice their `reward_xp`. Mothwood grinding: 623 XP a minute, about 13 minutes a
      level; a hero doing most quests of its lands gets about three quarters of its levels from them.
      Saved heroes keep their level; their next one costs more.
    - Then, user: "xp requirements for each level should raise with higher the level you are": × 1.03^(level-1)
      on top, so a step grows from +5% (level 30, before) to +8%. Level 10 costs 2337, 20 9523, 30 24484,
      49 94127; 292k XP to reach 33 (was 148k), 1.29M to 50. Mothwood grinding is now ~28 minutes a level.
    - Weak: the mage bot dies at its own level in the Breathing Hole too (12–21 times in a run, about 20% of its
      life a hit from the Skipper). That is from the boss rework (no. 68), not the gap; it needs a mage look.
71. **The Chrysalis** (2026-12-27), user: "continue with the Duskmere dungeons". The plan: three instances,
    each committed when it lands: the Chrysalis (Mothwood, 26–27), a Shatterfields dungeon (29–30), then the Last
    Lantern raid (32–33) with the tier 4 legendaries.
    - A cocoon under the Mothwood's roots (door at (36, -68), `cave_roots`). The layout is the Breathing Hole's,
      mirrored left to right (W = 126) and renamed by a script; four placements broke in the mirror because the
      walls are not symmetric and were moved by hand. Village Lampblack (Wickmistress Orla Snuff, Tallow's Ends,
      Pip), honey pools.
    - Enemies: silk tender (melee, steady), wick thief (ranged), dust reader (caster, heals), glowgrub, silk
      cocoon (nest). Bosses: Dame Dustwing (a great moth: dust mines, wingbeat sweep, molting bloom), the Candle
      Thief (volley, lit wick lines, a leap), the Unhatched (a cocoon with a sun inside: sunrise wall, hatching
      bloom, first-light sweep).
    - Gear: 19 epic tier 4 pieces (`chrysalis_items.gd`): Lampwarden (plate) and Dustweave (cloth), eight weapons,
      three ranged. Worn looks reuse older pieces recolored (`gear_dusk.txt`).
    - New atlas rows 408–425 (the sheet is now 16×440); the theme `chrysalis` (rows 408–416).
    - Bot, lv27, seed 7: warrior cleared in 298 s, no deaths (Dustwing 78 s, Thief 64 s, Unhatched 83 s; left
      with 37–45% life); mage in 188 s, no deaths (37–42 s a boss, 67–75% life left).
    - Weak: the honey pools are flat bright orange; the layout is a mirror of the Breathing Hole, so a player who
      knows that one will feel it. The cave mouth is the old `cave_roots`, not one of its own.
72. **Noonfall** (2026-12-27), user: "push it and continue with the Shatterfields dungeon".
    - The crater beside Where the Sun Fell (door at (148, 43), `cave_obsidian`). A map of its own this time,
      not a mirror: in at the Rim Stair (north), Shardrest just under it, the Gaffer north-west, Lady Facet
      north-east, the Last Spark south-east; two of them crack the rim and the slope goes down to High Noon.
      Lava pools; no fishing.
    - Enemies: shard miner (melee, steady), glint slinger (ranged), sunwatcher (caster, heals), cinderling, glow
      seam (nest), and the Shatterfields' shardling. Bosses: the Gaffer (a glassblower: pane wall, bubble
      bloom, cullet mines; molten glass), Lady Facet (a prism: refraction lines, splinter volley, sweep), the
      Last Spark (an ember hound: leap, tail sweep, ember mines; summons cinderlings), High Noon (the splinter:
      noon wall, sundial sweep, corona bloom). The overworld already had a `glassblower` enemy, so the boss
      is the Gaffer.
    - Gear: 19 epic tier 4 pieces (`noonfall_items.gd`): Furnaceguard (plate), Prismweave (cloth), eight
      weapons, three ranged; each set drops from all four bosses.
    - Bot, lv30, seed 7: warrior cleared in 377 s, no deaths (55–71 s a boss; Lady Facet left it at 18% life);
      mage in 250 s, no deaths (33–46 s a boss).
    - Fixed on the way: the loot test grouped the Drain's and the Chrysalis's bosses as one dungeon.
73. **Entrances on the map** (2026-12-27), user: "i need visual indication on map where is the dungeon/raid
    entrance, see World of Warcraft for examples". As there: a mark per instance door on the world map (a
    stone doorway with a turning portal; raids bigger, framed in gold, red inside) and a tooltip on hover with
    the name, Dungeon or Raid, and the levels in the nameplate colors for your level. The minimap shows the
    same mark when a door is in its ring. Shown whether or not you have been there (as in WoW).
    - Data: `TravelGate.instance_levels` / `raid`, written by the land builder from the dungeon layout's
      `LEVELS` and `DAILY`; such a gate joins `InstanceMark.GROUP`. A test checks all 18 doors carry it.
    - Weak: the tooltip needs the mouse (the map has no cursor for a gamepad yet); a mark can sit under a
      zone's name (the Chrysalis under "The Mothwood 25–28"); the zoomed-out sea chart has no marks.
74. **The Last Lantern** (2026-12-27), user: "push and continue". The Duskmere's raid, 32–33, `DAILY`.
    - The lighthouse at the north point (door on the `last_lantern` house at (150, -63), out at (150, -61)).
      The keepers lit its lamp from the last sunset and swore to keep it; now the flame burns the tower and
      the dark comes in where it does not reach. The map reuses the Long Winter's rooms (proven to build) with
      its own floor (`lantern`, flagstones), props, water and names: the Sea Door, the Keepers' Hall (village:
      Head Keeper Oriel Vane, Wicker Hobb's shop, Little Flint), the Oil Store, the Wick Room, the Lens
      Gallery, the Watch Rooms, the Great Stair; lairs: the Shutter Room, the Outer Gallery, the Dark Store,
      the Lamp Room.
    - Enemies: wickwarden (melee, steady), sootshot (ranged), dimsayer (caster, heals), shadowmite, dark well
      (nest), and the Quiet's hush. Bosses as solids (`boss_models_lantern.gd`): the Shutter (iron louvres
      with the light behind them), the Night Watch (a keeper's ghost with bell and lamp), the Unlit (a heap of
      the dark with eyes; summons shadowmites), the Last Flame (lockout `last_flame`, listed under the clock).
    - Gear (`lantern_items.gd`): the Long Winter's table ×1.6 on flat stats with new names and text: three
      sets of five (Beaconguard, Lampblack, Wickweave), the Keeper's Oilcloth, eleven epic weapons; the tier 4
      legendaries from the Last Flame, specials a notch over the north's, in each class's `legendary_sets.gd`.
      The raid's hammer is the Foghorn Maul: `bell_hammer` was already a forge item.
    - Bot, lv33, seed 7, all six clear without deaths: warrior 444 s (67–96 s a boss), mage 251 s (one death
      to trash), druid 353 s, summoner 194 s, ranger 158 s, rogue 151 s (15–33 s a boss: too easy for them).
      The Unlit first killed the mage 15 times and the ranger 20: now 64 000 life, attack 12, one shadowmite
      at a time (two at most), slower charges. At lv31 the mage fails (12 deaths); the warrior still clears.

75. **The Brass Reach** (2026-12-28), user: "push and continue with the Brass Reach". Levels 25–37, the
    tenth land and the first with tier 5 gear.
    - A machine city that still winds itself every morning, though the Makers who built it are gone. Tinwhistle
      (harbor, Town Clock, shop "Sprocket & Daughters", Orsa's forge, Tam's workbench, Apothecary Vell's
      cauldron) in the southwest; Cogwater (canals, the Long Cut and the Old Cut, the Great Wheel), the
      Smokeflats (chimneys, the Tall Stack), the Idle Works (yards and gantries, the Foreman, a stopped machine
      the size of a hill) and Boilerheart (hot red ground, the Boiler, whose firebox door is open from inside:
      the hook for its dungeons). On the chart between Midwater and the Undertide, at CHART_CELL 6 so it fits.
    - Layout: generated by `.tmp/brass1/` (head/mid/tail.py) from the game's own RegionField: camps, herbs and
      veins placed per region by rule. Ground verdigris, soot, rust dust and clinker (atlas rows 460–468);
      scenery in `art_scenery_brass.gd` (pipe trees, smokestacks, gantries, cog piles, steam vents, brick and
      plate houses, gas lamps, the clock, the great wheel, the foreman, the boiler).
    - Enemies (13, `brass.txt`; heads drawn new, bodies recolored from older ones, as the Duskmere did):
      cogling 25, sluicer 26, oilwright 27 (caster, heals), soot hound 28 (skinnable), smog wisp 29,
      coalheaver 30 (caster, hot coals underfoot; `stoker` was taken by the Unsinkable's rig), rustjack 31,
      riveter 32, foreman 33 (caster, heals), idle colossus 33 (elite), scaldling 34, redline 35, whistler 36
      (caster). A new projectile look, `cog`.
    - Tier 5 (`brass_items.gd`, levels 33–41): tier 4's numbers ×1.58 on weapons (uncommon 38, rare 47,
      epic 58; shots 21/25/30) and ×1.55 on armor, a quarter more on percents; 36 weapons, 43 armor pieces
      (Rivetplate, Stoker's, Soot Cloak; Gaugeplate, Sootwalker, Draftsman's, Smokesignal Cape; Colossus,
      Springheel, Clockwright, Steamveil Cape). Their looks are the Undertide's pieces recolored
      (`gear_brass.txt` is all `from=`). Drops: `gear_brass` from level 33 (`GearTiers`), `potions_brass`
      too; dungeons of tier 5 already have a `TIER_LOOT` row. No legendaries: the raid that gives them is
      Giantsfall's.
    - Trades: galvan (Mining 29) and obdurite (33) with spinel, smelting, obdurite pickaxe, knife and rod;
      herbs copperleaf, smokebloom, oilthistle, kettleroot (seeds grow only here and in Midwater); fish canal
      perch, soot loach, slickfin, scald char (hot water); four dishes; a garden plot by the clock; Midwater's
      books take Tinwhistle's recipes.
    - Bot, 150 s per run, no deaths anywhere: cog (lv26) warrior 36 kills, mage 39, ranger 61; smoke (29)
      36/54/70; works (32) 37/54/68; boiler (35) 34/50/65; at most two potions. The works and boiler runs wear
      tier 5 epics. A little slower than the Duskmere's runs, which are older than the 30% kill XP, so XP is
      not comparable.
    - Weak: the riveter is the unbell in gunmetal and still reads as a bell; the idle colossus is very red.
      The soot hound is the galehound's shape. Music (tinwhistle, smokeflats, boilerheart) not tuned by ear.
76. **The Assembly** (2026-12-28), user: "push and continue with the Brass Reach dungeons". The plan: two
    instances, each committed when it lands: the Assembly (Idle Works, 33–34, three bosses), then one in
    Boilerheart (36–37, four bosses) behind the Boiler's firebox door.
    - The hall under the Idle Works where the Makers put the city's machines together; the line never stopped
      and has run short of brass, so it builds with whatever walks in. Its door is a house of its own,
      `assembly_hall` (a brick shed under a sawtooth roof, `art_scenery_brass.gd`), off the Foreman road at
      (126, 46); the first spot was inside a mountain range. A map of its own, all straight-walled rooms: in at
      the Loading Dock, the Canteen (the night shift from Last Shift: Shift Captain Dorrit Hale, Penny Spanner's
      shop, Tick), the Sorting Floor, the Long Line, the Drawing Office, the Paint Shop and the Test Floor; either
      lieutenant opens the test floor door to the First Bench. Cooling tanks for pools. The paint shop was first
      three cells from the final room, close enough for the builder to open the rock and skip the seal: shrunk.
    - Floor theme `assembly` (riveted iron plates, `_plates` in `art_terrain.gd`) on the rows the Lantern left
      free (442–443/447–448, 444 from column 8).
    - Enemies: line hand (melee, steady), rivet gunner (ranged), inspector (caster, heals), scrapmite (the sudling
      in scrap), parts bin (nest), and the Works' rustjack. Bosses as solids (`boss_models_assembly.gd`): Mother
      Press (a stamping press: the ram goes up before it comes down; oil underfoot), the Timekeeper (a punch clock
      on legs with a bell and a time card; hot rivets), the Prototype (the Makers' first machine, half plated;
      summons scrapmites).
    - Gear (`assembly_items.gd`, generated by `.tmp/asm1/items.py` from the Chrysalis's table): ×1.55 on weapons
      (epic 60–65, shots 32), ×1.5 on other flat stats, a fifth more on percents; Pressguard (plate) and Blueprint
      (cloth), eight weapons, three ranged. Looks in a new `GearLooksWorks` (icons row 478) and `gear_works.txt`
      (recolors). `_tier_5_boss` in `dungeon_content.gd`.
    - Bot, lv34, seed 7, all six clear: warrior 340 s, no deaths (63–87 s a boss), druid 261 s, ranger 154 s,
      rogue 142 s, summoner 154 s, mage 221 s, no deaths. The Prototype first killed the mage twice: now attack 12,
      slam 40, charge 36 and not in phase 1, one scrapmite at a time (two at most), less oil and a lighter slow.
    - Weak: the mage still dies twice to the Prototype on seed 11 (then wins). The rooms are plain boxes; the
      Long Line's conveyor is a row of props, not a moving belt. Music not tuned by ear.
77. **The Firebox** (2026-12-28), the second half of the same request: the Brass Reach's second dungeon.
    - Inside the Boiler in Boilerheart; the door is the Boiler house itself (`the_boiler`, a path down to the
      Gauge Hill road). The Boiler's heat winds the Mainspring, which winds the city each morning, and for forty
      years it has been winding it tighter. The stokers who went in to bank the fire live in the Ashpan (Head
      Stoker Inga Flue, Old Bram Cinder's shop, the child Kettle, who has never seen cold). Oval chambers, not
      rooms: the Firebox Door, the Firegrate, the Steam Drum, the Tube Bank, the Superheater, the Flue Ways;
      the Bellows (north-west), Sister Valve (north-east) and the Flue Wyrm (the Smokebox, south-west), any two
      of which drop the damper on the way down from the Flue Ways to the Heart and the Mainspring.
    - The atlas grew to 16×512 (`build_art.gd` SHEET). Floor `firebox` (herringbone fire brick, `_firebrick`)
      on rows 487–488/492–493, plain tiles row 491; **`build_test_room.gd` ROWS must list new terrain rows**,
      or the tileset has no tiles there (test_all_dungeons failed with "no tile at (3, 487)"). Props 496–502,
      weapons 503. Lava for liquid.
    - Enemies: ash raker (melee, steady), spark thrower, valve tender (caster, heals), clinkerling (the sudling
      as a coal), coal scuttle (nest), plus the Reach's scaldling. Bosses (`boss_models_firebox.gd`): the
      Bellows (a hide between two boards that fills before it blows), Sister Valve (a copper nun with a valve
      wheel and a whistle for a head), the Flue Wyrm (a serpent of stovepipe rings) and the Mainspring (a
      glowing coil in a brass cage with a winding key). Content and gear made from Noonfall's by script
      (`.tmp/fbx1/items.py` ×1.58 on weapons, ×1.55 on other flat stats); the ids `valve_scald` and `hiss`
      were taken, so the sister's patterns are `sister_*` and the tender's spell `tender_hiss`.
    - Balance at lv37, seed 7: warrior 470 s, no deaths (54–88 s a boss); ranger 300 s, one death (Wyrm);
      mage 324 s, one (Mainspring); rogue 195 s, summoner 196 s, druid 309 s, none. The ranger first died 14
      times: the Wyrm charged at 360 with a 0.55 s windup and got 50% faster (now 300, 0.75 s, +30%, one add at
      a time); lava pools were in two lairs (taken out: a kiting hero backed into them); boss life down 12%
      (72k/67k/67k/76k) and patterns −1; the Mainspring lost a ring wave, three spiral waves and its charge.
    - Weak: the ranger is still the class that struggles here (dies in about half the Mainspring fights from
      a cold start on some seeds). The bot often reaches a boss hurt and loses the first try in seconds.
      Music not tuned by ear.
78. **Giantsfall** (2026-12-28), user: "push and continue with Giantsfall". Levels 28–40, the eleventh land,
    the second with tier 5 gear. Its two dungeons and its raid (the Beating Dark, the tier 5 legendaries) come
    next.
    - A giant fell out of the sky before there were years and the land grew over it. Knucklebay (shop "Knap &
      Knuckle", Gerda's forge, Rook's workbench, Herbwife Nell's cauldron) sits in the curl of its fingers on the
      west shore, around the Knuckle. Ribgate (turf between standing ribs, the Great Rib over the road, Rib
      Hollow), Marrowmoor (a pink moor where pilgrims sleep and dream the giant's dreams; Mirestead, the Marrow
      Well), the Skullcap (the white brow, frost pines and teeth, Browhold, the Eye: a socket of still water) and
      Heartpit (red ground, vein trees, Pulsewatch and the Heart, which beats about once a day: the hook for
      the dungeons). On the chart in the top right corner, the only free one, at CHART_CELL 8.
    - Layout: the Brass Reach's geometry turned over (`M(p) = (x, 22 - y)` outside the town, which keeps its
      frame), generated by `.tmp/gf1/` with the RegionField export (`regions.gd`) as before. Ground fellgrass,
      marrow, bonedust and veinred (atlas rows 504–512, later 504–511 and 184: see 79); cliffs `ribrock` and
      `veinrock`. The scenery sheet grew to 32×292 (`art_scenery_giant.gd`, rows 260–291). Two clashes on the
      way: `house_turf` was already the Skerrows' (mine is `house_peat`), and a cliff block takes four rows, so
      mine at row 256 ran into the Reach's brick at 254 (moved beside the Heart).
    - Enemies (14, `giant.txt`, every one an older enemy recolored by `.tmp/gf2/enemies.py`, rigs copied):
      bonepicker 28 (the kilnhand), ribwing 29 (the hush owl), marrowtick 30 (the louse), bonesetter 31 (caster,
      heals), gristlehound 31 (skinnable), dreamwisp 32, sleepwalker 33 (caster, heals), brow ram 34
      (skinnable), skullcrow 35, thoughtkeeper 36 (caster, heals), skullwarden 37 (elite, the sunfall golem in
      bone), clotling 37, bloodmote 38 (the wisp in red), pulsecaller 39 (caster, heals, the drumhand). The
      ribwing, skullcrow and bloodmote float (test_enemy_art GLIDERS).
    - Gear (`giant_items.gd` by `.tmp/gf2/items.py`): the Brass Reach's rare and epic tables, rare ×1.085 (main
      stat 51), epic ×1.07 (62); the Firebox's epics (64) stay a little above. 24 weapons and 32 armor pieces:
      Ribplate, Fleecewalker, Moorweaver and the Bonebell Cape (rare); Skyforged, Browstalker, Dreamweave and
      the Heartbeat Cape (epic). Looks are the Reach's pieces recolored per suit (`gear_giant.txt`,
      `GearLooksGiant`, icons rows 518–519). Drops share `gear_brass` (they are tier 5); enemies of 36 and up
      drop from `potions_giant` (marrow tonic, heartbeat draught with the Reach's two).
    - Trades: skyiron (Mining 37: vein, rich vein, ore, bar at Smithing 37, recipes at 38), giant's bone
      (common) and marrow (rare); herbs bonebell, marrowcap, browmoss, heartroot; fish rib carp, moor eel,
      socket trout, pulsefin (fights); four dishes; gristlehound hide and ram fleece; a garden plot in the palm;
      Midwater's books take Knucklebay's recipes. `heartstring` was taken, so the epic bow is the Red Sinew.
    - `enemy_roles.gd` and `enemy_spells.gd` passed 1000 lines: the voices moved to `enemy_voices.gd` and the
      boss casts to `boss_casts.gd`; the old names are kept as aliases.
    - Bot, 150 s, no deaths anywhere: rib (lv29) warrior 32 kills; moor (32) mage 55, one potion; skull (35)
      ranger 67, two potions; pit (38) warrior 34. About the Reach's numbers at the same levels.
    - Weak: every enemy is a recolor, so the shapes are known (the brow ram is the wool ram, the bloodmote a
      red wisp). The Knuckle in the square looks like a stack of balls more than a knuckle. Music (knucklebay,
      marrowmoor, heartpit) not tuned by ear.
79. **The Marrow Well** (2026-12-28), user: "push and continue with the Giantsfall dungeons". Giantsfall's first
    dungeon, 35–36, three bosses, tier 5.
    - **The atlas fix first:** Giantsfall (entry 78) had grown `world_atlas.png` to 16×528 = 256×8448 px, past
      the 8192 px the web build can load (see Testing tips), and it was pushed that way. It is back to 16×512:
      rows 512–519 moved to the empty rows 184–191 (the veinred plateau to 184, the icons and weapons to
      185–191; `giant_content.gd` ROW/METAL_ROW, `giant_items.gd`, fishing, farm, cooking, mining, `GearLooksGiant`
      ICON_ROW, the layout generator `.tmp/gf1/tail.py`), and the Marrow Well's art went to 192–199. Rows
      178–199 had been "kept for farming", which uses only 178–183. The slot map in ART_PIPELINE now lists the
      other empty rows; past them, widen the sheet to 32 columns.
    - The giant's thighbone split when it fell, and the well goes down through the split into the marrow, where
      the dreams pool. The door is the well house in Marrowmoor (`marrow_well`; a path round to its south side,
      `.tmp/gf1/head.py`, and `settle()` in `mid.py` no longer pushes houses off paths whose note starts with
      "Round ", or the well moved away from its own path). Oval chambers going down from the north: the Well Mouth,
      the Lull (the dreamers' camp: Sleepwarden Agna Hollis, Mother Murl's shop, the child Pim), the Spongework and
      the Dreaming Pools west to the Red Hollow (the Marrow Mother), the Red Galleries and the Marrow Run east to
      the Nightmare's Bed (the Old Nightmare); either opens the Soft Door below the Narrows to the Bottom of the
      Well (the Long Fall).
    - Floor `well` (spongy bone, `_spongebone`) on the rows the Firebox had left free (489–490/494–495, plain
      tiles row 491 from column 8); ramp `well0–9`; wine for the marrow pools. Props, nest, hazards rows 192–198,
      weapons 199 (`.tmp/mw1/art.py`). Armor looks in a new catalog for Giantsfall's dungeons, `GearLooksBone`
      (`gear_bone.txt`, icons row 273; 274–279 kept for the rest).
    - Content, items and scenes made from the Firebox's by script (`.tmp/mw1/content.py`, `items.py`): levels one
      lower, boss life ×0.93, flat gear stats ×0.96 (between the Assembly and the Firebox). The Wyrm's drops went
      to the other two; the Mother took over the summons (marrowmites), the Long Fall charges instead. Enemies
      (`well.txt`, the Firebox's four recolored by `.tmp/mw1/enemies.py`): deep sleeper (melee, steady), splinter
      thrower, dreamspeaker (caster, heals), marrowmite, marrow bud (nest). Bosses (`boss_models_well.gd`): the
      Marrow Mother (a pink mass in a cradle of bone, budding, that swells before the marrow comes up), the Old
      Nightmare (a long dark neck out of its own shadow, a jaw of teeth, five eyes, spider arms) and the Long Fall
      (a body of night sky in plates of bone, arms flung up, hair streaming up, hovering over its shadow).
    - Balance at lv36, seed 1, no deaths: warrior 303 s (51–68 s a boss), ranger 147 s (9 potions), mage 189 s,
      rogue 129 s, summoner 126 s, druid 205 s. Seed 7: mage clean; the ranger died once to the Long Fall, which
      it reached hurt, and won the second try. Softer than the Firebox (warrior 54–88 s there), as a level lower
      should be. No tuning was needed.
    - Weak: the enemies are the Firebox's in new colors, and the Mother's face is a little blank. Music not tuned
      by ear.
80. **Behind the Eye** (2026-12-28), user: "push and continue with Behind the Eye". Giantsfall's second dungeon,
    38–39, four bosses, tier 5.
    - The Eye on the Skullcap is a socket of still water and the door (`the_eye` house; a path "Round to the
      Eye's door" in `.tmp/gf1/head.py`, so `settle()` leaves the house where it is). You swim down through it
      and come up inside the skull. The Browhold folk who went in to listen to the giant think live in the
      Listening Room (Listener Tamsin Gale, Corvin Ash's shop, the child Nib). It never finishes a thought: the
      last one it had, as it fell, is too bright and drowns out the rest. The Forgotten in the Blank (south-west,
      past the Optic Way), the Iris in the Lens Room (north-west, past the Folds), the Old Grudge in its pit
      (north-east, past the Echo Chamber and the Old Paths); any two open the Last Fold off the Sutures to the
      middle of the mind and the Last Thought.
    - Made from the Firebox by script, as the Marrow Well was: the map is the Firebox's (`.tmp/eye1/layout.py`
      renames regions, props and folk; same cells, so it built clean on the first try), content
      (`content.py`: levels +2, enemy attack ×1.05) and items (`items.py`: flat stats ×1.05; set bonuses
      Suturebound: −10% damage taken, +10% to bosses; Mindweave: −15% cooldowns, shots fly 25% farther).
      Enemies are the Firebox's four recolored (`.tmp/eye1/enemies.py`): suture guard, tear slinger, memory monk
      (caster, heals), stray notion; nest: the half thought.
    - Floor `eye` (polished skull plates with zigzag sutures, `_sutures`) in atlas rows 273–275/278–279, which
      had been kept for this; the armor icons moved from 273 to 276. Props rows 434–438, nest and hazards
      403–404, weapons 405 (`.tmp/eye1/art.py`). Still free: 277, 301–303, 362–367, 389–391, 406–407, 439.
    - Bosses (`boss_models_eye.gd`): the Iris (a veined eyeball on stalks of nerve; it was first a flat disc,
      which from the side and back was a pale blob, so it became a ball), the Old Grudge (a red knotted lump with
      fists, muttering), the Forgotten (a pale coil with a blank where its face should be), the Last Thought (a
      knot of bright threads round a white-hot middle).
    - Balance at lv39. A mistake first: the layout kept the Firebox's lair and camp levels (36/37), so the first
      bot runs fought bosses two levels low; at that level the Firebox's life ×1.08 was too easy (warrior 41–49 s)
      and I raised it to ×1.5. With the right levels (38, the Last Thought 39) that was far too hard (warrior
      84–117 s a boss, the ranger never got past the Iris), so it is back to the Firebox's ×1.08 and the Last
      Thought, the ranger's hard fight as the Mainspring was, ×0.93 (78k/72k/72k/70k). Seed 1: warrior 401 s
      (68–74 s a boss), ranger 205 s, mage 266 s, druid 281 s, rogue 170 s, summoner 166 s, no deaths. Seed 7:
      warrior 399 s, mage 326 s (one death, the Grudge), ranger 318 s (three: two to camps on the way, one to
      the Last Thought). Seed 3: ranger 271 s, two. The ranger is still the class that struggles, as in the
      Firebox; the camps at 38 hit it hard.
    - Weak: the enemies and the map are the Firebox's under new names (the shape of a boiler, not of a skull).
      The Iris got smaller as a ball. Music not tuned by ear.
81. **Coins and a debug console** (2026-12-28), user: "the coin sprite looks like shit", "the loot feed coin still
    looks like shit", "i need a debug console midplay to spawn items, give player levels, spawn npc, start/stop
    quests, teleport to locations".
    - Coins: gold on the ground and in the loot feed were circles drawn in code. Now pixel art in atlas row 439
      (`art/coins.txt`, from `.tmp/coin1/coins.py`): a coin turning on its edge (6 frames) and three piles
      (from 8, 40 and 200 gold; `ItemPickup.coin_cell`, used by `LootFeed` too, which shows the coin face-on
      because an edge-on frame read as a bar). Weak: piles 2 and 3 look alike, and the steps don't grow with
      level, so late drops are all the big pile.
    - Debug console: autoload `DebugConsole` (` or F1, action `debug_console`) pauses and shows a log and a
      line; `DebugCommands` does the work (pure enough to test without the overlay). `give` takes an id or a
      unique part of a name; `spawn <enemy> [count] [level]` looks in enemies/, boss/ and nest/; `npc <name>`
      makes a townsperson whose quests (by `QuestData.giver`) are then offered; `quest start|finish|drop|reset`
      ignores requirements (`finish` brings COLLECT items and pays rewards); `tp` knows waystones, doors,
      landmarks and townsfolk in the scene, or a cell; `land` and `dungeon` change scene; `god` is
      `HealthComponent.invulnerable`. It is in release builds too (no flag hides it).
82. **The Beating Dark** (2026-12-28), user: "push and continue with the Beating Dark raid". Giantsfall's raid,
    39–40, four bosses, one run per in-game day, the tier 5 legendaries.
    - Inside the giant's heart, which is still beating three hundred years after it fell. Its door is the Heart in
      Heartpit (`the_heart` house; a path "Round to the Heart's door" in `.tmp/gf1/head.py`, spawn `FromDark`).
      The Pulsehold folk, who came down to hear it beat, live in the Right Atrium (Pulsekeeper Odile Thrum, Hollin
      Thrum's shop, the child Tock). The Valve (north-west), the Murmur (north-east) and the Clot King (east, it
      sheds clotmites) keep the Heartstrings; any two slacken them, and at the Top of the Heart is the Stowaway:
      whatever rode down inside the giant, working its heart to keep its ride alive. It holds the legendaries.
    - Made from the Last Lantern by script (`.tmp/dark1/`): `layout.py` (same rooms and cells, levels 39/40,
      camps 39; floor theme `gullet`, liquid `wine`, so no new floor rows were needed),
      `content.py` (bosses 88k/83k/78k/96k on `_tier_5_boss`, enemy attack and defense ×~1.2, Giantsfall
      materials), `items.py` (the Lantern's 51 items, flat stats ×1.68 = the tier 4→5 step measured between an
      epic weapon of the Lantern and one of the Firebox; legendary and set specials ×1.15 with their texts
      rewritten to match), `looks.py` (`GearLooksDark`, icon rows 301–302, `heroes/gear_dark.txt`: the
      Lantern's shapes recolored), `art.py` (`art/dark.txt`: new props in rows 362–366, nest and hazards row 365,
      weapon icons rows 367 and 406), `scenes.py` (enemy sheet rows 205–208, the Firebox's four in the heart's
      colors: valve warden, clot slinger, pulse singer (caster, heals), clotmite; nest: the bleeding vein).
      The 24 new legendaries went into each class's legendary set (`legendary_sets.gd`).
    - Mistakes on the way: two item ids clashed with existing ones (`heartroot` is Heartpit's herb,
      `valve_crossbow` a Firebox drop) and the first content build overwrote them; restored from git and
      renamed (`heartroot_totem`, `leaflet_crossbow`). A prop called `heart_banner` already existed (the
      Warden's Heart): the duplicate key broke `dungeon_props.gd` and with it every dungeon layout, and
      build_dungeons hung instead of failing; now `pulse_banner`.
    - Bosses (`boss_models_dark.gd`): the Valve (a ring of muscle with four leaves of gristle that open before it
      pushes), the Murmur (a hooded shape of red-violet mist with a beating light in its chest that skips), the
      Clot King (a lump of clotted blood with things caught in it and a crown of bone splinters), the Stowaway
      (a thin blue traveller with a glass head full of stars, hanging in the heartstrings). Their faces were
      first drawn inside the bodies and didn't show; moved out to the surface.
    - Balance at lv40, seed 7: warrior 469 s (71–88 s a boss), ranger 188 s (one death, to a camp on the way),
      mage 272 s, rogue 181 s, summoner 179 s, druid 304 s. The Last Lantern at 33 was 444/158/251/151/194/353,
      so the raid sits where the last one did. The first runs had the camps at 36 (the script kept a lower
      number); at 39 every class is 5–10% slower. The Last Lantern's own camps are at 25 in a level-32 raid,
      which looks like the same slip; not changed here.
    - Weak: the map and the enemies are the Lantern's and the Firebox's under new names and colors; the armor
      too (the Lantern's shapes, recolored). The Stowaway's glass head reads as a plain blue ball. Music not
      tuned by ear.
83. **The Skyfold** (2026-12-28), user: "push and continue". Levels 32–50, the twelfth land and the first of the
    three to 50, with the first tier 6 gear. Its dungeons and its raid (the Eye of the Storm) come next.
    - Five islands held up in the sky, joined by rope bridges (`PIERS`) over open air. Kitewharf (shop "Lofting &
      Line", Hal Teague's forge, Tanner Wynn's workbench, Herbalist Linnet's cauldron, Harbormaster Quill) on the
      lowest island around the Tether, the rope that moors it to the sea; the ship is the Updraft. The Kite Isles
      (32–35, kites on the turf, Kitemaster Oriel), the Cloud Gardens (35–38, orchards on cloudmoss, Gardener
      Bryony), the Tempest Stair (39–42, stormslate and lightning rods, Rodwarden Kestrel), Zenith (43–46, gilded
      grass under a sun that never sets, Sunkeeper Aurel, the Zenith Gate) and the Open Blue (47–50, the last
      islands, Edgewatcher Sabine at the Last Post). On the chart in the bottom right, with ships to Giantsfall,
      the Amberlands and the Brass Reach.
    - **The atlas is 32 columns wide now** (`build_art.gd` SHEET 32×512, 512×8192 px): it had no rows left. The
      Skyfold's art is in columns 16–31 (herbs, fish, dishes and zephyrite in rows 185–187, weapons in 472–474,
      armor icons in 475–477); the tileset still makes terrain from columns 0–15 only. Ground: cloudmoss (389,
      plateau 390, cliff `cloudrock`), stormslate (391, plateau 303, cliff `stormrock`), gildgrass (407).
    - **The sky** is water with its own row (277, layout `SEA_ROW`; `land_builder._split_water` reads it), pale
      and flat, so you cannot walk off the edge. The first try had two white streaks in every sky tile; one tile
      repeated over the whole sky read as a lake. They went, and a new weather layer came in instead:
      `ZoneData.clouds` → `ZoneClouds` (shader `zone_clouds.gdshader`), big slow cloud shadows that drift over
      islands and sky by day, mixed per region like the snow and the sea.
    - Enemies (16, `sky.txt`, recolors of Giantsfall's by `.tmp/sky2/enemies.py`, stats ×1.04 a level): kite
      reaver 32, gustwing 33, thistle beetle 34, windwright 35 (caster), mistfox 36 (skinnable), cloudling 37,
      bloomwarden 38 (caster), storm goat 39 (skinnable), stormcrow 40, rodkeeper 41 (caster), sunmite 43,
      gildhawk 44, sunwarden 45 (elite), zephyr 47, driftray 48, windcaller 49 (caster). Five of them float.
      Enemy sheet now 225 rows.
    - Gear (`sky_items.gd`, 79 pieces of tier 6: 36 weapons, 43 armor; `GearLooksSky`, `gear_sky.txt`): flat
      stats ×1.55 and percents ×1.25 of the Brass Reach's tables. `GearTiers.LAST_LEVEL` already ended tier 6 at
      50, so Zenith and the Open Blue (43+) drop tier 6 (`gear_sky`), the Kite Isles tier 4 and the Gardens and
      the Stair tier 5. The first build kept `TIER = 5` from the copied script: the bot found the new axe at
      level 34; fixed before anything else.
    - Trades: zephyrite (Mining 43, gem windglass, bar at Smithing 43), skystone; herbs windthistle, cloudbloom,
      stormcap, gildpetal, skybell (Herbalism 39–47), two potions (cloud tonic, sunlit draught, from 42); fish
      kitefin, cloud carp, storm pike, sunscale; four dishes; mistfox pelt and goat fleece; five seeds; a garden
      plot. 18 quests from Quill, Teague, Wynn, Linnet and the five villages.
    - Music: `kitewharf` (harp and flute in D, three to the bar), `cloud_gardens` (slow bells and flute, also
      Zenith's) and `open_blue` (far-thunder drums and horn in E minor, also the Stair's).
    - Bot, 120 s, no deaths, no errors, warrior and mage in each region: xp_min kite (lv34) 487/437, cloud (37)
      961/1287, tempest (41) 1222/1560, zenith (45) 1226/2179, blue (49) 1729/2312; 17–48 kills.
    - Weak: every enemy is a recolor again, and the map is Giantsfall's way of building (islands from coasts,
      the town painter copied from Knucklebay's). The island edges are a grass shore over sky, not a rock
      underside, so they still look a bit like lake shores. Three fishing boxes are too small (build warnings).
      Music not tuned by ear.
84. **The Stormloft** (2026-12-28), user: "push and continue". The Skyfold's first dungeon, 42–43, three bosses,
    the first dungeon with tier 6 gear.
    - The great lightning rod on the Tempest Stair is hollow. Rodkeepers catch storms in jars inside it and send
      them down as rain; they live in the Coilhouse (Loftmaster Ivo Brand, Wenna Strake's shop, the child Kip).
      The Jar Racks and the Open Floor go up the west side to the Jar Room (the Jarred Gale: the biggest storm
      they ever caught, its jar cracked, letting out gustlets); the Wind Gallery and the Rafters up the east to
      the Ram's Pen (the Thunder Ram: a storm goat struck between the horns, now cloud with horns of lightning).
      Either opens the Copper Door past the Catwalk to the Top of the Rod, where the Bolt That Stayed stands in
      its cage of coils. The door is the rod itself (`storm_rod`, which got a copper housing with a door), with a
      path from the Rod Waystone.
    - **Dungeon floors in the right half of the atlas.** No full row was left in columns 0–15. A theme may now
      start at a column: `THEMES` in the builder takes a seventh entry, art_terrain's a third,
      `Terrain.paint(..., column)`, and build_test_room makes tiles in all 32 columns of the `WIDE` rows
      (487–495). The loft: rock 487/492 and cobbles 488/493 from column 16, plain tiles row 491 from column 16,
      ramp `loft0–9`, floor `_loftboards`. Its liquid is the sky (`LIQUID "sky"`, row 277): gaps in the boards.
    - Made from the Marrow Well by script (`.tmp/loft1/`: content, items, layout, enemies, art, reg). Enemies
      (`loft.txt`, the Well's four in copper and storm blue): coil warden, spark slinger, stormsinger (caster,
      heals), gustlet, storm jar (nest). Props mostly the Assembly's and the Firebox's copper; new ones in
      `art/loft.txt` (rows 192–199 from column 16): lightning rod, storm lamp, banner, hut, storm jars, the caught
      bolt, static and gusts on the floor, eleven weapons. Armor: `GearLooksLoft` (icons row 276 from column 16),
      pieces in `gear_bone.txt`. Bosses: `boss_models_loft.gd`. Tier 6 in `dungeon_content.gd` (`TIER_LOOT` 6,
      `_tier_6_boss`).
    - Gear: the Well's x1.4 flat, x1.15 percents (main stat 87–94, the open land's epics are 90). Rodguard (plate;
      3 pieces: 10% less damage, 8% faster swings) and Stormweave (cloth; 15% shorter skill cooldowns, mana).
    - **A mistake caught by the bot:** the first content scaled the Well's shot damage x1.32 for seven levels,
      but a boss's shots already add its attack stat, which grows 0.6 a level (`boss_tuning.gd`): seven levels
      counted twice, a Gale bullet 48 against the Well's 38. The mage died twice on both seeds. Pattern damage
      is the Well's now; boss life x1.35 (90k, 84k, 95k).
    - Balance at lv43, seed 1: warrior 371 s (83–84 s a boss), ranger 148 s (9 potions), mage 308 s (lost the
      Ram and the Bolt once each, won the second tries), rogue 130 s, summoner 135 s, druid 255 s; seed 7:
      warrior 392 s, mage 205 s clean. A step harder than the Well (warrior 303 s there).
    - Weak: the enemies are the Well's recolored; the board floor reads as brick at play size; the Thunder Ram is
      the smallest of the three. Music (`loft`: A minor, quick, pizzicato and bells) not tuned by ear.
85. **Wrong numbers fixed, and a baseline of every dungeon** (2026-12-29), user: "continue with the plan"
    (`docs/POLISH_PLAN.md`, item 0).
    - **Potions:** there was no wait between them, and from the Amberlands on one healed 1.5–3.7 times a
      hero's whole life (the Sunlit Draught 1520 at the Stormloft, where heroes have 300–540). Now every
      potion waits `PotionCooldown.SECONDS` (10) after the last (shaded on the Q slot, "Not yet"), and heals
      are cut to about a life up to level 16 and 60% of one from level 22 (`.tmp/pot1/rescale.py`: life by
      level from bot runs, the recipe's Alchemy level as the potion's level; up to level 5 unchanged).
    - **Crit** stops at `DamageCalc.CRIT_CAP` (75%); the rest adds to the crit multiplier one for one. The
      rogue had 104% at level 9. The bag shows "75% x2.2".
    - **New Game** asks before it replaces the one save. A skill a talent sealed reads "--", not "Lv1".
    - **The old dungeons had broken.** A full run of every dungeon for every class (first in months) found
      the 19 before the Assembly losing 10–30 times. Bisect: the boss rework (no. 68) and above all the level
      gap (no. 70). Before it heroes out-levelled a dungeon on its camps; now kills pay 30% and nobody does,
      and an early boss took 9–17% of a hero's life a hit against 2–3% at the Stormloft (life grows ~10 a
      level, a boss's hits much slower). `BossData.hit_scale` (set by boss_tuning from the level: 0.55 at 0
      up to 1 at 30, applied in `Hurtbox` through `LevelGap.boss_scale`) evens it out.
    - **The bots were wrong too:** the dungeon bot carried 15 HP potions everywhere, and the ranger's never
      reached its bag (500 arrows and the gear filled it first): every ranger number in this file since the
      ranged slot was without potions, which is why "the ranger runs dry". The bot now wears its bags (two
      delver's packs from level 9, four from 20) and a quiver, carries the best potion its dungeon's trader
      sells, waits for the cooldown, and fights at the dungeon's top level.
    - **Baseline, seed 1, 700 s cap, every run a clear:** deaths warrior 0, ranger 11, mage 24, rogue 2,
      summoner 1, druid 0 over 25 dungeons. The mage dies most in the Gullet (5), the Tombs (7), the Kiln (4)
      and the Breathing Hole (6). Times: summoner 115–204 s, ranger 124–328, rogue 127–211, mage 127–507,
      druid 157–355, warrior 190–494 (the slowest everywhere from the Hall on). Logs: `.tmp/base4/`.
86. **Save slots, settings, a title backdrop** (2026-12-29), plan item 1.
    - Three save slots (`SaveManager.SLOTS`; slot_1 is the old single save). The title: Continue loads
      the slot saved last (`latest_slot`), New Game asks for a slot and asks again before replacing a hero
      (`peek` reads class, level and land without loading), Load picks one, Settings, Quit.
    - Settings (`src/settings/`, all in `user://settings.cfg`, applied by `SceneRouter._ready`): the window
      (`DisplayMode`: x2, x3, x4, full screen) and 16 rebindable keys (`KeyBindings`): a new key replaces an
      action's first keyboard key only (arrows, mouse and gamepad stay); an action that had it gets the old
      one; "Reset keys" restores project.godot's. Rows: `ChoiceRow`, `KeyRow`.
    - The title draws the sea chart (`ChartArt`) behind the menu under a dark wash, drifting slowly.
    - Still to do in item 1: the game's name (the user's call), gamepad button names in prompts, Haven.
87. **Haven rebuilt, keys in prompts** (2026-12-29), plan item 1.
    - Haven was a walled square of bare dirt with pillars and barrels. Now: lawn inside the walls, cobbled lanes
      from the square to the stall and the tanner, a dirt yard at the smithy, four thatched cottages (whitewashed
      timber and old fieldstone: `house_haven`, `house_haven_stone`), Brannoc's stall (`stall_haven`, the
      counter he stands behind), the well in the square (`well_haven`), four street lamps lit at night, flowers.
      Art: `art_scenery_haven.gd` (uses the harbor's doors and windows and the Greenmaw's thatch). The town's
      houses, plants and lights are `HOUSES`, `PLANTS`, `LIGHTS` of `haven_painter.gd`, added to world_layout's
      (which was at the 1000-line limit). Services and NPCs did not move; the new-game spawn is one cell south.
    - Plants placed by hand in a layout's PROPS (flowers, tufts) now go on the decor layer without a shadow,
      like the planner's own (the variant is still picked once, so other lands' scenery is unchanged).
    - The zone banner has a dark band behind it, so it reads over a busy town.
    - Prompts ("E: Talk"), the placing outline and the first-level key hints name the key as bound now
      (`InputNames.of`), or the gamepad button (A, RB, RT…) once a gamepad was the last thing used
      (`InputNames.note`, fed by `SceneRouter._input`; any key or click goes back to keys).
88. **Readability** (2026-12-29), plan item 2.
    - The "blotchy ground" in Mirefen, Kelpmoor, Marrowmoor and the Tempest Stair was mostly the drifting fog:
      four hard alpha steps over clear ground. Now a thin even haze lies under the drifts (`haze` 0.4 of the
      fog everywhere), six steps, and the fog thins to a quarter in a ring around the hero (`clear_at`, fed
      by the Overworld). Ribgate's grey patches are where it meets the Skullcap's bone dust: left as is.
    - Dark lands and nights: every actor's sprite (`hit_flash.gdshader`, already on all of them through
      `HitFeedback`) lightens its edge pixels toward a pale blue when the light is dim. `HitFeedback.rim_for`
      (none above 80% light, full at 50%) and `set_rim` (the light partly divided back out of the color, so it
      stays pale under the CanvasModulate); the Overworld sets it each frame, small changes are skipped, and
      it goes back to 0 on leaving (dungeons keep their own light).
    - Nameplates: in a pack only the nearest enemy of each kind shows its name (`NameplateStack._pick_names`,
      held 16 px so it doesn't flick); the rest keep level, bar and signs. Stacking was already there.
    - Trees, houses and tall rocks in front of the hero fade to 45% (`SeeThroughProps`, the script
      LandBuilder puts on every land's Props layer; one tile per picture, so `_tile_data_runtime_update`).
    - Keys left over from item 1: the HUD slots (1 2 3, F, C, R, Q), the Skills page and the cast bar's
      interrupt cap now use `InputNames` (`short` cuts to three letters for a slot). `ClassInterrupt.KEY` is gone.
    - Rebuilding the lands also refreshed Giantsfall's scene, whose three dungeon doors had no levels or raid mark.
89. **Fuller fields** (2026-12-29), plan item 2.
    - The Skyfold's regions had plants on 8–9% of the ground (the Greenmaw and the Marches 15–20%). Three new
      ground details in `art_scenery_sky.gd` (`skystones`, `featherfall`, `giltblades`, row 297 of the scenery
      sheet) and denser decor: every Skyfold region now has three or four kinds at 13–18%. Saltwind Coast and
      Gildsand got a little more too.
    - `SeeThroughProps` faded a house when the hero stood beside its roof (the picture's box has clear corners).
      It now looks at the picture's pixels over four points on the hero's body (`PROBES`); headless runs have
      no pixels and fall back to the box.
90. **Shake and flashes** (2026-12-29), plan item 1.
    - Settings has Shake (Full, Half, Off) and Flashes (Full, Soft: hit flashes at 35%), in `Comfort`
      (src/settings/, user://settings.cfg, loaded by SceneRouter). `Fx.shake` and `HitFeedback.flash` read it.
    - The settings page's last line named T P L as fixed text; it uses `InputNames` now.
91. **Corridor torches** (2026-12-29), plan item 3, first part.
    - Torches hung only over town floors and lair doors, so the ways between rooms were black stretches
      (Overflow, the Ashpan, the Bloodways, the Oil Store). `open_dungeon_builder._hang_way_torches` puts a
      torch (and its light) on the wall over a way wherever none hangs within `WAY_TORCH_GAP` (11) cells.
      Every dungeon has 1.5–2.3 times the lights now (the Drain 13 → 28). Only the torch layer changed.
    - Not done: corridors that run up and down have no top wall, so they stay dark; still few props in them.
92. **Lamps in up-and-down corridors** (2026-12-29), plan item 3.
    - Ways that run up and down have no top wall for a torch. `_lamp_ways` stands the dungeon's own lamp (the
      small glowing prop its layout places most, `_way_lamp`; a brazier if none) against a side wall that runs
      straight 3 cells up and down (`WAY_RUN`), where no glowing prop stands within 11 cells. Lamps go in before
      the wall torches, which then keep their distance from them. 1–8 per dungeon (the Burrows none).
    - Tried first: wall torches on the side rock. The torch tile carries a square of wall face, which looks
      like a box stuck to the rock from above.
    - Not done: still few props along the corridors.
93. **Quieter carpets and Stormloft boards** (2026-12-29), plan item 3.
    - The Crownless Hall's carpet was one bright flat red that glowed under every candle. Its ramp is darker
      (wine, `carpet0-3` in scenery.gpl) and `art_terrain._carpet` weaves a diamond lattice (dark lines,
      light centers) instead of faint dots; the Long Winter's and the Unsinkable's carpets share the weave.
    - The Stormloft's boards read as grey brick: short boards with dark ends in a brick bond.
      `_loftboards` now draws grain, soft board ends with a copper nail, some darker boards and a knot.
    - Left as it is: Belowstairs' plain marble (a servants' floor; the worn tile breaks it up a little).
94. **The Stormloft's own enemies** (2026-12-29), plan item 3.
    - Its four were the Marrow Well's in new colors. `assets/_source/enemies/loft.txt` now draws them anew
      (same rigs, same rows): the coil warden a copper machine wound with coil, a lightning rod for a crest
      (its head is 3 px taller, so `TOPS` 9 → 6); the spark slinger a rigger in a wide hat, goggles and a
      blowing scarf, spark jars on the belt; the stormsinger a hood crowned with lightning and a forked staff;
      the gustlet a little whirlwind with eyes (`TOPS` 12 → 13).
    - Left: other late dungeons that reuse enemies (see POLISH_PLAN item 3).
95. **Behind the Eye's and the Beating Dark's own enemies** (2026-12-29), plan item 3.
    - Both were the Firebox's four in new colors, as the Marrow Well still is (so each Giantsfall dungeon now
      looks its own). `eye.txt`: the suture guard a skull-plate helm with a zigzag suture and one eye and a
      bone cleaver; the tear slinger a weeping veil that spreads like a bell and a crook; the memory monk a
      glass jar for a head with a memory glowing in it and a censer; the stray notion a bright star with eyes.
      `dark.txt`: the valve warden a crown of three valve flaps, a toothed bone jaw, a heart chamber in its chest
      and a vein hook; the clot slinger a leech mouth with tendrils; the pulse singer a heart beating over its
      hood; the clotmite a drop of blood with eyes. Same rigs and sizes; the blobs' `TOPS` 12 → 13.
    - Left: the Skyfold's open-land enemies (Giantsfall's in sky colors), the Brass Reach's and Giantsfall's
      recolors, and the blobs of the Duskmere dungeons (the sudling recolored).
96. **Four Skyfold enemies of their own** (2026-12-29), plan item 3.
    - The Skyfold's sixteen are Giantsfall's in sky colors, and two pairs shared one body inside the land
      (gustwing and driftray the ribwing, stormcrow and gildhawk the skullcrow). `sky.txt` now draws the
      driftray as a manta (horn fins, white belly, whip tail; fins for wings, a flat side view) and the
      gildhawk as a hawk (hooked beak, barred chest, fan tail, fingered wings; its side view is still the
      crow's). The kite reaver has an aviator's cap, goggles, ear flaps and a red scarf, and its spear
      flies a diamond kite; the windwright a wide hat with a pinwheel (head 3 px taller, `TOPS` 9 → 6).
      The driftray's `TOPS` 7 → 8.
    - Left in the Skyfold: the other twelve (thistle beetle, mistfox, cloudling, bloomwarden, storm goat,
      rodkeeper, sunmite, sunwarden, zephyr, windcaller and the two kept birds) are still Giantsfall shapes.
97. **Skyfold trees with shapes of their own** (2026-12-29), plan item 3.
    - The gilt tree (Zenith) and the blue birch (the Open Blue) were round balls on a pole like the cloud tree,
      and their two variants nearly the same. `art_scenery_sky._gilt_tree` is now a forked trunk under flat
      tiers of gold leaf like a sunshade (one tier, or two); `_blue_birch` a tall slim birch with small leaf
      clusters up the trunk (two different arrangements). Same atlas slots, so no land rebuild.
    - Left: the cloud tree's two variants are still near twins.
98. **Rock under the Skyfold's islands** (2026-12-29), plan item 3.
    - The islands' south edges met the sky like a lake shore. Under every edge over open sky (not under
      bridges) `LandBuilder._paint_undersides` lays an `Underside` layer (z -1, over the sky): rock hanging up
      to three cells, earth and roots at the top, banded and darker toward a jagged bottom, a root or two
      hanging out. Tiles in atlas row 33 (`art_outdoor._underside`: depth × ends, the profile repeats every
      tile so neighbours meet and narrows to a point at an end). Only lands whose `SEA_ROW` is the sky.
    - Stepped (diagonal) edges come out as a row of points rather than one face; it reads as crags.
99. **Boss sizes** (2026-12-29), plan item 3.
    - Measured every boss's standing frame (painted pixels) and put each dungeon's side by side. Three read
      too small for their place: the Thunder Ram (1126 px against its siblings' 1700), Gnawjaw (940, the
      smallest boss of all, beside the Burrows' Overburden at 2200) and Noonfall's Last Spark (872).
    - `BossCanvas.grow` scales a whole model about its feet (positions and radii) without touching its
      numbers; set it first thing in a model. The Ram is drawn at 1.3 (now 1844 px), Gnawjaw and the Last
      Spark at 1.25 (1412 and 1328). `TOPS` updated (43 → 32, 25 → 16, 42 → 31).
    - The Last Spark's model read `BossPose.stride` (pixels, 5 when walking) as a 0-1 factor times 6, so
      its paws swung ±30 px and it hopped 10 px (an 83 px wide side view). Now it steps by `stride`.
    - Every dungeon's last boss is as tall as or taller than its lieutenants; the rest looked right.

100. **Druid and smith looks** (2026-12-29), plan item 3.
    - Both prebaked rows (class portrait and townsfolk) were one brown mass. The druid's long grey hair
      covered its whole body; now short grey hair, so the face, the moss mantle and the robe show, and the
      bark robe's middle seam is a green vine (`GearLooks._bark_robe`, also on the herbalist). The class's
      `default_appearance` in `data/classes/druid.tres` follows `ArtPuppets.BAKED`.
    - The smith was bald with bronze skin and bare arms over a brown apron: now warm skin, short black hair
      and a moustache, and an iron-grey shirt under the apron (`_smith_apron`).

101. **Class spread** (2026-12-30), plan item 4.
    - Boss seconds per clear, all six classes (warrior, ranger, mage, rogue, summoner, druid), before:
      Hollow 142/99/96/95/76/124 (1.9x), Hall 295/111/153/101/86/175 (3.4x), Stormloft 239/72/118/79/62/130
      (3.9x). The dungeon bot now says where each fight's time went (walk, swing, ranged, charge,
      telegraph, dodge) and what each skill dealt, and every bot ends with a `STATS` line (attack, magic,
      crit chance and multiplier). That showed three bot faults behind most of the gap:
      - The bot took every talent in its class's part of the wheel, the two trade-off capstones too: the
        warrior wore crit gear under Iron Vow ("no crits"). Talents whose text says ", but" are a person's
        choice now; the bots take them only from `build=`.
      - Melee tapped attack every 0.32 s and ranged every 0.3 s, whatever the class: attack speed never
        showed. Now both press again as the swing or shot ends (`autoplay_pace.gd`), never faster than a
        person mashes (0.2 s).
      - It swung only within 18 px of an enemy's middle, which a big boss's body never lets it reach: the
        reach now grows with the enemy's hurtbox.
    - Then the warrior was still last (its hits average about 1.5x with crits against the rogue's 4x, and
      it walks in and out of telegraphs): it grows 3 attack a level (`data/classes/warrior.tres`; casters
      grow 1 magic). Swinging as fast as the rogue (1.4) was tried and gave 3%, so it stays at 1.15. The
      ranger, fastest everywhere, shoots a little slower (class `shot_time` 0.2 -> 0.23).
    - After: Burrows 81/70/64/78/69/77 (1.3x), Hollow 105/96/91/94/92/102 (1.15x), Tombs 108/95/133/95/103/132
      (1.4x; the mage died 5 times), Long Winter 169/110/165/166/152/177 (1.6x), Hall 179/102/160/153/159/179
      (1.75x), Behind the Eye 177/92/149/132/144/156 (1.9x), Stormloft 138/75/143/107/99/129 (1.9x). The ranger is
      the fastest from the mid-20s; the warrior and druid the slowest. A Broken Crown hunt (60 s, no level or gear
      given): warrior 681 XP a minute, druid 799, mage and rogue 903, summoner 953, ranger 978.
    - The same build varies by up to a fifth between runs (gear rolls); compare with `seed=`.

102. **XP holes** (2026-12-30), plan item 4.
    - A new baseline: every region, six classes, one 60 s hunt each (276 runs). Since history 70 (quests carry the
      levels) the hunts pay about a third of the old tables' XP, so the holes were measured again, as minutes of
      hunting a level (the XP to the next level over the median XP a minute).
    - XP per camp turned out about even between regions of the same level (enemy XP by level; the later lands'
      camps were placed by one rule, 18 a region): most holes are walking, from the region's shape and where
      its waystone stands. Fixed by more enemies in the camps there (a third member, a copy of the first, in
      camps of two; nothing moved): every one in Ribgate, the Skullcap and the Long Trench, every other one in
      Blossomdeep, Pinefall and Crowgate, all of Thunderroot's, and the Skullcap's camps of one got a second.
      The Kite Isles had only 8 camps around the town, and the bot ran out of them: two more on the open turf
      at its edges (no more fit outside the town and the house plot) and two camps grown.
      The Long Trench's camps name their members with short consts (`tide_layout.gd`) to stay on one line.
    - Minutes a level, before -> after: Blossomdeep (8) 13.0 -> 11.9 (Ashen Ridge 9.9), Thunderroot (14) 17.3
      -> 15.5 (Redstep Mesa 13.9), Pinefall (15) 21.6 -> 15.7 (Applemere 16.5), Crowgate (21) 25.5 -> 19.6 (White
      Stair 20.6), Long Trench (27) 30.4 -> 20.6 (Mothwood 21.6), Ribgate (29) 28.7 -> 24.5 (Smokeflats 20.2), Kite
      Isles (34) 38.5 -> 24.8 (Idle Works 20.1), the Skullcap (35) 40.5 -> 29.0 (Boilerheart 23.5; Heartpit, 38,
      is 37). The Brass Reach is the most generous land from 29 on.
    - One 60 s hunt from one waystone is a rough measure: the same region moves by a tenth between runs.
    - Left: the Skerrows still have no dungeon from level 4 to 8.

103. **Companions in the fight** (2026-12-30), plan item 4.
    - Enemies never went for the hound or the treant, so they were free damage, and both vanished behind a big
      boss (y-sorted under its picture). Now an enemy a companion hits turns on it for a while (`Enemy.taunt`:
      `distance_to_target`/`direction_to_target` aim at the companion while `focus` lasts): the hound 2 s
      (fragile, and the ranger's interrupt), the treant 4 s (it is meant to hold them). Bosses keep their eyes on
      the hero. A companion standing just above an enemy at least 14 px wide draws in front of it (z 1).
    - Bots, before -> after: Hall ranger 102 -> 101 s of boss fights, druid 179 -> 176; Stormloft 75 -> 67 and
      129 -> 123; no deaths. Hunts (60 s): Broken Crown ranger 978, druid 903 XP a minute; Mothwood 1248 and 764.
    - Tests: `test_companions.gd`.

104. **What hunting pays against what things cost** (2026-12-30), plan item 4.
    - The hunt bot counts money (`autoplay_ledger.gd`): coins, and what the loot would sell for (gear, materials,
      the rest), as `gold_min`. `tools/economy.gd` reads every shop, recipe, plot, room, piece of furniture and bed,
      prices it in minutes of hunting at its level (`INCOME`, from the bot) and looks for money loops (a recipe whose
      bought inputs cost less than it sells for: none in 784).
    - Measured (45 hunts and 22 gathering runs of 60 s, a warrior, everything sold): about 50 gold a minute at level
      2, 200 at 10, 700 at 20, 1500 at 30, 1800 at 40, 2500 at 50. Coins are a fifth of it; the rest is selling. Noisy
      (one gear drop can be half a minute's worth); gathering runs pay about as much as hunting.
    - Nothing cost more than 25 minutes of that; a plot cost about one minute, every room together 25 minutes at
      level 4 and two at 20. The house was meant as the long goal (the note said 1500 gold by level 9 from quests,
      and never counted hunting). Now: a plot is ten minutes at its land's level (900 gold in the Hearthlands to
      19000 in the Skyfold), rooms x10 (800 to 4500), furniture and garden beds x5, moving the house 500.
    - Left as they are: potions, food and arrows cost seconds (the potion cooldown is the limit), and crafting's
      gold and bought inputs are a few minutes. Real play earns less than the bot (selling trips, walking, bag
      space), so a person will find these prices higher; retune `INCOME` when someone has played.

105. **The Hundred Nights** (2027-01-01), user: "yes, start in the skyfold". The Skyfold's second dungeon, 46–47, four
    bosses, `nights`. Door: the gate in Zenith (`zenith_gate`), whose arch now shows night; a path leads there
    from Sunstep.
    - Files: `nights_layout.gd`, `nights_content.gd`, `nights_items.gd`, `boss_models_nights.gd`, `art/nights.txt`,
      `enemies/nights.txt`, `music/nights.txt`. The map is a ring: two sides of the same length, each with a
      lieutenant off it, the third at the top; any two open the Evening Door into the middle.
    - New: theme `nights`, liquid `night`, twelve props, the night porter (melee), star pitcher (ranged), moon
      clerk (caster, mends and hits) and nightcap, all drawn for it; no enemy is a recolor.
    - Gear: Evenguard (plate: a tenth less damage taken, harder on the unhurt) and Nightloom (cloth: shorter
      cooldowns, harder from afar), one piece of each per boss, 8 weapons, 3 ranged, all epic. No legendaries: the raid's.
    - Bots (level 47, gear 3, six classes): no deaths; seconds a boss 27/26/26/30 (ranger) to 47/52/50/55
      (warrior) and 47/60/36/51 (rogue). The last boss fell about as fast as the others, so
      it went 112000 -> 126000 life after that, and the Comet 95000 -> 100000. With gear 2 and those numbers: 27-86 s, no deaths but the mage's (7, and time ran out at the last boss).
    - `build_content.gd` gave the warrior +1 attack a level and the ranger no `shot_time`, so a rebuild undid
      history 101's class tuning; the generator now has both numbers.
106. **The Eye of the Storm** (2027-01-01), user: "merge it and start on the raid". The Skyfold's raid, 49–50, four
    bosses, `gyre`, one run a day. Door: the Last Post (`last_post`), now a wheel of cloud with a calm hole in it.
    - Files: `gyre_layout.gd`, `gyre_content.gd`, `gyre_items.gd`, `boss_models_gyre.gd`, `gear_looks_gyre.gd`,
      `art/gyre.txt`, `enemies/gyre.txt`, `heroes/gear_gyre.txt`, `music/gyre.txt`. The map is a pinwheel: the
      village in the middle, three arms to three lieutenants, two short cuts between arms; any two open the way north.
    - New: theme `gyre`, thirteen props, the runaway weathervane (melee), hailmonger (ranged), forecaster (caster,
      mends and hits) and stray umbrella, all drawn for it; four bullet looks (hailstone, shingle, ribbon, gust).
    - Gear: 16 epic armor pieces in three sets (Anchorhold, Galerunner, Weatherwise), 11 epic weapons and the 24
      tier 6 legendaries: two weapons and two armor pieces a class, added to the classes' legendary sets.
    - Bots (level 50, gear 3, six classes): no deaths; seconds a boss 31/24/27/33 (ranger) to 60/59/62/67
      (warrior). Life went up after the first runs: 122/114/112/146 -> 128/124/126/180 thousand. With gear 2: 39–153 s,
      no deaths but the mage's, who lost four tries at the Long Wind and did not beat it.

## Design decisions and why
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
- **Mining and Blacksmithing** (`tools/content/mining_content.gd`):
  - Ore: iron, coal, obsidian, raw amber, red gold at Mining 1/3/6/8/12, 15/24/45/80/110 XP;
    a rich vein gives 3–5 ore and 2.5 times the XP. Gems: 4–8% per vein, three times that in rich ones.
  - Improving takes one bar for the first step, two and three for the next (common and uncommon iron,
    rare steel, epic and legendary obsidian; tier 2 amber, epics red gold).
  - A reroll never gives the same bonus back, so a gem always changes something.
- **Skinning and Leatherworking** (`tools/content/leather_content.gd`, `armor_hide.gd`):
  - Hides at Skinning 1/2/3/5/7/10/12 for 8/11/14/22/32/45/60 XP, about half a vein's: beasts are fought
    anyway. Six pieces of a set take 24–30 hides.
  - Epic leather needs fine hides: 5% a skin, times the knife's luck (1/1.5/2/3/4), and always one from a
    beast that is a dungeon boss (Gnawjaw, Brassback, the Lotus Matron).
  - Patch: 2 hides, +2 defense (Leatherworking 3) on tier 1 gear, +4 (9) on tier 2.
- **Fishing** (`tools/content/fishing_content.gd`):
  - Fishing 1 to 11 for 10–120 XP, two thirds of a vein's. About 6 seconds a catch with the old rod.
  - The float stays under for 0.7 s. One in eight is a big one: three fish, twice the XP. Eels,
    cinderfins and carp always fight. Cinderfins live in lava and need an obsidian or red gold rod.
  - One catch in 20 is something else (gold, a gem, an old bag); better rods find up to four times that.
  - The others that bite: common ones 25–60 to the main fish's 100, rare fighters 7–10 (18 for the squid).
- **Cooking** (`tools/content/cooking_content.gd`):
  - One meal at a time, for ten minutes, so a dish is a choice and not a stack. Eating is for after a
    fight (35% of life over 8 s); potions stay the thing to drink during one.
  - Bonuses are about a tenth of a hit or of life at the dish's level: +4 life or +1 attack at the start,
    +10 life, +4 attack and magic and 3% crit for the best one (Cooking 15).
  - Beasts leave food 30–60% of the time, apart from the loot table and the hide. A dish sells for a fifth more than
    what is in it, so cooking bought things for gold loses money.
- **Camps** (`tools/content/camp_content.gd`):
  - Tent: 3 hides, 4 silk, 2 firewood, Leatherworking 2. Full camp: the tent, 6 lurker skins, 8 silk, 3 coal,
    Leatherworking 5. The Skerrows make both from fleece and moorcotton. Lighting the fire and each rest take
    one firewood; a pile gives 1–2 and is back after two minutes, so wood is a small chore, not the limit.
  - The limit is time: six in-game hours awake (5 minutes) between rests. Awake time is what veins, herbs and
    raid days are measured in.
  - Well rested is +10% XP from kills for ten minutes; the rack makes a meal last 15 minutes instead of 10.
  - No fast travel to a camp (waystones keep their job) and none in dungeons.
- **Houses** (`tools/content/home_content.gd`):
  - Plots 150 g (Hearthlands, Skerrows), 300 (Greenmaw, the cleared acre by Vinewharf), 350 (Midwater), 500 (Amberlands). Cabin 80 g, kitchen 150, storeroom 200,
    workshop 320, trophy hall 450: 1200 g in all, with 74 timber, 66 stone, 7 iron bars, 5 steel bars and 2 garnets.
  - Bots take in 80–360 g in 150 s, counting everything they could sell, and they don't rest or read.
    How long a person needs for the whole house is not known.
  - It saves time and gives no power: bed without firewood and well rested, meals of 15 minutes, 24 more stash
    slots everywhere, all stations in one room.
  - A fallen tree: 2–3 timber, 2.4 s, back after 4 minutes. A vein: 1–2 stone on top. Four merchants sell
    timber (9 g) and stone (3 g) for whoever is short.
- **Farming** (`tools/content/farm_content.gd`):
  - Vegetables at Farming 1–12: 10–32 in-game hours (8 to 27 minutes) dry, half that watered, 25–145 XP. Herbs at
    2–15: 24 hours, 2–4 of them, 30–200 XP. The soil stays wet for 12 hours.
  - A bed: 3 timber, 2 stone and 75, 125, 200, 300, 450, 650 gold for the first to the sixth on a plot (x5 in history 104).
  - A harvest sells for 8–30 gold a bed, two to four times its seeds: less than hunting pays in the same time.
  - One harvest in 16 is a prize (twice the crop and XP); three in ten leave a sack of compost (two more next time).
  - A wild herb drops its seeds one time in eight.
  - Dishes keep the rule of Cooking: about a tenth of a hit or of life. The Harvest Supper (Cooking 15) has the
    most life and defense together.
- **Talent wheel:**
  - Points come from levels and from the skills you fight with, so using your weapon also
    grows the wheel. Smithing, Gathering and Alchemy give none.
  - Buying a far spot buys the path to it; refunds are free and drop what gets cut off. Trying
    builds should cost nothing while numbers still move.
  - Cooldown talents stop at 40% of the original and buffs at 70% uptime (`SkillTuner`).
  - Glyphs are drawn at runtime (`TalentGlyphs`), not in the atlas.
- **Drop rates** were lowered on purpose (user request). Potions are now scarcer, so the
  potion economy is the main thing to watch.

- **Art is generated from text** (`tools/build_art.gd` + `assets/_source/`), like the levels:
  reproducible, diffable, and editable without a paint program. Aseprite is in the dev shell
  if hand-painting is ever wanted; export into the same slots.
- **The new atlas keeps the old slot roles** (floor at (0,4), warrior at (0,8)…), so the swap
  only changed one texture path in 66 files and no map moved. New art goes in free slots
  (see the slot map in `ART_PIPELINE.md`).
- **Blended terrain uses a dual grid** (one layer per terrain, offset half a tile) instead of
  Godot's terrain autotiler: 16 tiles per terrain instead of 47, generated, and the
  collision grid stays the plain square one underneath. The seam test in `test_art.gd`
  caught a 1 px step once (noise not quite 0 on the border); keep that window exact.
- **Hero frames are generated, not drawn**: one 16×24 drawing per character → 6 frames. It
  only works if the legs are alone on rows 19–22 (the elder's cane had to stop at row 18).
- **Readability rules that came out of the first in-game look:** keep floors quiet (the first
  floor had a pebble in every tile and showed a grid); the old grey stone slab tile read as
  random blocks where dungeons scatter it, so it became warm cobblestones.

- **Day and night** (`WorldClock`, `DayNight`):
  - Night is a cool blue dusk (zone tint × `NIGHT_SKY`), not cave-dark: enemies must stay
    readable outside the lantern. It's 20:00–05:00, about 7.5 of each 20 minutes.
  - Night is optional risk for reward: camps a level higher (+20% HP, +10% attack, +25%
    XP), extra night camps, and a herb you can only get then. Nothing is locked behind
    night except moonpetals (one potion tier that has a day-time neighbor anyway).
  - `set_hour()` moves inside the current day (06:00 to 06:00), so bots and tests can
    jump to night without touching raid lockouts. Resting came later (history 27, 51).
  - Night camps are listed after all day camps so `Camp1..N` names in tests stay put.
- **Living world:**
  - Level tag colors follow the XP rules, not raw danger: yellow means full XP, green
    means less XP, grey means almost none. Red/orange warn about stronger enemies.
  - Patrols walk on the roads only (roads are clear of trees), slowly (22 px/s leader,
    members at half speed) so you can see them coming. They stop while fighting; after a
    leash the members walk back to their spots.
  - Resting crosses 06:00 when you rest at night, which starts a new day and resets raid
    lockouts. Accepted: with six hours awake between rests a day takes at least about
    10 minutes of play instead of 20. Revisit if raids get farmed that way.

## Balance measured with the bots
The bots aren't players: they don't dodge bullets well, and they don't aim the mouse. Use
the numbers to compare classes and catch regressions, not as absolute difficulty.
- **Top-down Warden (level 4, no Echo):**
  - Rogue, Summoner, Druid: ~20 s.
  - Warrior: ~29 s.
  - Ranger and Mage lose. The top-down bot can't aim; ranged classes face where they walk.
- **Hub bot after the rarer drops:** the Warrior and Mage sometimes die in the dungeons
  (fewer potions).
- **Open-world hunts (phase 5, 180 s, zone's middle level, zone weapon):** median XP/min
  meadow 43, wood ~113, mire ~167, ridge 283 → 1.4 / 2.0 / 2.8 / 2.7 bot-minutes per
  zone. Casters and ranger near the median with ~0 deaths; warrior lowest (85–90%, less
  on the ridge); rogue at the median, 0–1 deaths. Reproduce: run the hunt modes for all
  classes (8–12 at once with `xargs -P`) and compare `xp_min`, `deaths`, `hits`.
- **Gathering (phase 6, "gather" hunts, 150 s, ranger/warrior/mage):** 4–5.6 harvests a
  minute (11–14 per run, every node reached); Gathering goes from the zone's herb level
  to the next one in one run (meadow 0 → 177 xp = level 3, wood → 5, mire → 7). Hunting XP
  while gathering: meadow ~32, wood ~85, mire ~117, ridge ~238 per minute (about a
  quarter below pure hunting). One meadow run's sunleaf (~21) brews 14 health potions
  for 14 gold (Brannoc sells them at 15 g each). Reproduce:
  `autoplay.gd -- 150 <class> <zone> gather` and compare `harvests`, `xp_min`.
- **Day vs night (phase 7, 150 s hunts, ranger/warrior/mage, same seed):** night XP/min
  meadow 41–49 → 62–70, wood 90–98 → 102–147, mire 122–163 → 173–245, ridge 190–279 →
  186–513 (about +40–50%: camps a level higher plus the night camps). Hits taken go up
  10–50%; deaths stay rare (2 of 12 night runs died, ridge ranger twice and ridge warrior
  once; by day the mire and ridge warriors died once each). The warrior gains least
  (wood +13%, ridge none, 57 hits). Reproduce: `autoplay.gd -- 150 <class> <zone>
  [night]`.
- **With patrols (phase 8, day, 150 s, ranger/warrior/mage):** XP/min meadow 45–54 (was
  41–49), wood 93–122 (90–98), mire 125–208 (122–163), ridge 202–355 (190–279): about
  +10–25% from the 6 patrols (more enemies, and the bot walks to where a patrol is). 0–1
  deaths per run; the warrior still trails (mire 125, ridge 202). The hub bot rests at
  Haven's fire (to nightfall), then clears the Burrows as before (14 kills, 0 deaths).
- **Class skills (phase 9, day, 150 s, all six classes, 4 zones, `noskills` vs with
  skills, same seed):** hits taken 520 → 387 (−26%), deaths 5 → 1, kills 979 → 1005.
  The warrior finally keeps up: XP/min wood 86 → 115, mire 109 → 167, ridge 169 → 356
  (deaths 4 → 0; Shield Rush closes gaps, Battle Cry doubles as defense). Rogue +15–20%
  in mire/ridge. Ranged classes and summoner/druid stay within ±10% (their XP is bound
  by how fast the bot finds the next camp, not by damage; single runs vary ±20%):
  ranger wood −23% and mage ridge −16% look like noise from different routes, not a
  loss. XP/min with skills: meadow 45–60, wood 88–120, mire 167–255, ridge
  322–356. Reproduce: `autoplay.gd -- 150 <class> <zone> [noskills]`.
- **Raid (8× HP Warden, level 9; bot with a rare weapon, Wisp Echo, 5 potions):** every
  class wins at level 8 and 9 in 34–70 s; with 1 potion about half die once.
- **Talent wheel** (ridge, level 9, 90 s, four or more runs each; wheel vs the old branches):
  Warrior 23–27 → 32–36 kills and ~316 → ~525 XP/min; Mage 29–34 → 31–32 kills and ~418 →
  ~454 XP/min. The bot's wheel hero also starts with combat skills at 15, the old one at 1;
  a Warrior with the skills but no talents got 25 kills. Warden at level 9: Warrior 33 → 29 s,
  Mage 32 → 27 s (one run each). Fights give about 12–20 melee XP per character XP, so expect
  ~25 points at level 9 and up to 78 at level 30 with both skills at 50 (118 at level 50).
- **Talent wheel, balance pass** (2026-12-24, level 8 in rare gear, one raid fight from its door,
  three seeds; seconds to win, Ashen Vow / Hollow Warden, "-" = no win):
  | | no talents (2 seeds) | before | after |
  |---|---|---|---|
  | warrior | 138 / - | 66 / 132 | 68 / 129 |
  | ranger | - / - | 59 / 105 (1 of 3) | 44 / 91 (1 of 3) |
  | mage | 89 / - | 45 / 86 (1 of 3) | 42 / - |
  | rogue | - / - | 59 / 108 (1 of 3) | 52 / 102 |
  | summoner | 73 / - | 25 / 48 | 29 / 57 |
  | druid | 66 / 126 | 47 / 86 | 44 / 79 |
  The Warrior's old lead is gone since enemies got tougher: talents double its damage, about as
  for the Mage, and it kills slowest but never died. So it was not nerfed. The Summoner's
  damage went up 3.6x from talents: Empowered Spirits now costs 30% bolt damage and Full Pack no
  longer adds a slot. Warding (mage) and Thick Smoke (rogue) got more survival.

**The Hollow** (2026-12-24, level 5, uncommon weapon, no armor, talents spent, 5 potions; one
or two full clears per class, `autoplay_dungeon.gd`): lieutenants (2900–3300 HP) fall in 17–48 s,
the summoner needs 11–13 s; the Regent (4800 HP) in 19–49 s. A clear takes the bot 140–300 s;
people will explore and take several times that. Deaths per clear: 0 for warrior, summoner and druid,
0–1 rogue, 1–2 ranger, 0–6 mage. Loot (3000 simulated heroes per class and set): 2 pieces of a
chosen set after 2.2 runs on average, 4 after 6 (9 of 10 heroes by run 10).

**The Burrows** (2026-12-24, level 3, common gear): every class clears it in 95–186 s; Gnawjaw
(1700 HP) 11–40 s, the Rootknot (1700) 11–39 s, the Overburden (3200) 18–42 s; one death in
all runs (rogue). Loot: 2 pieces of a set after ~2 runs, all 4 after ~7.

**The raid** (2026-12-24, level 8, full rare gear): Cinder Maw 7000 HP, Ashen Vow and Marrow Choir
8500, Hollow Warden 11000. Fights take 35–70 s (summoner 16–31), a clear 171–349 s. Warrior, rogue,
druid and summoner clear without dying, ranger with 0–1 deaths. The mage lost to the Warden in
every run at 13000 HP and defense 8; at 11000 and 6 it wins with a full run behind it, but still
dies 0–4 times (three runs). Loot: 2 pieces after ~2.3 days, 4 after ~6.7; ~13% for a legendary per Warden kill.

**Enemy life** (2026-12-24): most enemies of your level fell to 1-2 basic attacks. HP now comes from
`TOUGHNESS` in `enemy_roles.gd` (attacks to kill) times `HERO_HIT` (a basic hit per level): cave
spider 8 -> 34, cutter 22 -> 93, hollow shade 22 -> 87, sentinel 90 -> 283. Boss HP is unchanged.
XP per kill is up 8-60% and skill XP per damage down to match, so XP per minute stays close (meadow
~80-105, was ~60-90). Not raised: gold and loot per kill.

**Casts and interrupts** (2026-12-24, 500 s dungeon runs, seed 2, with the bot's interrupt and with
`nointerrupt`): a cast that gets through hits 2.2x (bosses 1.8x) with 35% more bullets. Hits
taken with / without: Hollow warrior 43/65, ranger 32/51, mage 24/72, rogue 27/80, summoner 12/18,
druid 38/69. Deaths over the Hollow and the raid, six classes: 10 with, 34 without. One run each,
and luck is large: the mage's raid went from 0 to 12 deaths between seeds of one build. The bot
kicks 0.5 s into every cast; people will miss some.

**Ranged weapons** (2026-12-24, against main; 90 s hunts at each zone's level, dungeon clears on
two seeds): casters' XP per minute 87-116% of before, ranger 83-193% (up most on the ridge, where the
bow and barbed arrows help; at level 10 it is 106%). Dungeon clears take about as long as before.
A ranger uses 50-60 arrows a minute, 240-390 per dungeon clear (plain: 3 gold for 25). A warrior
bot that shoots on the way in earns about 15-30% less XP per minute than one that only swings
(it stands still to shoot); without shooting they are as before. The rogue loses nothing. The mage's raid still
varies from 0 to 7 deaths between seeds.

**Gear tiers** (2026-12-24, level 9, best set of each rarity with random affixes, no
talents; average hit counting crits, and HP counting defense). Calculated, not played:
| Hit / HP | all rare | all epic | all legendary, with its set |
|---|---|---|---|
| warrior | 26 / 199 | 41 / 221 | 41 / 304 |
| ranger | 27 / 105 | 40 / 110 | 43 / 135 |
| mage | 32 / 58 | 39 / 75 | 46 / 88 |
| rogue | 28 / 130 | 45 / 139 | 54 / 144 |
| summoner | 30 / 54 | 38 / 78 | 41 / 90 |
| druid | 31 / 79 | 37 / 116 | 43 / 166 |
In 60 s bot hunts on Ashen Ridge (level 8) a warrior kills about 20 in any of the three:
walking between camps is the limit there.

Chance of each rarity in a gear drop (common to legendary): early zones 56 / 28 / 11.5 / 4 /
0.5%, from level 5 on 40 / 32 / 19 / 7.5 / 1.5%. Each of the Warden's two rolls: 8%
legendary, 23% epic.

**Cistern and Tombs** (2026-12-24, levels 12 and 14, full rare tier 2 armor and no dungeon loot, 6–7
potions; `autoplay_dungeon.gd`, about 40 clears while tuning, so a few runs per class on the last
numbers): lieutenants (7000–9600 HP) fall in 14–50 s, the Cupbearer (12500) in 25–47 s, the King
(15000) in 26–56 s. A clear takes the bot 130–330 s. Deaths per clear: 0 for warrior, rogue, druid and
summoner; ranger 1–2 in the Cistern and 1–5 in the Tombs; mage 0–15 and 5–10. Like the older dungeons,
the mage's result depends mostly on luck.

**Belfry and Gullet** (2026-12-25, levels 9 and 12, full rare armor of their tier; one clear per class):
every class cleared both. Belfry: lieutenants (7000 HP) fall in 15–45 s, the Thirteenth Bell (9500) in
22–35 s, a clear takes 130–220 s; one death (mage). Gullet: lieutenants (7200–7600) in 12–33 s, Old Hunger
(12500) in 24–35 s, a clear takes 165–240 s; two deaths (ranger). Next to them the same day: raid bosses
19–55 s, Cistern 16–38 s, and the ranger got stuck dying to the Cupbearer.

**Amberlands** (2026-12-24, 200 s hunts at each region's level, tier 2 gear). Baseline: Ashen
Ridge, 300 s: warrior 71 hits taken / 1 death / 342 XP per minute, ranger 26 / 1 / 496, mage
47 / 4 / 456.
| Region | hits taken / deaths / XP per minute |
|---|---|
| Coast | mage 12 / 0 / 350, warrior 18 / 0 / 318 |
| Palmshade | rogue 24 / 0 / 460, mage 20 / 1 / 470 |
| Gildsand (before `steady`) | warrior 16 / 0 / 556, mage 19 / 0 / 540 |
| Mesa | warrior 32 / 0 / 555, ranger 13 / 0 / 818, mage 15 / 1 / 702, rogue 34 / 1 / 749 |

One run each, so read them loosely. A level takes 1.2–1.8 bot minutes. `HERO_HIT` from level 10
on is what the bots' heroes hit for in tier 2 gear.

- **Mining ("gather" hunts, 90 s, one run each):** 7–9 harvests a minute, 4–8 of 10–14 a vein. A bot that
  stops for everything earns 24–75% of the hunting XP (meadow 49 against 81 a minute, dunes 426 against
  739, mire 98 against 407), so gathering costs levels; one seed each, so read them loosely.

- **Skinning ("gather" hunts, 90 s, one run each):** no deaths; 5 bodies of 15 kills on the meadow, 8 of 12
  in Palmshade, 7 of 10 in the dunes, but only 0–2 in the wood and on the ridge, where beasts are one
  camp among others. The bot's harvests a minute stay at 9–12 with herbs and veins.

- **Fishing ("fish" hunts, 90–120 s, one run each):** 3–12 catches a minute where there is water, and
  a sixth to a half of the hunting XP while at it (meadow 15 against 81 a minute, coast 61 against 465,
  ridge 189 against 423). The mage died once in Stormshoal. Redstep Mesa has no water. The bot
  always knows when to press, so a person will catch less.

- **Meals (120 s hunts, one run each, with and without):** XP a minute 462 → 506 on the ridge (warrior, Cinderfin
  Skewer), 293 → 331 in the mire (mage, Squid in Ink), 219 → 221 in the wood (ranger, Hunter's Stew), 647 both
  times in the dunes (warrior, Sail Fillet). No deaths. One run each, so read it as "a little", not more.

**The Skerrows** (2026-12-24, 60 s hunts, one run each, next to an older region of about that level):
| Region | XP per minute | compare |
|---|---|---|
| Driftholm, level 2 | warrior 61, summoner 78 (1 death) | meadow 86, 66 (1 death) |
| Kelpmoor, 5 | mage 276, druid 255 | mire (6) 382, 343 |
| Bellcliff, 7 | ranger 416, mage 366 | ridge (8) 639, 549 |
| Stormshoal, 10 | rogue 519, warrior 342 | coast (9) 508, 377 |

**The Greenmaw** (2026-12-25, 150 s hunts, one run each, rare gear of the region's tier): 16 hunts, 3 deaths
(ranger, warrior and mage once each: two in 50 minutes would be more typical than none).
| Region, level | XP per minute | compare |
|---|---|---|
| Fernreach, 5 | warrior 197, mage 214, rogue 223 | Kelpmoor (5) 255–276 |
| Blossomdeep, 8 | warrior 327, summoner 336, ranger 404, druid 404, mage 422 | ridge (8) 549–639 |
| Drumhollow, 11 | mage 542, rogue 560, druid 575, ranger 608 | Palmshade 460–470, dunes 540–556 |
| Thunderroot, 14 | ranger 656, mage 782, warrior 802, summoner 946 | Mesa (14) 555–818 |

**The Honeyed Door and the Rootvault** (2026-12-25, full runs from boss to boss in the gear their levels
suggest, `autoplay_dungeon.gd`):
| Dungeon | lieutenants | last boss | tries lost |
|---|---|---|---|
| Honeyed Door, all six classes | 15–50 s | 20–49 s | ranger 0–5, mage 1–3, the others 0–1 |
| Rootvault, all but the ranger | 13–37 s | 17–38 s | 0 at bosses, the mage once to a camp |
| Rootvault, ranger, 7 runs with these or nearly these numbers | 13–31 s | 26–35 s | 4 cleared, 3 stuck at the Taproot |

The Taproot started at 17500 HP and is at 13200, with weaker shots, fewer spikes and one helper at a time.
The ranger's runs differ even with the same seed: it loses once its potions are gone, as it does at the
King of Hours and Old Hunger.

**The Kiln** (2026-12-26, `autoplay_dungeon.gd`, level 15 in fitting gear):
| Who | the Caught Noon | notes |
|---|---|---|
| warrior, rogue, summoner, druid, mage | 18–63 s | every class cleared full runs |
| ranger, two full runs after easing | 28–30 s | one try lost |
| ranger, straight to the last boss, 4 runs | about 57 s | 3 won, 1 lost with the boss at 26% |

Life: Old Bellows 11400, Sister Vitrine 10200, the Twelfth Attempt 11600, the Caught Noon 15400. The last
two were eased because ranger bots got stuck at them.

**The Russet Marches** (2026-12-26, 60 s hunts, one run each, six classes per region): 24 hunts, 3 deaths
(the mage twice and the ranger once, all in Applemere). To the next level: 1143 XP at 15, 1810 at 20, 2424 at 24.
| Region, level, gear | XP per minute |
|---|---|
| Applemere, 15, rare tier 2 | warrior 868, druid 978, mage 991, rogue 1161, summoner 1299, ranger 1456 |
| Bannerfield, 18, rare tier 3 | druid and mage 1234, warrior 1315, rogue and summoner 1641, ranger 1928 |
| Crowgate, 21, rare tier 3 | warrior 1072, druid 1468, mage 1543, rogue 1572, ranger 1718, summoner 1861 |
| Broken Crown, 23, epic tier 3 | warrior 2079, druid 2376, mage 2560, ranger and rogue 3012, summoner 3178 |

**The Rimelands** (2026-12-26, 60 s hunts, one run each, six classes per region): 24 hunts, 1 death (the mage in
Pinefall). The first round paid about a third less than the Marches, so every region got more camps.
| Region, level, gear | XP per minute |
|---|---|
| Pinefall, 15, rare tier 2 | druid 592, warrior 618, mage 914, rogue and summoner 1014, ranger 1421 |
| Glasswater, 18, rare tier 3 | warrior 981, druid 1124, rogue 1222, mage 1250, summoner 1352, ranger 1650 |
| White Stair, 21, rare tier 3 | druid 915, mage 1271, ranger 1386, rogue 1592, warrior 1774, summoner 2392 |
| Stormcrown, 23, epic tier 3 | druid, mage and warrior 1441, summoner 1787, ranger 2196, rogue 2438 |

**The Muster Barrow and the Crownless Hall** (2026-12-26, full runs, `autoplay_dungeon.gd`, level 19 and 25):
| Dungeon | lieutenants | last boss | tries lost |
|---|---|---|---|
| Muster Barrow, all six classes | 19–38 s | 25–46 s | the mage up to 5 at the last boss, the others 0 |
| Crownless Hall, all but the ranger | 13–65 s | 27–73 s | 0 |
| Crownless Hall, ranger, 4 runs | 20–40 s | 31–41 s | all cleared, two runs without a loss, one with 3 and one with 5 |

Life: Tally and Both Sides 21000, the Unburied War 28000; Sippet 42000, the Herald 40000, the Portrait 38000,
Nobody 52000. The first numbers (13000–28500) were half to two thirds of that and fell in 8–20 s: heroes of tier 3 grow
faster than `HERO_HIT` says, because crits, talents and sets multiply. The ranger died to the puddles of
the Portrait and Nobody, which it stands in, so those were weakened rather than the shots.

**The Breathing Hole and the Long Winter** (2026-12-27, full runs, `autoplay_dungeon.gd`, level 21 and 26, without
loot of these or later bosses):
| Dungeon, class | lieutenants | last boss | tries lost |
|---|---|---|---|
| Breathing Hole, all but the mage | 21–53 s | 26–62 s | 0 |
| Breathing Hole, mage, 4 runs | 25–43 s | 37–43 s | 0 to 6, most at the last boss |
| Long Winter, warrior, rogue, summoner, druid | 16–72 s | 24–85 s | 0 |
| Long Winter, mage, 4 runs | 27–41 s | 32–49 s | 0 to 1 at the last boss |
| Long Winter, ranger, 4 runs | 24–33 s | 46–53 s | 2 to 6, nearly all at the last boss |

Life: the Skipper 27000, the One That Got Away 25500, the Breather 33000; Heel 44000, the Host 45000, the clock
42000, Winter 54000. Winter began at 62000 and the ranger never beat him. The bot has its potions for one try only,
so a lost first try often means several. The final numbers of Winter were run again with the ranger, mage, druid,
warrior and summoner; the rogue's are from one step earlier, against a harder Winter.

**The Unsinkable and the Drain** (2026-12-27, full runs, `autoplay_dungeon.gd`, level 26 and 29, without
loot of these or later bosses):
| Dungeon, class | lieutenants | last boss | tries lost |
|---|---|---|---|
| Unsinkable, all six | 21–80 s | 25–84 s | 0 |
| Drain, all but the ranger | 23–95 s | 31–97 s | 0 |
| Drain, ranger, 3 runs | 28–52 s | 49–64 s | none, three (lieutenants), and one run that never beat the last boss |

Life: Clinker 54000, Encore 50000, the Captain 66000; the Stopper 60000, Limescale 56000, the Tangle 55000, the
Thirst 64000. The ship's bosses began a quarter lower and fell in 15–25 s. The Thirst began at 72000 with harder
slams, and the ranger never beat it on what potions were left. The Drain's rows for the classes other than the ranger
are from before that easing (the mage was run again: 37 s).

## Known issues / weak spots
- The Eye of the Storm: only bots have played it and its music was not heard by ear. The mage bot does not beat
  the Long Wind in gear below epic.
- The Hundred Nights: only bots have played it and its music was not heard by ear. The mage bot dies there in
  gear below epic.
- The Stormloft: only bots have played it; its floor reads as brick; the mage bot loses the Ram or the Bolt
  on some seeds and wins the retry.
- The Skyfold: only bots have played it and the music was not heard by ear. Island edges read a bit like lake
  shores (no rock underside under them); three of its fishing boxes are smaller than asked.
- The Unsinkable and the Drain: only bots have played them, and their music was not heard by ear. The ranger at the
  Long Thirst still loses often once its potions are gone.
- The Breathing Hole and the Long Winter: only bots have played them, and their music was not heard by ear. The
  mage at the Breather and the ranger at Winter need a few tries. The warrior's fights are the longest (a minute or more).
- The Crownless Hall is harder for the ranger than history 58 says: without the Hall's own loot, two bot runs
  lost 11 and 14 tries and never beat Nobody. Life or cooldowns in `hall_content.gd` are the knobs.
- The Rimelands: only bots have played it and the music was not heard by ear. Hunting XP is near the Marches'
  since history 102.
  Pinefall shares Thawmouth's tune, Stormcrown the White Stair's.
- The Muster Barrow and the Crownless Hall: only bots have played them, and their music was not heard by ear.
- The Russet Marches: only bots have played it and the music was not heard by ear. The Broken Crown pays the most
  hunting XP of its levels (15 minutes a level against 16 to 20), partly because the bot wears epic gear there. Applemere shares
  Windfall's tune, the Broken Crown Bannerfield's.
- Dungeon balance (history 85, 101): the mage dies most (Gullet, Tombs, Kiln, Breathing Hole). Older "the ranger runs
  dry" notes were a bot without potions.
- The Greenmaw: Blossomdeep still pays about a sixth less hunting XP than Ashen Ridge (history 102);
  Fernreach shares the town's tune and Thunderroot shares Drumhollow's. The music was not heard by ear, no person has
  played it. The same goes for the music of its two dungeons
  and of the Kiln, which only bots have played.
- The Skerrows: no dungeon before level 8, so from level 4 to 8 the other lands give better loot; Driftholm and its
  town share a tune, and so do Kelpmoor and Stormshoal. Not heard by ear or played by a person.
- The Belfry and the Gullet: bots fight at full gear, so the bosses are shorter than the minute they were
  meant to take, like in the older dungeons. Their two pieces of music were not heard by ear.
- The bite window, the fight, the fish prices and the size of the dishes' bonuses are guesses no person has
  tried; the fishing and cooking sounds were not heard by ear.
- The bag's Skills list has two columns of seven, all taken (XP and 13 skills): the next skill needs another layout.
- Whisperwood and Ashen Ridge give few hides an hour (see the skinning numbers); more duskfang and ashscale
  camps in `world_layout.gd` would fix it. Leather costs are guesses.
- Camps: the bots don't camp, so costs, the rest limit and the 10% XP are guesses no person has tried, and
  the three new sounds were not heard by ear. In the thickest woods a full camp takes some looking.
  Branches are picked again after a reload, like the other nodes.
- Houses: no bot buys or builds, so prices are guesses, and the home music and the new sounds were not heard by
  ear. Midwater has only three fallen trees. Nobody lives in the house but you.
- Farming: no bot farms, so growing times, prices and XP are guesses, and the four garden sounds were not heard by ear.
- Smithing costs and vein XP are guesses too; no bot crafts its way up yet.
- The two Amberlands dungeons are hard for the ranger and the mage (King of Hours, Cupbearer). Knobs:
  `phase_cooldowns` and the pattern damage in `tombs_content.gd` and `cistern_content.gd`. A run gives
  two or three levels, like the older dungeons.
  Druid and summoner ran only before the last balance pass. Coast and Palmshade share a tune, and
  so do Gildsand and the Mesa. None of it was heard by ear or played by a person.
- Ships take heroes of any level; the captain only asks twice.
- Midwater has no bot mode and no shop gear of its own; its music was not heard by ear.
- All dungeons: the ranger kills bosses fastest from the mid-20s (about 1.9x the warrior, history 101), the mage dies
  most. Balance comes from bots at one level per dungeon. A drop left on the floor is lost if you die or leave.
- For the warrior the bow is for foes they can't reach,
  not for more damage. The "Gear tiers" table predates the ranged slot.
- The raid is hard for the mage and the rogue (3 and 6 bot deaths in the last runs). Knobs:
  `SPELL_POWER`, `BOSS_POWER`, `TOUGHNESS` in `enemy_roles.gd`.
- Enemies never hunt the hound or the treant, and both hide behind big bosses.
- `build_dungeons.gd` rewrites every dungeon scene, partly with new ids only; pass an id
  (`-- burrows`) to build just one.
- The raid's ash floor and dark monsters are a little dim.
- Legendary gear and its sets are a first draft: the raid has not been retuned for them.
- The mage lost all three Warden fights from its door (level 8, no loot from the run); the ranger
  won one of three. The bot can't aim or dodge well, so check with people first.
- The bot can't judge builds: it buys the class talents, then its own wedge.
- Tall trees fade when the hero is behind them (history 88), but enemies and bosses behind a crown
  are still hidden.
- Nothing but enemy levels warns you at the High Pass.
- The bot's test room still uses the old square walls (it's a dev room).
- The sound and music were never tuned by ear (history 38). Godot may print "resources still
  in use at exit" when it quits while sounds play; nothing is lost.
- The top-down bot can't aim ranged attacks (should fake mouse input).
- Mage is fragile in packed rooms.
- XP curve and drop rates are first guesses; they need human playtests.

## Ideas not done yet
- Art follow-ups (attack frames; see `ART_PIPELINE.md`). Lighting ideas:
  glowing projectiles that light the floor; the Warden's glow could flare on its roars.
- Talent wheel: saved builds.
- Audio follow-ups: more takes of the common blows, a theme per dungeon boss, victory music,
  gamepad names on the keys page.
- Class skills follow-ups: skill-specific hit effects
  (bursts reuse the plain projectile look), the bot never uses Blink to escape well (it only blinks when
  already facing away).
- Crafting, next steps: Alchemy beyond healing (buffs, mana once spells use it); nodes that
  remember being picked across a reload.
- A "transmog"-style look override; accessory slots; affixes that suit the
  weapon (a wand can roll attack).
- Open world: the plateau edge could read more clearly from the sides.
- Day/night follow-ups: fireflies or stars; night-only drops or quests beyond Wren's.
- Living world follow-ups: patrols that cross between zones or visit outposts; a bigger
  minimap toggle; showing undiscovered parts of the map as fog.

## Parked on purpose
- **Hardcore mode** (delete the save on death): taken off the roadmap for now (user
  decision, 2026-12-21). `GameState.hardcore` and its save field still exist but nothing
  uses them. Don't build it unless the user brings it back.

## Testing tips
- Release builds (`tools/export.sh`): one file each, the data packed inside; `tests/`, `tools/`, `docs/` and
  GUT are left out. ItemDB and QuestDB already strip `.remap` when they list folders, so a new folder scan
  must do the same or it finds nothing in an export. The exported game shares `user://` (saves, settings)
  with `godot --path .`. To look at a build on NixOS, run it through `steam-run` (it hides `/tmp`, so write a
  `--write-movie` into `.tmp/`). The Windows build has not been run (no Wine here).
- The web build is single-threaded (`variant/thread_support=false`) so it needs no COOP/COEP headers and works
  on itch.io or any static host; the game starts no threads, so nothing is lost. It runs on the Compatibility
  renderer (WebGL 2) and saves `user://` in the browser's IndexedDB, apart from the desktop saves. About 160 MB
  (120 MB pack + 40 MB engine). Headless check that worked: nixpkgs `chromium --headless=new
  --enable-unsafe-swiftshader --use-angle=swiftshader --virtual-time-budget=60000 --screenshot=...`.
  WebGL refuses textures past its max size (8192 on SwiftShader and many laptops, 16384 on most desktop
  GPUs): `world_atlas.png` is 256x8192 at 16x512 slots, right at the limit, so it must not grow taller;
  it is 32 columns wide since the Skyfold (512x8192).
- Integration tests instance real scenes (`add_child_autofree`) and drive input with
  `Input.parse_input_event`.
- When a bot or test misbehaves, trace positions per frame before changing game code. Several
  "game bugs" were bot bugs (input timing, route steps), and one bot "success" (the Caverns
  exit) was false until the bot checked that the scene actually changed.
