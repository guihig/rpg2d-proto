extends RefCounted
## Cooking for tools/build_content.gd: what beasts leave for the pot, what the shops
## sell for it, the dishes (MealData), the campfire's recipe book and the quests. Fish:
## fishing_content.gd; herbs: the lands' content; the garden's dishes: farm_content.gd.
##
## Balance: flat bonuses, since shares of a new hero's 3 attack or a mage's 1 defense are
## nothing. About a tenth of a hit from a hero of the dish's level (HERO_HIT in
## enemy_roles.gd) or of their life; two smaller ones together are worth one. A dish sells
## for a fifth more than what is in it, so cooking bought things for money loses it.

const FarmContent = preload("res://tools/content/farm_content.gd")

const ROW: int = 147
## [id, name, rarity, value, text], in the order of the icons.
const FOOD: Array[Array] = [
	[&"boar_meat", "Boar Meat", 0, 3, "Dark, and full of flavor. Mind the bristles."],
	[&"burrhorn_shank", "Burrhorn Shank", 0, 3, "Takes an hour to cook. Worth it."],
	[&"barkling_sap", "Barkling Sap", 0, 3, "Sweet as syrup. It smells of rain."],
	[&"kelp_ribbon", "Kelp Ribbon", 0, 3, "Salty before anyone salts it."],
	[&"lurker_tail", "Lurker Tail", 1, 9, "The part that isn't teeth."],
	[&"ashscale_steak", "Ashscale Steak", 1, 12, "It was half cooked already."],
	[&"crab_claw", "Crab Claw", 1, 14, "Bring a hammer."],
	[&"skitter_leg", "Skitter Leg", 1, 18, "Six per customer."],
	[&"salt", "Salt", 0, 1, "The first thing in every pot."],
	[&"flour", "Flour", 0, 1, "Milled in the valley."],
	[&"egg", "Egg", 0, 2, "Handle with care."],
	[&"onion", "Onion", 0, 2, "Nobody is crying. It's the onion."],
	[&"spices", "Spices", 0, 5, "Red, yellow and a black one nobody names."],
]
## The Greenmaw's food and dishes, whose icons are in a row of their own (ICONS).
const MAW_FOOD: Array[Array] = [
	[&"honeycomb", "Honeycomb", 1, 12, "The honeyguards want it back."],
]
## And the Russet Marches'.
const MARCHES_FOOD: Array[Array] = [
	[&"march_apple", "Marcher Apple", 1, 16, "It has stopped struggling."],
]
const MARCHES_DISHES: Array[Array] = [
	[
		&"orchard_pie",
		"Orchard Pie",
		1,
		14,
		{HP: 12, MP: 6},
		{&"march_apple": 2, &"flour": 1, &"egg": 1},
		"It cools on every windowsill in Windfall."
	],
	[
		&"salmon_cider",
		"Salmon in Cider",
		1,
		15,
		{HP: 10, ATK: 3},
		{&"weir_salmon": 1, &"march_apple": 1, &"onion": 1},
		"The salmon had the better day before this."
	],
	[
		&"conscript_skewer",
		"Conscript's Skewer",
		2,
		17,
		{ATK: 4, CRIT: 0.04},
		{&"boar_meat": 2, &"onion": 1, &"salt": 1},
		"On a stick, so you can march with it."
	],
	[
		&"tench_stew",
		"Moat Stew",
		2,
		19,
		{DEF: 9, HP: 10},
		{&"moat_tench": 1, &"turnip": 1, &"spices": 1},
		"Thick enough to hold a castle."
	],
	[
		&"coronation_feast",
		"Coronation Feast",
		3,
		23,
		{HP: 18, MAG: 4, ATK: 4},
		{&"herald_sturgeon": 1, &"leafback": 1, &"march_apple": 2},
		"Cooked every year, just in case."
	],
]
## The Rimelands'.
const RIME_FOOD: Array[Array] = [
	[&"sourmilk", "Sourmilk", 1, 17, "It stands up by itself. The spoon is for company."],
	[&"mutton", "Mutton", 1, 19, "It knocked you over first."],
]
const RIME_DISHES: Array[Array] = [
	[
		&"frostberry_waffle",
		"Frostberry Waffles",
		1,
		15,
		{HP: 10, MP: 10},
		{&"frostberry": 2, &"sourmilk": 1, &"flour": 1},
		"Heart-shaped. Nobody in Thawmouth will discuss it."
	],
	[
		&"smoked_char",
		"Smoked Char",
		1,
		16,
		{HP: 12, MAG: 3},
		{&"rime_char": 1, &"salt": 1, &"onion": 1},
		"Hung in the chimney until it looks worried."
	],
	[
		&"mutton_pot",
		"Woodcutter's Pot",
		2,
		18,
		{ATK: 4, DEF: 5},
		{&"mutton": 2, &"turnip": 1, &"carrot": 1},
		"It has been on the stove since Tuesday. Some Tuesday."
	],
	[
		&"widows_chowder",
		"Widow's Chowder",
		2,
		20,
		{DEF: 9, MP: 12},
		{&"glass_pike": 1, &"sourmilk": 1, &"onion": 1},
		"There is always one bowl too many. Leave it by the window."
	],
	[
		&"winters_plate",
		"The Guest's Plate",
		3,
		24,
		{HP: 19, ATK: 4, MAG: 4},
		{&"old_frostbeard": 1, &"lamp_burbot": 1, &"sourmilk": 2},
		"Set every night for forty years. He has never once said thank you."
	],
]
## The Undertide's.
const TIDE_FOOD: Array[Array] = [
	[&"ships_biscuit", "Ship's Biscuit", 1, 22, "Older than you. Tougher than you. Dunk it."],
	[
		&"sea_grapes",
		"Sea Grapes",
		1,
		24,
		"They pop. Then everything tastes of the beach for an hour."
	],
]
const TIDE_DISHES: Array[Array] = [
	[
		&"reef_salad",
		"Reef Salad",
		1,
		17,
		{MP: 16, MAG: 3},
		{&"reef_wrasse": 1, &"sea_grapes": 2, &"reefbloom": 1},
		"Dress it quickly. It has been known to leave."
	],
	[
		&"pearl_chowder",
		"Pearl Chowder",
		2,
		20,
		{HP: 18, DEF: 6},
		{&"pearl_ray": 1, &"onion": 1, &"potato": 1},
		"One bowl in a hundred has a pearl in it. Chew politely."
	],
	[
		&"biscuit_pudding",
		"Biscuit Pudding",
		2,
		23,
		{ATK: 7, HP: 10},
		{&"ships_biscuit": 3, &"nacre_lily": 1, &"flour": 1},
		"Soaked for nine days. It has given in, mostly."
	],
	[
		&"grouper_in_rust",
		"Grouper in Rust",
		2,
		25,
		{MAG: 8, DEF: 7},
		{&"rust_grouper": 1, &"rustweed": 1, &"onion": 1},
		"The rust is a spice down here. Down here, most things are."
	],
	[
		&"captains_table",
		"The Captain's Table",
		3,
		28,
		{HP: 28, ATK: 6, MAG: 6},
		{&"nobodys_supper": 1, &"rust_grouper": 1, &"sea_grapes": 2},
		"Set for nine hundred. Sit anywhere. He'll be along."
	],
]
## The Duskmere's: its four fish.
const DUSK_DISHES: Array[Array] = [
	[
		&"lampfish_skewer",
		"Lampfish on a Stick",
		1,
		24,
		{HP: 22, MAG: 6},
		{&"lampfish": 1, &"lampwort": 1, &"onion": 1},
		"Eat it by its own light. It is the only polite way."
	],
	[
		&"mothcarp_pie",
		"Mothcarp Pie",
		2,
		27,
		{ATK: 8, HP: 14},
		{&"mothcarp": 1, &"flour": 1, &"moth_orchid": 1},
		"Leave the window shut while it cools, or the moths will have it."
	],
	[
		&"eel_in_aspic",
		"Glass Eel in Aspic",
		2,
		30,
		{DEF: 9, MP: 20},
		{&"glass_eel": 1, &"sunsplinter": 1, &"carrot": 1},
		"You can see it in there. It can see you, too."
	],
	[
		&"quiet_supper",
		"A Quiet Supper",
		3,
		32,
		{HP: 32, ATK: 7, MAG: 7},
		{&"stillfin": 1, &"glass_eel": 1, &"mutecap": 1},
		"Nobody says a word. Nobody needs to."
	],
]
## The Brass Reach's: its four fish.
const BRASS_DISHES: Array[Array] = [
	[
		&"canal_perch_supper",
		"Canal Perch on Toast",
		2,
		28,
		{HP: 24, MAG: 7},
		{&"canal_perch": 1, &"copperleaf": 1, &"flour": 1},
		"The toast is burnt. Everything in Tinwhistle is a little burnt."
	],
	[
		&"sootloach_pie",
		"Sootloach Pie",
		2,
		31,
		{ATK: 9, HP: 16},
		{&"soot_loach": 1, &"potato": 1, &"smokebloom": 1},
		"Black on top, which is the crust, and black inside, which is the loach."
	],
	[
		&"slickfin_fry",
		"Slickfin Fry-Up",
		3,
		34,
		{DEF: 10, MP: 22},
		{&"slickfin": 1, &"oilthistle": 1, &"onion": 1},
		"Cooked in its own oil. It slides off the plate if you don't hold the plate level."
	],
	[
		&"end_of_shift_stew",
		"End of Shift Stew",
		3,
		36,
		{HP: 36, ATK: 8, MAG: 8},
		{&"scald_char": 1, &"kettleroot": 1, &"beans": 1},
		"Kept hot on the boiler all day, for whoever comes in last."
	],
]
## Giantsfall's: its four fish.
const GIANT_DISHES: Array[Array] = [
	[
		&"ribcarp_broth",
		"Rib Carp Broth",
		2,
		29,
		{HP: 26, DEF: 8},
		{&"rib_carp": 1, &"bonebell": 1, &"salt": 1},
		"Boiled on a bone fire in a bone pot. It is very clear and very good for you."
	],
	[
		&"mooreel_pie",
		"Moor Eel Pie",
		2,
		32,
		{MAG: 10, MP: 18},
		{&"moor_eel": 1, &"marrowcap": 1, &"flour": 1},
		"Eat it before bed and you will sleep without dreaming. Mostly."
	],
	[
		&"socket_trout_supper",
		"Socket Trout Supper",
		3,
		35,
		{ATK: 10, CRIT: 0.02},
		{&"socket_trout": 1, &"browmoss": 1, &"potato": 1},
		"It keeps looking at you from the plate. Eat it anyway; it sharpens the eye."
	],
	[
		&"heartpit_stew",
		"Heartpit Stew",
		3,
		38,
		{HP: 40, ATK: 9, MAG: 9},
		{&"pulsefin": 1, &"heartroot": 1, &"beans": 1},
		"Red, hot and thick. You can feel your heart keep time with it."
	],
]
## The Skyfold's: its four fish.
const SKY_DISHES: Array[Array] = [
	[
		&"kitefin_grill",
		"Grilled Kitefin",
		2,
		40,
		{HP: 44, DEF: 12},
		{&"kitefin": 1, &"windthistle": 1, &"salt": 1},
		"Grilled on the quay in a gale. The smoke goes sideways."
	],
	[
		&"cloud_carp_pie",
		"Cloud Carp Pie",
		2,
		43,
		{MAG: 14, MP: 26},
		{&"cloud_carp": 1, &"cloudbloom": 1, &"flour": 1},
		"Light as a cloud. You will want a second piece."
	],
	[
		&"stormpike_supper",
		"Stormpike Supper",
		3,
		46,
		{ATK: 14, CRIT: 0.025},
		{&"storm_pike": 1, &"stormcap": 1, &"potato": 1},
		"It crackles on the tongue. You see a little quicker after."
	],
	[
		&"sunscale_stew",
		"Sunscale Stew",
		3,
		49,
		{HP: 60, ATK: 12, MAG: 12},
		{&"sunscale": 1, &"gildpetal": 1, &"beans": 1},
		"Gold and warm as the light at Zenith. It never quite cools."
	],
]
const MAW_DISHES: Array[Array] = [
	[
		&"snapleaf_wrap",
		"Snapleaf in Fern",
		0,
		5,
		{HP: 5, MP: 4},
		{&"snapleaf": 1, &"fiddlehead": 1},
		"You eat the wrapping too."
	],
	[
		&"betta_tartlet",
		"Betta Tartlet",
		1,
		7,
		{CRIT: 0.04, MP: 5},
		{&"petal_betta": 1, &"flour": 1, &"nectarcup": 1},
		"Too pretty to eat. Eat it anyway."
	],
	[
		&"honeyed_ham",
		"Honeyed Ham",
		1,
		8,
		{HP: 7, ATK: 1.5},
		{&"boar_meat": 2, &"honeycomb": 1, &"salt": 1},
		"Sticky up to the elbows."
	],
	[
		&"clear_soup",
		"Very Clear Soup",
		1,
		10,
		{MAG: 2.5, HP: 5},
		{&"glass_catfish": 1, &"hushcap": 1, &"onion": 1},
		"There is a fish in it. Trust us."
	],
	[
		&"elder_platter",
		"The Elder's Platter",
		3,
		13,
		{HP: 9, DEF: 8},
		{&"river_elder": 1, &"honeycomb": 1, &"spices": 2},
		"Everyone stands up when it's carried in."
	],
]
## Food and dish -> atlas cell.
const ICONS: Dictionary[StringName, Vector2i] = {
	&"honeycomb": Vector2i(8, 213),
	&"lampfish_skewer": Vector2i(8, 402),
	&"mothcarp_pie": Vector2i(9, 402),
	&"eel_in_aspic": Vector2i(10, 402),
	&"quiet_supper": Vector2i(11, 402),
	&"canal_perch_supper": Vector2i(8, 470),
	&"sootloach_pie": Vector2i(9, 470),
	&"slickfin_fry": Vector2i(10, 470),
	&"end_of_shift_stew": Vector2i(11, 470),
	&"ribcarp_broth": Vector2i(8, 186),
	&"mooreel_pie": Vector2i(9, 186),
	&"socket_trout_supper": Vector2i(10, 186),
	&"heartpit_stew": Vector2i(11, 186),
	&"kitefin_grill": Vector2i(25, 186),
	&"cloud_carp_pie": Vector2i(26, 186),
	&"stormpike_supper": Vector2i(27, 186),
	&"sunscale_stew": Vector2i(28, 186),
	&"snapleaf_wrap": Vector2i(9, 213),
	&"betta_tartlet": Vector2i(10, 213),
	&"honeyed_ham": Vector2i(11, 213),
	&"clear_soup": Vector2i(12, 213),
	&"elder_platter": Vector2i(13, 213),
	&"march_apple": Vector2i(4, 271),
	&"orchard_pie": Vector2i(5, 271),
	&"salmon_cider": Vector2i(6, 271),
	&"conscript_skewer": Vector2i(7, 271),
	&"tench_stew": Vector2i(8, 271),
	&"coronation_feast": Vector2i(9, 271),
	&"sourmilk": Vector2i(4, 319),
	&"mutton": Vector2i(14, 319),
	&"frostberry_waffle": Vector2i(5, 319),
	&"smoked_char": Vector2i(6, 319),
	&"mutton_pot": Vector2i(7, 319),
	&"widows_chowder": Vector2i(8, 319),
	&"winters_plate": Vector2i(9, 319),
	&"ships_biscuit": Vector2i(0, 354),
	&"sea_grapes": Vector2i(1, 354),
	&"reef_salad": Vector2i(2, 354),
	&"pearl_chowder": Vector2i(3, 354),
	&"biscuit_pudding": Vector2i(4, 354),
	&"grouper_in_rust": Vector2i(5, 354),
	&"captains_table": Vector2i(6, 354),
}
const BOUGHT: Array[StringName] = [&"salt", &"flour", &"egg", &"onion", &"spices"]
## Who sells them.
const SHOPS: Array[StringName] = [
	&"haven_merchant",
	&"skerry_merchant",
	&"midwater_chandlery",
	&"amber_merchant",
	&"maw_merchant",
	&"marches_merchant",
	&"rime_merchant",
	&"tide_merchant",
	&"dusk_merchant",
	&"brass_merchant",
	&"giant_merchant",
	&"sky_merchant",
	&"burrows_trader",
	&"hollow_trader",
	&"cistern_trader",
	&"tombs_trader",
	&"belfry_trader",
	&"gullet_trader",
	&"hive_trader",
	&"vault_trader",
	&"kiln_trader",
	&"barrow_trader",
	&"hall_trader",
	&"breath_trader",
	&"winter_trader",
	&"liner_trader",
	&"drain_trader",
	&"chrysalis_trader",
	&"noonfall_trader",
	&"assembly_trader",
	&"firebox_trader",
	&"well_trader",
	&"loft_trader",
	&"nights_trader",
	&"gyre_trader",
	&"eye_trader",
	&"dark_trader",
	&"lantern_trader",
	&"heart_quartermaster",
]
## Enemy -> [what it leaves, how often].
const DROPS: Dictionary[StringName, Array] = {
	&"thornback_boar": [&"boar_meat", 0.6],
	&"burrhorn": [&"burrhorn_shank", 0.6],
	&"barkling": [&"barkling_sap", 0.4],
	&"frondling": [&"barkling_sap", 0.3],
	&"wrackling": [&"kelp_ribbon", 0.45],
	&"kelpwife": [&"kelp_ribbon", 0.5],
	&"gull": [&"egg", 0.4],
	&"bog_lurker": [&"lurker_tail", 0.45],
	&"ashscale": [&"ashscale_steak", 0.5],
	&"tide_crab": [&"crab_claw", 0.45],
	&"bell_louse": [&"crab_claw", 0.25],
	&"dune_skitter": [&"skitter_leg", 0.45],
	&"mudsnout": [&"boar_meat", 0.55],
	&"honeyguard": [&"honeycomb", 0.4],
	&"nectar_sot": [&"honeycomb", 0.4],
	&"grubling": [&"honeycomb", 0.15],
	&"pipkin": [&"march_apple", 0.55],
	&"hedgewitch": [&"march_apple", 0.3],
	&"bramblehog": [&"boar_meat", 0.5],
	&"crownhart": [&"boar_meat", 0.6],
	&"woolram": [&"mutton", 0.5],
	&"brow_ram": [&"mutton", 0.5],
	&"storm_goat": [&"mutton", 0.5],
	&"snowkin": [&"sourmilk", 0.35],
	&"stair_pilgrim": [&"sourmilk", 0.4],
	&"pufferling": [&"sea_grapes", 0.4],
	&"reefsinger": [&"sea_grapes", 0.4],
	&"cannoneer": [&"ships_biscuit", 0.5],
	&"figurehead": [&"ships_biscuit", 0.3],
}
const HP: StringName = &"max_hp"
const MP: StringName = &"max_mp"
const ATK: StringName = &"attack"
const MAG: StringName = &"magic"
const DEF: StringName = &"defense"
const RUN: StringName = &"move_speed"
const CRIT: StringName = &"crit_chance"
## [id, name, rarity, cooking level, {bonus: how much; a share for speed},
## {ingredient: count}, text], in the order of the icons.
const DISHES: Array[Array] = [
	[
		&"grilled_dace",
		"Grilled Dace",
		0,
		1,
		{HP: 4},
		{&"meadow_dace": 1, &"salt": 1},
		"On a stick, over a fire. Nothing to it."
	],
	[
		&"boar_roast",
		"Boar Roast",
		0,
		1,
		{ATK: 1},
		{&"boar_meat": 2, &"salt": 1},
		"The outside is black. The inside is perfect."
	],
	[
		&"sprat_fritters",
		"Sprat Fritters",
		0,
		2,
		{DEF: 3},
		{&"silver_sprat": 2, &"flour": 1},
		"Heads and all."
	],
	[
		&"herring_pie",
		"Herring Pie",
		0,
		2,
		{MAG: 1},
		{&"strand_herring": 2, &"flour": 1, &"egg": 1},
		"They look up at you through the crust."
	],
	[
		&"hunters_stew",
		"Hunter's Stew",
		1,
		3,
		{HP: 4, ATK: 1},
		{&"boar_meat": 1, &"glowcap": 1, &"onion": 1},
		"It glows a little. That's how you know it's done."
	],
	[
		&"bark_tea",
		"Bark Tea and Biscuits",
		0,
		3,
		{MP: 4},
		{&"barkling_sap": 1, &"flour": 1},
		"For long evenings and longer spells."
	],
	[
		&"burrhorn_hotpot",
		"Burrhorn Hotpot",
		1,
		4,
		{HP: 5, DEF: 2},
		{&"burrhorn_shank": 2, &"kelp_ribbon": 1, &"onion": 1},
		"Every house on the Skerrows has the only right recipe."
	],
	[
		&"smoked_trout",
		"Smoked Trout",
		0,
		4,
		{ATK: 1.5},
		{&"peat_trout": 2, &"salt": 1},
		"Hung in peat smoke until it gives in."
	],
	[
		&"moon_eel_soup",
		"Moon Eel Soup",
		2,
		4,
		{CRIT: 0.04},
		{&"moon_eel": 1, &"moonpetal": 1, &"onion": 1},
		"You see better in the dark afterwards. Or think you do."
	],
	[
		&"midnight_chowder",
		"Midnight Chowder",
		1,
		5,
		{MAG: 1, MP: 4},
		{&"dusk_loach": 1, &"lantern_guppy": 1, &"flour": 1},
		"Caught at night, eaten before anyone wakes."
	],
	[
		&"flounder_onions",
		"Flounder and Onions",
		1,
		5,
		{MAG: 1.5, HP: 3},
		{&"sand_flounder": 1, &"onion": 2, &"salt": 1},
		"Flat fish, flat pan."
	],
	[
		&"pike_dumplings",
		"Pike Dumplings",
		2,
		6,
		{HP: 6, ATK: 1.5},
		{&"old_pike": 1, &"flour": 1, &"egg": 1},
		"Count the bones. Then count them again."
	],
	[
		&"mudwhisker_fry",
		"Mudwhisker Fry",
		1,
		6,
		{DEF: 5},
		{&"mudwhisker": 1, &"flour": 1, &"spices": 1},
		"Tastes of everything the marsh ever ate."
	],
	[
		&"lurker_gumbo",
		"Lurker Gumbo",
		1,
		6,
		{HP: 8},
		{&"lurker_tail": 1, &"marsh_crayfish": 1, &"onion": 1},
		"It tried to eat you first."
	],
	[
		&"squid_in_ink",
		"Squid in Its Ink",
		2,
		7,
		{MAG: 1.5, CRIT: 0.03},
		{&"ink_squid": 1, &"onion": 1, &"spices": 1},
		"Black teeth for a day."
	],
	[
		&"cinderfin_skewer",
		"Cinderfin Skewer",
		2,
		8,
		{ATK: 2.5},
		{&"cinderfin": 1, &"emberroot": 1},
		"It cooks itself. You only hold it."
	],
	[
		&"ash_steak",
		"Steak under Ash",
		1,
		8,
		{ATK: 1.5, DEF: 4},
		{&"ashscale_steak": 2, &"salt": 1},
		"Buried at dusk, dug up at dawn."
	],
	[
		&"gar_steaks",
		"Reed Gar Steaks",
		2,
		9,
		{HP: 8, ATK: 1.5},
		{&"reed_gar": 1, &"bogbloom": 1, &"salt": 1},
		"Cut it with a saw."
	],
	[
		&"crab_boil",
		"Crab Boil",
		1,
		9,
		{DEF: 6, HP: 4},
		{&"crab_claw": 2, &"salt": 1, &"spices": 1},
		"Best with friends and no tablecloth."
	],
	[
		&"storm_broth",
		"Storm Broth",
		1,
		9,
		{HP: 7, MAG: 1.5},
		{&"skerry_lobster": 1, &"storm_cod": 1, &"kelp_ribbon": 1},
		"The beaconkeepers live on it, and they live long."
	],
	[
		&"palm_snapper",
		"Snapper in Palm Leaf",
		1,
		10,
		{MAG: 2.5, MP: 5},
		{&"salt_snapper": 1, &"palmheart": 1},
		"Open it at the table. Half the meal is the steam."
	],
	[
		&"ray_curry",
		"Ember Ray Curry",
		3,
		10,
		{MAG: 2.5, CRIT: 0.04},
		{&"ember_ray": 1, &"onion": 1, &"spices": 2},
		"Hot in both ways."
	],
	[
		&"skate_wings",
		"Thunder Skate Wings",
		2,
		11,
		{RUN: 0.05, ATK: 2.5},
		{&"thunder_skate": 1, &"flour": 1, &"salt": 1},
		"Your hair stands up. So do you."
	],
	[
		&"skitter_crunch",
		"Skitter Crunch",
		1,
		11,
		{RUN: 0.06, DEF: 4},
		{&"skitter_leg": 2, &"spices": 1},
		"Louder than you'd like."
	],
	[
		&"shrimp_bowl",
		"Amber Shrimp Bowl",
		1,
		11,
		{ATK: 2.5, HP: 6},
		{&"amber_shrimp": 3, &"egg": 1, &"spices": 1},
		"The harbor's breakfast, lunch and supper."
	],
	[
		&"perch_sunspine",
		"Perch and Sunspine",
		1,
		12,
		{CRIT: 0.07},
		{&"sweetwater_perch": 1, &"sunspine": 1},
		"Take the spines out. Most of them."
	],
	[
		&"sail_fillet",
		"Sailback Fillet",
		2,
		12,
		{ATK: 4},
		{&"sailback": 1, &"brinebell": 1, &"salt": 1},
		"One fish, one fillet, one very full hero."
	],
	[
		&"carp_in_clay",
		"Carp in Clay",
		2,
		13,
		{DEF: 8, HP: 8},
		{&"blind_carp": 1, &"rustroot": 1, &"salt": 1},
		"Break the shell. Mind the smell of old water."
	],
	[
		&"mesa_feast",
		"Mesa Feast",
		2,
		14,
		{HP: 7, ATK: 3, MAG: 3},
		{&"salt_snapper": 1, &"crab_claw": 1, &"rustroot": 1, &"flour": 1},
		"The whole coast on one plate."
	],
	[
		&"crown_platter",
		"Crowned Platter",
		3,
		15,
		{HP: 10, ATK: 4, MAG: 4, CRIT: 0.03},
		{&"crown_carp": 1, &"sunscale": 1, &"spices": 2},
		"Songs have been written about less."
	],
]
const COLLECT: int = QuestObjective.Kind.COLLECT
const CRAFT: int = QuestObjective.Kind.CRAFT
## Same form as MiningContent.QUESTS.
const QUESTS: Dictionary[StringName, Array] = {
	&"cook_1_grill":
	[
		"Fire and Salt",
		"Old Tarn",
		[&"angler_1_dace"],
		[[CRAFT, &"grilled_dace", 2, "Grilled dace cooked"]],
		[
			"You can catch them. Can you cook them? There's a pot by the fire, right there.",
			"One dace, one pinch of salt. Brannoc sells the salt.",
			"Eat before you walk out of the gate, not when something is biting you."
		],
		["Two grilled dace, at the pot by the fire. Salt is at Brannoc's."],
		["Smells like my boat. Good. Here: more than fish goes in a pot."],
		15,
		35,
		-1,
		1,
		{&"spices": 2, &"onion": 2}
	],
	&"angler_3_pike":
	[
		"The Old One",
		"Old Tarn",
		[&"angler_2_eel"],
		[[COLLECT, &"old_pike", 1, "Old pike"]],
		[
			"There's a pike in these ponds older than the wall. It has three of my hooks.",
			"It's no fool: it won't bite for a beginner. Fishing 5, and patience."
		],
		["The old pike. Any pond in the Hearthlands, when your Fishing is 5. It fights."],
		["That's him. That's him! Look, my hook. Put him in dumplings before I change my mind."],
		80,
		160,
		ItemData.Rarity.RARE,
		1,
		{&"flour": 1, &"egg": 1}
	],
	&"ylva_cook_hotpot":
	[
		"The Only Right Recipe",
		"Shepherd Ylva",
		[],
		[[CRAFT, &"burrhorn_hotpot", 1, "Burrhorn hotpot cooked"]],
		[
			"Osk puts turnip in his hotpot. Turnip!",
			"Two shanks, a ribbon of kelp, an onion. That's all there is, and all there ever was.",
			"Cook one at any fire. You'll want Cooking 4, so start with something small."
		],
		["A burrhorn hotpot. Two shanks, kelp, one onion. No turnip."],
		["That is it exactly. Go and breathe on Osk."],
		45,
		90,
		ItemData.Rarity.UNCOMMON,
		1,
		{&"spices": 3}
	],
	&"ilse_2_boil":
	[
		"Crab Night",
		"Harbormaster Ilse",
		[&"ilse_1_snapper"],
		[[CRAFT, &"crab_boil", 2, "Crab boils cooked"]],
		[
			"Once a month the harbor eats crab and nobody works. That's tonight.",
			"The cook ran off with a deckhand. Two pots, if your Cooking is 9?"
		],
		["Two crab boils. The claws walk the beach on both sides of town."],
		["Listen to that. Nobody's talking. That's how you know."],
		180,
		800,
		ItemData.Rarity.UNCOMMON,
		2,
		{}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the ingredients and the dishes to `items`. Needs the fish and the herbs.
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	var foods: Array[Array] = FOOD + MAW_FOOD + MARCHES_FOOD + RIME_FOOD + TIDE_FOOD
	for i: int in foods.size():
		var food: ItemData = _fill(ItemData.new(), foods[i], i)
		food.value = foods[i][3]
		food.stack_size = 99
		food.description = foods[i][4]
		items[food.id] = _save(food, "res://data/items/%s.tres" % food.id)
	for def: Array in _dishes():
		var cell: int = (
			FOOD.size()
			+ 1
			+ (DISHES + MAW_DISHES + MARCHES_DISHES + RIME_DISHES + TIDE_DISHES).find(def)
		)
		if def in FarmContent.DISHES:
			cell = (FarmContent.DISH_ROW - ROW) * 16 + FarmContent.DISH_COLUMN
			cell += FarmContent.DISHES.find(def)
		var dish: MealData = _fill(MealData.new(), def, cell)
		dish.stack_size = 10
		dish.description = def[6]
		for stat: StringName in def[4]:
			var more: float = def[4][stat]
			var share: bool = stat == RUN
			dish.modifiers.append(
				StatModifier.create(stat, 0.0 if share else more, more if share else 0.0)
			)
		var worth: int = 0
		for part: StringName in def[5]:
			worth += items[part].value * def[5][part]
		dish.value = ceili(worth * 1.2)
		items[dish.id] = _save(dish, "res://data/items/%s.tres" % dish.id)


## What the beasts leave. Runs after everything that writes enemies.
func build_drops(items: Dictionary[StringName, ItemData]) -> void:
	for id: StringName in DROPS:
		var path: String = "res://data/enemies/%s.tres" % id
		var enemy: EnemyData = load(path)
		enemy.food = items[DROPS[id][0]]
		enemy.food_chance = DROPS[id][1]
		_save(enemy, path)


## The campfire's recipes, and the kitchen shelf of every shop (after they are built).
func build_rest(items: Dictionary[StringName, ItemData]) -> void:
	var book: RecipeBook = RecipeBook.new()
	book.id = &"campfire"
	book.display_name = "Campfire"
	book.skill = &"cooking"
	book.greeting = "The pot is hot. Meals are for before the fight."
	for def: Array in _dishes():
		var recipe: RecipeData = RecipeData.new()
		recipe.id = StringName("cook_%s" % def[0])
		recipe.output = items[def[0]]
		recipe.skill = &"cooking"
		recipe.skill_level = def[3]
		recipe.xp = 12 + 6 * int(def[3])
		for part: StringName in def[5]:
			recipe.ingredients.append(RecipeIngredient.create(items[part], def[5][part]))
		book.recipes.append(_save(recipe, "res://data/crafting/recipes/%s.tres" % recipe.id))
	_save(book, "res://data/crafting/campfire.tres")
	for id: StringName in SHOPS:
		var path: String = "res://data/shops/%s.tres" % id
		var shop: ShopData = load(path)
		for food: StringName in BOUGHT:
			shop.stock.append(items[food])
		_save(shop, path)


## All dishes, the garden's too, by the Cooking they need.
func _dishes() -> Array[Array]:
	var out: Array[Array] = []
	for level: int in range(1, XpCurve.MAX_SKILL_LEVEL + 1):
		for def: Array in (
			DISHES
			+ MAW_DISHES
			+ MARCHES_DISHES
			+ RIME_DISHES
			+ TIDE_DISHES
			+ DUSK_DISHES
			+ BRASS_DISHES
			+ GIANT_DISHES
			+ SKY_DISHES
			+ FarmContent.DISHES
		):
			if def[3] == level:
				out.append(def)
	return out


func _fill(item: ItemData, def: Array, cell: int) -> ItemData:
	item.id = def[0]
	item.display_name = def[1]
	item.rarity = def[2]
	var at: Vector2i = ICONS.get(item.id, Vector2i(cell % 16, ROW + floori(cell / 16.0)))
	item.icon = _builder.call(&"_icon", at.x, at.y)
	return item


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
