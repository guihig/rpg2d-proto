# Open world plan

User request (2026-12-21): "the game should be an open world, with dungeons/raids being
instanced zones with predefined maps (like WoW)". Decisions (asked):
- **Seamless map.** One big outdoor map with Haven inside it; no loading between zones.
- **Haven + 4 zones** (the user chose "3–4"; zone 4 is the last phase and can be cut).
- **Instances reset on leave.** Each entry is a fresh copy of a fixed map. The raid (the
  Warden) has a loot lockout: its loot once per in-game day; you can still fight it.
- **Respawning camps.** WoW-style fixed camps and wanderers; zones have level ranges; a
  cleared camp comes back after ~90 s of game time.

## The world

```
 +-------------------------+-------------------------+
 | Whisperwood   (3–5)     | Ashen Ridge   (7–9)     |
 | dim old forest, river   | cliffs, ash, embers     |
 | ▼ The Hollow (4–6)      | ▼ Warden's Heart (raid) |
 +-----------  pass  ------+-------  bridge  ---------+
 | Hearthmeadow  (1–3)     | Mirefen       (5–7)     |
 | fields, farms, HAVEN    | marsh, pools, fog       |
 | ▼ The Burrows (2–4)     |                         |
 +-------------------------+-------------------------+
```
- Each zone is about 96×72 tiles (1536×1152 px, ~3×4 screens); the world is ~192×144
  tiles. Borders are natural (cliffs, river, dense trees) with a few passes, so zones are
  read as places and the route through them follows the level ranges.
- **Haven** sits in Hearthmeadow: today's town, with its walls and gates opening onto the
  fields. Its NPCs and services stay as they are.
- **Instances** are the existing dungeons on their fixed maps: the Burrows (entrance in
  Hearthmeadow), the Hollow (in Whisperwood), and the Warden's Heart raid (moved from
  behind the Hollow to Ashen Ridge, and harder). An entrance is a cave mouth / ruin with
  a `TravelGate`; leaving or dying puts you back at the entrance outside. (Since 2026-12-24 all
  three are `OpenDungeon`s: you wake at a waystone inside and the run is saved.)
- **Waystones** (one or two per zone): touching one discovers it (saved). You respawn at
  the nearest discovered waystone when you die, and the world map (M) can fast-travel
  between them.

## One land (2026-12-23, replaces the zone grid above)

User request (2026-12-23): "The map shouldnt be divided by zones soo abruptly, make one big
map, that intersects the zones smoothly without looking like it". The four walled
rectangles are gone; the places kept their cells, so quests, saves and bots still fit.

- **World:** 288×216 cells (was 200×152), one landmass with a coastline (`COAST`) and sea
  at the edge instead of rock. Mountains (`RANGES`) and the Emberrun river are landforms
  with ways through, not borders. Roads curve and join into loops.
- **Regions** (`RegionField`): each outdoor `ZoneData` is a few circles (`hearts`) bent by
  noise. A cell has a weight per region (they add up to 1) that fades over a wide band.
  - Ground: moss and ash lie in ragged patches over grass that runs on underneath.
  - Trees, clutter and decor: `_style_at(cell)` picks a region by weight, so they mingle.
  - Pools (bog, lava) need a 72% share, so they thin out before the border.
  - Light and fog: the Overworld mixes `tint` and `fog` by weight where you stand.
  - The name (banner, quests) is the strongest region, with a margin against flicker.
- **More ways round:** Whisperwood now joins Ashen Ridge directly over the High Pass. The
  level gap (3–5 to 7–9) is the only guard.
- **Outer lands:** 19 more camps, 11 herb patches and 4 landmarks (Gull Point, the South
  Strand, the High Pass, Cinder Shore).
- Saves standing where a hill or water is now wake at the nearest found waystone.
- `tests/integration/test_seamless_world.gd` walks the map: no jumps in light or fog, every
  place can be reached from Haven, camp levels fit their region.

## Lands (2026-12-24)

User requests (2026-12-24): "we to expand, more zones, more dungeons, more continents, more
enemies, many more", then "i am planning on the max levels beign 50, and the player has to have
multiple choices of leveling zones of same levels [...] and a harbor to connect these islands or
continents". The user approved this plan ("yes, go ahead with this"). Names, themes and order
are Claude's picks. From level 3 on there are three or more zones for every level, in at least
two lands. Each land is one seamless map with its own towns, enemies, music and dungeons.

| Land | Levels | Zones | State |
|---|---|---|---|
| Midwater, the harbor island | safe | where all ships meet | built |
| Hearthlands | 1–9 | Hearthmeadow 1–3, Whisperwood 3–5, Mirefen 5–7, Ashen Ridge 7–9 | built |
| Skerrows, windy fishing islands (second start) | 1–12 | Driftholm 1–4, Kelpmoor 3–6, Bellcliff 6–9, Stormshoal 9–12 | built |
| Greenmaw, a jungle over ruins | 4–16 | Fernreach 4–7, Blossomdeep 7–10, Drumhollow 10–13, Thunderroot 13–16 | built |
| Amberlands | 9–15 | Saltwind Coast 9–11, Palmshade 10–12, Gildsand 11–13, Redstep Mesa 13–15 | built |
| Russet Marches, endless autumn | 13–25 | Applemere 13–16, Bannerfield 16–19, Crowgate 19–22, the Broken Crown 22–25 | built |
| Rimelands, frozen north | 14–25 | Pinefall 14–17, Glasswater 17–20, the White Stair 20–23, Stormcrown 22–25 | built |
| Undertide, a walkable sea floor | 16–29 | Coral Steps 16–19, Pearlfields 19–22, Wreckwall 23–26, the Long Trench 26–29 | built |
| Duskmere, no sun | 22–32 | Lanternless Shore 22–25, Mothwood 25–28, the Shatterfields 28–31, the Quiet 30–32 | built, with the Chrysalis (26–27), Noonfall (29–30) and the Last Lantern raid (33) |
| Brass Reach, a machine city | 25–37 | Cogwater 25–28, Smokeflats 28–31, the Idle Works 31–34, Boilerheart 34–37 | built (tier 5 gear starts here); the Assembly (33–34) and the Firebox (36–37) built |
| Giantsfall, a giant's bones | 28–40 | Ribgate 28–31, Marrowmoor 31–34, the Skullcap 34–37, Heartpit 37–40 | built (more tier 5 gear, skyiron), the Marrow Well (35–36), Behind the Eye (38–39), the Beating Dark raid (39–40) |
| Skyfold, floating islands | 32–50 | Kite Isles 32–35, the Cloud Gardens 35–38, Tempest Stair 39–42, Zenith 43–46, the Open Blue 47–50 | built (the first tier 6 gear, zephyrite, cloud shadows), the Stormloft (42–43), the Hundred Nights (46–47) and the Eye of the Storm raid (49–50) |
| Everburn, glass and fire | 36–50 | Emberwood 36–39, Cinderfall 40–43, Lanternglass 43–46, Crownfire 47–50 | – |
| Unwritten, the pale edge, the ending | 40–50 | Inkshore 40–43, the Blank Fields 43–46, the Margins 46–49, the Last Page 48–50 | – |

Dungeons: two per land. Raids: the Warden's Heart 9 (built), the Kiln 15 (built), the Long Winter 25
(Rimelands, built), the Last Lantern 33 (Duskmere), the Beating Dark 40 (Giantsfall), and three at 50:
the Eye of the Storm (Skyfold), the Glass Throne (Everburn), the Final Word (Unwritten).

Order: Duskmere; Brass Reach and Giantsfall; Skyfold, Everburn, Unwritten.

- **Code:** `Lands` lists them (name, scene, map picture); `Character.land` is where the hero is.
  `tools/build_world.gd` builds each from its layout with `LandBuilder`. The two layouts have
  the same constants, so a new land is a new layout file, a town painter and its art.
- **Ships:** a `Ferry` (a `TravelGate`) at a pier opens the sea chart (`SeaChartScreen`): the lands
  drawn where they lie, and where this harbor sails (`Lands.routes`: the hub and the land's `near`;
  from Midwater everywhere). Levels are colored by the gap to yours; a land that starts 3 or more
  levels above you needs a second press. Every land has a spawn called `Harbor`.
- **Midwater** (`midwater_layout.gd`, `midwater_painter.gd`, `midwater_content.gd`): no enemies; its
  forge and cauldron know the recipes of every other town. A new land adds its books there.
- **The Skerrows** (`skerry_layout.gd`, `driftholm_painter.gd`, `skerry_content.gd`,
  `skerry_items.gd`): four islands (`COAST` and `MORE_COASTS`) joined by bridges (`PIERS`). A new hero
  picks a home, Haven or Driftholm (`Lands.HOMES`, the last row of the character creator).
- **The Greenmaw** (`maw_layout.gd`, `vinewharf_painter.gd`, `maw_content.gd`, `maw_items.gd`): one
  island bent around a bay, a river between Blossomdeep and Drumhollow with one bridge. Reached by
  ship. It crosses the border between gear tiers: Fernreach and Blossomdeep drop tier 1, Drumhollow
  and Thunderroot tier 2.
- **The Russet Marches** (`marches_layout.gd`, `windfall_painter.gd`, `marches_content.gd`,
  `marches_items.gd`): one landmass with four lobes. From Applemere two roads lead on, east over the Tally to
  Bannerfield or north to Crowgate, and both end in the Broken Crown. The first land of tier 3 (from
  level 16; Applemere drops tier 2). Its two dungeons are the Muster Barrow (Bannerfield) and the
  Crownless Hall, behind the castle's own door in the Broken Crown.
- **The Rimelands** (`rime_layout.gd`, `thawmouth_painter.gd`, `rime_content.gd`, `rime_items.gd`): one
  landmass that climbs from a hot harbor in the east. From Pinefall the road goes up to Glasswater, a frozen
  lake whose dark holes are pools; from Tenhole on the lake, west up the White Stair or straight north to
  Stormcrown. The same levels, tier, metals and drop table as the Marches (Pinefall drops tier 2 up to level 15). A region's
  `"snow"` in the layout makes it snow (`ZoneData.snow`, mixed like the fog). Its dungeon is
  the Breathing Hole, down the ladder of the diving hut on Glasswater; its raid, the Long Winter, is behind
  Winter's Door in Stormcrown.
- **The Undertide** (`tide_layout.gd` with its people and shops in `tide_folk.gd`, `hangwater_painter.gd`,
  `tide_content.gd`, `tide_items.gd`): one landmass you walk on under the sea. Hangwater is at the west shore;
  from Branchwick in the Coral Steps the road goes north-east over the Leftover (a river under the sea) to the
  Pearlfields, or south to Wreckwall, and both lead down into the Long Trench. The first two regions drop tier 3,
  enemies from level 25 on tier 4. A region's `"sea"` is how much light reaches it (`ZoneData.sea`, `ZoneSea`). Its dungeons are
  the Unsinkable (`liner`), the ship in Wreckwall, and the Drain (`drain`), under the Grate in the Long Trench.
- **The Duskmere** (`dusk_layout.gd`, written by a script from the real `RegionField`; people in `dusk_folk.gd`,
  `lampwick_painter.gd`, `dusk_content.gd`): the land the sun left. Lampwick is at the west shore and walks its
  great lantern out every evening; from Wickford the roads go north into the Mothwood, east across the Shatterfields
  (where the sun broke; its pieces still glow) and north-east into the Quiet, where sound gave up. A region's
  `"dusk"` takes that share of daylight away (`ZoneData.dusk` → `DayNight.dusk`), so noon there is night with a
  lantern; the clock, camps and moonpetals still follow the real hour. It stops at 32, the last level of tier 4.
  Its first dungeon is the Chrysalis (`chrysalis`, 26–27), a cocoon under the Mothwood's roots off the Silkhollow
  road, with the moth-keepers' village Lampblack and three bosses: Dame Dustwing, the Candle Thief, the Unhatched.
  The second is Noonfall (`noonfall`, 29–30), the crater beside Where the Sun Fell, with the diggers' village
  Shardrest and four bosses: the Gaffer, Lady Facet, the Last Spark and High Noon. Its raid is the Last Lantern
  (`lantern`, 32–33, one run a day), the lighthouse at the north point past Hushby, where the keepers kept the
  last flame of the sun until it began to burn the tower: the Shutter, the Night Watch, the Unlit and the Last
  Flame, which holds the tier 4 legendaries.
- **The Brass Reach** (`brass_layout.gd`, written by a script from the real `RegionField`; people in
  `brass_folk.gd`, `tinwhistle_painter.gd`, `brass_content.gd`): a machine city the Makers built to build itself,
  wound up and left; tinkers live in its gaps and keep it oiled. Tinwhistle on the west shore, Cogwater's canals
  around it, the Smokeflats north, the Idle Works east and Boilerheart in the far north-east. Tier 5 gear starts
  in the Idle Works (level 33). Its first dungeon is the Assembly (`assembly`, 33–34), the hall under the Idle
  Works where the city's machines were put together; the line never stopped, and lately it has run short of
  brass. Its door is a house of its own (`assembly_hall`) off the Foreman road. The night shift camps in the
  Canteen; three bosses: Mother Press, the Timekeeper and the Prototype (the first machine, never finished).
  The second is the Firebox (`firebox`, 36–37), inside the Boiler in Boilerheart, whose door is the Boiler's
  own: the fire has been winding the Mainspring tighter for forty years. The stokers who went in to bank it
  live in the Ashpan; the Bellows, Sister Valve and the Flue Wyrm keep it burning, and any two of them open
  the damper to the Heart, where the Mainspring is.
- **Giantsfall's dungeons:** the first is the Marrow Well (`well`, 35–36), down the split thighbone in
  Marrowmoor into the marrow, where the giant's dreams pool. Its door is the well house itself (`marrow_well`,
  a path round to its south side). The moor folk who come down to sleep live in the Lull; down the west side
  the Marrow Mother (who makes blood for nobody), down the east the Old Nightmare (the dream the giant always
  had), and either one opens the Soft Door to the Bottom of the Well, where the Long Fall (its last dream,
  falling) never lands. The second is Behind the Eye (`eye`, 38–39): the Eye on the Skullcap is a socket of
  still water, and its door; you swim down through it and come up inside the skull, where the giant thinks
  and never finishes. The Browhold folk who went in to listen live in the Listening Room. The Iris (which
  keeps all it ever saw), the Old Grudge (which never forgave) and the Forgotten (which takes everything) keep
  it from its last thought; any two open the Last Fold to the middle of the mind, where the Last Thought, the
  one it had as it fell, is still being thought. The raid is the Beating Dark (`dark`, 39–40, one run a day):
  the Heart in Heartpit is its door, and inside the heart still beats. The Pulsehold folk live in the Right
  Atrium in time with it. The Valve, the Murmur and the Clot King keep the Heartstrings; any two slacken them,
  and at the Top of the Heart the Stowaway, which rode down inside the giant, works the heart to keep its ride
  alive. It holds Giantsfall's legendaries.
- **The Skyfold's dungeons:** the first is the Stormloft (`loft`, 42–43), inside the great lightning rod on the
  Tempest Stair, whose door is the rod's copper housing (`storm_rod`). The rodkeepers who catch storms in jars
  live in the Coilhouse. The Jarred Gale (a cracked jar of storm) and the Thunder Ram (a goat struck by
  lightning) keep the Copper Door; either opens it, and at the Top of the Rod is the Bolt That Stayed.
  The second is the Hundred Nights (`nights`, 46–47), behind the gate in Zenith (`zenith_gate`). The sun there
  has not set for a hundred years, and every night that should have come is folded, tied with string and
  stacked behind the gate. The stargazers live in the Eyepiece, at the bottom of a ring of halls. The Unrisen
  Moon, the Nine-Star Heron and the Late Comet keep the Evening Door; any two open it, and in the middle of
  the ring waits the Hundredth Night.
  Its raid is the Eye of the Storm (`gyre`, 49–50), one run a day, behind a wheel of cloud at the Last Post
  (`last_post`) on the Open Blue. In the middle of the wind that folded the land up it doesn't blow at all, and
  everything it took has come down there. The people live in the Lull, in the centre, and three arms wind out
  from it, each to a boss: Number Nine (a house looking for its street), the Thunderhead and the Runaway Kite.
  Any two thin the Eyewall, and behind it is the Long Wind, which only ever wanted to be let in.
- **Gear follows levels:** `GearTiers.LAST_LEVEL` says which levels a tier covers (9, 15, 24, 32,
  41, 50). An enemy above its table's tier drops the next tier's gear of the same rarity; nothing
  gets weaker. Zones of the same level in two lands share a tier.
- **A new land** needs: a layout (with a `PLOT` for the house and its row in `home_content.gd`; its herbs and merchant in `farm_content.gd`), a painter, an entry in `Lands.ALL` (levels, chart spot, `near`), a
  `GROUND` color in `world_minimap.gd`, sounds in `Soundscape.PLACES`, and `build_world.gd` LAYOUTS.
  The builder also draws its sea chart picture (`assets/sprites/chart/`).
- **Waystones** only reach inside one land. A saved position from another land is ignored.
- **Pools:** `TIDY_POOLS` rounds a layout's pools and drops puddles (off for the Hearthlands, so the
  marsh stays as it was); `"pool_grain"` in a zone style sets their size.
- **Dungeon mouths:** in the Amberlands the Cistern Steps (Palmshade) and the Hourglass Tombs
  (Gildsand), and the Kiln, a raid, at the top of Redstep Mesa. In the Skerrows the Drowned Belfry (Bellcliff) and
  the Gullet (Stormshoal). In the Greenmaw the Honeyed Door (Blossomdeep) and the Rootvault
  (Thunderroot). In the Russet Marches the Muster Barrow (Bannerfield) and the Crownless Hall (Broken Crown).
  In the Rimelands the Breathing Hole (Glasswater) and the Long Winter, a raid (Stormcrown).
- Tests: `tests/integration/test_amberlands.gd`, and `land_checks.gd` runs the seamless-world
  checks on every land.

## How it's built (code)

- `tools/build_world.gd` + `tools/content/world_layout.gd`: like the hub and dungeon
  builders, a **layout file** (zone rects, biome per zone, borders and passes, paths,
  water, landmarks, camps, waystones, instance entrances) is painted into
  `src/world/overworld/world_map.tscn`. The generator overwrites the map; edit the layout.
  Painting is seeded per zone, so the map is fixed (a "predefined map"), not random.
- `src/world/overworld/overworld.tscn` (`Overworld extends Level`) replaces `hub.tscn` as
  the start scene. Haven's NPC/service wiring moves from `hub.gd` into it, keeping node
  names (World/Merchant, World/Forge…) so the hub tests port over.
- `ZoneData` (.tres per zone): id, name, level range, rect, ambient tint (Whisperwood is
  dimmer, Mirefen foggy), enemy roster. A `ZoneTracker` on the player emits
  `EventBus.zone_entered`, shows a banner ("Whisperwood · 3–5") and blends the tint.
- `Camp` node: spawn points + enemy ids + level. It **spawns its enemies only when the
  player comes within ~1.5 screens** and despawns them (if not fighting) when they leave,
  so only nearby camps cost anything. When all are dead it waits `respawn_time` (game
  time) before it can spawn again. Wanderers are camps with one enemy and a patrol path.
- **Enemy levels:** `EnemyScaling` (pure, tested): stats grow per level above the enemy's
  base (≈ +20% HP, +10% attack per level); XP follows the level gap (enemies 5+ levels
  below you give little, WoW's "grey" mobs). Existing `EnemyData` stay the base; camps set
  the level.
- `InstanceData`: id, scene, kind (dungeon/raid), level range, entrance spawn, lockout.
  Raid lockout uses a saved **world clock** (`GameState.world_time`, game time; one
  in-game day = 20 minutes of play). Locked: the boss drops no loot and the screen says so.
- Saving: `Character` keeps discovered waystones, lockouts and its last position (saved
  when touching a waystone, leaving an instance and on the save points that exist now).
  Continue puts you back where you were. Old saves start at Haven.
- Quests get an **explore** objective (reach a landmark/zone) and per-zone quest givers in
  Haven and at outposts.
- Performance: one big TileMapLayer per layer is fine at this size; enemies only exist
  near the player; outdoor maps use no 2D lights (daylight), only the zone tint.

## Art needed (all original, through `tools/build_art.gd`)
- Outdoor terrain: grass is there; add **dirt path**, **water** (shore edges, animated,
  solid), **marsh mud**, **ash/stone** ground, **cliff ledges** (rock terrain exists).
- Props: trees (2×3 tiles, canopy drawn over the player, solid trunk), bushes, flowers,
  rocks, fences, crops, bridges, reeds, dead trees, ember vents, ruins, cave mouths.
- New enemies (2 per zone, original): Hearthmeadow: *Thornback Boar* (charges), *Dewling*
  (hops, small rings). Whisperwood: *Barkling* (walking stump, seed shots), plus spiders
  and wisps above ground. Mirefen: *Bog Lurker* (ambush from pools), *Marsh Shade*.
  Ashen Ridge: *Cinder Imp* (fast, fire spirals), *Stone Sentinel* (slow elite). They reuse
  the existing enemy states and bullet patterns; mostly new data + art.

## Status
Phase 1 is done (2026-12-21). What differs from the plan above: outdoor cliffs are a
grassy plateau terrain covered in trees (the cave rock read as a black pit in daylight),
and zone tints wait for Whisperwood. Camps don't patrol yet (no wanderers).

Phase 2 is done (2026-12-21): Whisperwood (levels 3–5) north of Hearthmeadow through the
north pass, dimmer (a blue-grey zone tint the Overworld blends to), with dark oaks, dead
trees, ferns, mushrooms and logs; the Barkling; 10 camps (spiders, barklings, wisps, a
shade); Thornwatch, the scouts' outpost (campfire, waystone, Scout Fenna); the Moonpool;
and the Hollow's mouth, now the Hollow's real entrance (open: walking there is the gate;
the old sealed cave in the meadow is gone). New quest goal EXPLORE ("reach a place"),
fired by `Landmark` nodes and zone entry (`EventBus.place_reached`). Quests: Elder
Maribel's "The Road North" (reach Thornwatch), then Fenna's "Walking Wood" (5 barklings)
and "Eyes on the Wood" (find the Moonpool and the Hollow's mouth). The world builder
now takes any number of outdoor zones, each with a style (tree mix, density, clutter,
decor) in the layout.

Phase 3 is done (2026-12-21): Mirefen (levels 5–7) east of Hearthmeadow over the east
causeway (the farm track continues east). Marsh look from the layout style: its own
terrains (marsh moss, murky bog water), noise-scattered pools ("pools"), lily pads,
reeds, cattails, willows; a pale green tint and drifting fog (`ZoneData.fog`,
`ZoneFog`: a shader overlay anchored to world pixels, cut into 4 alpha steps). Enemies:
the Bog Lurker (sunk in the mud, dim and unhittable until you're within 70 px, then it
surfaces and lunges; `Lurk` state) and the Marsh Shade (slow 4-way spirals). 10 camps.
Mirestead (campfire, waystone, Bogwarden Hale), the Sunken Shrine (pillar ring, green
light, waystone), the Old Ferry. Quests: Maribel's "East of the Fields" (reach
Mirestead), Hale's "Teeth in the Mud" (6 lurkers) and "The Drowned Shrine" (find it + 4
shades). **World map (M):** `tools/build_world.gd` also draws
`assets/sprites/world_map.png` (1 px per cell); `WorldMapScreen` shows it with zone
names, found waystones and landmarks and you; standing at a found waystone you pick
another and travel (the overworld reloads at its marker). `map_zoom` (Z, pad Y) or the
mouse wheel zooms out to the whole world: every land on the sea chart (`ChartArt`, shared
with `SeaChartScreen`), a dot where you are, and the lands' levels. Not done: hiding
unexplored parts of the map; zooming in on another land.

Phase 4 is done (2026-12-22): Ashen Ridge (levels 7–9) north of Mirefen, up the Cinder
Steps from the Sunken Shrine. Grey ash ground with ember specks, lava pools (solid,
like water), an ash-topped plateau (`plateau_row`; two plateau looks overlap a cell so
no seam shows), burnt and dead trees, ember vents, obsidian rocks. Enemies: the Cinder
Imp (fast, tight fire spirals and aimed bursts) and the Stone Sentinel (32×32 elite,
90 HP, defense 6, 0.9 s windup before a heavy lunge). 10 camps; Emberwatch (Ashkeeper
Corin, waystone) and the Obsidian Gate (raid entrance, waystone). **The Warden's Heart
is a raid now:** its entrance is the Obsidian Gate (the Hollow's Heart door is sealed),
the Warden fights at level 9 with 6× HP (8× after phase 5; `Enemy.hp_scale`, set per room in
`build_dungeons.gd`), and its loot drops **once per in-game day**: `WorldClock`
(`Character.clock`, saved; GameState advances it while unpaused; a day is 20 minutes)
keeps `lockouts` (since 2026-12-24 the whole raid run is daily, with four bosses); a locked Warden says so when it wakes and drops nothing; the world
map shows the clock and the raid's status. Quests: Corin's "Sparks on the Wind" (8
imps) and "The Stone Watch" (3 sentinels + find the Gate); the Elder's "Heart of the
Hollow" now points at the ridge (level 8+). Fixed on the way: outdoor cave mouths north
of Haven were drawn under the ground tiles (`TravelGate.behind`).

Phase 5 is done (2026-12-22): a balance pass with the bots, all six classes, 180 s
hunts at each zone's middle level (meadow 2, wood 4, mire 6, ridge 8) with a weapon a
player would have by then, plus the raid at levels 8 and 9. Most of the work was making
the bot trustworthy first (pathfinding, human dodge rate, telegraph reading; see
DEV_NOTES 22). Zone pacing came out even: a zone's two levels take the bots 1.4 / 2.0 /
2.8 / 2.7 minutes (meadow → ridge; people will take a few times longer), so XP and
enemy numbers were left alone. Changes: melee swings cut enemy bullets, kiting enemies
back off at 60% speed, warrior (attack speed 1.15, +5 HP and +2 defense per level,
speed 96) and rogue (+4 HP and +1 defense per level) tuned, and the raid Warden has 8×
HP (6× before; the slam/charge stayed). With 4 extra potions every class wins the raid
at level 8 and 9 in 34–70 s, most drinking 3–5 potions; without them about half the
bots die once.

Phase 6 is done (2026-12-22): **gathering and Alchemy**. (Since 2026-12-24 the skill
shows as Herbalism, and veins are worked with Mining: see DEV_NOTES history 44.) Herb patches and ore veins
(`GatherNode` + `GatherData` in `data/gathering/`, placed by `world_layout.gd` GATHER):
one herb per zone (Sunleaf in the meadow, Glowcap in the wood, Bogbloom in the marsh,
Emberroot on the ridge; 7–8 patches each) and iron veins at the old quarry and on the
ridge. Use one (E) to harvest 1–2 for Gathering XP; it shows a picked stub and regrows
after 2 minutes (veins 3; game time, not saved). Each herb needs a Gathering level (1 / 3
/ 5 / 7), so it opens as you reach its zone. In Haven, Wren the Herbalist (west garden)
gives three quests and her cauldron brews potions on the new **Alchemy** skill: health
(Sunleaf), greater (Glowcap), the new Superior Potion (55 HP, Bogbloom) and Ember Elixir
(90 HP, Emberroot). Recipes now name their skill, so the same `CraftScreen` serves the
forge and the cauldron. A new CRAFT quest goal counts brews. Q now drinks the weakest
potion that heals what's missing. Bots ("gather" hunts): 4–5.6 harvests a minute, about
a Gathering level per zone in 2.5 bot-minutes, at a quarter less hunting XP.

Phase 7 is done (2026-12-22): **day and night**. The world clock (20-minute days, from
06:00) now drives the outdoors: `DayNight` multiplies the zone tint by the sky (a cool
blue at night, 20:00–05:00), lights the player's lantern and turns fires, torches and
glows up at night; Haven's wall torches got lights and ridge lava glows. Camps spawn a
level higher at night, and 8 night-only camps (wisps and shades, two per zone) come out
after dusk and leave at dawn. Moonpetals (Gathering 2, in the meadow and around the
Moonpool) open only at night and make the Moonlit Draught (45 HP, Alchemy 4); Wren has
a 4th quest for them. A sun/moon clock sits on the HUD; banners say when night falls.
Bots: night hunts give about +40–50% XP per minute for 10–50% more hits.

Phase 8 is done (2026-12-22): **a living world**. Enemies show their level over their
heads, colored by the gap to yours (red/orange above, yellow even, green and grey for
less XP). Six patrols walk the roads (dewlings on the quarry road, boars by the Burrows,
spiders toward the Hollow, marsh shades to the Sunken Shrine, imps toward the Obsidian
Gate and the smoldering fields); they stop to fight and walk back to their spots after.
A corner minimap shows the land around you with waystones, rest spots, herbs you can
pick and enemies. Campfires in Haven (new, by the south benches), Thornwatch, Mirestead
and Emberwatch let you rest until dawn or nightfall: it heals, regrows herbs and refills
emptied camps. Bots: day XP/min up about 10–25% from the patrols.

Phase 9 is done (2026-12-22): **class skills** (not an open-world feature, but the
next phase the user picked). Three active skills per class on keys 1–3, unlocking at
levels 1, 3 and 5 (see GDD), with cooldowns, mana costs (none for warrior and rogue), a
HUD skill bar and a Skills page in the talent screen. Bots: 26% fewer hits taken,
deaths 5 → 1 over 24 runs; the warrior's XP/min rose 34–111% and no longer trails.

## Phases (each one ends tested, bot-checked, documented and committed)
1. **Framework + Hearthmeadow.** World builder and layout, Overworld scene with Haven
   inside, ZoneData + banner, Camps (spawn near / despawn far / respawn), enemy levels and
   XP gap, the Burrows as an instance (enter/leave/death returns outside), waystones with
   discovery and death respawn, saved position. Outdoor art for the meadow (path, water,
   trees, flowers, fences) and its two enemies. Bot: walks out of Haven to the Burrows.
2. **Whisperwood + the Hollow entrance.** Forest art, Barkling, zone tint, explore
   quests, outposts.
3. **Mirefen + world map.** Marsh art and enemies, M map with zone names, discovered
   waystones and fast travel.
4. **Ashen Ridge + the raid.** Ridge art and enemies, the Warden's Heart moved here and
   tuned as a raid (level 8+), the world clock and loot lockout.
5. **Balance pass** with bots across the zone levels; docs.
6. **Gathering + Alchemy.** Herb patches and ore veins in every zone (Gathering skill),
   Wren the Herbalist and her cauldron in Haven (Alchemy skill), stronger potions,
   CRAFT quest goals, a "gather" bot mode.
7. **Day and night.** The world clock drives the outdoor light, the player's lantern
   and the torches; camps are stronger at night, night-only camps and herbs.
8. **Living world.** Enemy level tags, patrols on the roads, a corner minimap and
   campfires to rest at until dawn or nightfall.
9. **Class skills.** Three active skills per class on keys 1–3 (bursts, dashes, a
   blink, buffs, a heal, a double summon), HUD bar, Skills page, bot support.

## Open points (decide when we get there)
- Mounts or faster travel inside zones (the world is ~6×8 screens across).
