# Polish plan (audit of 2026-12-29)

How this was made: bot clips in 20 open-world zones, 12 dungeons and the title screen (`.tmp/audit1/`,
contact sheets `w1.png`, `w2.png`, `d2.png`, `t.png`), the known issues in `DEV_NOTES.md`, and a read
of the code behind what the pictures showed. Tick items off here as they land; move the reasons
into DEV_NOTES history as usual.

## 0. Wrong numbers and bugs (do first: everything after is measured with them)

- [x] **The bots heal with 15 HP potions at every level.** `autoplay_dungeon.gd` gives `health_potion`
  (15 HP) whatever the level; the hunt bot also carries only those. The game has potions up to 1520 HP.
  So every dungeon balance number since the Amberlands was measured with almost no healing, and
  "potions=9" in the logs means little. Fix: give the bot the best potion its level can buy or brew,
  then rerun all 25 dungeons for all six classes and write a new baseline table in DEV_NOTES.
- [x] **Crit has no cap.** The rogue shows 104% crit at level 9 and 141% at 32, the ranger 73–76%.
  Past 100% the stat does nothing (`DamageCalc` rolls `randf() < crit_chance`), and rogue affixes become
  dead rolls. Pick a rule: a cap (say 60–75%) with the rest turned into crit damage, or smaller crit
  numbers on rogue gear and talents. Then re-check the rogue's times.
- [x] **New Game overwrites the only save without asking.** There is one slot (`SaveManager.slot`)
  and `_start_new_game` saves at once. Add a confirmation at the very least; better, three slots on the
  title.
- [x] **A sealed skill reads "Lv1" on the HUD.** `HeroBar._draw_skill` shows "Lv%d" for any skill that
  `is_unlocked` refuses, and a seal (the Open Blue's Spellbreak) is one of the refusals. Draw a seal
  mark and the time left instead.
- [x] **The bag is full in nearly every dungeon run from level 15** ("Bag full" on the HUD; 16/16 in
  the bag shots). Loot left on the floor is lost. Options: bigger bags earlier, junk that sells itself,
  salvage at the forge, or a "send to stash" item.
- [x] **Prune DEV_NOTES "Known issues".** Some lines are stale (attacks are no longer "the rotating
  weapon icon": `HeroMotion` has five attack frames; the outer lands now have quests and waystones).
  The hand-off must be true.

Item 0 also found (history 85): potions healed up to 3.7 lives with no wait (now a 10 s cooldown and
60% of a life late), the 19 older dungeons had broken after the level gap (now `BossData.hit_scale`),
and the ranger bot never had potions. The bag fix was the bot's (it wore no bags); bags still stop at
10 slots from the Hollow on (see item 4).

## 1. First impression (what a new player sees in the first five minutes)

- [ ] **A name.** The title still says "RPG2D / working title, prototype build". The user picks the name.
- [x] **Title screen:** a painted backdrop (the sea chart, a camp at night), a logo, title music, a
  "Settings" entry instead of "Sound", save slots.
- [x] **Settings:** today only three volumes and a key list. Add window scale and fullscreen, key
  rebinding (keys and gamepad), gamepad button names in prompts, screen shake and flash toggles.
  Done (history 86): window and full screen, keyboard rebinding, three save slots, the chart backdrop.
  Left: gamepad rebinding, title music. Button names in prompts: done (history 87); shake and
  flash settings: done (history 90).
- [x] **Haven:** the oldest town and the first one seen. Its square is a large plain of dirt; the help
  line and the "Haven" banner overlap at the start. Bring it up to Kitewharf's or Knucklebay's level
  (painter like `kitewharf_painter.gd`, stalls, people moving, a well, flowers).
  Done (history 87): lawn, lanes, four cottages, the stall, the well, lamps, flowers; the banner has a
  band. Not done: townsfolk who walk about (no NPC walks yet anywhere).

## 2. Readability (can you see the hero, the enemy and the bullet)

- [x] **Blotchy ground blends.** Mirefen, Kelpmoor, Ribgate, Marrowmoor and the Tempest Stair mix two
  grounds in large camouflage blots with too much contrast; the hero gets lost in them. Lower the
  contrast between the blended tones, smaller blots, and keep paths clear.
  Done (history 88): it was the fog. A haze under softer drifts, and a clearing around the hero.
- [x] **Empty fields.** The Kite Isles, Zenith, the Open Blue and parts of the Amberlands are big flat
  areas of one color. Add ground details (tufts, stones, cracks, flowers) as decals placed by the
  scenery planner, not more trees.
  Done (history 89): three new ground details and denser decor in the Skyfold, a little more on the
  Amberlands' coast and dunes.
- [x] **Dark lands.** In the Duskmere and on the Tempest Stair the hero and enemies sink into the
  ground. Give actors a light rim or a stronger outline at night, or a bigger hero light there.
  Done (history 88): a pale rim on every actor when the light is dim.
- [x] **Nameplates overlap** in packs (two Dune Skitters on one line; a Gnawer under "Skin (hold)" and
  "Needs Skinning"). Stack plates that collide, and hide full-health plates of plain enemies until hurt.
  Done (history 88): one name per kind in a pack (plates already stacked). Not done: prompts over
  carcasses can still sit under a living enemy's plate.
- [x] **Tall trees hide the hero** (known). Fade a crown when the hero or a boss is under it.
  Done (history 88) for the hero; enemies behind a crown still hide.

## 3. Art polish

- [ ] **Late dungeons are long dark corridors:** Overflow (Drain), the Ashpan (Firebox), the Bloodways
  (Beating Dark), the Oil Store (Lantern). Few props, much black. A prop and light pass per dungeon,
  wider rooms where the layout allows.
  Started (history 91, 92): torches along every corridor's top wall, lamps in up-and-down ones. Left: props.
- [x] **Flat floors:** Belowstairs (Hall) repeats one tile; the Hall's red carpet is loud; the
  Stormloft's boards read as brick. A floor variation pass (`art_terrain.gd`).
  Done (history 93): a darker carpet with a lattice, boards with grain. Belowstairs kept plain.
- [ ] **Reused enemies:** dungeons from the Assembly on reuse earlier enemies in new colors (the
  Stormloft's four are the Marrow Well's). New silhouettes for at least each land's dungeon enemies.
  Started (history 94-96): the Stormloft's, Behind the Eye's and the Beating Dark's are drawn anew;
  four of the Skyfold's sixteen.
- [x] **Reused trees in the Skyfold:** the same round-crown tree stands in Marrowmoor, the Tempest
  Stair, Zenith and the Open Blue. One or two trees of its own per region.
  Done (history 97): a sunshade gilt tree for Zenith, a clustered birch for the Open Blue.
- [x] **Skyfold island edges** read as lake shores: draw the rock underside below the edge.
  Done (history 98).
- [x] **Boss sizes:** the Thunder Ram is the smallest of the Stormloft's three; check every dungeon's
  bosses side by side (`assets/sprites/bosses/`) for ones that read too small for their role.
  Done (history 99): the Thunder Ram, Gnawjaw and the Last Spark drawn bigger (`BossCanvas.grow`).
- [x] **Druid and smith looks** are uniformly brown (known).
  Done (history 100): short hair for the druid, a vine belt; black hair, moustache and a grey shirt for the smith.
- [ ] Attack effects: skill-specific hit effects (bursts reuse the plain projectile look); glowing
  shots that light the floor.

## 4. Mechanics and balance (after item 0's new baseline)

- [x] **Class spread:** in the Stormloft the warrior's boss fights take 83–90 s, the summoner's 19–22 s.
  The summoner kills bosses fastest in every dungeon, the mage dies most. Aim for about 2x between the
  fastest and slowest class, not 4x.
  Done (history 101): bot fixes (trade-off talents, attack pacing, reach), the warrior +3 attack a level, the
  ranger shoots slower. Now 1.15x to 1.9x; the ranger is fastest from the mid-20s.
- [x] **XP holes:** Pinefall, Glasswater, Stormcrown pay 15–35% less than the Marches' regions of the
  same level; the Greenmaw's first half a fifth to a third less; the Skerrows have no dungeon from 4 to 8.
  Done (history 102): measured again (the old numbers were from before quests carried the levels); more enemies
  in eight regions' camps, two camps more in the Kite Isles. Left: the Skerrows' dungeon gap (content).
- [x] **Companions:** enemies never attack the hound or the treant, and both hide behind big bosses.
  Done (history 103): an enemy a companion hits turns on it (not bosses); in front of big enemies.
- [x] **Economy with no bot:** crafting, houses, farming, camps, fishing and cooking prices are guesses.
  Write a small simulation (gold and materials per hour from the hunt bot's logs against the price
  lists) to find the prices that are off by an order of magnitude before a person plays.
  Done (history 104): the bot's `gold_min` and `tools/economy.gd`; houses were 10x too cheap and went up.
- [ ] **Bags stop growing at level 5:** the biggest has 10 slots (the Hollow). Bigger bags in later lands.
- [ ] **The bag's Skills list** is full (two columns of seven): the next profession needs a new layout.
- [ ] **Drops lost** when you die or leave; consider a loot bag at the death spot.
- [ ] **Bot gaps:** the top-down bot can't aim ranged attacks; the bots never camp, craft, farm or
  build, and never blink away. Each gap hides balance problems.

## 5. Audio

- [ ] Nothing has been heard by a person: 132 pieces of music from 67 scores, many shared between
  regions, and all the effects. A listening pass by the user is the only real fix; make it easy with a
  jukebox page in the debug console (`music <id>`, next/previous) and a list to mark "good / redo".
- [ ] A theme for each dungeon's last boss; victory music.

## 6. Content still to build (roadmap)

- [x] The Skyfold's second dungeon, the Hundred Nights (46–47, Zenith). Done (history 105).
- [x] The Eye of the Storm raid (50). Done (history 106).
- [ ] The Everburn and the Unwritten (40–50) and an ending.
- [ ] Something to do at level 50 (harder dungeon modes, weekly raid, collections).

## 7. Tech health

- [ ] **Files near the 1000-line lint cap:** `world_layout.gd` 996, `build_content.gd` 994,
  `cooking_content.gd` 985, `enemy_rigs.gd` 984, `autoplay.gd` 983, `rime_layout.gd` 988 and others.
  Split them before a feature has to.
- [ ] **Dungeons are made by throwaway scripts** in `.tmp/` that copy an older dungeon. Turn that into a
  real tool (`tools/new_dungeon.py` or GDScript), so a dungeon starts from a template on purpose.
- [ ] **Web build is 153 MB** (music and sound 87 MB): a lower music bitrate for web, or stream music.
- [ ] **The Windows build has never been run.**
- [ ] **DEV_NOTES is 1544 lines:** move history before entry 60 into `docs/HISTORY.md`.

## Suggested order

1. Item 0 (one session): fix the bots' potions, crit, save safety, the HUD seal; rerun every dungeon
   and write the new baseline. Everything else depends on these numbers.
2. Item 1 (one or two sessions): name, title, settings, save slots, Haven.
3. Item 2 (one session): ground blends, dark lands, nameplates.
4. A human playtest of the first hour, with the user, before more balance work.
5. Items 3 and 4 alternating with the content in item 6, one dungeon or land at a time.
6. Item 7 whenever a file blocks; item 5 when the user has time to listen.
