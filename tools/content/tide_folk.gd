extends RefCounted
## The Undertide's townsfolk (NPCS of tide_layout.gd), region by region.

## The first of them in art_puppets.gd BAKED.
const NPC_ROW: int = 110
const NPCS: Array[Dictionary] = [
	{
		"name": "Merchant",
		"pos": Vector2(168, 136),
		"display": "Ottoline Ballast",
		"row": NPC_ROW + 0,
		"prompt": "Trade",
	},
	{
		"name": "Harbormaster",
		"pos": Vector2(72, 190),
		"display": "Harbormaster Plimm",
		"row": NPC_ROW + 1,
		"lines":
		[
			"Hangwater. Look up. That's the harbor. It used to be down here with the rest of us.",
			"Ships come in from the side now. Down the wall of water, slowly, and please aim."
		],
	},
	{
		"name": "Smith",
		"pos": Vector2(424, 152),
		"display": "Dorrit Rivet",
		"row": NPC_ROW + 2,
		"flip": true,
		"lines":
		[
			"Everything down here rusts. Except tideiron. Tideiron sank already. It's done worrying.",
			"Hammer's got to be slow, or the sparks go up and don't come back."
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
		"display": "Hob Fender",
		"row": NPC_ROW + 3,
		"lines":
		[
			"Sailcloth, seahorse, gulpjaw. If it had a front and a back I can make trousers of it.",
			"Never cut a gulpjaw from the front. Obvious, you'd think. You'd be surprised."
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
		"display": "Doctor Limpet",
		"row": NPC_ROW + 4,
		"lines":
		[
			"Ears popping? Good. If they stop popping, come and see me. Quickly.",
			"Kelp for the lungs, lily for the nerves. The nerves need more lily, lately."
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
	# Branchwick, on the Coral Steps.
	{
		"name": "Gardener",
		"pos": Vector2(1120, -120),
		"display": "Gardener Merrow",
		"row": NPC_ROW + 5,
		"lines":
		[
			"I don't build houses. I ask the coral nicely, and in eleven years there's a pantry.",
			"When the tide turns, up there, the Organ plays. We all stop. You should, too."
		],
	},
	# Openshell, on the Pearlfields.
	{
		"name": "Diver",
		"pos": Vector2(1928, -456),
		"display": "Diver Annick",
		"row": NPC_ROW + 6,
		"lines":
		[
			"I was the best diver on this coast. Then the sea left. Now I walk. I'm the best walker.",
			"The big one, Old Mother, she opened once. She looked up, and she closed again."
		],
	},
	# Keelover, in Wreckwall.
	{
		"name": "Captain",
		"pos": Vector2(776, 1352),
		"display": "Captain Wick",
		"row": NPC_ROW + 7,
		"lines":
		[
			"Captain of the Unsinkable, at your service. She never sank! The sea left first. It counts.",
			"A captain stays with his ship. She's over there. I'm staying with her from here."
		],
	},
	# Plumb, in the Long Trench.
	{
		"name": "Sounder",
		"pos": Vector2(2344, 888),
		"display": "Sounder Eluned",
		"row": NPC_ROW + 8,
		"lines":
		[
			"There's a rope. It comes from up there. Every year, somebody lets down a bit more of it.",
			"Shh. Under the ooze. It's not a heartbeat. I thought so too, but it's far too patient."
		],
	},
]
