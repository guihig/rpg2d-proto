extends RefCounted
## The Duskmere's townsfolk (NPCS of dusk_layout.gd), region by region.

## The first of them in art_puppets.gd BAKED.
const NPC_ROW: int = 125
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Isolde Tapper",
		"row": NPC_ROW + 0,
		"prompt": "Trade",
	},
	{
		"name": "Lamplighter",
		"pos": Vector2(456, 190),
		"display": "First Lamplighter Verity",
		"row": NPC_ROW + 1,
		"lines":
		[
			"We light them in order. If you light them out of order, somebody writes to me.",
			"The big one in the square has never gone out. There's a rota. I'm on it. We're all on it."
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Garrick Cole",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"Best-lit job in town, this. Half of them only come in to read the paper.",
			"It wasn't always dark, you know. I had a sundial shop. Well. There you are."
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
		"display": "Posy Thread",
		"row": NPC_ROW + 3,
		"lines":
		[
			"If it's got more hole than coat, that's not damage, dear, that's lace.",
			"I sew by feel. Hold still. ...Was that you? Sorry."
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
		"display": "Nurse Nettle",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Follow the candle with your eyes. No, with your eyes. Put your hand down.",
			"Everybody's a little bit pale. It's nothing. Carrots don't help, before you ask."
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
	# Lampend, on the Lanternless Shore.
	{
		"name": "Keeper",
		"pos": Vector2(-440, -248),
		"display": "Old Tobit",
		"row": NPC_ROW + 5,
		"lines":
		[
			"First lamp on the road, this. People say last. Depends which way you're facing.",
			"See the stars in the water? Now look up. Go on. ...No. Nor me. Forty years."
		],
	},
	# Mothering, in the Mothwood.
	{
		"name": "Aunt",
		"pos": Vector2(-1032, -1224),
		"display": "Aunt Hollis",
		"row": NPC_ROW + 6,
		"lines":
		[
			"Knock on the silk, dear, not through the silk.",
			"I leave the light on for them at night. It's always night. It's got quite crowded."
		],
	},
	# Paneside, in the Shatterfields.
	{
		"name": "Skywatcher",
		"pos": Vector2(-2680, -776),
		"display": "Skywatcher Lorcan",
		"row": NPC_ROW + 7,
		"lines":
		[
			"Don't lean on that. That's a Thursday.",
			"In that one it's raining. In the next one it's just stopped. Have a seat, that one's got sun."
		],
	},
	# Hush, in the Quiet.
	{
		"name": "Librarian",
		"pos": Vector2(-1640, 888),
		"display": "Librarian Hester",
		"row": NPC_ROW + 8,
		"lines":
		[
			"[A card.] RETURNS ON THE LEFT. BORROWING ON THE RIGHT. SCREAMING OUTSIDE.",
			"[Another.] YOUR BOOK IS FORTY YEARS OVERDUE. SO IS EVERYBODY'S. WE HAVE STOPPED COUNTING."
		],
	},
]
