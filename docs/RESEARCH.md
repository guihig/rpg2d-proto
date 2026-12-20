# Research notes (2026-12-19)

## Engine
Sources consistently recommend Godot for indie 2D. Its 2D renderer is native rather than built on 3D, it is MIT-licensed, and RPGs such as Cassette Beasts shipped on it. Phaser is a browser-first, code-only alternative (relevant given a JS/TS background). Unity is heavier and has license thresholds.
- https://itch.io/blog/1067028/game-engine-showdown-2025-unity-vs-godot-vs-unreal-which-should-you-choose
- https://www.freecodecamp.org/news/what-2d-game-engine-to-use-for-your-next-game/
- https://www.cubix.co/blog/best-2d-game-engines-complete-comparison-guide/

## Architecture
Community consensus favors node composition (components) and FSMs per actor, sometimes running parallel FSMs for movement and attack.
- https://www.gdquest.com/library/pattern_finite_state_machine
- https://forum.godotengine.org/t/discussing-architectural-patterns-in-godot-after-2-years-of-development/138668
- https://forum.godotengine.org/t/asking-for-guidance-on-composition-best-practices-2d-topdown/142061

## Data-driven content
Custom Resources separate data from logic and are editable in the Inspector. Existing addons are worth studying for patterns: RPG Data Loader (typed items, quests and loot tables, seeded weighted rolls), Pandora, Inventory Forge and Lootie.
- https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html
- https://uhiyama-lab.com/en/notes/godot/custom-resource-data-driven/
- https://github.com/bitbrain/pandora (via https://store.godotengine.org/asset/bitbrain/pandora)
- https://github.com/ninetailsrabbit/Lootie

## Art
32×32 is the modern default for top-down RPGs, while 16×16 is the retro/SNES-GBA choice and gives more tile variety. Pick one grid early and never mix. We chose 16×16 to match the GBA inspiration.
- https://freegamesprites.com/news/tile-size-2d-game-pixel-art-guide
- https://pixeljoint.com/forum/forum_posts.asp?TID=19529

## Inspirations
- Shining Soul II: 8 classes, charged attacks, crafting, monster cards, "souls" any class can equip, challenge arena. https://www.giantbomb.com/games/3030-14289/ · https://almarsguides.com/retro/walkthroughs/gba/games/shiningsoul/misc/classguides/
- Realm of the Mad God: bullet hell + roguelike + MMO, permadeath, a simple move/shoot/loot loop. The common criticism is loot for other classes. https://en.wikipedia.org/wiki/Realm_of_the_Mad_God · https://www.giantbomb.com/realm-of-the-mad-god/3030-32017/user-reviews/2200-31512/
