# Roadmap

## Milestone 0: Foundation ← current
- [x] Planning docs, folder structure and `project.godot` with pixel-art display settings
- [x] Nix dev shell (`flake.nix`): Godot 4.7.2, gdtoolkit, Aseprite, sfxr, imagemagick
- [ ] Open the project in the editor once and verify the display settings
- [x] First git commit
- [x] GUT 9.7.1 installed (aseprite-wizard: optional, not added)
- [x] `EventBus`, `GameState` (with seeded rng) and `SceneRouter` autoloads
- [x] `StateMachine` + `State` base classes, with GUT tests
- [x] Components: Health, Stats, Hitbox, Hurtbox, Velocity, Knockback (+ `DamageCalc`/`DamageInfo`, 32 tests)
- [ ] Input map (move/attack/dodge) in project.godot
- [ ] Placeholder 16×16 tileset (Kenney CC0) and a test room

## Milestone 1: Combat prototype
- [ ] Player: move, dodge, basic attack, charged attack
- [ ] `DamageCalc` + tests, damage numbers, hitstop, hit flash
- [ ] Enemies: chaser + shooter with `BulletPattern`, projectile pooling
- [ ] Death → loot drop (`LootTable` + tests) → pickup → inventory

## Milestone 2: RPG systems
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
