extends RefCounted
## The Brass Reach's townsfolk (NPCS of brass_layout.gd), region by region.

## The first of them in art_puppets.gd BAKED.
const NPC_ROW: int = 144
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Pell Sprocket",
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
			"Tinwhistle. Set your watch by the Clock; everyone else does, and so does the city.",
			"Nobody built this town. We moved into it. The Makers left the doors open, you see.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Orsa Flange",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"The Makers' metal doesn't rust and doesn't bend. Galvan bends. I like galvan.",
			"Bring me obdurite from up by the Boiler and I'll show you something that doesn't.",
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
		"display": "Tam Hobnail",
		"row": NPC_ROW + 3,
		"lines":
		[
			"Soot hounds. Wild as anything, warm as a stove. Their hides keep the heat in.",
			"Oilcloth and leather, that's the Reach. Everything else here is metal, and it's cold.",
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
		"display": "Apothecary Vell",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Copperleaf for the lungs. Everybody here coughs. Everybody here coughs less, now.",
			"Kettleroot grows where the ground is hot enough to boil. Bring me some, carefully.",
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
	# Lockside, in Cogwater.
	{
		"name": "Lockkeeper",
		"pos": Vector2(1016, 616),
		"display": "Lockkeeper Odo",
		"row": NPC_ROW + 5,
		"lines":
		[
			"Up the Long Cut, through nine locks, to the works. Every lock opens on time. Every one.",
			"I don't open them. I just stand here. They'd open without me. I'd rather they didn't.",
		],
	},
	# The Great Wheel.
	{
		"name": "Miller",
		"pos": Vector2(696, 920),
		"display": "Miller Hesk",
		"row": NPC_ROW + 6,
		"lines":
		[
			"The wheel turns the shafts, the shafts turn the town. I grease it. That's the job.",
			"It ground flour once. Then it ground gears. Now it grinds whatever it likes.",
		],
	},
	# Flue End, on the Smokeflats.
	{
		"name": "Sweep",
		"pos": Vector2(888, -584),
		"display": "Sweep Corra",
		"row": NPC_ROW + 7,
		"lines":
		[
			"Somebody has to sweep the chimneys. The chimneys don't agree. They sweep back.",
			"Don't breathe through your mouth out there. Don't breathe through your nose either.",
		],
	},
	# Last Shift, in the Idle Works.
	{
		"name": "Shiftworker",
		"pos": Vector2(1800, 200),
		"display": "Shiftworker Ibb",
		"row": NPC_ROW + 8,
		"lines":
		[
			"The works stopped on my grandmother's shift. She clocked out. We've clocked in since.",
			"The machines don't work. But they're not idle. Idle's not the same as asleep.",
		],
	},
	# Gauge Hill, in Boilerheart.
	{
		"name": "Gaugewatcher",
		"pos": Vector2(2584, -456),
		"display": "Gaugewatcher Senna",
		"row": NPC_ROW + 9,
		"lines":
		[
			"Every needle on this hill has gone up a hair a year. This year it went up a finger.",
			"I write them down. Somebody should. The Makers didn't leave anyone to do it.",
		],
	},
]
