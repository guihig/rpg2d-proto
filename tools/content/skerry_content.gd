extends "res://tools/content/land_content.gd"
## The Skerrows (levels 1-12) for tools/build_content.gd: ten enemies with their shots
## and loot, the islands' herbs and what is brewed from them, Driftholm's shop, forge and
## cauldron, and the quests. The gear is in skerry_items.gd, the land itself in
## skerry_layout.gd, roles and spells in enemy_roles.gd (which also sets the final HP and
## XP); the tables' formats are in land_content.gd.
##
## Balance: the same levels as the Hearthlands and the first of the Amberlands, so the
## same strength; what differs is how they fight.
##   Wrackling 1       a hopping heap of weed; short, slow hops
##   Thieving Gull 2   quick dives, soft, off again
##   Burrhorn 3        a long, straight charge: step aside and hit it while it turns
##   Skerry Netter 5   keeps away and throws wide nets
##   Kelpwife 5        mends its friends and roots you in kelp: break it first
##   Cliffjack 7       throws its hook, then jumps after it
##   Tollshade 8       rings of slow, dense echoes
##   Galehound 10      the fastest leap in the islands, in packs
##   Squall Singer 11  calls the storm down on you, howls and sleet between
##   Cairnwalker 11    the elite: a walking grave, slow and heavy

const SkerryItems = preload("res://tools/content/skerry_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const UNCOMMON: int = ItemData.Rarity.UNCOMMON
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"netter_net": {"count": 2, "spread_degrees": 24.0, "speed": 96.0, "damage": 4, "windup": 0.5},
	"kelpwife_brack":
	{
		"count": 2,
		"spread_degrees": 18.0,
		"speed": 88.0,
		"damage": 3,
		"waves": 2,
		"wave_delay": 0.22
	},
	"jack_hook": {"speed": 150.0, "damage": 6, "windup": 0.45, "lifetime": 1.2},
	"toll_ring":
	{
		"count": 10,
		"spread_degrees": 360.0,
		"speed": 58.0,
		"damage": 5,
		"waves": 3,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 18.0,
	},
	"toll_echo": {"count": 1, "speed": 95.0, "damage": 5, "waves": 3, "wave_delay": 0.18},
	"squall_howl":
	{
		"count": 3,
		"spread_degrees": 360.0,
		"speed": 76.0,
		"damage": 7,
		"waves": 8,
		"wave_delay": 0.13,
		"rotation_per_wave_degrees": -22.0,
	},
	"squall_sleet":
	{
		"count": 4,
		"spread_degrees": 34.0,
		"speed": 115.0,
		"damage": 6,
		"waves": 2,
		"wave_delay": 0.2
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"wrackling":
	[
		"Wrackling",
		1,
		2,
		{&"attack": 1, &"move_speed": 36.0},
		{"aggro_range": 90.0, "leash_range": 190.0, "attack_range": 42.0, "attack_cooldown": 1.7},
		[1, 2, 0.3],
		[24, 1, {}],
	],
	&"gull":
	[
		"Thieving Gull",
		2,
		3,
		{&"attack": 1, &"move_speed": 66.0},
		{"aggro_range": 110.0, "leash_range": 210.0, "attack_range": 62.0, "attack_cooldown": 1.7},
		[2, 5, 0.5],
		[22, 1, {}],
	],
	&"burrhorn":
	[
		"Burrhorn",
		3,
		5,
		{&"attack": 2, &"defense": 1, &"move_speed": 46.0},
		{
			"steady": true,
			"aggro_range": 105.0,
			"leash_range": 220.0,
			"attack_range": 88.0,
			"attack_cooldown": 1.8
		},
		[1, 4, 0.3],
		[20, 1, {&"spider_silk": 2}],
	],
	&"netter":
	[
		"Skerry Netter",
		5,
		10,
		{&"attack": 1, &"defense": 1, &"move_speed": 40.0},
		{
			"aggro_range": 140.0,
			"leash_range": 240.0,
			"attack_range": 130.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 90.0
		},
		[3, 7, 0.45],
		[16, 2, {&"spider_silk": 4, &"iron_ore": 1}],
	],
	&"kelpwife":
	[
		"Kelpwife",
		5,
		11,
		{&"attack": 1, &"defense": 1, &"move_speed": 32.0},
		{
			"aggro_range": 140.0,
			"leash_range": 235.0,
			"attack_range": 130.0,
			"attack_cooldown": 1.8,
			"preferred_distance": 90.0
		},
		[3, 7, 0.45],
		[15, 2, {&"moorcotton": 2, &"shade_essence": 2}],
	],
	&"cliffjack":
	[
		"Cliffjack",
		7,
		16,
		{&"attack": 3, &"defense": 3, &"move_speed": 62.0},
		{
			"aggro_range": 135.0,
			"leash_range": 250.0,
			"attack_range": 60.0,
			"attack_cooldown": 1.3,
			"shoot_range": 130.0,
			"shoot_cooldown": 2.6
		},
		[5, 10, 0.5],
		[15, 2, {&"iron_ore": 2, &"coal": 1}],
	],
	&"tollshade":
	[
		"Tollshade",
		8,
		18,
		{&"attack": 1, &"defense": 2, &"move_speed": 34.0},
		{
			"aggro_range": 145.0,
			"leash_range": 245.0,
			"attack_range": 135.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 95.0
		},
		[5, 11, 0.5],
		[14, 2, {&"shade_essence": 3, &"spirit_shard": 2}],
	],
	&"galehound":
	[
		"Galehound",
		10,
		20,
		{&"attack": 10, &"defense": 3, &"move_speed": 78.0},
		{
			"steady": true,
			"aggro_range": 145.0,
			"leash_range": 270.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.5
		},
		[4, 9, 0.3],
		[16, 2, {}],
	],
	&"squall":
	[
		"Squall Singer",
		11,
		26,
		{&"attack": 4, &"defense": 4, &"move_speed": 38.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 142.0,
			"attack_cooldown": 1.4,
			"preferred_distance": 100.0
		},
		[8, 16, 0.55],
		[12, 2, {&"spirit_shard": 2, &"stormkelp": 1}],
	],
	&"cairn":
	[
		"Cairnwalker",
		11,
		46,
		{&"attack": 16, &"defense": 11, &"move_speed": 32.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 225.0,
			"attack_range": 74.0,
			"attack_cooldown": 1.8
		},
		[18, 34, 0.85],
		[5, 5, {&"obsidian": 3, &"garnet": 1}],
		true,
	],
}

const MATERIALS: Array[Array] = [
	[
		&"seathrift",
		"Sea Thrift",
		Vector2i(4, 138),
		0,
		2,
		"Pink and stubborn. Old Sunniva brews it into potions."
	],
	[&"moorcotton", "Moor Cotton", Vector2i(5, 138), 0, 5, "Grows where the ground would eat you."],
	[&"bellheather", "Bell Heather", Vector2i(6, 138), 1, 9, "It nods when the bells ring."],
	[&"stormkelp", "Stormkelp", Vector2i(7, 138), 1, 15, "Still trying to pull you in."],
	[&"burrhorn_fleece", "Burrhorn Fleece", Vector2i(10, 138), 0, 6, "Half wool, half burrs."],
	[&"galehound_pelt", "Galehound Pelt", Vector2i(11, 138), 1, 20, "It leans into the wind."],
]
const POTIONS: Array[Array] = [
	[&"heather_mead", "Heather Mead", Vector2i(8, 138), 2, 42, 70],
	[&"stormkelp_broth", "Stormkelp Broth", Vector2i(9, 138), 3, 72, 105],
]
## One herb per island, an island's worth of Herbalism apart.
const NODES: Array[Array] = [
	[&"seathrift", "Sea Thrift", "Pick", &"seathrift", 1, 12, Vector2i(0, 138), 120.0],
	[&"moorcotton", "Moor Cotton", "Pick", &"moorcotton", 3, 25, Vector2i(1, 138), 120.0],
	[&"bellheather", "Bell Heather", "Pick", &"bellheather", 6, 45, Vector2i(2, 138), 120.0],
	[&"stormkelp", "Stormkelp", "Cut", &"stormkelp", 9, 72, Vector2i(3, 138), 120.0],
]
const BREWS: Array[Array] = [
	[&"health_potion", 1, 2, 25, {&"seathrift": 3}, 2],
	[&"greater_potion", 3, 5, 40, {&"moorcotton": 2, &"seathrift": 2}, 2],
	[&"superior_potion", 5, 10, 60, {&"moorcotton": 3, &"bellheather": 1}, 2],
	[&"heather_mead", 6, 16, 80, {&"bellheather": 3}, 2],
	[&"stormkelp_broth", 8, 28, 115, {&"stormkelp": 3, &"bellheather": 1}, 2],
]
## Knives for Dagny's forge, and what Inga's workbench makes (leather_content.gd says which
## beast leaves which hide).
const KNIVES: Array[Array] = [
	[&"iron_knife", 1, 10, 40, {&"iron_bar": 2, &"burrhorn_fleece": 1}],
	[&"steel_knife", 4, 40, 100, {&"steel_bar": 2, &"burrhorn_fleece": 3}],
	[&"obsidian_knife", 7, 130, 200, {&"obsidian_bar": 2, &"galehound_pelt": 2, &"garnet": 1}],
]
const BENCH: Array[Array] = [
	[&"linen_pouch", 1, 5, 35, {&"burrhorn_fleece": 3}],
	[&"travelers_satchel", 2, 20, 60, {&"burrhorn_fleece": 5, &"moorcotton": 3}],
	[&"tent_kit", 2, 15, 60, {&"burrhorn_fleece": 3, &"moorcotton": 3, &"firewood": 2}],
	[
		&"camp_kit",
		5,
		80,
		160,
		{&"tent_kit": 1, &"burrhorn_fleece": 10, &"moorcotton": 5, &"coal": 3}
	],
	[&"hide_quiver", 3, 40, 90, {&"burrhorn_fleece": 6, &"moorcotton": 3}],
	[&"saltwool_hood", 3, 25, 70, {&"burrhorn_fleece": 4, &"moorcotton": 1}],
	[&"saltwool_shawl", 3, 25, 70, {&"burrhorn_fleece": 4, &"moorcotton": 1}],
	[&"saltwool_robe", 4, 35, 95, {&"burrhorn_fleece": 6, &"moorcotton": 3}],
	[&"saltwool_leggings", 4, 30, 80, {&"burrhorn_fleece": 5, &"moorcotton": 2}],
	[&"saltwool_socks", 3, 20, 60, {&"burrhorn_fleece": 3, &"moorcotton": 1}],
	[&"delvers_pack", 4, 60, 120, {&"burrhorn_fleece": 8, &"moorcotton": 6}],
	[&"fogbank_cloak", 7, 150, 190, {&"galehound_pelt": 5, &"stormkelp": 3}],
]
## What Dagny makes the way Tovin does in Haven, so a hero who starts here misses nothing
## of the first steps.
const COMMON_FORGE: Array[StringName] = [
	&"iron_bar",
	&"steel_bar",
	&"obsidian_bar",
	&"iron_pickaxe",
	&"steel_pickaxe",
	&"obsidian_pickaxe",
	&"ringed_rod",
	&"steel_rod",
	&"obsidian_rod",
	&"plain_arrow",
	&"barbed_arrow",
	&"iron_sword",
	&"round_shield",
	&"ash_spear",
	&"twin_fang",
	&"apprentice_staff",
	&"binders_rod",
	&"mossbound_totem",
]
const STOCK: Array[StringName] = [
	&"health_potion",
	&"greater_potion",
	&"superior_potion",
	&"plain_arrow",
	&"barbed_arrow",
	&"iron_ore",
	&"spider_silk",
	&"linen_pouch",
	&"short_bow",
	&"light_crossbow",
	&"oak_wand",
]
const QUESTS: Dictionary[StringName, Array] = {
	&"reeve_1_wrack":
	[
		"What the Tide Left",
		"Reeve Osk",
		[],
		[[KILL, &"wrackling", 5, "Wracklings raked up"]],
		[
			"You're up early. Or late. Either way you have hands, and I have wracklings.",
			"Heaps of weed with a temper. They hop up from the beach and sulk in the lanes.",
			"Rake up five, just outside of town. Watch for the squat before the hop.",
		],
		["Five wracklings. They're on the turf in every direction. Follow the smell."],
		["Five! The lanes will be clean until the next tide. That's nearly a day."],
		20,
		25,
		UNCOMMON,
		1,
		[],
	],
	&"reeve_2_gulls":
	[
		"Daylight Robbery",
		"Reeve Osk",
		[&"reeve_1_wrack"],
		[
			[KILL, &"gull", 6, "Gulls taught manners"],
			[EXPLORE, &"gull_head", 1, "Look in at Gull Head"],
		],
		[
			"They took my breakfast. Then my spoon. Now they want the key to the light.",
			"Teach six gulls some manners, and look in at the beacon on Gull Head, up north.",
		],
		["Gull Head is the north point of the island. Six gulls. Hold on to your hat."],
		["The light's burning and my spoon is back. That's a good day by our standards."],
		35,
		50,
		UNCOMMON,
		1,
		[],
	],
	&"reeve_3_croft":
	[
		"Word to Saltcroft",
		"Reeve Osk",
		[&"reeve_2_gulls"],
		[[EXPLORE, &"saltcroft", 1, "Walk to Saltcroft"]],
		[
			"You've outgrown the lanes. Go and see Ylva at Saltcroft, down the road east.",
			"Forty-one sheep and a problem with horns. Tell me when you've been there.",
		],
		["East out of town, along the road. You'll hear the sheep before you see them."],
		["Good. Ylva never asks for help, so I send it. Go and talk to her."],
		20,
		35,
		NO_GEAR,
		1,
		[&"greater_potion"],
	],
	&"dagny_1_iron":
	[
		"Twice as Thick",
		"Dagny Ironwake",
		[],
		[[COLLECT, &"iron_ore", 5, "Iron ore"]],
		[
			"Everything I make, the salt takes back. So I make it again. I need ore.",
			"Iron sits in the bluffs, in rusty lumps. You have a pickaxe. Five pieces.",
		],
		["Five iron ore. Hold on to the vein until it gives. Then hold on some more."],
		["Look at that. Take this, and if the salt gets it, come back."],
		35,
		40,
		UNCOMMON,
		1,
		[],
	],
	&"sunniva_1_thrift":
	[
		"Pink and Stubborn",
		"Old Sunniva",
		[],
		[[COLLECT, &"seathrift", 6, "Sea thrift"]],
		[
			"They call me old. I call me finished with bending down.",
			"Thrift grows all over the turf: a pink head on a thin neck. Six, please.",
		],
		["Six heads of sea thrift. You can't miss it. It won't let you."],
		["That's the good kind. Here, the last of what I brewed when my knees worked."],
		15,
		25,
		NO_GEAR,
		1,
		[&"greater_potion"],
	],
	&"sunniva_2_brew":
	[
		"Stir Against the Tide",
		"Old Sunniva",
		[&"sunniva_1_thrift"],
		[[CRAFT, &"health_potion", 2, "Health potions brewed"]],
		[
			"Now you. Three heads of thrift in the pot, a couple of coins for the bottles.",
			"Stir against the tide. If you don't know which way that is, the pot does.",
		],
		["Brew health potions at my cauldron, twice. Three thrift each time."],
		["Drinkable! I've buried people who'd have been glad of that."],
		30,
		40,
		NO_GEAR,
		1,
		[&"superior_potion"],
	],
	&"ylva_1_horns":
	[
		"Forty-One Sheep",
		"Shepherd Ylva",
		[],
		[[KILL, &"burrhorn", 6, "Burrhorns turned back"]],
		[
			"Forty-one last night. Thirty-eight this morning. I hate counting backwards.",
			"Burrhorns. They were rams once, before the thorns got in. They scatter the flock.",
			"Turn back six. When the head goes down, step aside. They can't steer.",
		],
		["Six burrhorns, on the high turf around the croft. Let them charge past you."],
		["Forty-one! No, wait. Forty-two. ...I'll keep it."],
		45,
		80,
		UNCOMMON,
		1,
		[],
	],
	&"ylva_2_bones":
	[
		"The Long Bones",
		"Shepherd Ylva",
		[&"ylva_1_horns"],
		[[EXPLORE, &"long_bones", 1, "Find the Long Bones"]],
		[
			"My gran said a whale walked ashore south of the town and lay down to think.",
			"The bones are still there. The sheep won't graze near them. Go and see why.",
		],
		["South of Driftholm, where the road bends along the shore. Big white ribs."],
		["Just bones, and just the wind in them? Then why did you come back so fast?"],
		40,
		60,
		NO_GEAR,
		1,
		[&"greater_potion", &"greater_potion"],
	],
	&"torvi_1_nets":
	[
		"Holes with String",
		"Peatwarden Torvi",
		[],
		[[KILL, &"netter", 8, "Skerry netters sent home"]],
		[
			"You crossed the long bridge? Then you've got sense or you've got none.",
			"Netters work the moor now. They used to catch fish. People struggle less, they say.",
			"Send eight of them home. A net flies slow, so don't stand where it's going.",
		],
		["Eight netters, by the pools. Keep moving sideways and get close."],
		["The peat boats went out this morning, and all of them came back in. Fancy that."],
		70,
		150,
		UNCOMMON,
		1,
		[],
	],
	&"torvi_2_stones":
	[
		"Shorter Every Year",
		"Peatwarden Torvi",
		[&"torvi_1_nets"],
		[
			[EXPLORE, &"sunk_stones", 1, "Find the Sunk Stones"],
			[KILL, &"kelpwife", 6, "Kelpwives sent under"],
		],
		[
			"There's a ring of stones to the east. It sinks. A hand's width every winter.",
			"The kelpwives sing there at dusk. I think they're singing it down.",
			"See if it still stands. And stop six of them, mid-verse if you can.",
		],
		["The Sunk Stones are east of Peatholm. Interrupt the kelpwives when they mend."],
		["Still five stones? There were seven when I was small. Well. Five is a good number."],
		100,
		230,
		RARE,
		1,
		[],
	],
	&"sunniva_3_cotton":
	[
		"Where the Ground Eats You",
		"Old Sunniva",
		[&"sunniva_2_brew"],
		[[COLLECT, &"moorcotton", 5, "Moor cotton"]],
		[
			"The strong brews need moor cotton. White tufts, over the bridge in Kelpmoor.",
			"You'll need Herbalism 3 and dry socks. Bring me five. Tufts, not socks.",
		],
		["Five moor cotton from Kelpmoor. Step where it grows, never next to it."],
		["Soft as a lie. With this you can brew the greater kind yourself."],
		60,
		100,
		NO_GEAR,
		1,
		[&"superior_potion"],
	],
	&"hallbera_1_jacks":
	[
		"Bronze Thieves",
		"Bellkeeper Hallbera",
		[],
		[[KILL, &"cliffjack", 8, "Cliffjacks knocked off"]],
		[
			"Shh. Hear that? That's four bells. Last spring it was nine.",
			"Cliffjacks climb up at night with hooks and carry them off for the bronze.",
			"Knock eight of them off my cliffs. The hook comes first, then the rest of them.",
		],
		["Eight cliffjacks, all over the white steps. Step off the line of the hook."],
		["Two bells came back this morning, hung crooked. An apology, I think."],
		120,
		300,
		RARE,
		1,
		[],
	],
	&"hallbera_2_belfry":
	[
		"Three Means",
		"Bellkeeper Hallbera",
		[&"hallbera_1_jacks"],
		[
			[EXPLORE, &"drowned_belfry", 1, "Find the Drowned Belfry"],
			[KILL, &"tollshade", 8, "Tollshades quieted"],
		],
		[
			"One for fog. Two for ships. Last night something rang three.",
			"It came from the old belfry in the east, the one that slid into the sea.",
			"Go and listen at the door. And quiet eight of the shades that came out with it.",
		],
		["The belfry is on the east shore. Break the shades' tolling, or outwalk the rings."],
		["It rang when you touched the door? Then it knows we're here. We'll need to go in."],
		160,
		420,
		RARE,
		1,
		[&"heather_mead"],
	],
	&"sunniva_4_kelp":
	[
		"One for the Brave",
		"Old Sunniva",
		[&"sunniva_3_cotton"],
		[[COLLECT, &"stormkelp", 5, "Stormkelp"]],
		[
			"There's one more. I only picked it once, and I was young and showing off.",
			"Stormkelp, on the black rocks of Stormshoal. Herbalism 9. Five blades.",
		],
		["Five blades of stormkelp from Stormshoal. Cut it low, and let go when it pulls."],
		["It's still moving. Good. Here, drink this before you go anywhere like that again."],
		120,
		320,
		NO_GEAR,
		2,
		[&"stormkelp_broth", &"stormkelp_broth"],
	],
	&"ragn_1_hounds":
	[
		"Weather with Teeth",
		"Beaconkeeper Ragn",
		[],
		[[KILL, &"galehound", 8, "Galehounds driven off"]],
		[
			"Come in by the fire. Not too close to the edge of the light, if you please.",
			"Galehounds. When the wind drops, that isn't calm. That's them, holding it.",
			"Drive off eight. They crouch before they leap. That's all the warning you get.",
		],
		["Eight galehounds. Never turn your back on two. Never stop for three."],
		["I slept. An hour, at least. I'd forgotten what you do there."],
		170,
		430,
		RARE,
		2,
		[],
	],
	&"ragn_2_gullet":
	[
		"The Gullet",
		"Beaconkeeper Ragn",
		[&"ragn_1_hounds"],
		[
			[EXPLORE, &"the_gullet", 1, "Find the Gullet"],
			[KILL, &"squall", 6, "Squall singers silenced"],
			[KILL, &"cairn", 3, "Cairnwalkers laid to rest"],
		],
		[
			"Every wreck out here was sung onto the rocks. I've heard the song. It's lovely.",
			"It comes from the west, where the shore opens like a throat.",
			"Find it. Silence six singers. And lay three of the cairns down. They were my crew.",
		],
		["West, past the wrecks, to the Gullet. Interrupt the singers when the sky darkens."],
		["Rest, lads. ...It's breathing, isn't it? The Gullet. I'll build the fire higher."],
		260,
		640,
		EPIC,
		2,
		[&"stormkelp_broth"],
	],
}


## Herbs and potions (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"skerry_merchant"
	shop.display_name = "Marit's Net Loft"
	shop.greeting = "If it floats, I mend it. If it sinks, I sell it."
	for id: StringName in STOCK + SkerryItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/skerry_merchant.tres")


## Gathering nodes, Dagny's forge, Old Sunniva's cauldron and Inga's workbench. Needs
## Haven's forge.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = RecipeBook.new()
	pot.id = &"skerry_cauldron"
	pot.display_name = "Old Sunniva's Cauldron"
	pot.skill = &"alchemy"
	pot.greeting = "Mind the steam. It bites the curious."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "skerry_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/skerry_cauldron.tres")

	var forge: RecipeBook = RecipeBook.new()
	forge.id = &"skerry_forge"
	forge.display_name = "Dagny's Forge"
	forge.greeting = "Twice as thick, half as pretty. What are we making?"
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	for def: Array in SkerryItems.RECIPES:
		forge.recipes.append(make_recipe(items, "skerry_", &"smithing", def))
	for def: Array in KNIVES:
		forge.recipes.append(make_recipe(items, "skerry_", &"smithing", def))
	save(forge, "res://data/crafting/skerry_forge.tres")

	var bench: RecipeBook = RecipeBook.new()
	bench.id = &"skerry_workbench"
	bench.display_name = "Inga's Workbench"
	bench.skill = &"leatherworking"
	bench.greeting = "Wet wool, dry wool, no difference. Sit."
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "skerry_", &"leatherworking", def))
	save(bench, "res://data/crafting/skerry_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)
