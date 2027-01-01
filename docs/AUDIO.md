# Audio

All sound is original and made from text in the repo, like the art. No samples. Never edit
the files in `assets/audio/`: change the source and rebuild.

| What | Source | Built files |
|---|---|---|
| Sound effects | `tools/content/audio/sfx_content.gd` | `assets/audio/sfx/*.wav`, `data/audio/sounds.tres` |
| Music | `assets/_source/music/*.txt` | `assets/audio/music/*.ogg` |
| Ambience | `tools/content/audio/ambience_content.gd` | `assets/audio/ambience/*.ogg` |

`godot --headless -s tools/build_audio.gd` builds everything in about a minute (it needs
ffmpeg). Name what you changed to build only that: `-- sfx`, `-- ambience`, `-- haven boss`.
Then run `godot --headless --import`.

## Changing a sound
- **How loud one sound is:** the second argument of its `_add` in `sfx_content.gd`. Every take
  is first brought to the same loudness, so the numbers compare.
- **How loud an instrument is:** `vol=` of its `voice` line in the score.
- **The whole mix:** `SoundMix.MAKEUP_DB`; music and ambience against the effects:
  `MUSIC_DB` and `AMBIENCE_DB` in `soundscape.gd`.
- The score format is described at the top of `music_maker.gd`, the effect layers at the top
  of `sfx_maker.gd`. A bar that doesn't add up fails the build.

## Playing a sound
- `Audio.play(&"coins")` for the hero and menus; `Audio.play_at(&"hatch", position)` for the
  world (softer from afar, panned, silent beyond `EARSHOT`).
- A sound can't stack on itself: its `gap` says how soon it may play again.
- Sounds for `EventBus` signals and for every button are in `SoundCues`. Enemies have an
  `EnemyVoice` child, the hero `Footsteps`.
- An unknown id only prints a warning in the game, but `tests/unit/test_audio.gd` fails on it.

## Names put together by the code
| Name | For |
|---|---|
| `attack_<class>`, `charged_<class>` | the six classes |
| `shot_bow`, `shot_crossbow` | shooting arrows (wands use the caster's `attack_<class>`) |
| `arrow_stick`, `magic_fizz` | a shot that hits a wall: a thing sticks, a spell goes out |
| `enemy_shot`, `enemy_magic` | an enemy throws something / casts |
| `skill_<skill id>` | class skills and interrupts |
| `alert_<voice>`, `die_<voice>` | `EnemyData.voice`, set by `VOICES` in `enemy_roles.gd` |
| `hit_<material>` | `EnemyVoice.MATERIALS`: voice → material |
| `step_<ground>` | the third entry of `Soundscape.PLACES` |
| `drop_<rarity>` | loot falling to the ground |

## Music and ambience
`Soundscape` looks at the scene four times a second and picks the piece: a boss fight first,
then the night (outdoors, except in the zones of `OWN_NIGHTS`), then the place. A piece you come back
to goes on where it was. In the open world a piece plays for a few minutes, then rests a while
so you hear the place. An open menu muffles the music. Caves add an echo to the effects.

The pieces share a four-note motif (the "lantern theme", steps 5 1 2 3 of the scale), so the
world sounds like one place. New pieces should use it somewhere.

Two regions can share a piece: `Soundscape.SHARED` (Saltwind Coast plays Palmshade's, Redstep Mesa
plays Gildsand's, Driftholm's fields the town's, Stormshoal Kelpmoor's, Fernreach the piece of
Vinewharf, Thunderroot Drumhollow's, Applemere Windfall's waltz, the Broken Crown Bannerfield's march, Pinefall Thawmouth's waltz, Stormcrown the White Stair's bells, the Coral Steps Hangwater's, Wreckwall the Long Trench's, the Lanternless Shore Lampwick's, the Shatterfields the Quiet's, Cogwater Tinwhistle's, the Idle Works the Smokeflats', Ribgate Knucklebay's, the Skullcap Heartpit's). Giantsfall has three: `knucklebay` (a lute and flute in D minor, three to the bar), `marrowmoor` (a slow harp and ocarina in E minor) and `heartpit` (a kick drum that beats like a heart under horns in C minor). The Skyfold has three: `kitewharf` (harp and flute in D, three to the bar; the Kite Isles too), `cloud_gardens` (slow bells and flute in F; Zenith too) and `open_blue` (far-thunder drums and a horn in E minor; the Tempest Stair too). The Stormloft's `loft`: quick, A minor, pizzicato, bells and a horn. The Hundred Nights' `nights`: a slow lullaby in B flat, harp, flute and a clock. The Eye of the Storm's `gyre`: a low line that never lands under a waltz in E minor, G major in the middle. The Amberlands have their own background sound, `shore` and `dunes`; the Rimelands `blizzard`, the Undertide `undersea`, and steps in snow (`step_snow`);
their dungeons have a piece each (`cistern`, `tombs`) over the older cave sounds, and so have the
Drowned Belfry (`belfry`, a waltz) and the Gullet (`gullet`, a work song over a heartbeat), the Honeyed Door (`hive`) and the
Rootvault (`vault`), the Kiln (`kiln`), the Muster Barrow (`barrow`, two marches that never met) and the Crownless Hall (`hall`, a minuet),
the Breathing Hole (`breath`) and the Long Winter (`winter`), the Unsinkable (`liner`, the waltz the band is still
playing) and the Drain (`drain`), the Chrysalis (`chrysalis`, a slow waltz in C minor inside a cocoon) Noonfall (`noonfall`, heat over black glass) the Last Lantern (`lantern`, a slow waltz in D minor with a fog bell) the Assembly (`assembly`, a stamping
beat and a clockwork marimba in D minor) the Firebox (`firebox`, a slow forge beat, breathing horns and a
cello in E minor) and the Marrow Well (`well`, a lullaby in D minor, three to the bar, a humming choir, a harp
like dripping water and a far-off heartbeat) and Behind the Eye (`eye`, E minor in four: a bell that keeps starting
the same figure and breaking off, held strings, a cello thinking aloud and a soft ticking pulse) and the Beating Dark (`dark`, C minor at 64: a lub-dub on the drum
under everything, a cello walking in time, swelling strings and a far bell).

## Volumes
`SoundMix` makes the buses in code: Music, Effects, Ambience, and Interface (follows Effects).
The player sets 0 to 10 on the Esc page or with "Sound" on the title (`SettingsScreen`); it is
kept in `user://settings.cfg`, outside the saves. A limiter on Master stops clipping.
