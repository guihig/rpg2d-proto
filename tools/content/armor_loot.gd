extends RefCounted
## The armor found as loot, for tools/content/armor_content.gd: one entry per
## look in GearLooksLoot (same id).
##
## Balance (base stats per piece, before affixes; a chest counts double):
##   uncommon  about 2 defense, or 4 HP, 1 magic, 2% crit, 3% speed
##   rare      about 3 defense and a second small stat
##   epic      about 5 defense, or 2 power and a second stat
##   legendary an epic and a half, plus a power
## Common pieces only change your look, except chests.

## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const DEFS: Dictionary[StringName, Array] = {
	# Head
	&"padded_cap": ["Padded Cap", "HEAD", "COMMON", [], "Mostly stops the itching."],
	&"kettle_helm": ["Kettle Helm", "HEAD", "UNCOMMON", [[&"defense", 2]], "Also boils water."],
	&"feathered_cap":
	["Feathered Cap", "HEAD", "UNCOMMON", [[&"crit_chance", 0.02]], "The bird was glad to help."],
	&"scholars_cap":
	[
		"Scholar's Cap",
		"HEAD",
		"UNCOMMON",
		[[&"magic", 1], [&"max_mp", 3]],
		"Square, like its owner."
	],
	&"knights_greathelm":
	[
		"Knight's Greathelm",
		"HEAD",
		"RARE",
		[[&"defense", 3], [&"max_hp", 4]],
		"Echoes when you talk."
	],
	&"mirage_hood":
	[
		"Mirage Hood",
		"HEAD",
		"RARE",
		[[&"crit_chance", 0.03], [&"crit_multiplier", 0.1]],
		"You were never quite there."
	],
	&"moonsilk_hat":
	[
		"Moonsilk Hat",
		"HEAD",
		"RARE",
		[[&"magic", 2], [&"max_mp", 5]],
		"Pale by day, bright by night."
	],
	&"ashen_warhelm":
	[
		"Ashen Warhelm",
		"HEAD",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 6]],
		"Still warm from the last war on the Ridge."
	],
	&"briar_crown":
	["Briar Crown", "HEAD", "EPIC", [[&"magic", 3], [&"max_hp", 6]], "It blooms when you win."],
	# Shoulders
	&"canvas_spaulders": ["Canvas Spaulders", "SHOULDERS", "COMMON", [], "Old sail, new job."],
	&"fur_collar": ["Fur Collar", "SHOULDERS", "COMMON", [], "Shed, not hunted."],
	&"studded_spaulders":
	["Studded Spaulders", "SHOULDERS", "UNCOMMON", [[&"defense", 2]], "Every stud is a promise."],
	&"scribes_mantle":
	["Scribe's Mantle", "SHOULDERS", "UNCOMMON", [[&"max_mp", 5]], "Ink does not show on it."],
	&"bear_mantle":
	[
		"Bear Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 2], [&"max_hp", 5]],
		"Heavy as an arm around you."
	],
	&"runed_mantle":
	["Runed Mantle", "SHOULDERS", "RARE", [[&"magic", 2]], "The runes read you back."],
	&"steel_pauldrons":
	[
		"Steel Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 3], [&"max_hp", 2]],
		"They turn a blow, and heads."
	],
	&"emberhorn_pauldrons":
	[
		"Emberhorn Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 4], [&"attack", 2]],
		"Horns of slag, tipped with fire."
	],
	&"wispfeather_mantle":
	[
		"Wispfeather Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 3], [&"max_mp", 6]],
		"Wisps have no feathers. And yet."
	],
	# Chest
	&"chain_hauberk":
	["Chain Hauberk", "CHEST", "UNCOMMON", [[&"defense", 3]], "Ten thousand small rings."],
	&"hunters_vest":
	[
		"Hunter's Vest",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 1], [&"crit_chance", 0.02]],
		"Pockets for everything but noise."
	],
	&"adept_robe":
	["Adept's Robe", "CHEST", "UNCOMMON", [[&"magic", 2]], "Fewer ink stains than before."],
	&"steel_cuirass":
	["Steel Cuirass", "CHEST", "RARE", [[&"defense", 5], [&"max_hp", 4]], "Polished daily."],
	&"shadestitched_leathers":
	[
		"Shadestitched Leathers",
		"CHEST",
		"RARE",
		[[&"defense", 2], [&"crit_chance", 0.04]],
		"The seams are sewn with dusk."
	],
	&"moonsilk_robe":
	["Moonsilk Robe", "CHEST", "RARE", [[&"magic", 3], [&"max_mp", 5]], "Woven one night a month."],
	&"obsidian_plate":
	[
		"Obsidian Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 8]],
		"Cut from the gate that would not open."
	],
	&"voidsilk_robe":
	["Voidsilk Robe", "CHEST", "EPIC", [[&"magic", 5], [&"max_mp", 8]], "Light falls into it."],
	&"wyrmhide_jerkin":
	[
		"Wyrmhide Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 4], [&"attack", 2], [&"crit_chance", 0.04]],
		"The wyrm outgrew it."
	],
	# Cloak
	&"grey_cloak": ["Grey Cloak", "CLOAK", "COMMON", [], "Color of a long road."],
	&"rust_cloak": ["Rust Cloak", "CLOAK", "UNCOMMON", [[&"max_hp", 4]], "Thick, brown, reliable."],
	&"tidecloth_cloak":
	["Tidecloth Cloak", "CLOAK", "UNCOMMON", [[&"max_mp", 5]], "Never entirely dry."],
	&"emberlined_cloak":
	["Emberlined Cloak", "CLOAK", "RARE", [[&"attack", 2]], "Warm on the coldest night."],
	&"mist_cloak":
	["Mist Cloak", "CLOAK", "RARE", [[&"move_speed", 0, 0.04]], "Mirefen fog, folded twice."],
	&"ironlink_cape":
	["Ironlink Cape", "CLOAK", "UNCOMMON", [[&"defense", 2]], "It doesn't flutter. It clinks."],
	&"steelguard_cape":
	[
		"Steelguard Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 2], [&"max_hp", 3]],
		"Blue cloth, steel in the hem."
	],
	&"cinder_cloak":
	[
		"Cinder Cloak",
		"CLOAK",
		"EPIC",
		[[&"attack", 3], [&"crit_chance", 0.03]],
		"Its hem has been burning for years."
	],
	# Legs
	&"patched_breeches": ["Patched Breeches", "LEGS", "COMMON", [], "More patch than breeches."],
	&"riveted_greaves":
	["Riveted Greaves", "LEGS", "UNCOMMON", [[&"defense", 2]], "Loud on stairs."],
	&"fleet_trousers":
	["Fleet Trousers", "LEGS", "UNCOMMON", [[&"move_speed", 0, 0.02]], "Cut for running."],
	&"steel_greaves":
	["Steel Greaves", "LEGS", "RARE", [[&"defense", 3], [&"max_hp", 3]], "Knees of a statue."],
	&"moonsilk_leggings":
	["Moonsilk Leggings", "LEGS", "RARE", [[&"magic", 1], [&"max_mp", 6]], "Cool as a pond."],
	&"obsidian_legplates":
	[
		"Obsidian Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 5], [&"max_hp", 5]],
		"Veins of old fire run through them."
	],
	# Feet
	&"wooden_clogs": ["Wooden Clogs", "FEET", "COMMON", [], "Clop, clop."],
	&"iron_sabatons": ["Iron Sabatons", "FEET", "UNCOMMON", [[&"defense", 2]], "Mind your toes."],
	&"trail_boots":
	["Trail Boots", "FEET", "UNCOMMON", [[&"move_speed", 0, 0.03]], "They know the way."],
	&"steel_sabatons":
	["Steel Sabatons", "FEET", "RARE", [[&"defense", 3], [&"max_hp", 2]], "Leave deep prints."],
	&"fenstrider_boots":
	["Fenstrider Boots", "FEET", "RARE", [[&"move_speed", 0, 0.05]], "The marsh lets go of them."],
	&"obsidian_sabatons":
	[
		"Obsidian Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 4], [&"max_hp", 5]],
		"The ground remembers each step."
	],
	&"cinderstep_boots":
	[
		"Cinderstep Boots",
		"FEET",
		"EPIC",
		[[&"defense", 2], [&"move_speed", 0, 0.06]],
		"The grass remembers where you walked."
	],
}
## Two per class. After the DEFS fields: class, specials, what they do.
const LEGENDARIES: Dictionary[StringName, Array] = {
	&"sunforged_helm":
	[
		"Sunforged Helm",
		"HEAD",
		"LEGENDARY",
		[[&"defense", 5], [&"attack", 2], [&"max_hp", 6]],
		"Its wings lift at dawn.",
		&"warrior",
		{&"charged_power": 0.15},
		"Charged attacks hit 15% harder."
	],
	&"sunforged_plate":
	[
		"Sunforged Plate",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 9], [&"max_hp", 12]],
		"Hammered on the first bright morning.",
		&"warrior",
		{&"damage_taken": -0.08},
		"You take 8% less damage."
	],
	&"galewoven_jerkin":
	[
		"Galewoven Jerkin",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 4], [&"attack", 3], [&"move_speed", 0, 0.05]],
		"Threaded with a wind that never settled.",
		&"ranger",
		{&"dodge_cooldown": -0.2},
		"You can dodge 20% more often."
	],
	&"galewing_cloak":
	[
		"Galewing Cloak",
		"CLOAK",
		"LEGENDARY",
		[[&"attack", 3], [&"crit_chance", 0.05]],
		"It leans into every fall.",
		&"ranger",
		{&"extra_charged_shots": 1.0},
		"Charged volleys fire one more shot."
	],
	&"starbrim_hat":
	[
		"Starbrim Hat",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 4], [&"max_mp", 8]],
		"The stars on it are in tonight's places.",
		&"mage",
		{&"high_mana_power": 0.1},
		"Above 80% mana: +10% magic."
	],
	&"quiet_stars_robe":
	[
		"Robe of Quiet Stars",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 6], [&"max_mp", 12]],
		"Hold still and you can hear them.",
		&"mage",
		{&"mana_regen": 0.3},
		"Mana comes back 30% faster."
	],
	&"nameless_cowl":
	[
		"Nameless Cowl",
		"HEAD",
		"LEGENDARY",
		[[&"attack", 2], [&"crit_multiplier", 0.15]],
		"Whoever wore it last is still a secret.",
		&"rogue",
		{&"dodge_cooldown": -0.15},
		"You can dodge 15% more often."
	],
	&"nightweave_leathers":
	[
		"Nightweave Leathers",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 4], [&"attack", 2], [&"crit_chance", 0.06]],
		"Cut from the hour nobody saw.",
		&"rogue",
		{&"attack_speed": 0.08},
		"Melee attacks are 8% faster."
	],
	&"lanternhorn_circlet":
	[
		"Lanternhorn Circlet",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 4], [&"max_mp", 8]],
		"So the lost can find you.",
		&"summoner",
		{&"minion_duration": 0.4},
		"Spirits stay 40% longer."
	],
	&"many_voices_vestment":
	[
		"Vestment of Many Voices",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 6], [&"max_mp", 12]],
		"Every thread hums its own note.",
		&"summoner",
		{&"minion_power": 0.15},
		"Spirits deal 15% more damage."
	],
	&"eldertide_crown":
	[
		"Eldertide Crown",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 3], [&"defense", 3], [&"max_hp", 6]],
		"The forest bows first.",
		&"druid",
		{&"heal_on_kill": 0.02},
		"Kills heal 2% of your health."
	],
	&"heartgrove_robe":
	[
		"Heartgrove Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 5], [&"defense", 4], [&"max_hp", 10]],
		"Plant it and it would grow.",
		&"druid",
		{&"bloom_heal": 0.4},
		"Bloom heals 40% more."
	],
}
## Sold by Brannoc.
const SHOP: Array[StringName] = [
	&"padded_cap",
	&"fur_collar",
	&"grey_cloak",
	&"kettle_helm",
	&"scholars_cap",
	&"hunters_vest",
	&"trail_boots",
]
## Tovin's forge, like ArmorContent.RECIPES. Epics need Spirit Shards.
const RECIPES: Array[Array] = [
	[&"iron_sabatons", 2, 15, 50, {&"iron_bar": 3}],
	[&"riveted_greaves", 2, 15, 50, {&"iron_bar": 3, &"spider_silk": 1}],
	[&"studded_spaulders", 2, 15, 50, {&"iron_bar": 1, &"spider_silk": 4}],
	[&"chain_hauberk", 2, 20, 60, {&"iron_bar": 5, &"spider_silk": 2}],
	[&"adept_robe", 2, 20, 60, {&"spider_silk": 8, &"shade_essence": 1}],
	[&"steel_cuirass", 4, 60, 120, {&"steel_bar": 5, &"spider_silk": 4, &"shade_essence": 2}],
	[&"shadestitched_leathers", 4, 60, 120, {&"spider_silk": 12, &"shade_essence": 6}],
	[&"moonsilk_robe", 4, 60, 120, {&"spider_silk": 14, &"moonpetal": 3}],
	[&"obsidian_plate", 6, 200, 220, {&"obsidian_bar": 6, &"shade_essence": 4, &"spirit_shard": 3}],
	[&"voidsilk_robe", 6, 200, 220, {&"spider_silk": 24, &"shade_essence": 8, &"spirit_shard": 3}],
]
