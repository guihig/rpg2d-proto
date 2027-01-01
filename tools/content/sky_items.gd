extends RefCounted
## The gear of the Skyfold (levels 32-50) for tools/build_content.gd: tier 6, the first of
## its kind, for the levels 42-50. 36 weapons (each kind uncommon, rare and epic) and 43
## pieces of armor, with a table of their own (gear_sky). Icons: assets/_source/art/sky.txt
## (columns 16-31 of rows ICON_ROW+, in this order); looks: GearLooksSky.
##
## Balance: tier 6 starts (uncommon, main stat 59) a step above tier 5's epics (58-64), like
## every tier before: rare 73, epic 90; shots 33, 39, 46; flat stats 1.55 times tier 5's of
## the same rarity and a quarter more of the percent stats. Written by .tmp/sky2/items.py.

const TIER: int = 6
const ICON_ROW: int = 472
## Icons start in this column of the atlas (the left half is the Brass Reach's).
const ICON_COLUMN: int = 16
const ICON_COLUMNS: int = 16
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description].
const WEAPONS: Dictionary[StringName, Array] = {
	&"kite_cutter":
	[
		"Kite Cutter",
		&"sword",
		"UNCOMMON",
		[[&"attack", 59]],
		"For cutting kite lines in a hurry. It has cut other things since."
	],
	&"windmill_axe":
	[
		"Windmill Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 64], [&"move_speed", 0, -0.031]],
		"The blade off a windmill sail, on a handle. It still wants to go round."
	],
	&"tether_maul":
	[
		"Tether Maul",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 59], [&"max_hp", 39]],
		"The weight from the end of a tether rope. It held a house down once."
	],
	&"gust_knife":
	[
		"Gust Knife",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 54], [&"crit_chance", 0.046]],
		"So light that the wind steers it a little. Usually the right way."
	],
	&"sky_harpoon":
	[
		"Sky Harpoon",
		&"spear",
		"UNCOMMON",
		[[&"attack", 59]],
		"For catching driftrays. It flies straighter than anything up here."
	],
	&"cloudstaff":
	[
		"Cloudstaff",
		&"staff",
		"UNCOMMON",
		[[&"magic", 59]],
		"A staff with a little cloud caught at the top. It rains on you sometimes."
	],
	&"weathervane":
	[
		"Weathervane",
		&"rod",
		"UNCOMMON",
		[[&"magic", 59], [&"max_mp", 29]],
		"It points where the spell should go, whatever you say."
	],
	&"windchime":
	[
		"Windchime",
		&"totem",
		"UNCOMMON",
		[[&"magic", 59], [&"defense", 12]],
		"Seven chimes on a ring. They ring before the wind comes."
	],
	&"kite_shield":
	[
		"Kite Shield",
		&"shield",
		"UNCOMMON",
		[[&"defense", 46]],
		"An actual kite, stretched on a frame. It flies when you let go of it."
	],
	&"gull_bow":
	[
		"Gull Bow",
		&"bow",
		"UNCOMMON",
		[[&"shot", 33], [&"crit_chance", 0.031]],
		"White and curved like a gull's wing. The arrows scream like one."
	],
	&"winch_crossbow":
	[
		"Winch Crossbow",
		&"crossbow",
		"UNCOMMON",
		[[&"shot", 33], [&"max_hp", 29]],
		"Wound with a kite winch. It takes a while and then it is worth it."
	],
	&"feather_wand":
	[
		"Feather Wand",
		&"wand",
		"UNCOMMON",
		[[&"shot", 33], [&"max_mp", 29]],
		"One long feather from something nobody has seen whole."
	],
	&"squall_blade":
	[
		"Squall Blade",
		&"sword",
		"RARE",
		[[&"attack", 73], [&"crit_chance", 0.062]],
		"It comes on suddenly and it is gone before you know it hit."
	],
	&"thunderclap_axe":
	[
		"Thunderclap Axe",
		&"axe",
		"RARE",
		[[&"attack", 79], [&"max_hp", 46]],
		"The noise arrives a moment after the axe does."
	],
	&"anvil_cloud":
	[
		"Anvil Cloud",
		&"hammer",
		"RARE",
		[[&"attack", 73], [&"defense", 20]],
		"A storm cloud's flat top, beaten into a hammer. It rumbles."
	],
	&"updraft":
	[
		"Updraft",
		&"dagger",
		"RARE",
		[[&"attack", 68], [&"crit_chance", 0.094]],
		"A thin blade that lifts into the hand. Letting go of it is the hard part."
	],
	&"lightning_rod":
	[
		"Lightning Rod",
		&"spear",
		"RARE",
		[[&"attack", 73], [&"crit_multiplier", 0.312]],
		"A spear of copper and glass, taken off a roof on the Stair. Hold the other end."
	],
	&"raincaller":
	[
		"Raincaller",
		&"staff",
		"RARE",
		[[&"magic", 73], [&"crit_multiplier", 0.312]],
		"Rain falls on what it points at. It is very good at pointing."
	],
	&"barometer":
	[
		"Barometer",
		&"rod",
		"RARE",
		[[&"magic", 73], [&"max_hp", 54]],
		"The needle swings before a spell does. Watch the needle."
	],
	&"storm_idol":
	[
		"Storm Idol",
		&"totem",
		"RARE",
		[[&"magic", 68], [&"defense", 25], [&"max_hp", 39]],
		"A little god of the Stair carved in slate. It is in a temper."
	],
	&"thunderhead":
	[
		"Thunderhead",
		&"shield",
		"RARE",
		[[&"defense", 64], [&"max_hp", 54]],
		"Round and grey and heavy, and the air around it crackles."
	],
	&"tempest_bow":
	[
		"Tempest Bow",
		&"bow",
		"RARE",
		[[&"shot", 39], [&"crit_chance", 0.077]],
		"Strung with a line that was out in a storm for a week. It hums."
	],
	&"bolt_from_the_blue":
	[
		"Bolt from the Blue",
		&"crossbow",
		"RARE",
		[[&"shot", 39], [&"defense", 20]],
		"Nobody sees it coming. That is the whole idea."
	],
	&"static_wand":
	[
		"Static Wand",
		&"wand",
		"RARE",
		[[&"shot", 39], [&"crit_chance", 0.062]],
		"Your hair stands up when you hold it. So does theirs, after."
	],
	&"zenith_edge":
	[
		"Zenith Edge",
		&"sword",
		"EPIC",
		[[&"attack", 90], [&"crit_chance", 0.094], [&"max_hp", 54]],
		"Forged where the sun never sets. The edge never cools."
	],
	&"the_last_gust":
	[
		"The Last Gust",
		&"axe",
		"EPIC",
		[[&"attack", 96], [&"crit_multiplier", 0.39]],
		"The wind that lifted the Skyfold, they say, caught in an axe. It is still pushing."
	],
	&"skyfall_maul":
	[
		"Skyfall Maul",
		&"hammer",
		"EPIC",
		[[&"attack", 90], [&"max_hp", 90], [&"defense", 20]],
		"Light going up, heavier than an island coming down."
	],
	&"halo_knife":
	[
		"Halo Knife",
		&"dagger",
		"EPIC",
		[[&"attack", 85], [&"crit_chance", 0.125], [&"crit_multiplier", 0.312]],
		"A ring of gold for a guard. It shines on what it cuts."
	],
	&"sunspear":
	[
		"Sunspear",
		&"spear",
		"EPIC",
		[[&"attack", 90], [&"move_speed", 0, 0.046], [&"crit_chance", 0.062]],
		"A ray of Zenith's sun, held still long enough to put a handle on."
	],
	&"eye_of_calm":
	[
		"Eye of Calm",
		&"staff",
		"EPIC",
		[[&"magic", 90], [&"max_mp", 76], [&"crit_chance", 0.062]],
		"The quiet in the middle of a storm, in a staff. Around it, the storm."
	],
	&"compass_rose":
	[
		"Compass Rose",
		&"rod",
		"EPIC",
		[[&"magic", 90], [&"max_hp", 68], [&"max_mp", 54]],
		"It knows every direction at once and picks the worst one for them."
	],
	&"weathercock":
	[
		"Weathercock",
		&"totem",
		"EPIC",
		[[&"magic", 85], [&"defense", 37], [&"max_hp", 68]],
		"A golden cock off the top of the Rod. It crows before lightning."
	],
	&"sunshield":
	[
		"Sunshield",
		&"shield",
		"EPIC",
		[[&"defense", 84], [&"max_hp", 105]],
		"Polished so bright the arrows look away."
	],
	&"horizon":
	[
		"Horizon",
		&"bow",
		"EPIC",
		[[&"shot", 46], [&"crit_chance", 0.094], [&"crit_multiplier", 0.312]],
		"As long as you can see. The arrows go about that far."
	],
	&"hailstorm":
	[
		"Hailstorm",
		&"crossbow",
		"EPIC",
		[[&"shot", 46], [&"crit_multiplier", 0.547]],
		"It shoots ice, a lot of it, and all of it hurts."
	],
	&"polestar":
	[
		"Polestar",
		&"wand",
		"EPIC",
		[[&"shot", 46], [&"max_mp", 76], [&"crit_chance", 0.077]],
		"The one star that holds still, on a wand. Point it and it stays pointed."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"gustplate_helm":
	[
		"Gustplate Helm",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 31]],
		"Plate with slots that whistle in the wind. You hear yourself coming."
	],
	&"gustplate_pauldrons":
	[
		"Gustplate Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 26]],
		"Wide and flat, to keep you on the ground in a gale."
	],
	&"gustplate_plate":
	[
		"Gustplate Plate",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 56], [&"max_hp", 29]],
		"Kitewharf's guards wear it. It is weighted at the hem so they don't blow off the quay."
	],
	&"gustplate_greaves":
	["Gustplate Greaves", "LEGS", "UNCOMMON", [[&"defense", 31]], "Heavy at the shin, on purpose."],
	&"gustplate_boots":
	[
		"Gustplate Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 26]],
		"Iron soles. Up here, that is a kindness."
	],
	&"kiterunner_cap":
	[
		"Kiterunner's Cap",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 14], [&"attack", 8], [&"crit_chance", 0.031]],
		"Tied under the chin. Everyone who didn't tie it has lost one."
	],
	&"kiterunner_mantle":
	[
		"Kiterunner's Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 14], [&"attack", 8], [&"max_hp", 19]],
		"Kite silk, doubled. It snaps in the wind like a sail."
	],
	&"kiterunner_apron":
	[
		"Kiterunner's Apron",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 31], [&"attack", 12], [&"max_hp", 29]],
		"Pockets for line, pegs and a knife to cut it all loose."
	],
	&"kiterunner_trousers":
	[
		"Kiterunner's Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 19], [&"attack", 8], [&"max_hp", 22]],
		"Tight at the ankle, so the wind can't get in and lift you."
	],
	&"kiterunner_boots":
	[
		"Kiterunner's Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 14], [&"attack", 5], [&"move_speed", 0, 0.031]],
		"Soft, for running along a ridge with a kite pulling at you."
	],
	&"windsock_cloak":
	[
		"Windsock Cloak",
		"CLOAK",
		"UNCOMMON",
		[[&"defense", 12], [&"max_hp", 29]],
		"Striped and long. You can tell the wind by it, and so can your friends."
	],
	&"stormplate_helm":
	[
		"Stormplate Helm",
		"HEAD",
		"RARE",
		[[&"defense", 39], [&"max_hp", 39]],
		"Grey steel with a copper crest that takes the lightning so you don't."
	],
	&"stormplate_pauldrons":
	[
		"Stormplate Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 36], [&"attack", 8]],
		"Rain runs off them in sheets. So does most else."
	],
	&"stormplate_plate":
	[
		"Stormplate Plate",
		"CHEST",
		"RARE",
		[[&"defense", 70], [&"attack", 12], [&"max_hp", 53]],
		"The Rodkeepers forge it on the top step, in the storm, on purpose."
	],
	&"stormplate_greaves":
	[
		"Stormplate Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 43], [&"max_hp", 39]],
		"Copper at the knee, to carry the strike down into the rock."
	],
	&"stormplate_sabatons":
	[
		"Stormplate Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 36], [&"max_hp", 29]],
		"Grounded. You can feel it in your teeth."
	],
	&"cloudstrider_hood":
	[
		"Cloudstrider Hood",
		"HEAD",
		"RARE",
		[[&"defense", 25], [&"attack", 12], [&"crit_chance", 0.062]],
		"Damp as a cloud on the inside, cool as one on the outside."
	],
	&"cloudstrider_mantle":
	[
		"Cloudstrider Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 25], [&"attack", 14], [&"crit_chance", 0.031]],
		"Mistfox fur at the collar. It goes white in the rain."
	],
	&"cloudstrider_leathers":
	[
		"Cloudstrider Leathers",
		"CHEST",
		"RARE",
		[[&"defense", 51], [&"attack", 19], [&"max_hp", 39]],
		"Made for walking on the Gardens, where the ground is sometimes cloud."
	],
	&"cloudstrider_leggings":
	[
		"Cloudstrider Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 31], [&"attack", 12], [&"crit_chance", 0.031]],
		"They don't get wet. Nobody up here knows why."
	],
	&"cloudstrider_boots":
	[
		"Cloudstrider Boots",
		"FEET",
		"RARE",
		[[&"defense", 25], [&"attack", 8], [&"move_speed", 0, 0.062]],
		"Light enough that a cloud would hold you, nearly."
	],
	&"skyscribe_hat":
	[
		"Skyscribe's Hat",
		"HEAD",
		"RARE",
		[[&"magic", 12], [&"max_mp", 39]],
		"The scribes who chart the islands wear these. The brim keeps the sun off the map."
	],
	&"skyscribe_mantle":
	[
		"Skyscribe's Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 12], [&"defense", 19]],
		"Covered in little compass roses, all of them right."
	],
	&"skyscribe_coat":
	[
		"Skyscribe's Coat",
		"CHEST",
		"RARE",
		[[&"magic", 25], [&"defense", 39], [&"max_hp", 45]],
		"Ink-stained at the cuffs. The ink is the color of the sky."
	],
	&"skyscribe_hose":
	[
		"Skyscribe's Hose",
		"LEGS",
		"RARE",
		[[&"magic", 12], [&"defense", 25], [&"max_hp", 22]],
		"For long walks with a map, and longer waits for the clouds to clear."
	],
	&"skyscribe_shoes":
	[
		"Skyscribe's Shoes",
		"FEET",
		"RARE",
		[[&"magic", 8], [&"defense", 12], [&"move_speed", 0, 0.046]],
		"Soft, for walking on maps."
	],
	&"stormfront_cape":
	[
		"Stormfront Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 25], [&"max_hp", 45]],
		"Grey and heavy and it arrives a moment before you do."
	],
	&"halcyon_helm":
	[
		"Halcyon Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 51], [&"max_hp", 67]],
		"Gold and calm. Storms go quiet around it, a little."
	],
	&"halcyon_pauldrons":
	[
		"Halcyon Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 45], [&"attack", 14], [&"max_hp", 39]],
		"Wings of gold at the shoulder. They are only for show, mostly."
	],
	&"halcyon_plate":
	[
		"Halcyon Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 96], [&"attack", 19], [&"max_hp", 88]],
		"Made at Zenith, in the sun that never sets. It is always warm."
	],
	&"halcyon_legplates":
	[
		"Halcyon Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 57], [&"max_hp", 67]],
		"They shine like the edge of a cloud with the sun behind it."
	],
	&"halcyon_sabatons":
	[
		"Halcyon Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 45], [&"max_hp", 60]],
		"Every step rings, like walking on a bell."
	],
	&"galewalker_hood":
	[
		"Galewalker Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 31], [&"attack", 14], [&"crit_chance", 0.077]],
		"Feathers sewn on in rows. They lift in a wind and so, a little, do you."
	],
	&"galewalker_spaulders":
	[
		"Galewalker Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 31], [&"attack", 19], [&"crit_chance", 0.031]],
		"Stormgoat fleece over leather. The wind cannot find a way in."
	],
	&"galewalker_jerkin":
	[
		"Galewalker Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 67], [&"attack", 26], [&"max_hp", 67]],
		"The Open Blue's hunters wear these, out where there is nothing to hold on to."
	],
	&"galewalker_leggings":
	[
		"Galewalker Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 43], [&"attack", 14], [&"crit_chance", 0.046]],
		"For jumping between islands. Don't miss."
	],
	&"galewalker_boots":
	[
		"Galewalker Boots",
		"FEET",
		"EPIC",
		[[&"defense", 31], [&"attack", 12], [&"move_speed", 0, 0.077]],
		"Each step is a little longer than it should be."
	],
	&"starweave_hood":
	[
		"Starweave Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 19], [&"defense", 14], [&"crit_chance", 0.046]],
		"Woven at night at Zenith, where you can see every star at once."
	],
	&"starweave_mantle":
	[
		"Starweave Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 19], [&"defense", 19], [&"max_mp", 60]],
		"Little stars in the weave. They come out at dusk."
	],
	&"starweave_robe":
	[
		"Starweave Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 34], [&"defense", 56], [&"max_hp", 74]],
		"Dark blue, with the stars in the right places. A scribe checked."
	],
	&"starweave_leggings":
	[
		"Starweave Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 19], [&"defense", 31], [&"max_hp", 39]],
		"They hang still, even in a gale."
	],
	&"starweave_slippers":
	[
		"Starweave Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 12], [&"defense", 25], [&"move_speed", 0, 0.062]],
		"You leave footprints of light, for a moment."
	],
	&"skyveil_cape":
	[
		"Skyveil Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 36], [&"max_hp", 67], [&"crit_chance", 0.031]],
		"Blue as the Open Blue. Against the sky you are hard to see."
	],
}
## Sold in Kitewharf, after the potions and arrows.
const SHOP: Array[StringName] = [
	&"kite_cutter",
	&"gust_knife",
	&"sky_harpoon",
	&"cloudstaff",
	&"windchime",
	&"gull_bow",
	&"feather_wand",
	&"gustplate_helm",
	&"kiterunner_apron",
	&"windsock_cloak",
]
const ISLE: Dictionary = {&"skyiron_bar": 3, &"skystone": 4, &"obdurite_bar": 1}
const STAIR: Dictionary = {&"skyiron_bar": 4, &"skystone": 6, &"zephyrite_bar": 1}
const ZENITH: Dictionary = {&"zephyrite_bar": 4, &"windglass": 1, &"spinel": 1}
## Kitewharf's smith's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"windmill_axe", 40, 5600, 5800, ISLE],
	[&"gust_knife", 40, 5600, 5800, ISLE],
	[&"cloudstaff", 40, 5600, 5800, ISLE],
	[&"windchime", 40, 5600, 5800, ISLE],
	[&"gull_bow", 40, 5600, 5800, ISLE],
	[&"feather_wand", 40, 5600, 5800, ISLE],
	[&"gustplate_helm", 40, 5600, 5800, ISLE],
	[&"gustplate_pauldrons", 40, 5600, 5800, ISLE],
	[&"gustplate_plate", 40, 5600, 5800, ISLE],
	[&"gustplate_greaves", 40, 5600, 5800, ISLE],
	[&"gustplate_boots", 40, 5600, 5800, ISLE],
	[&"squall_blade", 43, 6800, 6600, STAIR],
	[&"thunderclap_axe", 43, 6800, 6600, STAIR],
	[&"anvil_cloud", 43, 6800, 6600, STAIR],
	[&"updraft", 43, 6800, 6600, STAIR],
	[&"lightning_rod", 43, 6800, 6600, STAIR],
	[&"raincaller", 43, 6800, 6600, STAIR],
	[&"barometer", 43, 6800, 6600, STAIR],
	[&"storm_idol", 43, 6800, 6600, STAIR],
	[&"thunderhead", 43, 6800, 6600, STAIR],
	[&"tempest_bow", 43, 6800, 6600, STAIR],
	[&"bolt_from_the_blue", 43, 6800, 6600, STAIR],
	[&"static_wand", 43, 6800, 6600, STAIR],
	[&"stormplate_helm", 43, 6800, 6600, STAIR],
	[&"stormplate_pauldrons", 43, 6800, 6600, STAIR],
	[&"stormplate_plate", 43, 6800, 6600, STAIR],
	[&"stormplate_greaves", 43, 6800, 6600, STAIR],
	[&"stormplate_sabatons", 43, 6800, 6600, STAIR],
	[&"zenith_edge", 46, 8400, 7600, ZENITH],
	[&"the_last_gust", 46, 8400, 7600, ZENITH],
	[&"skyfall_maul", 46, 8400, 7600, ZENITH],
	[&"halo_knife", 46, 8400, 7600, ZENITH],
	[&"sunspear", 46, 8400, 7600, ZENITH],
	[&"eye_of_calm", 46, 8400, 7600, ZENITH],
	[&"compass_rose", 46, 8400, 7600, ZENITH],
	[&"weathercock", 46, 8400, 7600, ZENITH],
	[&"sunshield", 46, 8400, 7600, ZENITH],
	[&"horizon", 46, 8400, 7600, ZENITH],
	[&"hailstorm", 46, 8400, 7600, ZENITH],
	[&"polestar", 46, 8400, 7600, ZENITH],
	[&"halcyon_helm", 46, 8400, 7600, ZENITH],
	[&"halcyon_pauldrons", 46, 8400, 7600, ZENITH],
	[&"halcyon_plate", 46, 8400, 7600, ZENITH],
	[&"halcyon_legplates", 46, 8400, 7600, ZENITH],
	[&"halcyon_sabatons", 46, 8400, 7600, ZENITH],
]
## The workbench's: the light armor.
const PELT: Dictionary = {&"mistfox_pelt": 4, &"skystone": 3}
const FLEECE: Dictionary = {&"stormgoat_fleece": 5, &"windglass": 1, &"skyiron_bar": 1}
const BENCH: Array[Array] = [
	[&"kiterunner_cap", 38, 5600, 5800, PELT],
	[&"kiterunner_mantle", 38, 5600, 5800, PELT],
	[&"kiterunner_apron", 38, 5600, 5800, PELT],
	[&"kiterunner_trousers", 38, 5600, 5800, PELT],
	[&"kiterunner_boots", 38, 5600, 5800, PELT],
	[&"windsock_cloak", 38, 5600, 5800, PELT],
	[&"cloudstrider_hood", 42, 6800, 6600, FLEECE],
	[&"cloudstrider_mantle", 42, 6800, 6600, FLEECE],
	[&"cloudstrider_leathers", 42, 6800, 6600, FLEECE],
	[&"cloudstrider_leggings", 42, 6800, 6600, FLEECE],
	[&"cloudstrider_boots", 42, 6800, 6600, FLEECE],
]


## Saves the weapons (the armor comes with every other look: armor_content.gd).
static func build_weapons(
	builder: Object, affixes: AffixPool, items: Dictionary[StringName, ItemData]
) -> void:
	var index: int = 0
	for id: StringName in WEAPONS:
		var def: Array = WEAPONS[id]
		var shield: bool = def[1] == &"shield"
		var values: Dictionary = {
			"id": id,
			"name": def[0],
			"icon": Vector2i(ICON_COLUMN + index % ICON_COLUMNS, ICON_ROW + index / ICON_COLUMNS),
			"rarity": ItemData.Rarity[def[2]],
			"slot": EquipmentData.Slot.OFFHAND if shield else EquipmentData.Slot.WEAPON,
			"type": def[1],
			"tier": TIER,
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
		}
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		index += 1
