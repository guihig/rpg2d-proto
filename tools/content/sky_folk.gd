extends RefCounted
## The Skyfold's townsfolk (NPCS of sky_layout.gd), region by region.

## The first of them in art_puppets.gd BAKED.
const NPC_ROW: int = 179
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Marta Lofting",
		"row": NPC_ROW + 0,
		"prompt": "Trade",
	},
	{
		"name": "Harbormaster",
		"pos": Vector2(72, 190),
		"display": "Harbormaster Quill",
		"row": NPC_ROW + 1,
		"lines":
		[
			"Kitewharf. Hold on to something. Not the edge; that's where it stops.",
			"The Updraft brought you up. It brings everyone up. Getting down is your own business.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Hal Teague",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"Up here the wind brings the iron to you. Skyiron, and higher up, zephyrite.",
			"Zephyrite's on the Stair and above. It hums in the forge. Bring me some.",
		],
	},
	{
		"name": "Forge",
		"pos": Vector2(408, 152),
		"display": "Forge",
		"texture": Rect2(32, 96, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Tanner",
		"pos": Vector2(360, 88),
		"display": "Tanner Wynn",
		"row": NPC_ROW + 3,
		"lines":
		[
			"Mistfoxes in the Gardens, white as the cloud they hide in. Good pelts, hard to find.",
			"The storm goats on the Stair grow fleece so thick the lightning gives up on it.",
		],
	},
	{
		"name": "Workbench",
		"pos": Vector2(376, 88),
		"display": "Workbench",
		"texture": Rect2(240, 1984, 16, 16),
		"prompt": "Craft",
		"still": true,
	},
	{
		"name": "Alchemist",
		"pos": Vector2(120, 248),
		"display": "Herbalist Linnet",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Nothing up here has soil enough. It grows anyway: windthistle, cloudbloom, stormcap.",
			"Higher up there's gildpetal, and at the very edge skybell. Bring me what you find.",
		],
	},
	{
		"name": "Cauldron",
		"pos": Vector2(136, 248),
		"display": "Cauldron",
		"texture": Rect2(160, 480, 16, 16),
		"prompt": "Brew",
		"still": true,
	},
	{
		"name": "StashChest",
		"pos": Vector2(312, 232),
		"display": "Stash",
		"texture": Rect2(80, 112, 16, 16),
		"prompt": "Open",
		"still": true,
	},
	# Tailwind, where the kites go up.
	{
		"name": "Kitemaster",
		"pos": Vector2(800, 464),
		"display": "Kitemaster Oriel",
		"row": NPC_ROW + 5,
		"lines":
		[
			"Every kite on the Skyfold goes up from Tailwind. Every kite but the Great one.",
			"The reavers fly the cut ones now. Kites with knives on. I never taught that.",
		],
	},
	# Cloudrest, in the orchards of the Cloud Gardens.
	{
		"name": "Gardener",
		"pos": Vector2(736, -992),
		"display": "Gardener Bryony",
		"row": NPC_ROW + 6,
		"lines":
		[
			"The orchards grow on cloud. Don't ask how; I only prune them.",
			"Things get in from the mist. Foxes, and the little clouds that bite.",
		],
	},
	# Rodholm, on the first step of the Tempest Stair.
	{
		"name": "Rodwarden",
		"pos": Vector2(1920, 160),
		"display": "Rodwarden Kestrel",
		"row": NPC_ROW + 7,
		"lines":
		[
			"The storm lives on the Stair. The Rod on the top step takes its lightning.",
			"The rodkeepers used to share it out. Now they keep it all. Mind your hair.",
		],
	},
	# Sunstep, under the high crags of Zenith.
	{
		"name": "Sunkeeper",
		"pos": Vector2(2592, -1248),
		"display": "Sunkeeper Aurel",
		"row": NPC_ROW + 8,
		"lines":
		[
			"The sun never sets at Zenith. We sleep in shifts and keep the shutters shut.",
			"Some things up here have looked at it too long. They shine. Don't let them near.",
		],
	},
	# Driftmoor, at the edge of the Open Blue.
	{
		"name": "Edgewatcher",
		"pos": Vector2(2656, 1168),
		"display": "Edgewatcher Sabine",
		"row": NPC_ROW + 9,
		"lines":
		[
			"Past the Last Post there's nothing. Blue all the way down and all the way out.",
			"Things come in from it. Rays that swim in air, and wind that wants something.",
		],
	},
]
