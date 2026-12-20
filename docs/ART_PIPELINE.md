# Art & Asset Pipeline

## Specs
- Grid: **16×16** tiles (GBA-era scale, and more tile variety per unit of art time).
- Characters: 16×24 (humanoid) or 24×24. Bosses: 32×32 to 64×64.
- Internal resolution 480×270, integer-scaled. Never scale sprites by fractions.
- Palette: one limited project palette (32–48 colors) stored in `assets/_source/palette.gpl`.
- Directions: 4-way sprites (flip left/right). Animations: idle 2–4f, walk 4–6f, attack 3–5f, hurt 1–2f, death 4–6f.

## Tools
- Aseprite (or LibreSprite/Pixelorama) for sprites and tiles.
- Godot TileMapLayer + TileSet terrains (autotiling) for maps.
- Source files go in `assets/_source/`, exported PNGs in `assets/sprites|tilesets/`.
- Optional: the aseprite-wizard Godot addon imports `.aseprite` tags as AnimationPlayer/SpriteFrames.

## Placeholder strategy
Start with CC0 packs (Kenney "Tiny Dungeon"/"Tiny Town" are 16×16, plus OpenGameArt) so code never waits on art.
Record every third-party asset and its license in `assets/CREDITS.md`.

## Juice checklist
Hit flash shader, 2–4 frame hitstop, screen shake (small), damage numbers, particle burst on death, drop sparkle by rarity color.
