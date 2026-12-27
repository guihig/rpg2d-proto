extends "res://tools/content/land_content.gd"
## The Duskmere (levels 22-32) for tools/build_content.gd: thirteen enemies with their
## shots and loot, the herbs that grow without a sun and what is brewed from them, moth
## silk, stag hide and the glass the sun left, Lampwick's shop, forge, cauldron and
## workbench, and the quests. The land itself is in dusk_layout.gd, roles and spells in
## enemy_roles.gd (which also sets the final HP and XP); the tables' formats are in
## land_content.gd. Its metals are the Undertide's: tideiron and nadir.
##
## Balance: the Lanternless Shore starts beside Wreckwall (22-25, tier 3 drops until 24);
## from the Mothwood on everything drops tier 4, and the Quiet expects a full set of it.
##   Wickwalker 22       a candle that walks; a long snuffer, swung low
##   Saltghast 23        what the sea left of a sailor; salt in fans
##   Dimmer 24           puts out lights, and mends the others
##   Pale Stag 25        white, fast, and it does not stop for you
##   Dustmoth 26         a moth as big as a dog; dust, three at a time
##   Cocoon Widow 27     threads underfoot; the cast to break in the Mothwood
##   Shardling 28        a crab of glass; hard, short charge
##   Prism Eye 29        splits the light it gets into seven
##   Glassblower 30      blows the sun's glass into rings
##   Sunfall Golem 30    the elite: a piece of the sun that got up
##   Hush 30             you will not hear it coming; that is the point
##   Unbell 31           a bell that rings without sound; rings of it anyway
##   Mute Choir 32       sings nothing, very loudly

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"ghast_salt":
	{
		"count": 5,
		"spread_degrees": 50.0,
		"speed": 132.0,
		"damage": 15,
		"waves": 2,
		"wave_delay": 0.24,
		"windup": 0.45
	},
	"dimmer_gutter":
	{
		"count": 10,
		"spread_degrees": 360.0,
		"speed": 78.0,
		"damage": 16,
		"waves": 4,
		"wave_delay": 0.36,
		"rotation_per_wave_degrees": 18.0
	},
	"dimmer_snuff": {"count": 3, "spread_degrees": 26.0, "speed": 126.0, "damage": 15},
	"moth_dust":
	{
		"count": 3,
		"spread_degrees": 24.0,
		"speed": 140.0,
		"damage": 17,
		"waves": 3,
		"wave_delay": 0.18,
		"windup": 0.4
	},
	"widow_spinning":
	{
		"count": 4,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 18,
		"waves": 9,
		"wave_delay": 0.14,
		"rotation_per_wave_degrees": 21.0
	},
	"widow_thread":
	{
		"count": 2,
		"spread_degrees": 12.0,
		"speed": 134.0,
		"damage": 17,
		"waves": 3,
		"wave_delay": 0.18
	},
	"prism_split":
	{
		"count": 7,
		"spread_degrees": 84.0,
		"speed": 126.0,
		"damage": 20,
		"waves": 2,
		"wave_delay": 0.32,
		"windup": 0.5
	},
	"blower_rings":
	{
		"count": 14,
		"spread_degrees": 360.0,
		"speed": 82.0,
		"damage": 21,
		"waves": 4,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 13.0
	},
	"blower_bead":
	{
		"count": 3,
		"spread_degrees": 22.0,
		"speed": 140.0,
		"damage": 20,
		"waves": 2,
		"wave_delay": 0.22
	},
	"unbell_toll":
	{"count": 10, "spread_degrees": 360.0, "speed": 96.0, "damage": 21, "windup": 0.55},
	"choir_silence":
	{
		"count": 18,
		"spread_degrees": 360.0,
		"speed": 80.0,
		"damage": 23,
		"waves": 4,
		"wave_delay": 0.44,
		"rotation_per_wave_degrees": 10.0
	},
	"choir_breath":
	{
		"count": 3,
		"spread_degrees": 24.0,
		"speed": 140.0,
		"damage": 22,
		"waves": 2,
		"wave_delay": 0.22
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"wickwalker":
	[
		"Wickwalker",
		22,
		54,
		{&"attack": 31, &"defense": 15, &"move_speed": 56.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 245.0,
			"attack_range": 86.0,
			"attack_cooldown": 1.5
		},
		[20, 38, 0.5],
		[12, 3, {&"kingsilver_ore": 1, &"lampwort": 1}]
	],
	&"saltghast":
	[
		"Saltghast",
		23,
		56,
		{&"attack": 15, &"defense": 9, &"move_speed": 50.0},
		{
			"aggro_range": 160.0,
			"leash_range": 270.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 100.0
		},
		[20, 38, 0.5],
		[12, 3, {&"lampwort": 1, &"spirit_shard": 1}]
	],
	&"dimmer":
	[
		"Dimmer",
		24,
		64,
		{&"attack": 15, &"defense": 11, &"move_speed": 40.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[24, 44, 0.6],
		[11, 3, {&"lampwort": 2, &"spirit_shard": 2}]
	],
	&"pale_stag":
	[
		"Pale Stag",
		25,
		66,
		{&"attack": 39, &"defense": 15, &"move_speed": 76.0},
		{
			"steady": true,
			"aggro_range": 130.0,
			"leash_range": 270.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.6
		},
		[22, 42, 0.45],
		[12, 3, {&"moth_orchid": 1}]
	],
	&"dustmoth":
	[
		"Dustmoth",
		26,
		68,
		{&"attack": 17, &"defense": 9, &"move_speed": 58.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[23, 44, 0.45],
		[12, 3, {&"moth_silk": 1}]
	],
	&"cocoon_widow":
	[
		"Cocoon Widow",
		27,
		76,
		{&"attack": 18, &"defense": 12, &"move_speed": 42.0},
		{
			"aggro_range": 160.0,
			"leash_range": 265.0,
			"attack_range": 148.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 102.0
		},
		[27, 50, 0.6],
		[11, 3, {&"moth_silk": 2, &"moth_orchid": 1}]
	],
	&"shardling":
	[
		"Shardling",
		28,
		76,
		{&"attack": 45, &"defense": 20, &"move_speed": 52.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 240.0,
			"attack_range": 86.0,
			"attack_cooldown": 1.6
		},
		[26, 48, 0.5],
		[12, 3, {&"sunglass_shard": 1, &"tideiron_ore": 1}]
	],
	&"prism_eye":
	[
		"Prism Eye",
		29,
		78,
		{&"attack": 20, &"defense": 10, &"move_speed": 44.0},
		{
			"aggro_range": 170.0,
			"leash_range": 280.0,
			"attack_range": 150.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 104.0
		},
		[26, 48, 0.5],
		[12, 3, {&"sunglass_shard": 1, &"sunsplinter": 1}]
	],
	&"glassblower":
	[
		"Glassblower",
		30,
		90,
		{&"attack": 21, &"defense": 14, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 152.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[32, 58, 0.6],
		[10, 3, {&"sunsplinter": 2, &"spirit_shard": 2}]
	],
	&"sunfall_golem":
	[
		"Sunfall Golem",
		30,
		180,
		{&"attack": 62, &"defense": 32, &"move_speed": 44.0},
		{
			"steady": true,
			"aggro_range": 120.0,
			"leash_range": 245.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.6
		},
		[80, 140, 0.85],
		[5, 6, {&"sunglass_shard": 3, &"nadir_ore": 2, &"sunstone": 1}],
		true
	],
	&"hush":
	[
		"Hush",
		30,
		84,
		{&"attack": 48, &"defense": 17, &"move_speed": 80.0},
		{
			"steady": true,
			"aggro_range": 105.0,
			"leash_range": 265.0,
			"attack_range": 100.0,
			"attack_cooldown": 1.5
		},
		[28, 52, 0.45],
		[12, 3, {&"mutecap": 1}]
	],
	&"unbell":
	[
		"Unbell",
		31,
		86,
		{&"attack": 21, &"defense": 12, &"move_speed": 44.0},
		{
			"aggro_range": 165.0,
			"leash_range": 275.0,
			"attack_range": 140.0,
			"attack_cooldown": 1.8,
			"preferred_distance": 92.0
		},
		[30, 54, 0.5],
		[12, 3, {&"mutecap": 1, &"nadir_ore": 1}]
	],
	&"mute_choir":
	[
		"Mute Choir",
		32,
		98,
		{&"attack": 22, &"defense": 15, &"move_speed": 40.0},
		{
			"aggro_range": 165.0,
			"leash_range": 270.0,
			"attack_range": 154.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 106.0
		},
		[36, 64, 0.6],
		[10, 3, {&"mutecap": 2, &"spirit_shard": 2, &"nadir_ore": 1}]
	],
}
const MATERIALS: Array[Array] = [
	[
		&"lampwort",
		"Lampwort",
		Vector2i(4, 401),
		1,
		62,
		"It learned to glow when the sun stopped. Nobody taught it to stop."
	],
	[
		&"moth_orchid",
		"Moth Orchid",
		Vector2i(5, 401),
		2,
		76,
		"Fold it shut and it flies away. Leave it open and so do the moths."
	],
	[
		&"sunsplinter",
		"Sunsplinter",
		Vector2i(6, 401),
		2,
		90,
		"A weed that grew round a splinter of the sun, and kept it."
	],
	[&"mutecap", "Mutecap", Vector2i(7, 401), 2, 104, "Squeeze it. Nothing. Squeeze it harder."],
	[
		&"pale_stag_hide",
		"Pale Stag Hide",
		Vector2i(10, 401),
		2,
		110,
		"White as a sheet, and about as easy to keep clean."
	],
	[
		&"moth_silk",
		"Moth Silk",
		Vector2i(11, 401),
		2,
		96,
		"Spun for a cocoon that was never left. Soft, and a little hopeful."
	],
	[
		&"sunglass_shard",
		"Sunglass Shard",
		Vector2i(12, 401),
		2,
		120,
		"A piece of the sun, cold at the edges, warm where you hold it."
	],
	[
		&"sunstone",
		"Sunstone",
		Vector2i(13, 401),
		3,
		300,
		"The middle of a shard, where the light went when it had nowhere else."
	],
]
const POTIONS: Array[Array] = [
	[&"wickwater", "Wickwater", Vector2i(8, 401), 3, 480, 600],
	[&"bottled_morning", "Bottled Morning", Vector2i(9, 401), 3, 580, 720],
]
## What enemies from level 28 on drop: potion -> weight.
const DROPPED: Dictionary[StringName, int] = {
	&"pearl_cordial": 4, &"deepwater_elixir": 4, &"wickwater": 2
}
## One herb per region.
const NODES: Array[Array] = [
	[&"lampwort", "Lampwort", "Pick", &"lampwort", 22, 330, Vector2i(0, 401), 120.0],
	[&"moth_orchid", "Moth Orchids", "Pick", &"moth_orchid", 25, 400, Vector2i(1, 401), 120.0],
	[&"sunsplinter", "Sunsplinter", "Pull", &"sunsplinter", 28, 470, Vector2i(2, 401), 120.0],
	[&"mutecap", "Mutecaps", "Pick", &"mutecap", 30, 540, Vector2i(3, 401), 120.0],
]
const BREWS: Array[Array] = [
	[&"pearl_cordial", 20, 130, 440, {&"lampwort": 3, &"moth_orchid": 1}, 2],
	[&"deepwater_elixir", 26, 200, 680, {&"lampwort": 3, &"sunsplinter": 1}, 2],
	[&"wickwater", 25, 260, 820, {&"moth_orchid": 3, &"lampwort": 2}, 2],
	[&"bottled_morning", 30, 360, 1020, {&"sunsplinter": 3, &"mutecap": 2}, 2],
]
const BENCH: Array[Array] = [
	[&"tent_kit", 2, 15, 60, {&"pale_stag_hide": 1, &"moth_silk": 2, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"pale_stag_hide": 2, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"pale_stag_hide": 1, &"moth_silk": 2}],
	[&"delvers_pack", 4, 60, 120, {&"pale_stag_hide": 2, &"moth_silk": 4}],
]
## What Brannoc makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [&"iron_bar", &"steel_bar", &"barbed_arrow", &"ember_arrow"]
const TIDE_FORGE: Array[StringName] = [
	&"tideiron_bar", &"nadir_bar", &"nadir_pickaxe", &"nadir_knife", &"nadir_rod"
]
const STOCK: Array[StringName] = [
	&"stormroot_tonic",
	&"pearl_cordial",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"coal",
	&"spider_silk",
	&"delvers_pack",
]
const EMBER: String = "Harbormaster Ember"
const BRANNOC: String = "Brannoc Soot"
const MABLI: String = "Mabli Shears"
const DIM: String = "Apothecary Dim"
const ROOK: String = "Lamplighter Rook"
const ODA: String = "Spinner Oda"
const FENN: String = "Glazier Fenn"
const NAIN: String = "Whisperer Nain"
const QUESTS: Dictionary[StringName, Array] = {
	&"ember_1_wicks":
	[
		"Lights Out",
		EMBER,
		[],
		[[KILL, &"wickwalker", 8, "Wickwalkers snuffed"]],
		[
			"Welcome to Lampwick. Mind the step. Mind all the steps. It's dark.",
			"The candles out on the shore have started walking. Walking! With the flame still on.",
			"They knock the lamps over. Eight of them, east of town. Pinch them out."
		],
		["Eight wickwalkers on the shore, east of town. They swing low: step back, not sideways."],
		["Eight. And not a single lamp knocked over on the way back? You're a natural."],
		600,
		2300,
		RARE,
		3,
		[]
	],
	&"ember_2_wickford":
	[
		"The Lamplighters' Road",
		EMBER,
		[&"ember_1_wicks"],
		[[EXPLORE, &"wickford", 1, "Reach Wickford"]],
		[
			"Every evening, which is every evening, Rook walks the flame out to Wickford.",
			"Last night the lamps on that road went out one after the other. Like a row of teeth.",
			"Go along the road. If Rook's all right, tell him I said he's late."
		],
		["Along the Harbor Road, east and south, to Wickford."],
		["Rook's fine? Good. Did you tell him he's late? Good. He is."],
		520,
		1900,
		NO_GEAR,
		3,
		[&"pearl_cordial"]
	],
	&"brannoc_1_nadir":
	[
		"Heavy Enough",
		BRANNOC,
		[],
		[[COLLECT, &"nadir_ore", 6, "Nadir ore"]],
		[
			"Iron's the same in the dark. You know what isn't? The things you hit with it.",
			"I want something with weight. Nadir. It turns up in the Shatterfields and the Quiet,",
			"where the sun went in deep. Six chunks. Mining 25."
		],
		["Six nadir ore, from the veins of the Shatterfields and the Quiet."],
		["Feel that. It's heavier than it looks. That's how I like my customers, too."],
		1300,
		3800,
		RARE,
		4,
		[&"nadir_bar", &"nadir_bar"]
	],
	&"mabli_1_stag":
	[
		"White as a Sheet",
		MABLI,
		[],
		[[COLLECT, &"pale_stag_hide", 5, "Pale stag hides"]],
		[
			"The stags in the Mothwood went white when the sun went. Then they went fast.",
			"Their hides are the best thing I've had on this bench. Five of them.",
			"Skinning 25. And don't let them see you coming. They don't stop for anyone."
		],
		["Five pale stag hides, from the Mothwood. Skinning 25."],
		["Beautiful. Not a mark on them. I'll make you something you won't want to sit in."],
		900,
		2800,
		RARE,
		4,
		[]
	],
	&"dim_1_lampwort":
	[
		"Eyes Front",
		DIM,
		[],
		[[COLLECT, &"lampwort", 5, "Lampwort"]],
		[
			"Everyone squints. All day. All night. Same thing. Then the headaches.",
			"Lampwort tea helps. It grows by the roads on the shore. It glows. You can't miss it.",
			"Five. Herbalism 22. ...You're squinting at me. That's two cups for you."
		],
		["Five lampwort, by the roads of the Lanternless Shore."],
		["Lovely. Sit down, I'll put the pot on. Mind, the pot's the glowing one."],
		560,
		2000,
		NO_GEAR,
		3,
		[&"pearl_cordial", &"pearl_cordial"]
	],
	&"dim_2_orchids":
	[
		"Something to Sleep By",
		DIM,
		[&"dim_1_lampwort"],
		[
			[COLLECT, &"moth_orchid", 5, "Moth orchids"],
			[CRAFT, &"wickwater", 2, "Wickwater brewed"]
		],
		[
			"Nobody sleeps. How would you know when to? I give them wickwater. One sip, then bed.",
			"Five moth orchids, from the Mothwood. Herbalism 25.",
			"Then brew me two bottles in the cauldron. Don't sip it. I mean it."
		],
		["Five moth orchids, then two bottles of Wickwater in the cauldron."],
		["Two bottles. Did you sip it? You did. Go home. Go to bed."],
		900,
		3000,
		NO_GEAR,
		4,
		[&"wickwater", &"wickwater"]
	],
	&"dim_3_sunsplinter":
	[
		"A Splinter of It",
		DIM,
		[&"dim_2_orchids"],
		[[COLLECT, &"sunsplinter", 5, "Sunsplinter"]],
		[
			"I've an old patient. She remembers the sun. She says it was warm. I believe her.",
			"Sunsplinter still is. A weed that grew round a bit of the glass.",
			"Five, from the Shatterfields. Herbalism 28. For her. She'd like to hold one."
		],
		["Five sunsplinter, among the glass of the Shatterfields."],
		["Warm. She's right. ...Huh. So that's what that was."],
		1150,
		3700,
		NO_GEAR,
		4,
		[&"wickwater", &"wickwater"]
	],
	&"dim_4_mutecaps":
	[
		"Your Own Heartbeat",
		DIM,
		[&"dim_3_sunsplinter"],
		[[COLLECT, &"mutecap", 5, "Mutecaps"]],
		[
			"In the Quiet you can't hear yourself. People come back and they've forgotten their voice.",
			"Mutecaps grow there. Brewed right, they give it back. Brewed wrong, they don't. I'll try.",
			"Five. Herbalism 30. Talk to yourself on the way. Keep in practice."
		],
		["Five mutecaps, from the grey moor of the Quiet."],
		["Say something. ...There. I heard that. Did you?"],
		1400,
		4600,
		NO_GEAR,
		4,
		[&"bottled_morning", &"bottled_morning"]
	],
	&"rook_1_lamps":
	[
		"Who Puts Them Out",
		ROOK,
		[&"ember_2_wickford"],
		[[KILL, &"saltghast", 6, "Saltghasts laid down"], [KILL, &"dimmer", 4, "Dimmers stopped"]],
		[
			"I light them, they go out. Not the wind. There is no wind. It's the dimmers.",
			"They come up with the saltghasts, from the sea, and the dimmers put the lights out.",
			"Stop a dimmer before it finishes. When it puts a light out, the ghasts get bold."
		],
		["Six saltghasts and four dimmers, on the shore. Interrupt the dimmers' casts."],
		["The road's lit. All of it. I'd forgotten what it looked like. It looks long."],
		950,
		3100,
		RARE,
		3,
		[]
	],
	&"rook_2_cold_light":
	[
		"The Cold Light",
		ROOK,
		[&"rook_1_lamps"],
		[[EXPLORE, &"cold_light", 1, "Visit the Cold Light"]],
		[
			"There's a lighthouse on the south shore. Old Gwil keeps it. Keeps it dark, I mean.",
			"He climbs up every evening and trims the wick. Nothing to light it with.",
			"Take him this. It's a bit of the Kept Flame. Don't let it go out on the way."
		],
		["South along the shore, to the Cold Light."],
		["He lit it? He... It's lit. You can see it from here. Look. You can see it from here."],
		800,
		2700,
		NO_GEAR,
		4,
		[&"wickwater"]
	],
	&"oda_1_moths":
	[
		"Round and Round",
		ODA,
		[],
		[[KILL, &"dustmoth", 8, "Dustmoths"]],
		[
			"The moths remember the sun. So they go round the lamps, round and round. Then us.",
			"They've grown. As big as dogs, some. And the dust stings.",
			"Eight of them. They come at you in threes. Step between."
		],
		["Eight dustmoths in the Mothwood. They spit dust in threes."],
		["Eight. I'll spin you something from their wings. It won't fly. Probably."],
		1100,
		3500,
		RARE,
		4,
		[]
	],
	&"oda_2_widows":
	[
		"The Waiting Ones",
		ODA,
		[&"oda_1_moths"],
		[
			[KILL, &"cocoon_widow", 5, "Cocoon widows"],
			[EXPLORE, &"pale_mother", 1, "Find the Pale Mother"]
		],
		[
			"Some things in the cocoons are waiting for morning. The widows spin them in. To keep.",
			"I don't want to know what for. Five of them, and they mend each other. Stop that.",
			"Then go to the Pale Mother, the big tree. See if anything in her is waking up."
		],
		["Five cocoon widows, then the Pale Mother in the west of the wood."],
		["Nothing woke? Good. Good. ...You're sure? Nothing moved at all?"],
		1300,
		4100,
		EPIC,
		4,
		[&"wickwater"]
	],
	&"fenn_1_shards":
	[
		"Sweeping Up",
		FENN,
		[],
		[[KILL, &"shardling", 8, "Shardlings broken"]],
		[
			"When the sun fell it broke. When glass breaks, you sweep it up. We didn't. Now look.",
			"The bits have got legs. Little crabs of it. They'll cut through your boots.",
			"Eight. Hit them hard. Glass doesn't like that."
		],
		["Eight shardlings in the Shatterfields. Hard shells, short charges."],
		["You've cut yourself. Everyone does. Wear it like a badge. A small badge."],
		1300,
		4200,
		RARE,
		4,
		[]
	],
	&"fenn_2_sunfall":
	[
		"Where the Sun Fell",
		FENN,
		[&"fenn_1_shards"],
		[
			[EXPLORE, &"sun_crater", 1, "Reach Where the Sun Fell"],
			[KILL, &"prism_eye", 6, "Prism eyes closed"],
			[KILL, &"sunfall_golem", 3, "Sunfall golems put down"]
		],
		[
			"I was a boy. It rang like a bell. Then there was a hole, east of here, still warm.",
			"Something's getting up out of it. Big pieces. And eyes in the glass that watch.",
			"Go and look. Close the eyes. If the big ones are walking, put them back down."
		],
		["East to Where the Sun Fell. Six prism eyes and three sunfall golems."],
		[
			"Getting up. The sun's getting up. In pieces. ...Is that good? I can't tell if that's good."
		],
		1500,
		4800,
		EPIC,
		4,
		[&"bottled_morning"]
	],
	&"nain_1_hush":
	[
		"(Written on a Slate)",
		NAIN,
		[],
		[[KILL, &"hush", 8, "Hushes"]],
		[
			"(She writes:) Don't talk. Out there they come to the noise.",
			"(She writes:) The hushes. Grey. Fast. You won't hear them. You'll see them, once.",
			"(She writes:) Eight. Then come back. Walk softly."
		],
		["Eight hushes on the moor of the Quiet. They come fast and they come silent."],
		["(She writes:) Thank you. (Then, very quietly, she says it.)"],
		1450,
		4700,
		RARE,
		4,
		[]
	],
	&"nain_2_bell":
	[
		"The Unrung Bell",
		NAIN,
		[&"nain_1_hush"],
		[
			[EXPLORE, &"unrung_bell", 1, "Reach the Unrung Bell"],
			[KILL, &"unbell", 5, "Unbells broken"],
			[KILL, &"mute_choir", 5, "Mute choirs stopped"]
		],
		[
			"(She writes:) There's a bell in the east. Nobody has ever rung it. Sound ends there.",
			"(She writes:) The choir sings to it. Nothing comes out. But the nothing hurts.",
			"(She writes:) Stop them mid-song. Break the little bells. Then look at the big one."
		],
		["East to the Unrung Bell. Five unbells, five mute choirs: stop every song."],
		[
			"(She writes:) The tongue was tied up? With rope? From the inside.",
			"(She writes:) Then someone wanted it quiet. And the Last Lantern is just north of it."
		],
		1700,
		5400,
		EPIC,
		4,
		[&"bottled_morning"]
	],
}


func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)
	var table: LootTable = LootTable.new()
	for id: StringName in DROPPED:
		table.entries.append(_builder.call(&"_entry", id, DROPPED[id]))
	save(table, "res://data/loot_tables/potions_dusk.tres")


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"dusk_merchant"
	shop.display_name = "Tallow and Wick"
	shop.greeting = "Come in, close the door. The light gets out otherwise."
	for id: StringName in STOCK:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/dusk_merchant.tres")


## Gathering nodes, Brannoc's forge, the apothecary's cauldron and Mabli's workbench.
## Needs the forges of Haven and Hangwater.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"dusk_cauldron", "Apothecary Dim's Cauldron", &"alchemy")
	pot.greeting = "Stir it by the light of itself. There isn't any other."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "dusk_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/dusk_cauldron.tres")

	var forge: RecipeBook = _book(&"dusk_forge", "Brannoc's Forge", &"smithing")
	forge.greeting = "Hit it where it rings. You'll hear where."
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("tide_forge", TIDE_FORGE))
	save(forge, "res://data/crafting/dusk_forge.tres")

	var bench: RecipeBook = _book(&"dusk_workbench", "Mabli's Workbench", &"leatherworking")
	bench.greeting = "White leather. Don't touch it with those hands."
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "dusk_", &"leatherworking", def))
	save(bench, "res://data/crafting/dusk_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
