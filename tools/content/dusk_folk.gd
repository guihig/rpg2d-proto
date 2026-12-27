extends RefCounted
## The Duskmere's townsfolk (NPCS of dusk_layout.gd), region by region.

## The first of them in art_puppets.gd BAKED.
const NPC_ROW: int = 125
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Wenna Tallow",
		"row": NPC_ROW + 0,
		"prompt": "Trade",
	},
	{
		"name": "Harbormaster",
		"pos": Vector2(72, 190),
		"display": "Harbormaster Ember",
		"row": NPC_ROW + 1,
		"lines":
		[
			"Lampwick. Mind the lamps, they're older than you and better behaved.",
			"Ships come in by the lighthouse that still works. It's that one. The only one."
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Brannoc Soot",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"Iron's the same in the dark. It's the smith that's different. I hit by ear now.",
			"Nadir and tideiron come up from the Undertide. Down here we just make them into things."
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
		"display": "Mabli Shears",
		"row": NPC_ROW + 3,
		"lines":
		[
			"Moth silk, stag hide, the odd widow. Nothing in the Mothwood dies quietly but the silk.",
			"A good jerkin keeps the dark off. Not all of it. Enough of it."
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
		"display": "Apothecary Dim",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Lampwort for the eyes. You squint less. You see more of what you'd rather not, mind.",
			"Bring me mutecaps and I'll brew you something to hear your own heart by."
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
	# Wickford, on the Lanternless Shore.
	{
		"name": "Lamplighter",
		"pos": Vector2(920, 616),
		"display": "Lamplighter Rook",
		"row": NPC_ROW + 5,
		"lines":
		[
			"Every evening, which is all of them, I walk the road with the flame and light what I can.",
			"Past Wickford the lamps stop. Not because we stop. Because they get knocked over."
		],
	},
	# The Cold Light, on the shore.
	{
		"name": "Keeper",
		"pos": Vector2(120, 984),
		"display": "Keeper Gwil",
		"row": NPC_ROW + 6,
		"lines":
		[
			"I climb up and I trim the wick and there's nothing to light it with. I do it anyway.",
			"If the sun comes back it'll want to know where the coast is. I'll be ready."
		],
	},
	# Silkhollow, in the Mothwood.
	{
		"name": "Spinner",
		"pos": Vector2(888, -584),
		"display": "Spinner Oda",
		"row": NPC_ROW + 7,
		"lines":
		[
			"The moths go round and round the lamps. They're not stupid. They remember the sun.",
			"Don't light a lantern near the cocoons. Something in them is waiting for a morning."
		],
	},
	# Glazemouth, on the edge of the glass.
	{
		"name": "Glazier",
		"pos": Vector2(1800, 200),
		"display": "Glazier Fenn",
		"row": NPC_ROW + 8,
		"lines":
		[
			"It fell there. All of it. I was a boy. It rang like a bell, and then it was in pieces.",
			"Pick up a shard and it's warm. Still. After all this time. I keep one in my bed."
		],
	},
	# Hushby, in the Quiet.
	{
		"name": "Whisperer",
		"pos": Vector2(2584, -456),
		"display": "Whisperer Nain",
		"row": NPC_ROW + 9,
		"lines":
		["...", "(She writes on a slate:) Don't shout. Out there, they come to the noise."],
	},
]
