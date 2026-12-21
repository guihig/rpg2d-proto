# Art & Asset Pipeline

All art is original and built from text: `tools/build_art.gd` paints
`assets/tilesets/world_atlas.png` (256×256, a 16×16 grid of 16 px tiles) from the palette and
pixel maps in `assets/_source/`. No third-party art is used. (The Kenney Tiny Dungeon
placeholder pack was removed in the art pass, 2026-12-21.)

## Style
Inspirations (feel only, never their content): **Vagante** (dark, moody caves, tiny readable
sprites), **Terraria** (crisp 16 px tiles, chunky outlines, warm earth and wood), **Shining
Soul** (colorful chibi heroes with bold class silhouettes).
- **Palette:** 38 colors in `assets/_source/palette.gpl`, in short ramps: stone (cool slate,
  `1`–`5`), earth (`6`–`0`), wood (`n m l j`), red, gold, green, blue, spirit teal, violet,
  skin, white, plus `k` outline and `K` void. No pure black: the darkest tones lean purple.
  Use only palette keys; add a color to the palette (with a key) before using it.
- **Light** from the top-left: highlights on top and left edges, shade on bottom and right.
- **Outlines:** sprites (characters, enemies, items, props) get a 1 px `k` outline, added
  automatically (`outline` flag). Ground tiles have no outline.
- **Ground:** warm earth floors, cobblestone streets and patches, dark slate wall tops with a
  lit lip toward the room, brick wall fronts, near-black purple rock between rooms. Keep
  floors quiet (few details) so actors and bullets stand out.
- **Characters:** 16×16 chibi, facing **right** (the game flips them): head about rows 2–8, a
  short body, feet on row 14. Each class has one strong silhouette feature (warrior crest,
  mage hat, ranger hood, rogue mask, summoner circlet, druid antlers) and its own color.
- **Enemies:** cool and violet tones so they read as hostile against the warm floor; glowing
  eyes in red/violet.
- **Bosses** are drawn at native size (Warden 32×32, Matron 48×32) and shown at scale 1.
  Never scale sprites by fractions; prefer drawing bigger over scaling.
- **Items:** weapons stand upright, point up (the player's swing rotates the icon). Recolors
  (`from=` + `swap=`) give related items their own icon cheaply.

## Building the atlas
```
godot --headless -s tools/build_art.gd      # writes assets/tilesets/world_atlas.png
godot --headless --import                   # then re-import
```
Re-running overwrites the atlas. Edit the sources, not the PNG:
- **Procedural tiles** (in `tools/build_art.gd`, seeded so output never changes by itself):
  rock, wall tops, bricks, floors, floor shadow, cobblestones.
- **Pixel maps** in `assets/_source/art/*.txt` (`terrain`, `characters`, `creatures`,
  `items`). Each starts with a header:
  ```
  = <name> <col> <row> [<w>x<h>] [outline] [over] [from=<name>] [swap=ab,cd]
  ```
  then `h*16` rows of `w*16` palette keys (`.` = transparent). `over` draws on top of the
  procedural tile in that slot. Leave a 1 px margin for outlined sprites.
- The bosses' pixel maps were made with a small shape script (ellipses for bodies, lines for
  legs); edit their rows directly now.

The tileset (`assets/tilesets/world_tiles.tres`, collisions: SOLID, ONE_WAY, PROPS) is built
by `tools/build_test_room.gd`. After changing tiles, rebuild the maps that use them
(`build_hub`, `build_dungeons`, `build_sideview`); after moving an item icon, edit its coords in
`tools/build_content.gd` / `tools/content/*.gd` and run `build_content`.

## Slot map (col, row)
Slots kept the roles of the old placeholder atlas, so maps and scenes didn't move.
| Slots | What |
|---|---|
| (0,0) (0,1) (0,2) | rock / void (solid); rubble; crack |
| (1..3, 0..2) | wall tops: corners, edges, center (solid) |
| (5,2) | wall front with banner · (4,3) wall front (bricks; side-view solid surface) |
| (0..3, 3) | wooden one-way platforms: left, middle, right, single |
| (5,3) spikes · (6,3) cobblestones · (9,3) stairs down · (10..11, 3) double door (32×16) |
| (0,4) floor · (1,4) floor with pebbles · (2,4) floor in wall shadow · (5,4) bones |
| (6,4) spider silk · (8,4) shade essence |
| (4,5) pillar · (6,5) barrel · (7,5) crate · (0,6) table · (1,6) stool · (2,6) anvil · (5,6) bars |
| (8,1..2) shrine (16×32); its lower half (8,2) is the dungeon waystone |
| (0,7) mage · (2,7) merchant · (3,7) smith · (0,8) warrior · (3,8) summoner · (4,8) druid · (3,9) rogue · (4,9) ranger · (1,11) elder |
| (0,9) wisp (also the Wisp Echo) · (0,10) bat · (1,10) shade · (2,10) spider · (2,11) summoner minion |
| (12..13, 0..1) Hollow Warden 32×32 · (12..14, 2..3) Brood Matron 48×32 |
| (5,7) chest / Linen Pouch · (6,7) Traveler's Satchel · (7,7) Delver's Pack · (10,11) Hollowsilk Bag |
| rows 8–11, cols 5–11 | weapons, shield, potions, shard, ore (see `items.txt` headers) |
Free for new art: most of rows 12–15, columns 12–15 below row 4, and the gaps in rows 4–7.

## Still to do
- Animations: everything is one frame plus procedural bob/squash/flash. Next: 2-frame walk
  and idle for heroes, wing flaps for bats, flicker for wisps (add frames in free slots and
  switch `Sprite2D` to `hframes` or `AnimatedSprite2D`).
- Pixel font (the HUD still uses Godot's default font), particles, parallax backgrounds for
  the side view, tile variants with autotiling.

## Juice checklist
Hit flash shader, 2–4 frame hitstop, screen shake (small), damage numbers, particle burst on
death, drop sparkle by rarity color.
