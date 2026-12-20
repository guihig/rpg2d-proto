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

## Milestone 2: RPG systems ← current
- [ ] ClassData × 3, character XP/levels, skill XP by use
- [ ] Equipment slots + affixes, inventory UI
- [ ] Save/load (versioned JSON)

## Milestone 3: Vertical slice
- [ ] Hub town (shop, stash, quest NPC, crafting bench)
- [ ] 2 dungeons + 1 multi-phase boss
- [ ] Echo system (1 Echo), talents (1 branch per class)
- [ ] Hardcore toggle, audio pass, original art pass

## Milestone 4+
More classes, gathering/crafting skills, more content, balancing, export builds.
