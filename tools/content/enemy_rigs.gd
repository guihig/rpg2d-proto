extends RefCounted
## How each regular enemy is put together and moves (for art_enemies.gd).
## The pieces are pixel maps in assets/_source/enemies/*.txt; the poses are the
## heroes' (HeroMotion), so everyone in the game steps, winds up and strikes with
## the same rhythm. Kinds: folk (two legs), beast (four), spider, bat, spirit
## (one drawing that waves), blob (one that squashes) and crab (six short legs, two
## claws and maybe a tail that stings over the head).
## Positions are [front, back, side], in the canvas of the text files.

const DuskRigs = preload("res://tools/content/enemy_rigs_dusk.gd")
const FRONT: int = HeroPieces.FRONT
const BACK: int = HeroPieces.BACK
const SIDE: int = HeroPieces.SIDE
## Where the text files' (0, 0) is in a cell.
const ORIGIN: Vector2i = Vector2i(4, 6)
const SOLE_ROW: int = 21
const CELL: int = EnemySheet.CELL

## What folk get unless their entry says otherwise (the heroes' build).
const FOLK: Dictionary = {
	"arm": 2,
	"leg": 2,
	"arm_length": 2,
	"shoulder_r": [Vector2i(6, 16), Vector2i(16, 16), Vector2i(11, 16)],
	"shoulder_l": [Vector2i(16, 16), Vector2i(6, 16), Vector2i(13, 16)],
	"hip_r": [Vector2i(9, 18), Vector2i(13, 18), Vector2i(10, 18)],
	"hip_l": [Vector2i(13, 18), Vector2i(9, 18), Vector2i(12, 18)],
}
const RIGS: Dictionary = {
	&"cutter": {"kind": "folk", "sleeve": "123", "hand": "34", "legs": "12", "boots": "nm"},
	&"chanter":
	{"kind": "folk", "motes": "vz", "sleeve": "rRq", "hand": "sS", "legs": "Kr", "boots": "Kn"},
	&"ashbound":
	{
		"kind": "folk",
		"sleeve": "123",
		"hand": "23",
		"legs": "12",
		"boots": "123",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 16), Vector2i(17, 16), Vector2i(10, 16)],
		"shoulder_l": [Vector2i(17, 16), Vector2i(4, 16), Vector2i(13, 16)],
		"hip_r": [Vector2i(8, 18), Vector2i(13, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(13, 18), Vector2i(8, 18), Vector2i(12, 18)],
	},
	&"piper": {"kind": "folk", "sleeve": "pPv", "hand": "5w", "legs": "5w", "boots": "45"},
	&"imp": {"kind": "folk", "sleeve": "rRq", "hand": "yY", "legs": "rR", "boots": "Kn"},
	&"barkling":
	{
		"kind": "folk",
		"sleeve": "nml",
		"hand": "Gh",
		"legs": "nm",
		"boots": "nm",
		"shoulder_r": [Vector2i(5, 14), Vector2i(17, 14), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(17, 14), Vector2i(5, 14), Vector2i(14, 15)],
	},
	&"sentinel":
	{
		"kind": "folk",
		"sleeve": "234",
		"hand": "34",
		"legs": "23",
		"boots": "123",
		"leg": 4,
		"arm": 4,
		"arm_length": 6,
		"shoulder_r": [Vector2i(1, 9), Vector2i(19, 9), Vector2i(9, 9)],
		"shoulder_l": [Vector2i(19, 9), Vector2i(1, 9), Vector2i(12, 9)],
		"hip_r": [Vector2i(7, 14), Vector2i(13, 14), Vector2i(8, 14)],
		"hip_l": [Vector2i(13, 14), Vector2i(7, 14), Vector2i(12, 14)],
	},
	# Beasts: legs as [column, right foot of the pose?, on the far side?].
	&"boar":
	{
		"kind": "beast",
		"legs": "Knm",
		"hip": 16,
		"feet":
		[
			[[7, true, false], [15, false, false]],
			[[7, false, false], [15, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [12, true, false]],
		],
	},
	&"gnawer":
	{
		"kind": "beast",
		"legs": "7eE",
		"hip": 18,
		"feet":
		[
			[[7, true, false], [15, false, false]],
			[[7, false, false], [15, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [12, true, false]],
		],
	},
	&"lurker":
	{
		"kind": "beast",
		"legs": "667",
		"hip": 19,
		"feet":
		[
			[[5, true, false], [17, false, false]],
			[[5, false, false], [17, true, false]],
			[[8, true, true], [16, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"duskfang":
	{
		"kind": "beast",
		"legs": "223",
		"hip": 15,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [12, true, false]],
		],
	},
	&"ashscale":
	{
		"kind": "beast",
		"legs": "123",
		"hip": 18,
		"feet":
		[
			[[5, true, false], [16, false, false]],
			[[5, false, false], [16, true, false]],
			[[8, true, true], [17, false, true], [4, false, false], [14, true, false]],
		],
	},
	# The heroes' companions.
	&"hound":
	{
		"kind": "beast",
		"legs": "334",
		"hip": 15,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[8, true, true], [16, false, true], [5, false, false], [13, true, false]],
		],
	},
	&"treant":
	{
		"kind": "folk",
		"motes": "hH",
		"sleeve": "nml",
		"hand": "ml",
		"legs": "nm",
		"boots": "nm",
		"leg": 3,
		"arm": 3,
		"arm_length": 4,
		"shoulder_r": [Vector2i(5, 11), Vector2i(17, 11), Vector2i(10, 12)],
		"shoulder_l": [Vector2i(17, 11), Vector2i(5, 11), Vector2i(13, 12)],
		"hip_r": [Vector2i(8, 16), Vector2i(13, 16), Vector2i(9, 16)],
		"hip_l": [Vector2i(13, 16), Vector2i(8, 16), Vector2i(12, 16)],
	},
	&"spider": {"kind": "spider"},
	&"bat": {"kind": "bat"},
	&"shade": {"kind": "spirit", "motes": "vz", "claws": "pPv", "tail": 1.0},
	&"marsh": {"kind": "spirit", "motes": "uz", "claws": "tTu", "tail": 1.0},
	&"wisp": {"kind": "spirit", "claws": "", "tail": -1.0},
	&"dewling": {"kind": "blob"},
	# The Amberlands (desert.txt).
	&"crab": {"kind": "crab", "legs": "rRq", "wide": 9},
	&"skitter": {"kind": "crab", "legs": "nyY", "wide": 8},
	&"wrecker": {"kind": "folk", "sleeve": "dDS", "hand": "dD", "legs": "nm", "boots": "Kn"},
	&"palmcat":
	{
		"kind": "beast",
		"legs": "mlj",
		"hip": 16,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[7, true, true], [16, false, true], [4, false, false], [14, true, false]],
		],
	},
	&"frondling":
	{
		"kind": "folk",
		"motes": "hH",
		"sleeve": "gGh",
		"hand": "hH",
		"legs": "nm",
		"boots": "nm",
		"shoulder_r": [Vector2i(6, 15), Vector2i(16, 15), Vector2i(11, 15)],
		"shoulder_l": [Vector2i(16, 15), Vector2i(6, 15), Vector2i(13, 15)],
	},
	&"sandwraith": {"kind": "spirit", "motes": "Az", "claws": "90A", "tail": 1.0},
	&"reaver": {"kind": "folk", "sleeve": "dDD", "hand": "rR", "legs": "rR", "boots": "nm"},
	&"acolyte":
	{"kind": "folk", "motes": "zY", "sleeve": "iaA", "hand": "sS", "legs": "ia", "boots": "yY"},
	&"colossus":
	{
		"kind": "folk",
		"sleeve": "fds",
		"hand": "ds",
		"legs": "ds",
		"boots": "fds",
		"leg": 5,
		"arm": 4,
		"arm_length": 6,
		"shoulder_r": [Vector2i(1, 10), Vector2i(19, 10), Vector2i(9, 10)],
		"shoulder_l": [Vector2i(19, 10), Vector2i(1, 10), Vector2i(12, 10)],
		"hip_r": [Vector2i(6, 15), Vector2i(13, 15), Vector2i(8, 15)],
		"hip_l": [Vector2i(13, 15), Vector2i(6, 15), Vector2i(12, 15)],
	},
	# The Amberlands' dungeons (tombs.txt).
	&"gulper": {"kind": "blob"},
	&"spoutling": {"kind": "folk", "sleeve": "fdD", "hand": "yY", "legs": "fd", "boots": "nyY"},
	&"keeper":
	{"kind": "folk", "motes": "uc", "sleeve": "bBB", "hand": "tT", "legs": "bB", "boots": "gG"},
	&"guard": {"kind": "folk", "sleeve": "9ia", "hand": "yY", "legs": "9a", "boots": "nm"},
	&"scarab": {"kind": "crab", "legs": "Kby", "wide": 9},
	&"archer": {"kind": "folk", "sleeve": "9ia", "hand": "90", "legs": "9a", "boots": "nm"},
	&"priest":
	{"kind": "folk", "motes": "zY", "sleeve": "pPv", "hand": "aA", "legs": "pP", "boots": "yY"},
	# The Skerrows (skerrows.txt).
	&"wrackling": {"kind": "blob"},
	&"gull": {"kind": "bat"},
	&"burrhorn":
	{
		"kind": "beast",
		"legs": "223",
		"hip": 16,
		"feet":
		[
			[[7, true, false], [15, false, false]],
			[[7, false, false], [15, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [12, true, false]],
		],
	},
	&"netter": {"kind": "folk", "sleeve": "yYY", "hand": "sS", "legs": "yY", "boots": "123"},
	&"kelpwife":
	{"kind": "folk", "motes": "uT", "sleeve": "gGh", "hand": "cu", "legs": "tT", "boots": "gG"},
	&"cliffjack": {"kind": "folk", "sleeve": "233", "hand": "dD", "legs": "12", "boots": "nm"},
	&"tollshade": {"kind": "spirit", "motes": "uz", "claws": "tTu", "tail": 1.0},
	&"galehound":
	{
		"kind": "beast",
		"legs": "334",
		"hip": 15,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"squall":
	{"kind": "folk", "motes": "cw", "sleeve": "bBB", "hand": "eE", "legs": "bB", "boots": "nm"},
	&"cairn":
	{
		"kind": "folk",
		"sleeve": "234",
		"hand": "34",
		"legs": "23",
		"boots": "223",
		"leg": 4,
		"arm": 4,
		"arm_length": 6,
		"shoulder_r": [Vector2i(1, 9), Vector2i(19, 9), Vector2i(9, 9)],
		"shoulder_l": [Vector2i(19, 9), Vector2i(1, 9), Vector2i(12, 9)],
		"hip_r": [Vector2i(6, 16), Vector2i(13, 16), Vector2i(8, 16)],
		"hip_l": [Vector2i(13, 16), Vector2i(6, 16), Vector2i(12, 16)],
	},
	# The Skerrows' dungeons (deeps.txt).
	&"diver": {"kind": "folk", "sleeve": "789", "hand": "yY", "legs": "78", "boots": "123"},
	&"louse": {"kind": "crab", "legs": "123", "wide": 9},
	&"glimmer": {"kind": "spirit", "motes": "uw", "claws": "", "tail": 1.0},
	&"chorister":
	{"kind": "folk", "motes": "uc", "sleeve": "5ww", "hand": "tT", "legs": "Kb", "boots": "Kb"},
	&"bilge": {"kind": "folk", "sleeve": "bBB", "hand": "Aw", "legs": "78", "boots": "Kn"},
	&"powder": {"kind": "folk", "sleeve": "nml", "hand": "dD", "legs": "12", "boots": "Kn"},
	&"leech": {"kind": "blob"},
	&"brinewitch":
	{"kind": "folk", "motes": "uw", "sleeve": "pPv", "hand": "hH", "legs": "pP", "boots": "bB"},
	# The Greenmaw (greenmaw.txt).
	&"mudsnout":
	{
		"kind": "beast",
		"legs": "Knm",
		"hip": 16,
		"feet":
		[
			[[7, true, false], [15, false, false]],
			[[7, false, false], [15, true, false]],
			[[6, true, true], [15, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"dartling": {"kind": "folk", "sleeve": "bBc", "hand": "yY", "legs": "bB", "boots": "yY"},
	&"snapfern": {"kind": "blob"},
	&"petalmoth": {"kind": "bat", "motes": "Ez"},
	&"honeyguard": {"kind": "bat"},
	&"rosemantis": {"kind": "folk", "sleeve": "gGh", "hand": "hH", "legs": "gG", "boots": "gh"},
	&"maskling": {"kind": "folk", "sleeve": "K12", "hand": "12", "legs": "K1", "boots": "yY"},
	&"drumhand":
	{"kind": "folk", "motes": "uz", "sleeve": "K12", "hand": "TT", "legs": "K1", "boots": "yY"},
	&"idolcat":
	{
		"kind": "beast",
		"legs": "334",
		"hip": 15,
		"feet":
		[
			[[7, true, false], [14, false, false]],
			[[7, false, false], [14, true, false]],
			[[7, true, true], [16, false, true], [4, false, false], [14, true, false]],
		],
	},
	&"stormquill": {"kind": "bat"},
	&"sparktoad": {"kind": "blob", "motes": "uc"},
	&"rootwarden":
	{
		"kind": "folk",
		"sleeve": "nml",
		"hand": "cu",
		"legs": "nm",
		"boots": "nml",
		"leg": 4,
		"arm": 3,
		"arm_length": 7,
		"shoulder_r": [Vector2i(2, 9), Vector2i(19, 9), Vector2i(9, 9)],
		"shoulder_l": [Vector2i(19, 9), Vector2i(2, 9), Vector2i(12, 9)],
		"hip_r": [Vector2i(6, 16), Vector2i(13, 16), Vector2i(8, 16)],
		"hip_l": [Vector2i(13, 16), Vector2i(6, 16), Vector2i(12, 16)],
	},
	# The Greenmaw's dungeons (undermaw.txt).
	&"combguard": {"kind": "folk", "sleeve": "nyY", "hand": "nm", "legs": "nm", "boots": "Kn"},
	&"nectarsot": {"kind": "blob"},
	&"candlewife":
	{"kind": "folk", "motes": "zw", "sleeve": "rRq", "hand": "aA", "legs": "rR", "boots": "9i"},
	&"grubling": {"kind": "blob"},
	&"sentry":
	{
		"kind": "folk",
		"sleeve": "fdD",
		"hand": "tT",
		"legs": "fd",
		"boots": "gtT",
		"leg": 5,
		"arm": 4,
		"arm_length": 6,
		"shoulder_r": [Vector2i(1, 10), Vector2i(19, 10), Vector2i(9, 10)],
		"shoulder_l": [Vector2i(19, 10), Vector2i(1, 10), Vector2i(12, 10)],
		"hip_r": [Vector2i(6, 15), Vector2i(13, 15), Vector2i(8, 15)],
		"hip_l": [Vector2i(13, 15), Vector2i(6, 15), Vector2i(12, 15)],
	},
	&"coilback": {"kind": "crab", "legs": "K12", "wide": 9},
	&"stormwick": {"kind": "spirit", "motes": "uc", "claws": "", "tail": 1.0},
	&"knotling": {"kind": "blob"},
	# The Kiln (kiln.txt).
	&"kilnhand": {"kind": "folk", "sleeve": "rrR", "hand": "nm", "legs": "K12", "boots": "Kn"},
	&"crackpot": {"kind": "blob"},
	&"shardslinger": {"kind": "folk", "sleeve": "678", "hand": "dD", "legs": "rR", "boots": "nm"},
	&"glazewright":
	{"kind": "folk", "motes": "uw", "sleeve": "gtT", "hand": "K1", "legs": "gt", "boots": "Kt"},
	# The Russet Marches (marches.txt).
	&"bramblehog":
	{
		"kind": "beast",
		"legs": "dDS",
		"hip": 18,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[8, true, true], [14, false, true], [5, false, false], [12, true, false]],
		],
	},
	&"pipkin": {"kind": "folk", "sleeve": "gGh", "hand": "rR", "legs": "gG", "boots": "nm"},
	&"hedgewitch":
	{"kind": "folk", "motes": "Yh", "sleeve": "gGG", "hand": "DS", "legs": "67", "boots": "Kn"},
	&"levyman": {"kind": "folk", "sleeve": "8i9", "hand": "DS", "legs": "bB", "boots": "nm"},
	&"volleyer": {"kind": "folk", "sleeve": "678", "hand": "DS", "legs": "bB", "boots": "67"},
	&"bannerman":
	{"kind": "folk", "motes": "zq", "sleeve": "234", "hand": "45", "legs": "rR", "boots": "23"},
	&"gallowcrow": {"kind": "bat"},
	&"strawman": {"kind": "folk", "sleeve": "rrR", "hand": "Yz", "legs": "78", "boots": "Yz"},
	&"crowcaller":
	{"kind": "folk", "motes": "vq", "sleeve": "Kb1", "hand": "yY", "legs": "K1", "boots": "yY"},
	&"crownhart":
	{
		"kind": "beast",
		"legs": "nFl",
		"hip": 14,
		"feet":
		[
			[[9, true, false], [14, false, false]],
			[[9, false, false], [14, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"kingless":
	{
		"kind": "folk",
		"sleeve": "234",
		"hand": "45",
		"legs": "23",
		"boots": "234",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"magister":
	{"kind": "folk", "motes": "zv", "sleeve": "pPv", "hand": "DS", "legs": "pP", "boots": "Kp"},
	# The Russet Marches' dungeons (oldwar.txt).
	&"barrowpike": {"kind": "folk", "sleeve": "rRq", "hand": "aA", "legs": "9ia", "boots": "9ia"},
	&"moundarcher": {"kind": "folk", "sleeve": "bBc", "hand": "aA", "legs": "9ia", "boots": "9ia"},
	&"mourner":
	{"kind": "folk", "motes": "Tu", "sleeve": "K12", "hand": "34", "legs": "K1", "boots": "K1"},
	&"rattlebone": {"kind": "blob"},
	&"standingarmor":
	{
		"kind": "folk",
		"sleeve": "234",
		"hand": "45",
		"legs": "234",
		"boots": "345",
		"leg": 5,
		"arm": 4,
		"arm_length": 6,
		"shoulder_r": [Vector2i(1, 10), Vector2i(19, 10), Vector2i(9, 10)],
		"shoulder_l": [Vector2i(19, 10), Vector2i(1, 10), Vector2i(12, 10)],
		"hip_r": [Vector2i(6, 15), Vector2i(13, 15), Vector2i(8, 15)],
		"hip_l": [Vector2i(13, 15), Vector2i(6, 15), Vector2i(12, 15)],
	},
	&"footman": {"kind": "folk", "sleeve": "pPv", "hand": "5w", "legs": "5w", "boots": "K1"},
	&"courtier":
	{"kind": "folk", "motes": "zq", "sleeve": "rRq", "hand": "5w", "legs": "rR", "boots": "yY"},
	&"footstool": {"kind": "blob"},
	# The Rimelands (rimelands.txt).
	&"woolram":
	{
		"kind": "beast",
		"legs": "678",
		"hip": 17,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [14, false, true], [5, false, false], [12, true, false]]
		]
	},
	&"snowkin": {"kind": "folk", "sleeve": "nm", "hand": "mm", "legs": "45", "boots": "45"},
	&"hoarsinger":
	{"kind": "folk", "motes": "cw", "sleeve": "bBc", "hand": "45", "legs": "bB", "boots": "5w"},
	&"floetusk":
	{
		"kind": "beast",
		"legs": "678",
		"hip": 19,
		"feet":
		[
			[[6, true, false], [17, false, false]],
			[[6, false, false], [17, true, false]],
			[[8, true, true], [16, false, true], [5, false, false], [13, true, false]]
		]
	},
	&"harpooner": {"kind": "folk", "sleeve": "234", "hand": "aA", "legs": "23", "boots": "nm"},
	&"lampwidow":
	{"kind": "folk", "motes": "zY", "sleeve": "K12", "hand": "45", "legs": "K1", "boots": "K1"},
	&"hushowl": {"kind": "bat"},
	&"stairpilgrim": {"kind": "folk", "sleeve": "678", "hand": "cu", "legs": "67", "boots": "nm"},
	&"bellmonk":
	{"kind": "folk", "motes": "zY", "sleeve": "rRq", "hand": "DS", "legs": "rR", "boots": "nm"},
	&"snowmaw":
	{
		"kind": "beast",
		"legs": "345",
		"hip": 16,
		"feet":
		[
			[[7, true, false], [16, false, false]],
			[[7, false, false], [16, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [13, true, false]]
		]
	},
	&"winterguard":
	{
		"kind": "folk",
		"sleeve": "1Bc",
		"hand": "cu",
		"legs": "b1",
		"boots": "1Bc",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"skyweaver":
	{"kind": "folk", "motes": "hv", "sleeve": "KpP", "hand": "12", "legs": "Kp", "boots": "Kp"},
	# The Rimelands' dungeons (longwinter.txt).
	&"icediver": {"kind": "folk", "sleeve": "9aa", "hand": "nm", "legs": "78", "boots": "12"},
	&"lineangler": {"kind": "folk", "sleeve": "gGh", "hand": "sS", "legs": "nm", "boots": "12"},
	&"breathkeeper":
	{"kind": "folk", "motes": "cw", "sleeve": "btT", "hand": "Bc", "legs": "bt", "boots": "bt"},
	&"icefry": {"kind": "blob"},
	&"porter": {"kind": "folk", "sleeve": "45w", "hand": "nm", "legs": "45w", "boots": "5w"},
	&"draught":
	{"kind": "folk", "motes": "cw", "sleeve": "Bcu", "hand": "cu", "legs": "Bc", "boots": "Bc"},
	&"frostpainter": {"kind": "folk", "sleeve": "bBc", "hand": "cu", "legs": "Kb", "boots": "Kb"},
	&"mitten": {"kind": "blob"},
	# The Undertide (undertide.txt).
	&"chimneycrab": {"kind": "crab", "legs": "rRq", "wide": 9},
	&"pufferling": {"kind": "blob"},
	&"reefsinger":
	{"kind": "folk", "motes": "Ew", "sleeve": "RqS", "hand": "uw", "legs": "rR", "boots": "rR"},
	&"oysterman": {"kind": "folk", "sleeve": "nml", "hand": "nm", "legs": "Kn", "boots": "Kn"},
	&"seahorse": {"kind": "spirit", "claws": "", "tail": 1.0},
	&"pearlkeeper":
	{"kind": "folk", "motes": "vw", "sleeve": "45w", "hand": "Ew", "legs": "45", "boots": "4v"},
	&"figurehead": {"kind": "folk", "sleeve": "nsD", "hand": "sD", "legs": "b1", "boots": "nf"},
	&"cannoneer": {"kind": "folk", "sleeve": "rRq", "hand": "Tu", "legs": "aA", "boots": "K1"},
	&"logkeeper":
	{"kind": "folk", "motes": "Pv", "sleeve": "b1B", "hand": "Pv", "legs": "b1", "boots": "K1"},
	&"gulpjaw":
	{
		"kind": "beast",
		"legs": "K1B",
		"hip": 19,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [14, false, true], [5, false, false], [12, true, false]]
		],
	},
	&"lanternjelly": {"kind": "spirit", "motes": "uz", "claws": "", "tail": 1.0},
	&"deepwarden":
	{
		"kind": "folk",
		"sleeve": "123",
		"hand": "yz",
		"legs": "12",
		"boots": "fdY",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"depthspeaker":
	{"kind": "folk", "motes": "uT", "sleeve": "Kb1", "hand": "tT", "legs": "Kb", "boots": "Kb"},
	# The Undertide's dungeons (underneath.txt).
	&"stoker": {"kind": "folk", "sleeve": "234", "hand": "tT", "legs": "12", "boots": "K1"},
	&"steward": {"kind": "folk", "sleeve": "45w", "hand": "Tu", "legs": "12", "boots": "K1"},
	&"bandsman":
	{"kind": "folk", "motes": "zu", "sleeve": "rRq", "hand": "tT", "legs": "Kb", "boots": "K1"},
	&"shiprat": {"kind": "blob"},
	&"plumber": {"kind": "folk", "sleeve": "rRq", "hand": "Tu", "legs": "bB", "boots": "nm"},
	&"valvekeeper":
	{"kind": "folk", "motes": "5w", "sleeve": "gtT", "hand": "yY", "legs": "gt", "boots": "fd"},
	&"gutterspout": {"kind": "folk", "sleeve": "345", "hand": "yY", "legs": "345", "boots": "yY"},
	&"sudling": {"kind": "blob"},
}

## Wing piece for each idle and walk frame of the bat.
const FLAP_IDLE: Array[String] = ["up", "up", "mid", "down", "down", "mid"]
const FLAP_WALK: Array[String] = ["up", "up", "mid", "mid", "down", "down", "mid", "mid"]
## The dewling's hop: wider, taller, off the ground (px) for each frame.
const HOP_IDLE: Array[Vector3i] = [
	Vector3i(0, 0, 0),
	Vector3i(0, 0, 0),
	Vector3i(1, -1, 0),
	Vector3i(2, -2, 0),
	Vector3i(1, -1, 0),
	Vector3i(0, 0, 0)
]
const HOP_WALK: Array[Vector3i] = [
	Vector3i(3, -4, 0),
	Vector3i(1, -1, 0),
	Vector3i(-2, 2, 1),
	Vector3i(-2, 1, 4),
	Vector3i(-1, 0, 5),
	Vector3i(-1, 1, 3),
	Vector3i(1, -1, 0),
	Vector3i(3, -3, 0)
]
const HOP_ATTACK: Array[Vector3i] = [
	Vector3i(4, -6, 0),
	Vector3i(-2, 1, 2),
	Vector3i(0, -1, 1),
	Vector3i(3, -4, 0),
	Vector3i(1, -1, 0)
]
const HOP_CAST: Array[Vector3i] = [
	Vector3i(-1, 1, 0), Vector3i(-2, 2, 0), Vector3i(-2, 2, 1), Vector3i(-1, 1, 0)
]

var _name: StringName
var _rig: Dictionary
var _image: Image


## Frame `i` of `view` of enemy `id`, without the outline.
func frame(id: StringName, view: int, i: int) -> Image:
	_name = id
	_rig = RIGS[id] if RIGS.has(id) else DuskRigs.RIGS[id]
	_image = Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8)
	var cast: int = i - EnemySheet.CAST_FIRST
	var pose: HeroMotion.Pose = _cast(cast, view) if cast >= 0 else HeroMotion.poses(view)[i]
	match _rig.kind:
		"folk":
			_folk(view, i, pose)
		"beast":
			_beast(view, pose)
		"spider":
			_spider(view, i, pose)
		"bat":
			_bat(view, i, pose)
		"spirit":
			_spirit(view, i, pose)
		"blob":
			_blob(view, i, pose)
		"crab":
			_crab(view, i, pose)
	if cast >= 0:
		_motes(cast)
	return _image


## Casting: both hands up, swaying, until the spell goes off.
static func _cast(n: int, view: int) -> HeroMotion.Pose:
	var pose: HeroMotion.Pose = HeroMotion.Pose.new()
	pose.body.y = [0, -1, -1, 0][n]
	pose.head.y = [0, 0, -1, -1][n]
	pose.sway = [0, 1, 0, -1][n]
	var up: int = [-4, -5, -5, -4][n]
	pose.hand_right = Vector2i(5, up + 1) if view == SIDE else Vector2i(0, up)
	pose.hand_left = Vector2i(3, up) if view == SIDE else Vector2i(0, up)
	return pose


## Sparks that rise around a caster.
func _motes(n: int) -> void:
	var ramp: String = _rig.get("motes", "wz")
	for k: int in 4:
		var step: int = (n + k * 2 + k / 2) % EnemySheet.CAST_COUNT
		var at: Vector2i = Vector2i([1, 21, 4, 18][k], [12, 10, 4, 3][k] - step * 2)
		_fill(
			Rect2i(at, Vector2i(1, 2 if step < 2 else 1)), PuppetRenderer.palette_color(ramp[k % 2])
		)


static func _is_strike(i: int) -> bool:
	return i == HeroMotion.ATTACK_FIRST + 1 or i == HeroMotion.ATTACK_FIRST + 2


static func _is_attack(i: int) -> bool:
	return i >= HeroMotion.ATTACK_FIRST and i < HeroMotion.ATTACK_FIRST + HeroMotion.ATTACK_COUNT


## Attacking, hurt or casting: the hands show.
static func _is_acting(i: int) -> bool:
	return i >= HeroMotion.ATTACK_FIRST


# --- Folk -----------------------------------------------------------------------------


func _folk(view: int, i: int, pose: HeroMotion.Pose) -> void:
	var weapon: String = "weapon"
	if _is_strike(i) and HeroPieces.has("strike.%s" % _name, view):
		weapon = "strike"
	var order: Array = [
		["tail", "leg_l", "leg_r", "torso", "arm_l", "shoulders", "head", weapon, "arm_r"],
		[weapon, "arm_r", "arm_l", "leg_l", "leg_r", "torso", "shoulders", "tail", "head"],
		["tail", "arm_l", "leg_l", "leg_r", "torso", "head", weapon, "arm_r", "shoulders"],
	][view]
	for part: String in order:
		match part:
			"arm_r":
				_arm(_at("shoulder_r", view) + pose.body, pose.hand_right, false)
			"arm_l":
				_arm(_at("shoulder_l", view) + pose.body, pose.hand_left, view == SIDE)
			"leg_r":
				_leg(view, _at("hip_r", view), pose.foot_right, false)
			"leg_l":
				_leg(view, _at("hip_l", view), pose.foot_left, view == SIDE)
			"head":
				_piece("head", view, pose.head)
			"tail":
				_piece("tail", view, pose.body, pose.sway)
			"weapon", "strike":
				_piece(part, view, pose.body + pose.hand_right)
			_:
				_piece(part, view, pose.body)


func _value(key: String) -> Variant:
	return _rig.get(key, FOLK.get(key))


func _at(key: String, view: int) -> Vector2i:
	return _value(key)[view]


func _arm(shoulder: Vector2i, reach: Vector2i, far: bool) -> void:
	var width: int = _value("arm")
	var hand: Vector2i = shoulder + Vector2i(0, _value("arm_length")) + reach
	var sleeve: String = _rig.sleeve
	var light: Color = HeroPieces.tone(sleeve, 1 if far else 3)
	var dark: Color = HeroPieces.tone(sleeve, 1 if far else 2)
	var length: int = maxi(1, maxi(absi(hand.x - shoulder.x), absi(hand.y - shoulder.y)))
	if width > 2:  # keep a thick arm apart from the body behind it
		for n: int in length + 1:
			var edge: Vector2i = Vector2i(Vector2(shoulder).lerp(hand, float(n) / length).round())
			_fill(Rect2i(edge + Vector2i(-1, 1), Vector2i(1, width)), HeroPieces.tone(sleeve, 1))
	for n: int in length:
		var at: Vector2i = Vector2i(Vector2(shoulder).lerp(hand, float(n) / length).round())
		_fill(Rect2i(at, Vector2i(width - 1, width - 1)), light)
		_fill(Rect2i(at + Vector2i(width - 1, 0), Vector2i(1, width - 1)), dark)
		_fill(Rect2i(at + Vector2i(0, width - 1), Vector2i(width, 1)), dark)
	var fist: int = width if reach.length() > 3.0 or width > 2 else 1
	_fill(Rect2i(hand, Vector2i(width, fist)), HeroPieces.tone(_rig.hand, 2 if far else 3))
	if width > 2:  # a big fist gets a shaded underside
		var under: Rect2i = Rect2i(hand + Vector2i(0, fist - 1), Vector2i(width, 1))
		_fill(under, HeroPieces.tone(_rig.hand, 2))


func _leg(view: int, hip: Vector2i, step: Vector2i, far: bool) -> void:
	var width: int = _value("leg")
	var sole: Vector2i = Vector2i(hip.x + step.x, SOLE_ROW + step.y)
	for y: int in range(hip.y, sole.y):
		var t: float = float(y - hip.y) / maxi(1, sole.y - hip.y)
		var x: int = hip.x + roundi(step.x * t)
		_fill(Rect2i(x, y, width, 1), HeroPieces.tone(_rig.legs, 1 if far else 2))
	var toe: int = 1 if view == SIDE else 0
	_fill(Rect2i(sole, Vector2i(width + toe, 1)), HeroPieces.tone(_rig.boots, 1 if far else 2))
	_fill(
		Rect2i(sole + Vector2i.UP, Vector2i(width, 1)), HeroPieces.tone(_rig.boots, 2 if far else 3)
	)


# --- Beasts, spider, bat ----------------------------------------------------------------


func _beast(view: int, pose: HeroMotion.Pose) -> void:
	if view != BACK:
		_piece("tail", view, pose.body, -pose.sway)
	for leg: Array in _rig.feet[view]:
		var step: Vector2i = pose.foot_right if leg[1] else pose.foot_left
		var sole: Vector2i = Vector2i(leg[0] + step.x * 2 / 3, SOLE_ROW + maxi(step.y, -1))
		for y: int in range(_rig.hip + pose.body.y, sole.y + 1):
			var t: float = float(y - _rig.hip) / (SOLE_ROW - _rig.hip)
			var x: int = leg[0] + roundi(step.x * 2.0 / 3.0 * t)
			var level: int = 1 if leg[2] else 2
			_fill(Rect2i(x, y, 2, 1), HeroPieces.tone(_rig.legs, level + int(y == sole.y)))
	_piece("ears", view, pose.head)
	_piece("body", view, pose.body)
	_piece("head", view, pose.head)
	if view == BACK:
		_piece("tail", view, pose.body, pose.sway)


## Eight thin legs: knees above the body, every other foot in the air.
func _spider(view: int, i: int, pose: HeroMotion.Pose) -> void:
	var walk: int = i - HeroMotion.WALK_FIRST
	var walking: bool = walk >= 0 and walk < HeroMotion.WALK_COUNT
	for side: int in [1, 0]:
		var tone: String = "1" if view == SIDE and side == 1 else "3"
		for n: int in 4:
			var step: Vector2i = Vector2i.ZERO
			if walking:
				var phase: int = (walk + (n + side) % 2 * 4) % HeroMotion.WALK_COUNT
				step = Vector2i(HeroMotion.STEP_X[phase], HeroMotion.STEP_LIFT[phase])
			elif n == 3 and (i == HeroMotion.ATTACK_FIRST or i >= EnemySheet.CAST_FIRST):
				step = Vector2i(0, -6)  # front legs up: about to pounce
			var hip: Vector2i
			var knee: Vector2i
			var foot: Vector2i
			if view == SIDE:
				hip = Vector2i(9 + n * 2 + side, 14)
				foot = Vector2i([0, 6, 15, 21][n] + side * 2, SOLE_ROW - side) + step * 2 / 3
				knee = Vector2i((hip.x + foot.x) / 2 + [-2, -1, 1, 2][n], 9 + side + step.y / 2)
			else:
				var out: int = 1 if side == 0 else -1
				var middle: int = 12 if side == 0 else 11
				hip = Vector2i(middle + out * 4, 12 + n)
				foot = Vector2i(middle + out * [12, 12, 10, 7][n], [14, 18, 20, 21][n] + step.y)
				knee = Vector2i(middle + out * [9, 10, 8, 6][n], [6, 10, 13, 16][n] + step.y / 2)
			_line(hip + pose.body, knee + pose.body, "2" if tone == "3" else tone)
			_line(knee + pose.body, foot, tone)
	if view == BACK:
		_piece("head", view, pose.head)
	_piece("abdomen", view, pose.body)
	if view != BACK:
		_piece("head", view, pose.head)


## Three short legs a side, scuttling in turns; the claws reach out to strike
## and rise for a windup or a cast, with the tail.
func _crab(view: int, i: int, pose: HeroMotion.Pose) -> void:
	var walk: int = i - HeroMotion.WALK_FIRST
	var walking: bool = walk >= 0 and walk < HeroMotion.WALK_COUNT
	for side: int in [1, 0]:
		var far: bool = view == SIDE and side == 1
		for n: int in 3:
			var step: Vector2i = Vector2i.ZERO
			if walking:
				var phase: int = (walk + (n + side) % 2 * 4) % HeroMotion.WALK_COUNT
				step = Vector2i(HeroMotion.STEP_X[phase], HeroMotion.STEP_LIFT[phase])
			var hip: Vector2i
			var foot: Vector2i
			if view == SIDE:
				hip = Vector2i(8 + n * 4, 17)
				foot = Vector2i(5 + n * 6 + side * 2, SOLE_ROW - side) + step * 2 / 3
			else:
				var out: int = 1 if side == 0 else -1
				var middle: int = 12 if side == 0 else 11
				hip = Vector2i(middle + out * 4, 16 + n)
				foot = Vector2i(middle + out * (_rig.wide - n * 2), 19 + n + step.y)
			var key: Color = HeroPieces.tone(_rig.legs, 1 if far else 2)
			var length: int = maxi(1, maxi(absi(foot.x - hip.x), absi(foot.y - hip.y)))
			for k: int in length + 1:
				var t: float = float(k) / length
				var at: Vector2 = Vector2(hip + pose.body).lerp(foot, t)
				at.y -= 2.0 * sin(PI * t)
				_fill(Rect2i(Vector2i(at.round()), Vector2i.ONE), key)
	var reach: Vector2i = Vector2i.ZERO
	if _is_strike(i):
		reach = [Vector2i(1, 3), Vector2i(-1, -3), Vector2i(2, 1)][view]
	elif i == HeroMotion.ATTACK_FIRST or i >= EnemySheet.CAST_FIRST:
		reach = Vector2i(0, -3)
	elif walking:
		reach = Vector2i(0, walk / 2 % 2)
	var mirrored: Vector2i = reach if view == SIDE else Vector2i(-reach.x, reach.y)
	var sting: Vector2i = pose.body + Vector2i(pose.sway, 0)
	if _is_strike(i):
		sting += [Vector2i(0, 2), Vector2i(0, -1), Vector2i(3, 2)][view]
	if view != BACK:
		_piece("tail", view, sting)
	if view == SIDE:
		_piece("claw_l", view, pose.body + mirrored)
	_piece("body", view, pose.body)
	if view != SIDE:
		_piece("claw_l", view, pose.body + mirrored)
	_piece("claw_r", view, pose.body + reach)
	if view == BACK:
		_piece("tail", view, sting)


func _bat(view: int, i: int, pose: HeroMotion.Pose) -> void:
	var wing: String = "up"
	var rise: int = 0
	if i < HeroMotion.IDLE_COUNT:
		wing = FLAP_IDLE[i]
	elif i >= HeroMotion.WALK_FIRST and i < HeroMotion.ATTACK_FIRST:
		wing = FLAP_WALK[i - HeroMotion.WALK_FIRST]
	elif i >= EnemySheet.CAST_FIRST:
		wing = FLAP_WALK[(i - EnemySheet.CAST_FIRST) * 2]
	elif _is_strike(i):
		wing = "down"
	elif i > HeroMotion.ATTACK_FIRST:
		wing = "mid"
	rise = {"up": 1, "mid": 0, "down": -1}[wing]
	if i == HeroMotion.ATTACK_FIRST:
		rise += 1  # sinks a little before it comes at you
	var at: Vector2i = Vector2i(pose.body.x, rise + (2 if _is_strike(i) and view == FRONT else 0))
	var piece: String = "wing_%s.%s" % [wing, _name]
	if view == SIDE:
		_piece("body", view, at)
		_piece("wing_" + wing, view, at)
		return
	var source: Image = HeroPieces.image_of(piece, FRONT)
	var spot: Vector2i = HeroPieces.position_of(piece, FRONT) + at
	_blend(source, spot)
	var mirrored: Image = source.duplicate()
	mirrored.flip_x()
	_blend(mirrored, Vector2i(23 - spot.x - source.get_width() + 1, spot.y))
	_piece("body", view, at)


# --- Spirits ----------------------------------------------------------------------------


## One drawing whose loose end waves: the hem of a shade, the tip of a flame.
func _spirit(view: int, i: int, pose: HeroMotion.Pose) -> void:
	var piece: String = "body.%s" % _name
	var source: Image = HeroPieces.image_of(piece, view)
	var at: Vector2i = HeroPieces.position_of(piece, view)
	var size: Vector2i = source.get_size()
	var moving: bool = i >= HeroMotion.WALK_FIRST and i < HeroMotion.ATTACK_FIRST
	var turn: float = TAU * i / HeroMotion.IDLE_COUNT
	if moving:
		turn = TAU * (i - HeroMotion.WALK_FIRST) / HeroMotion.WALK_COUNT
	var lift: int = roundi(sin(turn))
	var lean: Vector2i = Vector2i(pose.body.x, lift)
	if _is_acting(i):
		lean = pose.body
	if _rig.claws != "" and (_is_acting(i)):
		_claws(view, pose, view == BACK)
	for y: int in size.y:
		var loose: float = float(y) / (size.y - 1)
		if _rig.tail < 0.0:
			loose = 1.0 - loose
		loose = maxf(0.0, loose * 1.6 - 0.6)
		var push: float = sin(turn + y * 0.8) * loose
		if view == SIDE:
			push -= loose * (2.0 if moving or _is_strike(i) else 0.0)
		_image.blend_rect(
			source, Rect2i(0, y, size.x, 1), ORIGIN + at + lean + Vector2i(roundi(push), y)
		)
	if _rig.claws != "" and (_is_acting(i)):
		_claws(view, pose, view != BACK)


func _claws(view: int, pose: HeroMotion.Pose, now: bool) -> void:
	if not now:
		return
	var ramp: String = _rig.claws
	for right: bool in [false, true]:
		var key: String = "shoulder_r" if right else "shoulder_l"
		var from: Vector2i = FOLK[key][view] + pose.body + Vector2i(0, -2)
		var reach: Vector2i = pose.hand_right if right or view != SIDE else pose.hand_right
		if not right and view != SIDE:
			reach.x = -reach.x
		var to: Vector2i = from + reach + Vector2i(0, 2)
		for n: int in 7:
			var p: Vector2i = Vector2i(Vector2(from).lerp(to, n / 6.0).round())
			_fill(Rect2i(p, Vector2i(2, 2)), HeroPieces.tone(ramp, 2))
		_fill(Rect2i(to, Vector2i(2, 2)), HeroPieces.tone(ramp, 3))


func _blob(view: int, i: int, pose: HeroMotion.Pose) -> void:
	var hop: Vector3i = Vector3i(2, -3, 0)
	if i < HeroMotion.IDLE_COUNT:
		hop = HOP_IDLE[i]
	elif i >= HeroMotion.WALK_FIRST and i < HeroMotion.ATTACK_FIRST:
		hop = HOP_WALK[i - HeroMotion.WALK_FIRST]
	elif _is_attack(i):
		hop = HOP_ATTACK[i - HeroMotion.ATTACK_FIRST]
	elif i == HeroMotion.BLINK:
		hop = Vector3i.ZERO
	elif i >= EnemySheet.CAST_FIRST:
		hop = HOP_CAST[i - EnemySheet.CAST_FIRST]
	var piece: String = "body.%s" % _name
	var source: Image = HeroPieces.image_of(piece, view).duplicate()
	var size: Vector2i = source.get_size() + Vector2i(hop.x, hop.y)
	source.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	_blend(source, Vector2i(12 - size.x / 2 + pose.body.x, SOLE_ROW + 1 - size.y - hop.z))


# --- Drawing ----------------------------------------------------------------------------


func _piece(part: String, view: int, offset: Vector2i, sway: int = 0) -> void:
	var piece: String = "%s.%s" % [part, _name]
	if not HeroPieces.has(piece, view):
		return
	_blend(
		HeroPieces.image_of(piece, view),
		HeroPieces.position_of(piece, view) + offset + Vector2i(clampi(sway, -1, 1), 0)
	)


func _blend(source: Image, at: Vector2i) -> void:
	_image.blend_rect(source, Rect2i(Vector2i.ZERO, source.get_size()), ORIGIN + at)


func _fill(rect: Rect2i, color: Color) -> void:
	_image.fill_rect(Rect2i(rect.position + ORIGIN, rect.size), color)


func _line(from: Vector2i, to: Vector2i, key: String) -> void:
	var length: int = maxi(1, maxi(absi(to.x - from.x), absi(to.y - from.y)))
	for n: int in length + 1:
		var at: Vector2i = Vector2i(Vector2(from).lerp(to, float(n) / length).round())
		_fill(Rect2i(at, Vector2i.ONE), PuppetRenderer.palette_color(key))
