# Art & Asset Pipeline

All art is original and built from text: `tools/build_art.gd` paints
`assets/tilesets/world_atlas.png` (256×1376, a 16×86 grid of 16 px tiles) and
`assets/sprites/characters.png` (heroes and townsfolk, 24×24 frames) from the palette and
pixel maps in `assets/_source/`. Shots have their own sheet, `assets/sprites/projectiles.png`: drawings in
`assets/_source/projectiles.txt`, painted by `tools/content/art_projectiles.gd` in 8 directions,
plain and with the red rim of enemy bullets; `ProjectileLooks.LOOKS` lists them and says which are magic.
No third-party art is used. (The Kenney Tiny Dungeon
placeholder pack was removed in the art pass, 2026-12-21.)

## Style
Inspirations (feel only, never their content): **Vagante** (dark, moody caves, tiny readable
sprites), **Terraria** (crisp 16 px tiles, chunky outlines, warm earth and wood), **Shining
Soul** (colorful chibi heroes with bold class silhouettes).
- **Palette:** 47 colors in `assets/_source/palette.gpl`, in short ramps: stone (cool slate,
  `1`–`5`), earth (`6`–`0`), wood (`n m l j`), red, gold, green, blue, spirit teal, violet,
  skin, white, plus `k` outline and `K` void. No pure black: the darkest tones lean purple.
  Use only palette keys; add a color to the palette (with a key) before using it.
- **Light** from the top-left: highlights on top and left edges, shade on bottom and right.
- **Shading (v2):** soft. Ramps are blended with a 4×4 ordered dither or rounded into clean
  patches (`ramp_key`), driven by smooth noise that wraps every 16 px (`wave`), never per-pixel
  static.
- **Outlines:** sprites (characters, enemies, items, props) get a 1 px *selective* outline,
  added automatically (`outline` flag): each outline pixel is a dark shade of the color it
  touches (`k` mixed 28% toward it), so edges stay soft instead of flat black. Ground tiles
  have no outline.
- **Ground:** warm earth floors; rock, cobblestones and grass/moss are *blended terrains*
  (below) with organic edges, never hard tile seams. Town walls (slate tops, brick fronts) stay
  architectural and square. Keep floors quiet so actors and bullets stand out.
- **Characters (v4, hand-drawn pieces):** small chibi heroes in the spirit of Archvale
  (never its content): a big round head, two-pixel eyes, a tiny body, flat tones and a 1 px
  outline in a dark shade of each color. About 18 px tall in 24×24 frames, feet on row 22.
  `HeroSheet` (`src/entities/appearance/`) puts them together **at runtime** (cached, ~12 ms
  a sheet) from the pixel maps in `assets/_source/heroes/*.txt` (`HeroPieces`): one piece per
  view for heads, hair, faces, helms, torsos, shoulders and cloaks. Arms, legs and boots are
  short strokes colored by the look (`GearLooks` sleeve / legs / boots).
- **Three real views, always:** *front* (walking down, both eyes), *back* (walking up, no
  face) and *side* (walking right, one eye near the leading edge; mirrored for left). Up to
  v3 there was one 3/4 drawing for every direction, so walking up or down looked back to
  front; no pose or light tweak can fix that. A new piece needs all three views.
- **Animation:** 25 frames per view, posed in `HeroMotion`: idle 6 + a blink, walk 8, attack 5
  (wind-up, strike held, settle), hurt 1, roll 4. The head and loose cloth follow the body a
  frame late. `FrameAnimator` plays them; `face(direction)` picks the view (diagonals keep
  the current one) and the walk speed follows the real speed. Nests and minions
  have 2 frames, doors 4 opening frames, the waystone a 4-frame glow, wall torches a
  4-frame flicker (an animated tile).
- **Enemies:** cool and violet tones so they read as hostile against the warm floor; glowing
  eyes in red/violet. Regular enemies are drawn like the heroes: pieces with front, back and
  side views in `assets/_source/enemies/*.txt`, put together and posed by
  `tools/content/enemy_rigs.gd` (kinds: folk, beast, spider, bat, spirit, blob) at build time
  into `assets/sprites/enemies.png` (`art_enemies.gd`; layout: `EnemySheet`). 32×32 cells,
  feet on row 28, 25 frames per view: the heroes' layout with a 4-frame **casting** loop in
  place of the roll. `EnemyAnimator` plays them from `Enemy.acted` and `Enemy.facing`.
  New enemy: its pieces, a rig, a name at the END of `EnemySheet.ROWS` and its `TOPS`, and
  a scene with `vframes` and `row_offset` set (every other scene's `vframes` grows too).
- **Bosses** are drawn at native size and shown at scale 1. Each is modeled once from simple
  solids (balls, limbs, cones, boxes) in `tools/content/boss_models_<dungeon>.gd`, and
  `BossCanvas` draws that model as palette pixels from the front, back and side, so the views
  always agree. `BossPose` turns a frame into pose numbers (arms, feet, lean, jaw). In a model
  (0,0,0) is the ground under it, x+ its own left, y+ up, z+ forward. Sheet layout: `BossSheet`
  (one file per boss, 96×96 cells, 37 frames, three rows: front, side, back); check that a pose stays inside its cell.
  To draw a model bigger, set `c.grow` (scale about the feet) at the top of it rather than changing its numbers.
- The hound and treant are drawn like enemies (`enemies/companions.txt`) into `companions.png`.
  Never scale sprites by fractions; prefer drawing bigger over scaling.
- **Items:** weapons stand upright, point up (the player's swing rotates the icon). Recolors
  (`from=` + `swap=`) give related items their own icon cheaply.

## Building the atlas
```
godot --headless -s tools/build_art.gd      # writes the atlas, characters, enemies…
godot --headless -s tools/build_bosses.gd   # writes bosses/<id>.png, one per boss (add `-- <id>..` for some)
godot --headless --import                   # then re-import
```
Re-running overwrites both PNGs. Edit the sources, not the PNGs:
- **Procedural tiles** (in `tools/build_art.gd`, deterministic): rock, wall tops, bricks,
  floors, floor shadow, cobblestones, and the door's opening frames.
- **Blended terrains** (`tools/content/art_terrain.gd`), "dual grid" autotiling: 16 tiles
  per terrain, one per corner mask (top-left 1, top-right 2, bottom-left 4, bottom-right 8).
  The edge follows a smooth field (the four corners blended plus wrapping noise that is 0 on
  the tile border), so any two tiles meet without a seam (`tests/unit/test_art.gd` checks).
  Rock has a cliff face on its south side and casts a soft shadow; cobbles leave loose stones
  past the edge; grass has tufts and an overhang. Two variants per terrain, mixed by hash.
- **Placing them** (`tools/content/terrain_painter.gd`): the map generators keep the normal
  grid for floors and collision (rock tiles are solid), and add one `TileMapLayer` per
  terrain, offset half a tile up-left, whose cell (x, y) shows the mask of map cells
  (x-1..x, y-1..y). Ground is z -2, terrain layers and torches z -1, so the y-sorted map root
  still draws them in order.
- **Pixel maps** in `assets/_source/art/*.txt` (`terrain`, `creatures`, `items`, zone files, `gathering`). Each starts with a header:
  ```
  = <name> <col> <row> [<w>x<h>] [outline] [over] [from=<name>] [swap=ab,cd]
  ```
  then `h*16` rows of `w*16` palette keys (`.` = transparent). `over` draws on top of the
  procedural tile in that slot. Leave a 1 px margin for outlined sprites.
- The boss drawings in `burrows.txt`, `hollow.txt` and `heart.txt` are the old ones and no
  longer shown; change the models instead (see Bosses above).

The tileset (`assets/tilesets/world_tiles.tres`, collisions: SOLID, PROPS) is built
by `tools/build_test_room.gd`. After changing tiles, rebuild the maps that use them
(`build_world`, `build_dungeons`); after moving an item icon, edit its coords in
`tools/build_content.gd` / `tools/content/*.gd` and run `build_content`.

## Lighting (caves, and the open world at night)
- `CaveLighting` (a `CanvasModulate`, `src/world/lighting/`) darkens each generated dungeon
  map to `DARK` and hangs a small warm lantern (radius 96) on the player. The HUD is on a
  CanvasLayer, so it is never darkened.
- Each wall torch gets a `FlickerLight` (warm, radius 88), placed by `build_dungeons.gd`
  under the map's `TorchLights`. Wisps carry a teal `FlickerLight` and an unshaded sprite;
  waystones glow teal in time with their pulse (off while sealed).
- **The boss arena is much darker** (`"darkness"` in the Heart's layout →
  `CaveLighting.dark`), so the torches, the lantern and the Warden's own violet glow
  (a `FlickerLight` in `hollow_warden.tscn`) pool in it. Telegraphs and bullets stay unshaded.
- **Walls block light.** The tileset has an occlusion layer: rock tiles (0,0) and (0,2)
  occlude the whole tile; the cliff rock (0,1), which `build_dungeons.gd` puts right above a
  floor, occludes only its top half, so the cliff face drawn there still catches light from
  the room. All cave lights cast hard-edged shadows (`CaveLighting.cast_shadows`). Torch
  lights sit 5 px into the floor below the wall, outside the occluders.
- Light textures are **banded** (5 hard rings, `CaveLighting.light_texture`) so light reads
  as pixel art, not a smooth blur.
- **Readability rule:** anything that can hurt you or that you must read is unshaded
  (`CaveLighting.unshaded`): projectiles, damage/float text, interaction prompts,
  nameplates, pickups,
  boss telegraphs (the boss's body stays lit normally). The darkness was lightened once
  after spiders and bats nearly vanished in dark corners; keep enemies visible.
- **Night outdoors** (`DayNight`, open world phase 7): the Overworld's light is the zone
  tint times the sky (`DayNight.sky_at`: white by day, `NIGHT_SKY` (0.36, 0.40, 0.66) at
  the darkest hour), so night is a cool blue dusk, not a cave. The player's lantern
  (radius 112 outdoors) fades in as daylight goes. Every `FlickerLight` (campfires, the
  Sunken Shrine, Haven's six wall torches, wisps) burns at 45% by day and full at night
  (`FlickerLight.dim`). Ridge lava is unshaded, so it glows through the night. Moonpetals
  carry a small pale-blue light while open.

## Scenery sheet (outdoor trees, rocks, plants, caves, cliffs)
`assets/tilesets/scenery.png` (512×4160) is its own sheet, the tileset's source 1, so it can
change without touching the atlas. Drawn by `tools/content/art_scenery.gd` (trees) and
`art_scenery_props.gd` (the rest), and `art_scenery_amber.gd` for the desert, `art_scenery_harbor.gd` for Midwater, `art_scenery_skerry.gd` for the Skerrows, `art_scenery_marches.gd` for the Russet Marches, `art_scenery_rime.gd` for the Rimelands, `art_scenery_tide.gd` for the Undertide, `art_scenery_dusk.gd` for the Duskmere, `art_scenery_brass.gd` for the Brass Reach (rows 224–259), `art_scenery_giant.gd` for Giantsfall (rows 260–291; its cliffs `ribrock` and `veinrock` beside the Heart), `art_scenery_sky.gd` for the Skyfold (rows 292–316, cliff `cloudrock`), `art_scenery_maw.gd` for the Greenmaw (from row 80 of the sheet); slots, sizes and kinds are in `scenery_sheet.gd`; colors are
named ramps (`leaf0`–`leaf5`…) in `assets/_source/scenery.gpl`, also used by the outdoor ground
and water.
- **Look:** pixel art with a cartoon shape. Crowns are piles of round lobes, shingled with leaf
  clumps painted from the bottom up, so each clump hangs over the next. Flat steps of a ramp, no
  dithering; shadows lean blue, lights lean yellow; short stout trunks with flared roots; a soft
  shadow on the ground under everything that stands.
- **Variants:** two or three drawings per tree (`oak_a`, `oak_b`, …) and five off-grid nudges
  (`JITTER`, tile alternatives), so rows of trees don't line up.
- **Quiet ground:** grass, moss and ash are nearly one tone. Detail comes from placed plants.
- **Cliffs:** a two-tile rock face (32 px pattern) under a lighter plateau with a rim. Cave
  mouths are 48×48 and drawn to fill exactly that face.
- **Placement** is rules, not hand-moving: see the header of `scenery_planner.gd`
  (`tests/unit/test_scenery.gd` checks the built map).
- To add a sprite: an entry in `scenery_sheet.gd`, a drawing in `art_scenery*.gd`, its group in a
  zone style in `world_layout.gd`; then `build_art.gd`, import, `build_test_room.gd`,
  `build_world.gd`, import.

## Slot map (col, row)
Slots kept the roles of the old placeholder atlas, so maps and scenes didn't move.
| Slots | What |
|---|---|
| (0,0) (0,1) (0,2) | rock / void (solid); rubble; crack |
| (1..3, 0..2) | wall tops: corners, edges, center (solid) |
| (5,2) | wall front with banner · (4,3) wall front (bricks) |
| (6,3) cobblestones · (9,3) stairs down · (10..11, 3) double door (32×16) |
| (0,4) floor · (1,4) floor with pebbles · (2,4) floor in wall shadow · (5,4) bones |
| (6,4) spider silk · (8,4) shade essence |
| (4,5) pillar · (6,5) barrel · (7,5) crate · (0,6) table · (1,6) stool · (2,6) anvil · (5,6) bars |
| (8,2) waystone (dungeon travel point) |
| (0,9) wisp (also the Wisp Echo) · (0,10) bat · (1,10) shade · (2,10) spider · (2,11) summoner minion |
| (12..13, 0..1) free (the old 32×32 Hollow Warden; it is on rows 82–84 now) |
| (5,7) chest / Linen Pouch · (6,7) Traveler's Satchel · (7,7) Delver's Pack · (10,11) Hollowsilk Bag |
| rows 8–11, cols 5–11 | weapons, shield, potions, shard, ore (see `items.txt` headers) |
| row 12 / 17 | rock terrain, column = corner mask (variant 1 / 2) |
| row 13 / 18 | cobblestone terrain · row 14 / 19 grass/moss terrain |
| (0..7, 15) | door opening, 4 frames of 32×16 · (8..11, 15) waystone glow · (12..15, 15) torch |
| row 16 | old 2-frame enemies, only the minion is still used: bat (0–1), wisp (2–3), shade (4–5), spider (6–7), minion (8–9), boar (10–11), dewling (12–13) |
| row 24 | water terrain (art_outdoor.gd) · row 25 grassy cliff top (art_terrain.gd; the face is in the scenery sheet) |
| rows 26–28 | outdoor: fence (10,26), post (11,26), signpost (9,27), crops (6–7,28); invisible blocker (15,26); the rest is free |
| row 29 | campfire 4 frames (7–10,29); the rest is free (Barkling: 2 frames at (14–15,16)) |
| row 30 | gathering (`assets/_source/art/gathering.txt`): Sunleaf (4,30), Glowcap (5,30), Bogbloom (6,30), Emberroot (7,30), iron vein (8,30), spent vein (9,30), Wren's cauldron (10,30), picked stub (11,30), moonpetal open (12,30) and closed by day (13,30) |
| row 31 | herb icons: Sunleaf (4,31), Glowcap (5,31), Bogbloom (6,31), Emberroot (7,31); Superior Potion (8,31), Ember Elixir (9,31), Moonpetal (10,31), Moonlit Draught (11,31) |
| row 32 | Mirefen (`assets/_source/art/mire.txt`): Bog Lurker 2 frames (5–6,32), Marsh Shade 2 frames (7–8,32) |
| row 33 | the rock under the Skyfold's islands (art_outdoor.gd `UNDERSIDE_ROW`: 3 depths × 4 ends, columns 0–11); the rest and rows 34–35 are free |
| row 36 / 37 | marsh moss terrain (art_terrain.gd) / bog water terrain (art_outdoor.gd), one variant each |
| row 38 / 39 / 40 | ash terrain (art_terrain.gd) / lava terrain (art_outdoor.gd) / ash cliff top (art_terrain.gd) |
| row 41 | Ashen Ridge (`assets/_source/art/ridge.txt`): Cinder Imp 2 frames (3–4,41) |
| rows 42–44 | Stone Sentinel 2 frames of 32×32 (4,42) and (6,42) |
| cols 12–15, rows 4–8 | class skill icons (`assets/_source/art/skills.txt`), 18 in `skill_content.gd` order from (12,4): warrior, ranger, mage, rogue, summoner, druid, three each; then the six interrupts from (14,8) to (15,9) in class order |

| row 53 | armor icons of the Hollow's sets (`GearLooksHollow`) |
| row 54 | the Hollow's weapons, its bow and crossbow (`assets/_source/art/hollow.txt`), then the raid's (cols 8–9, `heart.txt`) |
| rows 56–66 | the Hollow: bosses, Lampless, village, ruins, plants, seal posts (`hollow.txt`; regions in `dungeon_props.gd`) |
| rows 67–68 | armor icons of the Burrows' and the raid's sets (`GearLooksDeep`, `heroes/gear_deep.txt`) |
| row 69 | their weapons; cols 14–15 the Burrows' bow and crossbow |
| rows 70–75 | bosses 32×32: Gnawjaw, the Rootknot, the Overburden, Cinder Maw, Ashen Vow, Marrow Choir |
| rows 72, 80 | small monsters (gnawer, ashbound, marrow piper) |
| rows 76–79 | props · rows 80–81: ground hazards |
| rows 82–84 | the Hollow Warden, 48×48 frames (`burrows.txt` and `heart.txt` hold rows 69–84) |
| rows 86–90 | the Amberlands' ground: sand, oasis grass, red earth and their cliff tops (`amber_layout.gd` names the rows) |
| rows 92–93 | tier 2 armor icons (`GearLooksAmber`, `heroes/gear_amber.txt`) |
| row 94 | pier boards and posts, packed desert earth; the rest is free |
| rows 95–98 | the Amberlands' weapons, herbs and potions (`assets/_source/art/amber.txt`); the end of 98 and row 99 are free |
| rows 100–108 | the stone, floors, water and sand of the two Amberlands dungeons (`THEMES` in `art_terrain.gd`; ramps `cistern0–9`, `tomb0–9` in `scenery.gpl`) |
| rows 109–112 | their armor icons, then their weapons |
| rows 113–119 | their props, nests and floor hazards (`art/cistern.txt`, `art/tombs.txt`) |
| rows 120–121 | mining (`assets/_source/art/mining.txt`): veins, rich veins and their spent looks, ore, gem, bar and pickaxe icons |
| rows 122–123 | icons of the forged armor (`GearLooksForge`); the rest is free |
| row 124 | leather (`assets/_source/art/leather.txt`): nine hides, five knives, the quiver, the workbench |
| rows 125–127 | icons of the leather armor (`GearLooksHide`, `heroes/gear_hide.txt`); the rest is free |
| rows 132–137 | the Skerrows' ground: turf, heath and shingle |
| rows 138–142 | the Skerrows' herbs and potions, armor icons (139–140) and weapons (`art/skerry.txt`) |
| rows 144–145 | fishing (`assets/_source/art/fishing.txt`): fish, rods, floats and the rings on water and lava |
| row 146 | the fish that bite beside a water's main one (also in `art/fishing.txt`) |
| rows 147–150 | cooking (`assets/_source/art/cooking.txt`): food and dishes (147–149), the pot (150) |
| rows 152–160 | the stone, floors, water and sand of the Belfry and the Gullet (ramps `belfry0–9`, `gullet0–9`) |
| rows 161–166 | their props, nests and floor hazards (`art/belfry.txt`, `art/gullet.txt`) |
| rows 167–168 | the weapons of the Belfry and of the Gullet |
| rows 169–170 | icons of their armor (`GearLooksDeeps`, `heroes/gear_deeps.txt`) |
| row 171 | the Gullet's bile (ramp `bile0–3`) |
| rows 172–176 | camps (`assets/_source/art/camping.txt`): kit icons, branches, chest, drying rack, both tents, the bare fire |
| row 177 | timber and stone, the axe, the fallen tree and what is left of it (`assets/_source/art/homes.txt`) |
| rows 178–183 | farming (`assets/_source/art/farming.txt`): vegetables, watering can, compost (178); how crops grow (179: sprout, leafy, vine, grain, ripe ones, young herb); beds dry and wet, dishes (180); seed bags, recolors of one (181–182); the scarecrow |
| row 184 | Giantsfall's veinred plateau (moved here from row 512 when the atlas went back to 16×512) |
| rows 185–187 | Giantsfall's herbs, potions, hide, fleece, giant's bone and marrow; fish, seeds and dishes; skyiron (`art/giant.txt`, `.tmp/gf2/art.py`) |
| rows 188–189 | its weapons (`giant_items.gd`) |
| rows 190–191 | icons of its armor (`GearLooksGiant`, `heroes/gear_giant.txt`: the Brass Reach's rare and epic pieces recolored) |
| rows 192–198 | the Marrow Well's props, nest and floor hazards (`art/well.txt`, `.tmp/mw1/art.py`) |
| row 199 | its weapons |
| rows 200–208 | the Greenmaw's ground: jungle, petal meadow, hollow moss and storm soil |
| row 209 | its herbs, potions, hides and fish (`assets/_source/art/maw.txt`) |
| rows 210–211 | icons of its armor (`GearLooksMaw`, `heroes/gear_maw.txt`) |
| rows 212–213 | its weapons, then its kitchen; rows 214–215 are free |
| rows 216–224 | the stone, floors, sand and plain tiles of the Honeyed Door and the Rootvault (ramps `hive0–9`, `vault0–9`) |
| rows 225–226 | their pools: honey and storm sap (glowing) |
| rows 227–233 | their props, nests and floor hazards (`art/hive.txt`, `art/vault.txt`) |
| rows 234–235 | the weapons of the Honeyed Door, then of the Rootvault |
| rows 236–239 | icons of their armor (`GearLooksUndermaw`, `heroes/gear_undermaw.txt`) |
| rows 240–241, 244 | the Kiln's stone, floors and plain tiles (ramp `kiln0–9`) |
| rows 242–243 | icons of its armor (`GearLooksKiln`, `heroes/gear_kiln.txt`) |
| rows 245–255 | its props, nest and weapons (`art/kiln.txt`); what is left is free |
| rows 256–264 | the Russet Marches' ground: autumn turf, stubble, crow soil, crimson turf and their plateaus |
| row 265 | its herbs, potions, hides and fish (`assets/_source/art/marches.txt`) |
| rows 266–268 | icons of its armor (`GearLooksMarches`, `heroes/gear_marches.txt`) |
| rows 269–271 | its weapons, then its kitchen and seed bags |
| row 272 | wolfram and kingsilver: veins, ore, bars, the jacinth and the kingsilver tools |
| rows 273–279 | Behind the Eye's ground: `eye` (273–274/278–279, skull plates with zigzag sutures), row 275 its plain tiles; row 276 the icons of Giantsfall's dungeon armor (`GearLooksBone`, `heroes/gear_bone.txt`: the Marrow Well's and Behind the Eye's sets); 277 free |
| rows 280–288 | the stone, floors and plain tiles (row 284) of the Muster Barrow and the Crownless Hall (ramps `barrow0–9`, `hall0–9`, `carpet0–4`): the Hall's paving is a red carpet with a gold hem |
| row 289 | wine, for its pools |
| rows 290–295 | their props, nests and floor hazards (`art/barrow.txt`, `art/hall.txt`) |
| rows 297–298 | the weapons of the Barrow, then of the Hall |
| rows 299–300 | icons of their armor (`GearLooksOldWar`, `heroes/gear_oldwar.txt`); row 296 is free; rows 301–302 the Beating Dark's armor icons (`GearLooksDark`, `heroes/gear_dark.txt`), 303 free |
| rows 304–312 | the Rimelands' ground: snow, lake ice, the Stair's packed snow, storm frost and their plateaus |
| row 313 | its herbs, potions, hides and fish (`assets/_source/art/rimelands.txt`) |
| rows 314–316 | icons of its armor (`GearLooksRime`, `heroes/gear_rime.txt`) |
| rows 317–319 | its weapons, then its kitchen and seed bags |
| rows 320–329 | the ground of the Breathing Hole and the Long Winter: walls, floors, the Winter's blue runner |
| rows 330–336 | their props, nests and floor hazards (`art/breath.txt`, `art/winter.txt`) |
| rows 337–339 | the weapons of both, the legendary ones last |
| rows 340–342 | icons of their armor (`GearLooksWinter`, `heroes/gear_winter.txt`) |
| row 343 | free |
| rows 344–352 | the Undertide's ground: coral sand, pearl sand, wreck silt, trench ooze and their plateaus |
| rows 353–357 | its herbs, potions, hides, fish and food, then its weapons (`art/undertide.txt`) |
| rows 358–361 | icons of its armor (`GearLooksTide`, `heroes/gear_tide.txt`) |
| rows 362–367 | the Beating Dark (`art/dark.txt`): props 362–364, the bleeding vein and the floor hazards 365–366, epic weapons 367 |
| rows 368–376 | the ground of the Unsinkable and the Drain: planks, parquet, tiles, walls and the stair carpet |
| rows 378–384 | their props, nests and floor hazards (`art/liner.txt`, `art/drain.txt`) |
| rows 385–386 | their weapons |
| rows 387–388 | icons of their armor (`GearLooksUnderneath`, `heroes/gear_underneath.txt`) |
| rows 392–400 | the Duskmere's ground: black sand, moth moss, glass dust, hush grass and their plateaus |
| rows 401–402 | its herbs, potions, hide, silk, shards, fish, seeds and dishes (`art/duskmere.txt`) |
| rows 403–404 | Behind the Eye's nest (the half thought) and floor hazards (`art/eye.txt`) |
| row 405 | its weapons |
| rows 406–407 | the Beating Dark's ranged and legendary weapons (406); 407 free |
| rows 408–416 | the ground of the Duskmere's dungeons: `chrysalis` (408–409/413–414, silk floors and waxy walls) and `noonfall` (410–411/415–416, black glass); row 412 their plain tiles |
| rows 417–423 | the Chrysalis's props, nest and floor hazards (`art/chrysalis.txt`) |
| row 424 | its weapons |
| row 425 | icons of the Duskmere dungeons' armor (`GearLooksDusk`, `heroes/gear_dusk.txt`) |
| rows 426–432 | Noonfall's props, nest and floor hazards (`art/noonfall.txt`) |
| row 433 | its weapons |
| rows 434–438 | Behind the Eye's props (`art/eye.txt`) |
| row 439 | coins on the ground: a coin turning (columns 0–5) and three piles (6–8) (`art/coins.txt`, `ItemPickup`) |
| rows 440–448 | the Last Lantern's ground: `lantern` (440–441/445–446, worn flagstones) and the Assembly's: `assembly` (442–443/447–448, riveted iron plates); row 444 their plain tiles |
| rows 449–455 | the Last Lantern's props, nest and floor hazards (`art/lantern.txt`) |
| row 456 | its weapons |
| row 457 | its legendary weapons |
| rows 458–459 | icons of its armor (`GearLooksLantern`, `heroes/gear_lantern.txt`) |
| rows 460–468 | the Brass Reach's ground: verdigris (460/465), soot (461), rust dust (462), clinker (463) and their plateaus (464, 466–468) (`art_terrain.gd`) |
| rows 469–471 | its herbs, potions, hide, cogwork and mainspring; fish, seeds and dishes; galvan, obdurite, spinel and their tools (`art/brass.txt`, `.tmp/brass4/art.py`) |
| rows 472–474 | tier 5 weapons (`brass_items.gd`) |
| rows 475–477 | icons of tier 5 armor (`GearLooksBrass`, `heroes/gear_brass.txt`: the Undertide's pieces recolored) |
| row 478 | icons of the Brass Reach dungeons' armor (`GearLooksWorks`, `heroes/gear_works.txt`: the Assembly's, then the Firebox's) |
| rows 479–485 | the Assembly's props, nest and floor hazards (`art/assembly.txt`, `.tmp/asm1/art.py`) |
| row 486 | its weapons |
| rows 487–495 | the Firebox's ground: `firebox` (487–488/492–493, herringbone fire brick), row 491 its plain tiles; the Marrow Well's: `well` (489–490/494–495, spongy bone), row 491 from column 8 its plain tiles |
| rows 496–502 | the Firebox's props, nest and floor hazards (`art/firebox.txt`, `.tmp/fbx1/art.py`) |
| row 503 | its weapons |
| rows 504–511 | Giantsfall's ground: fellgrass (504/509), marrow (505), bonedust (506), veinred (507) and their plateaus (508, 510–511; veinred's is row 184) (`art_terrain.gd`) |

**The atlas is 32×512 = 512×8192 px and must not grow taller** (browsers on many GPUs drop textures past
8192). It went to 32 columns for the Skyfold, when rows 277, 303, 389–391 and 407 (the last free ones) were
used. Columns 16–31 are free in most rows; the tileset (`build_test_room.gd`) only makes terrain from
columns 0–15, so ground tiles stay on the left half. The Skyfold: the sky (277), cloudmoss (389, plateau 390),
stormslate (391, plateau 303), gildgrass (407); herbs, potions, pelt, fleece, skystone, windglass (185, columns
16–31), fish, seeds, dishes (186), zephyrite (187) (`art/sky.txt`); tier 6 weapons in 472–474 and armor icons
(`GearLooksSky`, `heroes/gear_sky.txt`) in 475–477, all from column 16. The Stormloft: its rock and cobbles in
487–488/492–493 and plain tiles in 491, all from column 16 (`THEMES` take a column; `WIDE` rows in
build_test_room); props, nest, hazards and weapons in 192–199 from column 16 (`art/loft.txt`); armor icons in
276 from column 16 (`GearLooksLoft`). The Hundred Nights, all from column 16: its star tiles in 489–490/494–495,
plain tiles in 491 from column 24, pools of night in row 214; props, nest, hazards and weapons in 200–206
(`art/nights.txt`); armor icons in 276 from column 24 (in `GearLooksLoft`; that row is full now).
The Eye of the Storm, all from column 16: its windworn flags in 216–217/221–222 (`WIDE`), plain tiles in 220;
props, nest, hazards in 224–227, weapons in 229–230 (`art/gyre.txt`); armor icons in 231–232 (`GearLooksGyre`,
`heroes/gear_gyre.txt`). Its door is painted over the Last Post in the scenery sheet.

**Homes** (`assets/sprites/home.png`): the three houses, room tiles, furniture and trophy frames, painted by
`tools/content/art_home.gd` in build_art; regions in `HomeSheet` (`src/home/home_sheet.gd`).
**HUD** (`assets/ui/hud.png`, 256×128): carved wood and brass, painted by
`tools/content/art_hud.gd` as part of build_art; `HudSheet` (`src/ui/hud/hud_sheet.gd`) holds
the regions for both the painter and the game. The lantern flames are drawn at runtime.
**Book** (`assets/ui/book.png`): the open book, tabs, paper cards, buttons and slots, painted by
`tools/content/art_book.gd` in build_art; regions in `BookSheet`, drawn via `BookArt`, colors in
`Paper`.
**Fonts:** two of our own. **Lantern** (the project default, 10 px lines: capitals 7 px tall,
lowercase 5 px tall and mostly 4 wide with 2 px ascenders and descenders, digits 6 px tall and
4 wide; punctuation and symbols are still the first drawing's, on 6 px capitals) for small
text and numbers, **Lantern Sign** (16 px, capitals 10 px tall, serifs, thick uprights and thin
level strokes) for names and headings. The letters are pixel strips in `assets/_source/fonts/`
(the format is at the top of `lantern.txt`); `tools/build_fonts.gd` puts accents on them and
writes a `.fnt` + `.png` each. A sign missing from the big font is taken from the small one at
twice the size. Each is only crisp at its own size: draw text through `PixelText` (a test fails
on a direct `draw_string`), and floating text with `Fx.float_text`.

The world map picture `assets/sprites/world_map.png` (1 px per map cell) is generated by
`tools/build_world.gd` (`tools/content/world_minimap.gd`), not by build_art.

Free for new art: the old hero slots in rows 7–9 and 11 (cols 0–4), and
columns 12–15 of rows 10–11 (armor icons are in rows 45–49, loot weapons in 50–52; rows 20–23 are free).

Armor icons: rows 45+ (16 per row, in `GearLooks` order), drawn from the look's icon shapes
by `PuppetRenderer.icon` via `tools/content/art_puppets.gd`. New armor: a look in `GearLooks`
(icon shapes, sleeve/legs/boots colors), its front, back and side pieces in
`assets/_source/heroes/gear.txt`, and an item in `tools/content/armor_content.gd`; then
rebuild art and content. Armor that only drops, sells or is forged lives in `GearLooksLoot`,
`heroes/gear_loot.txt` and `tools/content/armor_loot.gd`. A piece header there may say `all`
for a piece that is the same from every side, and `from=<piece>[:view] swap=ab,cd` to copy a
piece and recolor it. Trousers and boots have no pieces, only color ramps; their icons are
stencils in `art_puppets.gd`.
Note: `palette.gpl` and `assets/_source/heroes/*.txt` are read at runtime; an export build
must include them (add `*.gpl` and `assets/_source/heroes/*.txt` to the export filter).

`characters.png` rows (prebaked portraits, `art_puppets.gd` BAKED; players are rendered live) (75 frames of 24×24 each: front, back, side blocks of idle 0–5, blink 6, walk 7–14, attack 15–19, hurt 20, roll 21–24): warrior 0, ranger 1, mage 2,
rogue 3, summoner 4, druid 5, merchant 6, smith 7, elder 8, scout 9, bogwarden 10, ashkeeper 11, herbalist 12, lampkeeper 13, peddler 14, digger 15, mourner 16. Classes point at their row with
`ClassData.sheet_row`, NPCs with `Npc.sheet_row`.

## Still to do
- The hero's weapon is still a rotating item icon.
- Particles.

## Juice checklist
Hit flash shader, 2–4 frame hitstop, screen shake (small), damage numbers, particle burst on
death, drop sparkle by rarity color.
