extends RefCounted
## Giantsfall's townsfolk (NPCS of giant_layout.gd), region by region.

## The first of them in art_puppets.gd BAKED.
const NPC_ROW: int = 160
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Hilde Knap",
		"row": NPC_ROW + 0,
		"prompt": "Trade",
	},
	{
		"name": "Harbormaster",
		"pos": Vector2(72, 190),
		"display": "Harbormaster Brannoc",
		"row": NPC_ROW + 1,
		"lines":
		[
			"Knucklebay. You're standing in a giant's hand. Don't worry, it hasn't closed in years.",
			"It fell before there were years. We came for the bone and stayed for the quiet.",
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Gerda Thew",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"It fell out of the sky, and it brought the sky's iron in its bones. Skyiron.",
			"It's up on the Skullcap and down in the pit. Bring me some and I'll make you a star.",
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
		"display": "Tanner Rook",
		"row": NPC_ROW + 3,
		"lines":
		[
			"Gristlehounds live on the moor. They chew the bones and they'll chew you.",
			"The rams on the brow grow fleece like snow. It keeps the wind out. Nothing else does.",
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
		"display": "Herbwife Nell",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Things grow strange on a giant. Bonebell rings when you pick it. Marrowcap glows.",
			"Heartroot grows where the ground is warm and red. It beats. Bring me some, gently.",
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
	# Rib Hollow, in Ribgate.
	{
		"name": "Ribwarden",
		"pos": Vector2(1016, -264),
		"display": "Ribwarden Tobin",
		"row": NPC_ROW + 5,
		"lines":
		[
			"We live in the lee of the lowest rib. The wind goes over. The pickers don't.",
			"Bonepickers carve the giant for its bone. We'd rather they didn't. It's rude.",
		],
	},
	# The Great Rib.
	{
		"name": "Carver",
		"pos": Vector2(696, -568),
		"display": "Carver Esk",
		"row": NPC_ROW + 6,
		"lines":
		[
			"The Great Rib's the only one that still stands up straight. I carve the fallen ones.",
			"Every bone in Knucklebay's a bone of it. It doesn't seem to mind. Yet.",
		],
	},
	# Mirestead, on Marrowmoor.
	{
		"name": "Dreamwatcher",
		"pos": Vector2(888, 936),
		"display": "Dreamwatcher Ilse",
		"row": NPC_ROW + 7,
		"lines":
		[
			"People come to the moor to sleep. They dream the giant's dreams. Some don't wake.",
			"Some wake and walk. They're still asleep. Don't wake them; they don't like it.",
		],
	},
	# Browhold, on the Skullcap.
	{
		"name": "Elder",
		"pos": Vector2(1800, 152),
		"display": "Elder Yarrow",
		"row": NPC_ROW + 8,
		"lines":
		[
			"Up here is the brow. Behind it, the giant's last thought. The keepers guard it.",
			"They say if anyone thinks it through to the end, the giant will get up. Hm.",
		],
	},
	# Pulsewatch, in Heartpit.
	{
		"name": "Pulsewatcher",
		"pos": Vector2(2584, 808),
		"display": "Pulsewatcher Moll",
		"row": NPC_ROW + 9,
		"lines":
		[
			"It beats once a day, about noon. The whole land jumps. You'll feel it.",
			"It used to be once a year. Then once a month. I count. Somebody has to.",
		],
	},
]
