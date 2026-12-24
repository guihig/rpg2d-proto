extends RefCounted
## Where everything is in the Hourglass Tombs, for tools/content/open_dungeon_builder.gd
## (all in map cells; format: hollow_layout.gd). Kings who took their time with them, as
## far as the sand let anybody dig: Spadewell, the diggers' camp, in the middle; the jar
## galleries and the beetles' floor in the south-west, the watchers and their captain in
## the north-west, the street that sank and the glass gallery in the east; and the
## King of Hours behind the dial gate in the north.
##
## The way through: the Sand Door -> Spadewell, then the three lieutenants in any order
## (the side ways go around the camp). Two dead bosses open the gate.

const DungeonProps = preload("res://tools/content/dungeon_props.gd")

const ID: String = "tombs"
const TITLE: String = "The Hourglass Tombs"
const FLAG: String = "reached_tombs"
const EXIT: String = "FromTombs"
const LEVELS: Vector2i = Vector2i(13, 14)
const SIZE: Vector2i = Vector2i(124, 106)
const SHOP: String = "res://data/shops/tombs_trader.tres"
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HUB: String = "res://src/world/overworld/amberlands.tscn"
const DARKNESS: Color = Color(0.52, 0.43, 0.42)
const THEME: String = "tomb"
const TOWN: String = "Spadewell"
const LIQUID: String = "water"
const PROPS: Dictionary[String, Array] = DungeonProps.ALL
const FLAT_PROPS: Array[String] = DungeonProps.FLAT
const TENT: String = "digger_tent"
const BANNER: String = "hour_banner"

const REGIONS: Array[Array] = [
	["The Sand Door", Vector2i(62, 95), Vector2(10, 5), "sand"],
	["Spadewell", Vector2i(62, 66), Vector2(16, 9), "town"],
	["The Jar Galleries", Vector2i(24, 72), Vector2(14, 9), "sand"],
	["The Hall of Watchers", Vector2i(22, 42), Vector2(13, 9), "ruin"],
	["The Sunken Street", Vector2i(100, 76), Vector2(15, 9), "sand"],
	["The Glass Gallery", Vector2i(102, 42), Vector2(14, 9), "ruin"],
	["The Dial Court", Vector2i(62, 37), Vector2(14, 6), "ruin"],
]
const LAIRS: Array[Array] = [
	["RollingFloor", "The Rolling Floor", Rect2i(6, 89, 23, 13), "sunroller", 13, Vector2i(17, 96)],
	["GlassRoom", "The Glass Room", Rect2i(94, 8, 21, 14), "glasswright", 13, Vector2i(104, 13)],
	["Guardroom", "The Guardroom", Rect2i(9, 8, 21, 14), "wrapped_captain", 13, Vector2i(19, 13)],
	["HourHall", "The Hour Hall", Rect2i(50, 5, 25, 17), "king_of_hours", 14, Vector2i(62, 12)],
]
const LIEUTENANTS: Array[String] = ["sunroller", "glasswright", "wrapped_captain"]
const FINAL: String = "king_of_hours"
const WAYS: Array[Array] = [
	[4, Vector2i(62, 95), Vector2i(61, 82), Vector2i(62, 66)],
	[4, Vector2i(62, 66), Vector2i(63, 50), Vector2i(62, 37)],
	[4, Vector2i(62, 37), Vector2i(62, 15)],
	[4, Vector2i(62, 66), Vector2i(43, 70), Vector2i(24, 72)],
	[4, Vector2i(62, 66), Vector2i(82, 72), Vector2i(100, 76)],
	[4, Vector2i(24, 72), Vector2i(20, 57), Vector2i(22, 42)],
	[4, Vector2i(100, 76), Vector2i(105, 58), Vector2i(102, 42)],
	[4, Vector2i(17, 74), Vector2i(17, 93)],
	[4, Vector2i(19, 40), Vector2i(19, 17)],
	[4, Vector2i(104, 40), Vector2i(104, 17)],
	[3, Vector2i(22, 42), Vector2i(42, 42), Vector2i(62, 37)],
	[3, Vector2i(102, 42), Vector2i(82, 42), Vector2i(62, 37)],
	[3, Vector2i(62, 95), Vector2i(42, 94), Vector2i(29, 79)],
	[3, Vector2i(62, 95), Vector2i(82, 94), Vector2i(97, 82)],
]
const ROADS: Array[Array] = [
	[Vector2i(62, 95), Vector2i(61, 82), Vector2i(62, 66), Vector2i(63, 50), Vector2i(62, 26)],
	[Vector2i(62, 66), Vector2i(43, 70), Vector2i(34, 71)],
	[Vector2i(62, 66), Vector2i(82, 72), Vector2i(90, 74)],
]
const POOLS: Array[Array] = []

const GUARD: String = "tomb_guard"
const SCARAB: String = "scarab"
const ARCHER: String = "dust_archer"
const PRIEST: String = "hour_priest"
const URN: String = "scarab_urn"
const ENEMIES: Dictionary[String, String] = {
	GUARD: "res://src/entities/enemies/tomb_guard.tscn",
	SCARAB: "res://src/entities/enemies/scarab.tscn",
	ARCHER: "res://src/entities/enemies/dust_archer.tscn",
	PRIEST: "res://src/entities/enemies/hour_priest.tscn",
	URN: "res://src/entities/enemies/nest/scarab_urn.tscn",
	"wraith": "res://src/entities/enemies/sand_wraith.tscn",
	"sunroller": "res://src/entities/enemies/boss/sunroller.tscn",
	"glasswright": "res://src/entities/enemies/boss/glasswright.tscn",
	"wrapped_captain": "res://src/entities/enemies/boss/wrapped_captain.tscn",
	"king_of_hours": "res://src/entities/enemies/boss/king_of_hours.tscn",
}
## Rich veins (GatherNode, once a run), off the ways behind the camps: [cell, kind].
const VEINS: Array[Array] = [
	[Vector2i(24, 33), &"rich_red_gold_vein"],
	[Vector2i(108, 69), &"rich_red_gold_vein"],
	[Vector2i(36, 68), &"rich_red_gold_vein"],
	[Vector2i(98, 34), &"rich_red_gold_vein"],
	[Vector2i(17, 64), &"rich_red_gold_vein"],
]
const CAMPS: Array[Array] = [
	# The Jar Galleries: break the urns or the scarabs keep coming
	[Vector2i(30, 70), 13, [URN, SCARAB, SCARAB], ""],
	[Vector2i(16, 69), 13, [URN, SCARAB], ""],
	[Vector2i(26, 77), 13, [SCARAB, SCARAB, SCARAB], ""],
	# The Hall of Watchers
	[Vector2i(27, 39), 13, [GUARD, ARCHER], ""],
	[Vector2i(15, 44), 13, [GUARD, GUARD, PRIEST], ""],
	[Vector2i(25, 47), 13, [ARCHER, ARCHER], ""],
	# The Sunken Street
	[Vector2i(94, 73), 13, ["wraith", SCARAB, SCARAB], ""],
	[Vector2i(107, 78), 13, [ARCHER, GUARD, ARCHER], ""],
	[Vector2i(97, 81), 13, [URN, SCARAB], ""],
	# The Glass Gallery
	[Vector2i(96, 44), 13, [PRIEST, GUARD], ""],
	[Vector2i(109, 40), 13, ["wraith", "wraith"], ""],
	[Vector2i(101, 48), 13, [PRIEST, ARCHER], ""],
	# The Dial Court
	[Vector2i(54, 38), 14, [GUARD, GUARD, PRIEST], ""],
	# Patrols
	[Vector2i(42, 94), 13, [SCARAB, SCARAB], [Vector2i(44, 94), Vector2i(34, 85)]],
	[Vector2i(82, 94), 13, [GUARD, ARCHER], [Vector2i(80, 94), Vector2i(91, 87)]],
	[Vector2i(42, 42), 13, [GUARD, PRIEST], [Vector2i(38, 42), Vector2i(48, 41)]],
	[Vector2i(105, 58), 13, ["wraith"], [Vector2i(103, 64), Vector2i(105, 54)]],
]
const WAYSTONES: Array[Array] = [
	["tombs_door", "Sand Door Waystone", Vector2i(58, 93), true],
	["tombs_spadewell", "Spadewell Waystone", Vector2i(65, 70), false],
	["tombs_dial", "Dial Court Waystone", Vector2i(69, 38), false],
]
const LANDMARKS: Array[Array] = [["spadewell", "Spadewell", Vector2i(62, 66)]]
const REST: Vector2i = Vector2i(58, 69)
const SPAWNS: Dictionary[String, Vector2i] = {
	"Default": Vector2i(62, 97), "FromHub": Vector2i(62, 97)
}
const GATES: Array[Array] = [
	[
		"WaystoneEntrance",
		Vector2i(66, 93),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromTombs",
		"Return",
		"Waystone: back outside",
		"",
		""
	],
	[
		"WaystoneDeep",
		Vector2i(70, 9),
		Rect2i(8, 15, 4, 1),
		HUB,
		"FromTombs",
		"Return",
		"Waystone: back outside",
		"HourHall",
		"The waystone has stopped. So has everything else in here."
	],
]
const SEAL_TITLE: String = "The dial gate"
const SEALS_NEEDED: int = 2
const SEAL_CELL: Vector2i = Vector2i(61, 26)
const SEAL_CELLS: Vector2i = Vector2i(4, 1)
const SEAL_POSTS: Array[Vector2i] = [Vector2i(57, 33), Vector2i(59, 33), Vector2i(66, 33)]

const NPCS: Array[Array] = [
	[
		"Surveyor",
		"Surveyor Amara",
		Vector2i(60, 63),
		"surveyor",
		[
			"We measured the lower hall on Tuesday. On Wednesday it was longer.",
			"Label everything. If it labels you back, run.",
		]
	],
	["Trader", "Fenn Halfprice", Vector2i(70, 65), "relic_seller", []],
	[
		"Porter",
		"Porter Dov",
		Vector2i(54, 65),
		"porter",
		[
			"Jars that rattle are full of beetles. Break the jar, not your nerve.",
			"Two of his three have to go before the dial turns. All three, and he's slower to rise.",
			"When the sand lights up under you, that's not treasure.",
		]
	],
	[
		"Scribe",
		"Scribe Lio",
		Vector2i(67, 61),
		"scribe",
		[
			"It says: here lies the king, until he has finished. It doesn't say what.",
		]
	],
]
const STASH: Vector2i = Vector2i(72, 61)
const DAILY: bool = false
const RUN_STONE: Vector2i = Vector2i(69, 96)

const PLACED: Array[Array] = [
	# Spadewell
	["digger_tent", Vector2i(51, 62)],
	["digger_tent", Vector2i(56, 61)],
	["digger_tent", Vector2i(73, 70)],
	["digger_tent", Vector2i(50, 71)],
	["market_stall", Vector2i(70, 62)],
	["mine_crates", Vector2i(75, 65)],
	["mine_crates", Vector2i(55, 72)],
	["burial_jars", Vector2i(65, 59)],
	["mine_cart", Vector2i(69, 73)],
	["hour_lamp", Vector2i(59, 65)],
	["hour_lamp", Vector2i(66, 65)],
	["hour_lamp", Vector2i(52, 67)],
	["hour_lamp", Vector2i(60, 73)],
	["hour_lamp", Vector2i(72, 67)],
	["fire_bowl", Vector2i(60, 59)],
	["fire_bowl", Vector2i(47, 66)],
	["fire_bowl", Vector2i(77, 67)],
	# The Sand Door
	["tomb_watcher", Vector2i(69, 95)],
	["tomb_watcher", Vector2i(55, 95)],
	["fire_bowl", Vector2i(59, 91)],
	["fire_bowl", Vector2i(64, 91)],
	# The Jar Galleries
	["tomb_pillar", Vector2i(14, 74)],
	["tomb_pillar", Vector2i(21, 68)],
	["tomb_pillar", Vector2i(28, 74)],
	["hour_lamp", Vector2i(33, 74)],
	["hour_lamp", Vector2i(14, 70)],
	# The Hall of Watchers: two rows of them
	["tomb_watcher", Vector2i(13, 40)],
	["tomb_watcher", Vector2i(24, 38)],
	["tomb_watcher", Vector2i(31, 43)],
	["tomb_watcher", Vector2i(18, 48)],
	["fire_bowl", Vector2i(17, 36)],
	["fire_bowl", Vector2i(22, 36)],
	["fire_bowl", Vector2i(29, 47)],
	# The Sunken Street
	["obelisk", Vector2i(92, 78)],
	["obelisk", Vector2i(103, 72)],
	["tomb_pillar", Vector2i(110, 74)],
	["hour_lamp", Vector2i(98, 72)],
	["hour_lamp", Vector2i(102, 82)],
	# The Glass Gallery
	["great_hourglass", Vector2i(100, 38)],
	["great_hourglass", Vector2i(108, 45)],
	["tomb_pillar", Vector2i(93, 40)],
	["tomb_pillar", Vector2i(112, 42)],
	["hour_lamp", Vector2i(98, 41)],
	["hour_lamp", Vector2i(105, 49)],
	# The Dial Court
	["great_hourglass", Vector2i(55, 35)],
	["great_hourglass", Vector2i(70, 35)],
	["obelisk", Vector2i(52, 36)],
	["obelisk", Vector2i(73, 37)],
	["hour_lamp", Vector2i(66, 41)],
	# The lairs
	["sand_drift", Vector2i(9, 92)],
	["sand_drift", Vector2i(26, 92)],
	["burial_jars", Vector2i(9, 100)],
	["burial_jars", Vector2i(26, 100)],
	["fire_bowl", Vector2i(12, 91)],
	["fire_bowl", Vector2i(22, 91)],
	["great_hourglass", Vector2i(97, 11)],
	["great_hourglass", Vector2i(111, 11)],
	["hour_lamp", Vector2i(101, 10)],
	["hour_lamp", Vector2i(107, 10)],
	["fire_bowl", Vector2i(97, 19)],
	["fire_bowl", Vector2i(111, 19)],
	["tomb_watcher", Vector2i(12, 12)],
	["tomb_watcher", Vector2i(26, 12)],
	["sarcophagus", Vector2i(12, 19)],
	["sarcophagus", Vector2i(26, 19)],
	["fire_bowl", Vector2i(16, 10)],
	["fire_bowl", Vector2i(22, 10)],
	["sarcophagus", Vector2i(62, 8)],
	["gold_hoard", Vector2i(58, 8)],
	["gold_hoard", Vector2i(66, 8)],
	["great_hourglass", Vector2i(53, 9)],
	["tomb_pillar", Vector2i(53, 16)],
	["tomb_pillar", Vector2i(72, 16)],
	["hour_lamp", Vector2i(56, 20)],
	["hour_lamp", Vector2i(69, 20)],
]
const BANNERS: Array[Vector2i] = [
	Vector2i(56, 5), Vector2i(60, 5), Vector2i(64, 5), Vector2i(68, 5)
]
const SCATTER: Dictionary[String, Array] = {
	"The Jar Galleries": [["burial_jars", 9], ["sand_drift", 5], ["rubble", 3]],
	"The Hall of Watchers": [["sarcophagus", 3], ["burial_jars", 3], ["rubble", 4]],
	"The Sunken Street": [["sand_drift", 7], ["burial_jars", 3], ["rubble", 4], ["gold_hoard", 1]],
	"The Glass Gallery": [["sarcophagus", 2], ["rubble", 5], ["gold_hoard", 1], ["sand_drift", 2]],
	"The Dial Court": [["rubble", 3], ["burial_jars", 1]],
	"The Sand Door": [["sand_drift", 3], ["rubble", 2]],
}
