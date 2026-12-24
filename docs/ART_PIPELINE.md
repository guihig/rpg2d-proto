# Art & Asset Pipeline

All art is original and built from text: `tools/build_art.gd` paints
`assets/tilesets/world_atlas.png` (256×720, a 16×45 grid of 16 px tiles) and
`assets/sprites/characters.png` (heroes and townsfolk, 20×24 frames) from the palette and
pixel maps in `assets/_source/`. No third-party art is used. (The Kenney Tiny Dungeon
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
- **Characters (v3, "puppets"):** inspired in feel by Archvale and Zelda: Echoes of Wisdom
  (never their content): cute chibi with a big round head, big eyes, stubby limbs, soft
  toy-like shading and a thick dark outline. Built from shapes (balls, limbs, cones, decals)
  in `src/entities/appearance/`: `PuppetParts` makes the body from an `Appearance` (skin,
  hair style/color, eyes, face) and `GearLooks` adds one look per worn armor piece (helms
  and hoods hide the hair; sleeves, legs and boots restyle the limbs). `PuppetRenderer`
  draws them **at runtime** (cached). Parts are designed in a 32×48 space and drawn
  **natively** at scale 0.42 into 20×24 frames (about 18 px tall, feet on row 22), at the
  same pixel size as the tiles: plain pixel art in the spirit of Archvale / Vagante (user
  feedback 2026-12-21: the 2× detail heroes were too big and too smooth). 3 flat tones per
  ramp (no blending), a 1 px dark outline, no inner contours (props keep them). Eyes have
  a minimum size so faces survive. Sheets face **right** (the game flips them to face
  left), and characters are lit from their front (`HERO_LIGHT`, top-right) so the face is
  lit and the back of the head shaded; props and icons keep the top-left light. **Chibi
  legs:** `PuppetRenderer.chibi` drops the hips `LEG_CUT` (3 design px) toward the feet
  and everything above with them (feet stay on the ground row); icons are unaffected.
  The strike frame thrusts the front arm forward; nothing swings out behind.
  **3/4 turn:** the face looks right (both eyes on the right half, the near left eye
  wider) and the body turns with it: the facing-side arm (`arm_f`, the weapon arm) is
  the far one, drawn behind the body (`L_ARM_F` < `L_BODY`), the left arm in front.
- **Animation:** heroes and townsfolk get 2 idle + 4 walk + 2 attack frames: poses in
  `PuppetRenderer.POSES` move and swing tagged parts (head, body, arms, legs). Enemies
  have 2 frames (row 16), doors 4 opening frames, the waystone a 4-frame glow, wall torches a
  4-frame flicker (an animated tile). `FrameAnimator` plays sprite frames.
- **Enemies:** cool and violet tones so they read as hostile against the warm floor; glowing
  eyes in red/violet.
- **Bosses** are drawn at native size (Warden 32×32) and shown at scale 1.
  Never scale sprites by fractions; prefer drawing bigger over scaling.
- **Items:** weapons stand upright, point up (the player's swing rotates the icon). Recolors
  (`from=` + `swap=`) give related items their own icon cheaply.

## Building the atlas
```
godot --headless -s tools/build_art.gd      # writes world_atlas.png + characters.png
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
- The bosses' pixel maps were made with a small shape script (ellipses for bodies, lines for
  legs); edit their rows directly now.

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
  (`CaveLighting.unshaded`): projectiles, damage/float text, interaction prompts, enemy level
  tags, pickups,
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
`assets/tilesets/scenery.png` (512×288) is its own sheet, the tileset's source 1, so it can
change without touching the atlas. Drawn by `tools/content/art_scenery.gd` (trees) and
`art_scenery_props.gd` (the rest); slots, sizes and kinds are in `scenery_sheet.gd`; colors are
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
| (12..13, 0..1) Hollow Warden 32×32 |
| (5,7) chest / Linen Pouch · (6,7) Traveler's Satchel · (7,7) Delver's Pack · (10,11) Hollowsilk Bag |
| rows 8–11, cols 5–11 | weapons, shield, potions, shard, ore (see `items.txt` headers) |
| row 12 / 17 | rock terrain, column = corner mask (variant 1 / 2) |
| row 13 / 18 | cobblestone terrain · row 14 / 19 grass/moss terrain |
| (0..7, 15) | door opening, 4 frames of 32×16 · (8..11, 15) waystone glow · (12..15, 15) torch |
| row 16 | 2-frame enemies: bat (0–1), wisp (2–3), shade (4–5), spider (6–7), minion (8–9), boar (10–11), dewling (12–13) |
| row 24 | water terrain (art_outdoor.gd) · row 25 grassy cliff top (art_terrain.gd; the face is in the scenery sheet) |
| rows 26–28 | outdoor: fence (10,26), post (11,26), signpost (9,27), crops (6–7,28); invisible blocker (15,26); the rest is free |
| row 29 | campfire 4 frames (7–10,29); the rest is free (Barkling: 2 frames at (14–15,16)) |
| row 30 | gathering (`assets/_source/art/gathering.txt`): Sunleaf (4,30), Glowcap (5,30), Bogbloom (6,30), Emberroot (7,30), iron vein (8,30), spent vein (9,30), Wren's cauldron (10,30), picked stub (11,30), moonpetal open (12,30) and closed by day (13,30) |
| row 31 | herb icons: Sunleaf (4,31), Glowcap (5,31), Bogbloom (6,31), Emberroot (7,31); Superior Potion (8,31), Ember Elixir (9,31), Moonpetal (10,31), Moonlit Draught (11,31) |
| row 32 | Mirefen (`assets/_source/art/mire.txt`): Bog Lurker 2 frames (5–6,32), Marsh Shade 2 frames (7–8,32) |
| rows 33–35 | free |
| row 36 / 37 | marsh moss terrain (art_terrain.gd) / bog water terrain (art_outdoor.gd), one variant each |
| row 38 / 39 / 40 | ash terrain (art_terrain.gd) / lava terrain (art_outdoor.gd) / ash cliff top (art_terrain.gd) |
| row 41 | Ashen Ridge (`assets/_source/art/ridge.txt`): Cinder Imp 2 frames (3–4,41) |
| rows 42–44 | Stone Sentinel 2 frames of 32×32 (4,42) and (6,42) |
| cols 12–15, rows 4–8 | class skill icons (`assets/_source/art/skills.txt`), 18 in `skill_content.gd` order from (12,4): warrior, ranger, mage, rogue, summoner, druid, three each; (14,8) and (15,8) still free |

**HUD** (`assets/ui/hud.png`, 256×128): carved wood and brass, painted by
`tools/content/art_hud.gd` as part of build_art; `HudSheet` (`src/ui/hud/hud_sheet.gd`) holds
the regions for both the painter and the game. The lantern flames are drawn at runtime.
**Book** (`assets/ui/book.png`): the open book, tabs, paper cards, buttons and slots, painted by
`tools/content/art_book.gd` in build_art; regions in `BookSheet`, drawn via `BookArt`, colors in
`Paper`.
**Fonts:** Tiny5 is also the project default. `PixelText` draws Tiny5 at 8 px (small text) and Jersey 10 at 18⅔ px (names).
Each is only crisp at that size. Their imports have antialiasing, hinting and subpixel
positioning off; keep that when you re-import.

The world map picture `assets/sprites/world_map.png` (1 px per map cell) is generated by
`tools/build_world.gd` (`tools/content/world_minimap.gd`), not by build_art.

Free for new art: the old hero slots in rows 7–9 and 11 (cols 0–4), (14..15, 8) and
columns 12–15 of rows 9–11 (rows 20+ now hold armor icons).

Armor icons: rows 20+ (16 per row, in `GearLooks` order), drawn from each look by
`PuppetRenderer.icon` via `tools/content/art_puppets.gd`. Add a look in `GearLooks` plus an
item in `tools/content/armor_content.gd`, then rebuild art and content.
Note: `palette.gpl` is read at runtime by `PuppetRenderer`; an export build must include
it (add `*.gpl` to the export filter).

`characters.png` rows (prebaked portraits, `art_puppets.gd` BAKED; players are rendered live) (8 frames of 20×24 each: idle 0–1, walk 2–5, attack 6–7): warrior 0, ranger 1, mage 2,
rogue 3, summoner 4, druid 5, merchant 6, smith 7, elder 8, scout 9, bogwarden 10, ashkeeper 11, herbalist 12. Classes point at their row with
`ClassData.sheet_row`, NPCs with `Npc.sheet_row`.

## Still to do
- Attack frames for heroes (the weapon swing is still a rotating icon), facing up/down
  frames, enemy attack poses, an animated boss.
- Particles.

## Juice checklist
Hit flash shader, 2–4 frame hitstop, screen shake (small), damage numbers, particle burst on
death, drop sparkle by rarity color.
