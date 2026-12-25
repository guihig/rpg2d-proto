extends RefCounted
## The bigger props of the open dungeons (their layouts use them by name).
## Pixel maps: assets/_source/art/<dungeon>.txt.

const WARM: Color = Color(1.0, 0.75, 0.45)
const TEAL: Color = Color(0.4, 1.0, 0.88)
const VIOLET: Color = Color(0.75, 0.55, 1.0)
const BLUE: Color = Color(0.45, 0.7, 1.0)
const GOLD: Color = Color(1.0, 0.85, 0.4)
const EMBER: Color = Color(1.0, 0.45, 0.28)
const LIME: Color = Color(0.7, 1.0, 0.5)

## Art of the bigger props, in atlas tiles, and how they stand:
## name -> [art, solid box px, frames, glow radius, glow color, glow height]
const ALL: Dictionary[String, Array] = {
	"camp_tent": [Rect2i(6, 60, 2, 2), Vector2(26, 9)],
	"village_tent": [Rect2i(8, 60, 2, 2), Vector2(28, 9)],
	"market_stall": [Rect2i(10, 60, 2, 2), Vector2(28, 9)],
	"lamp_post": [Rect2i(12, 60, 1, 2), Vector2(6, 5), 1, 76, WARM, 24.0],
	"dead_lamp": [Rect2i(13, 60, 1, 2), Vector2(6, 5)],
	"cocoon": [Rect2i(14, 60, 1, 2), Vector2(10, 6)],
	"mourner_statue": [Rect2i(15, 60, 1, 2), Vector2(12, 7)],
	"glowcap_tall": [Rect2i(0, 62, 2, 2), Vector2(12, 7), 1, 56, TEAL, 22.0],
	"glowcap_small": [Rect2i(2, 62, 1, 1), Vector2.ZERO, 1, 30, TEAL, 8.0],
	"gravestone": [Rect2i(3, 62, 1, 1), Vector2(10, 5)],
	"candles": [Rect2i(4, 62, 1, 1), Vector2.ZERO, 1, 34, WARM, 8.0],
	"rubble": [Rect2i(5, 62, 1, 1), Vector2(12, 6)],
	"brazier": [Rect2i(12, 59, 1, 1), Vector2(10, 6), 2, 60, TEAL, 10.0],
	"throne": [Rect2i(14, 62, 2, 2), Vector2(24, 8)],
	"sunken_bell": [Rect2i(0, 64, 2, 2), Vector2(26, 8)],
	"village_well": [Rect2i(2, 64, 2, 2), Vector2(26, 9)],
	"village_house": [Rect2i(4, 64, 3, 3), Vector2(40, 14), 1, 44, WARM, 16.0],
	"ruined_house": [Rect2i(7, 64, 3, 3), Vector2(40, 14)],
	"floor_web": [Rect2i(10, 64, 2, 2), Vector2.ZERO],
	"regent_banner": [Rect2i(12, 64, 1, 2), Vector2.ZERO],
	"lamp_crystal": [Rect2i(13, 64, 1, 2), Vector2(9, 6), 1, 48, BLUE, 12.0],
	# The Burrows (assets/_source/art/burrows.txt)
	"mine_cart": [Rect2i(0, 76, 2, 2), Vector2(26, 9)],
	"ore_lode": [Rect2i(2, 76, 2, 2), Vector2(26, 9), 1, 40, GOLD, 12.0],
	"mine_timber": [Rect2i(4, 76, 2, 2), Vector2(26, 6), 1, 60, WARM, 14.0],
	"great_root": [Rect2i(6, 76, 2, 2), Vector2(26, 8)],
	"mine_crates": [Rect2i(8, 76, 2, 2), Vector2(26, 9)],
	"spoil_heap": [Rect2i(10, 76, 2, 2), Vector2(26, 9)],
	"pit_lamp": [Rect2i(12, 76, 1, 2), Vector2(6, 5), 1, 72, WARM, 14.0],
	"pale_bloom": [Rect2i(13, 76, 1, 2), Vector2.ZERO, 1, 40, VIOLET, 22.0],
	# The Warden's Heart (assets/_source/art/heart.txt)
	"obsidian_spike": [Rect2i(0, 78, 1, 2), Vector2(11, 6)],
	"vow_standard": [Rect2i(1, 78, 1, 2), Vector2(6, 5)],
	"bone_heap": [Rect2i(2, 78, 2, 2), Vector2(26, 8)],
	"great_ribs": [Rect2i(4, 78, 3, 2), Vector2(40, 9)],
	"heart_crystal": [Rect2i(7, 78, 2, 2), Vector2(24, 8), 1, 64, EMBER, 14.0],
	"war_tent": [Rect2i(9, 78, 2, 2), Vector2(26, 9)],
	"weapon_rack": [Rect2i(11, 78, 2, 2), Vector2(26, 7)],
	"ember_brazier": [Rect2i(13, 78, 1, 1), Vector2(10, 6), 2, 68, EMBER, 10.0],
	"heart_banner": [Rect2i(15, 78, 1, 2), Vector2.ZERO],
	# The Sunken Cistern (assets/_source/art/cistern.txt)
	"cistern_pillar": [Rect2i(0, 113, 2, 3), Vector2(22, 9)],
	"water_king": [Rect2i(2, 113, 2, 3), Vector2(26, 10), 1, 44, TEAL, 20.0],
	"great_jar": [Rect2i(10, 113, 1, 2), Vector2(11, 6)],
	"tile_lamp": [Rect2i(11, 113, 1, 2), Vector2(8, 5), 1, 76, TEAL, 22.0],
	"reeds": [Rect2i(12, 113, 1, 2), Vector2.ZERO],
	"glow_lily": [Rect2i(9, 115, 1, 1), Vector2.ZERO, 1, 36, VIOLET, 8.0],
	"broken_pillar": [Rect2i(0, 116, 2, 2), Vector2(27, 9)],
	"sluice_wheel": [Rect2i(2, 116, 2, 2), Vector2(24, 8)],
	"reed_hut": [Rect2i(4, 116, 2, 2), Vector2(26, 9)],
	"cup_banner": [Rect2i(8, 118, 1, 2), Vector2.ZERO],
	"lily_pads": [Rect2i(9, 118, 2, 2), Vector2.ZERO],
	# The Hourglass Tombs (assets/_source/art/tombs.txt)
	"tomb_pillar": [Rect2i(4, 113, 2, 3), Vector2(22, 9)],
	"tomb_watcher": [Rect2i(6, 113, 2, 3), Vector2(26, 10), 1, 40, GOLD, 34.0],
	"obelisk": [Rect2i(8, 113, 1, 3), Vector2(13, 7)],
	"hour_banner": [Rect2i(9, 113, 1, 2), Vector2.ZERO],
	"hour_lamp": [Rect2i(13, 113, 1, 2), Vector2(9, 5), 1, 76, GOLD, 18.0],
	"fire_bowl": [Rect2i(10, 115, 1, 1), Vector2(10, 6), 2, 68, WARM, 10.0],
	"sarcophagus": [Rect2i(6, 116, 2, 2), Vector2(27, 13)],
	"burial_jars": [Rect2i(8, 116, 2, 2), Vector2(26, 9)],
	"sand_drift": [Rect2i(10, 116, 2, 2), Vector2(24, 8)],
	"gold_hoard": [Rect2i(12, 116, 2, 2), Vector2(26, 8), 1, 48, GOLD, 10.0],
	"great_hourglass": [Rect2i(14, 116, 2, 2), Vector2(24, 8), 1, 60, GOLD, 14.0],
	"digger_tent": [Rect2i(0, 118, 2, 2), Vector2(26, 9)],
	# The Drowned Belfry (assets/_source/art/belfry.txt)
	"bell_tower": [Rect2i(0, 161, 2, 3), Vector2(28, 9)],
	"organ_pipes": [Rect2i(2, 161, 2, 3), Vector2(28, 10), 1, 52, TEAL, 18.0],
	"ringer_statue": [Rect2i(4, 161, 2, 3), Vector2(24, 9), 1, 40, TEAL, 34.0],
	"belfry_banner": [Rect2i(12, 161, 1, 2), Vector2.ZERO],
	"coral_lamp": [Rect2i(14, 161, 1, 2), Vector2(9, 5), 1, 76, TEAL, 22.0],
	"anemone": [Rect2i(12, 163, 1, 1), Vector2.ZERO, 1, 34, VIOLET, 8.0],
	"barnacles": [Rect2i(14, 163, 1, 1), Vector2(12, 6)],
	"ringer_hut": [Rect2i(0, 164, 2, 2), Vector2(26, 9), 1, 40, WARM, 10.0],
	"choir_stall": [Rect2i(2, 164, 2, 2), Vector2(27, 9)],
	"glass_window": [Rect2i(4, 164, 2, 2), Vector2(26, 7), 1, 56, BLUE, 16.0],
	"kelp": [Rect2i(12, 164, 1, 2), Vector2.ZERO],
	"sea_candles": [Rect2i(13, 164, 1, 2), Vector2(10, 5), 1, 64, WARM, 18.0],
	# The Gullet (assets/_source/art/gullet.txt)
	"great_tooth": [Rect2i(6, 161, 1, 3), Vector2(12, 7)],
	"wreck_ribs": [Rect2i(7, 161, 2, 3), Vector2(28, 8)],
	"broken_mast": [Rect2i(9, 161, 2, 3), Vector2(14, 7)],
	"figure_post": [Rect2i(11, 161, 1, 3), Vector2(11, 6)],
	"gullet_banner": [Rect2i(13, 161, 1, 2), Vector2.ZERO],
	"ship_lantern": [Rect2i(15, 161, 1, 2), Vector2(8, 5), 1, 76, WARM, 18.0],
	"polyp_lamp": [Rect2i(13, 163, 1, 1), Vector2.ZERO, 1, 44, LIME, 9.0],
	"powder_keg": [Rect2i(15, 163, 1, 1), Vector2(11, 6)],
	"hull_hut": [Rect2i(6, 164, 2, 2), Vector2(26, 9), 1, 44, WARM, 8.0],
	"barrel_stack": [Rect2i(8, 164, 2, 2), Vector2(26, 9)],
	"ship_cannon": [Rect2i(10, 164, 2, 2), Vector2(24, 9)],
}
const FLAT: Array[String] = ["floor_web", "lily_pads"]
