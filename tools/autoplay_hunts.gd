extends RefCounted
## Where tools/autoplay.gd hunts: every region, and what a hero brings there.

## Open-world hunts: mode -> [character level, region id, start marker,
## best weapon rarity the bot gets for its class (what a player would have found)].
const HUNTS: Dictionary = {
	"meadow": [2, &"hearthmeadow", &"WaystoneBurrows", 0],
	"wood": [4, &"whisperwood", &"WaystoneThornwatch", 1],
	"mire": [6, &"mirefen", &"WaystoneMirestead", 2],
	"ridge": [8, &"ashen_ridge", &"WaystoneEmberwatch", 2],
	"coast": [9, &"saltwind_coast", &"WaystoneBrokenMasts", 1],
	"palms": [11, &"palmshade", &"WaystoneGreenwell", 1],
	"dunes": [12, &"gildsand", &"WaystoneHalfmoonDig", 2],
	"mesa": [14, &"redstep_mesa", &"WaystoneHighstep", 2],
	"drift": [2, &"driftholm", &"WaystoneSaltcroft", 0],
	"kelp": [5, &"kelpmoor", &"WaystonePeatholm", 1],
	"bell": [7, &"bellcliff", &"WaystoneBellwatch", 2],
	"storm": [10, &"stormshoal", &"WaystoneLastlight", 2],
	"fern": [5, &"fernreach", &"WaystoneFiddlehead", 1],
	"bloom": [8, &"blossomdeep", &"WaystonePetalfold", 2],
	"drum": [11, &"drumhollow", &"WaystoneSoftstep", 1],
	"thunder": [14, &"thunderroot", &"WaystoneRodwatch", 2],
	"apple": [15, &"applemere", &"WaystoneTheMere", 2],
	"banner": [18, &"bannerfield", &"WaystoneParley", 2],
	"crow": [21, &"crowgate", &"WaystoneRookrest", 2],
	"crown": [23, &"broken_crown", &"WaystoneRegentsRest", 3],
	"pine": [15, &"pinefall", &"WaystoneStovewood", 2],
	"glass": [18, &"glasswater", &"WaystoneTenhole", 2],
	"stair": [21, &"white_stair", &"WaystoneHalfway", 2],
	"summit": [23, &"stormcrown", &"WaystoneLastfire", 3],
	"coral": [17, &"coral_steps", &"WaystoneBranchwick", 2],
	"pearl": [20, &"pearlfields", &"WaystoneOpenshell", 2],
	"wreck": [24, &"wreckwall", &"WaystoneKeelover", 3],
	"trench": [27, &"long_trench", &"WaystonePlumb", 3],
	"lamp": [23, &"lanternless_shore", &"WaystoneWickford", 3],
	"moth": [26, &"mothwood", &"WaystoneSilkhollow", 3],
	"shard": [29, &"shatterfields", &"WaystoneGlazemouth", 3],
	"hush": [31, &"the_quiet", &"WaystoneHushby", 3],
	"cog": [26, &"cogwater", &"WaystoneLockside", 3],
	"smoke": [29, &"smokeflats", &"WaystoneFlueEnd", 3],
	"works": [32, &"idle_works", &"WaystoneLastShift", 3],
	"boiler": [35, &"boilerheart", &"WaystoneGaugeHill", 3],
	"rib": [29, &"ribgate", &"WaystoneRibHollow", 3],
	"moor": [32, &"marrowmoor", &"WaystoneMirestead", 3],
	"skull": [35, &"skullcap", &"WaystoneBrowhold", 3],
	"pit": [38, &"heartpit", &"WaystonePulsewatch", 3],
	"kite": [34, &"kite_isles", &"WaystoneTailwind", 3],
	"cloud": [37, &"cloud_gardens", &"WaystoneCloudrest", 3],
	"tempest": [41, &"tempest_stair", &"WaystoneRodholm", 3],
	"zenith": [45, &"zenith", &"WaystoneSunstep", 3],
	"blue": [49, &"open_blue", &"WaystoneDriftmoor", 3],
}
## Hunts past level 9: the hero wears gear of the second tier.
const SECOND_TIER: Array[String] = [
	"coast", "palms", "dunes", "mesa", "drum", "thunder", "apple", "pine"
]
## And past 15, of the third.
const THIRD_TIER: Array[String] = [
	"banner", "crow", "crown", "glass", "stair", "summit", "coral", "pearl", "wreck"
]
## And past 24, of the fourth.
const FOURTH_TIER: Array[String] = [
	"trench", "lamp", "moth", "shard", "hush", "cog", "smoke", "rib"
]
## And past 32, of the fifth.
const FIFTH_TIER: Array[String] = [
	"works", "boiler", "moor", "skull", "pit", "kite", "cloud", "tempest"
]
## And past 41, of the sixth.
const SIXTH_TIER: Array[String] = ["zenith", "blue"]
## "gather": Herbalism and Mining XP for the level a player would have by each zone
## (levels 1, 3, 5, 7, 9, 11, 13, 15, then the Skerrows; XpCurve.skill_xp_for_level).
const GATHER_XP: Dictionary = {
	"meadow": 0,
	"wood": 174,
	"mire": 388,
	"ridge": 650,
	"coast": 969,
	"palms": 1358,
	"dunes": 1833,
	"mesa": 2411,
	"drift": 0,
	"kelp": 174,
	"bell": 388,
	"storm": 650,
	"fern": 174,
	"bloom": 650,
	"drum": 1358,
	"thunder": 2411,
	"apple": 3000,
	"banner": 4400,
	"crow": 6800,
	"crown": 9400,
	"pine": 3000,
	"glass": 4400,
	"stair": 6800,
	"summit": 9400,
	"coral": 4000,
	"pearl": 6000,
	"wreck": 11000,
	"trench": 17000,
	"lamp": 14000,
	"moth": 20000,
	"shard": 27000,
	"hush": 33000,
	"cog": 20000,
	"smoke": 27000,
	"works": 36000,
	"boiler": 46000,
	"rib": 30000,
	"moor": 40000,
	"skull": 50000,
	"pit": 60000,
	"kite": 62000,
	"cloud": 74000,
	"tempest": 90000,
	"zenith": 110000,
	"blue": 130000,
}
## Mode -> the scene of its land, unless that is the Hearthlands.
const SCENES: Dictionary[String, Array] = {
	"res://src/world/overworld/amberlands.tscn": ["coast", "palms", "dunes", "mesa"],
	"res://src/world/overworld/skerrows.tscn": ["drift", "kelp", "bell", "storm"],
	"res://src/world/overworld/greenmaw.tscn": ["fern", "bloom", "drum", "thunder"],
	"res://src/world/overworld/russet_marches.tscn": ["apple", "banner", "crow", "crown"],
	"res://src/world/overworld/rimelands.tscn": ["pine", "glass", "stair", "summit"],
	"res://src/world/overworld/undertide.tscn": ["coral", "pearl", "wreck", "trench"],
	"res://src/world/overworld/duskmere.tscn": ["lamp", "moth", "shard", "hush"],
	"res://src/world/overworld/brass_reach.tscn": ["cog", "smoke", "works", "boiler"],
	"res://src/world/overworld/giantsfall.tscn": ["rib", "moor", "skull", "pit"],
	"res://src/world/overworld/skyfold.tscn": ["kite", "cloud", "tempest", "zenith", "blue"],
}
const HOME: String = "res://src/world/overworld/overworld.tscn"


static func tier(mode: String) -> int:
	if mode in SIXTH_TIER:
		return 6
	if mode in FIFTH_TIER:
		return 5
	if mode in FOURTH_TIER:
		return 4
	if mode in THIRD_TIER:
		return 3
	return 2 if mode in SECOND_TIER else 1


static func scene(mode: String) -> String:
	for path: String in SCENES:
		if mode in SCENES[path]:
			return path
	return HOME
