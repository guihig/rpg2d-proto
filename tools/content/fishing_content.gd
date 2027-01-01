extends RefCounted
## Fishing for tools/build_content.gd: the fish, the rods, the waters they are caught
## in (FishingData in data/gathering/fish_*.tres) and the quests. Where each water is:
## FISHING in the layouts.
##
## Balance: a catch takes about 6 seconds with the old rod (a cast, 2-6 seconds of
## waiting, the hook) and the next one is right there, so it pays two thirds of the XP of
## a vein of its level. One bite in eight is a big one:
## three fish and twice the XP, if the line holds. Eels, cinderfins and carp always fight.

const ROW: int = 144
## [id, name, rarity, value, text], in the order of the icons.
const FISH: Array[Array] = [
	[&"meadow_dace", "Meadow Dace", 0, 4, "Small, quick, and curious to a fault."],
	[&"strand_herring", "Strand Herring", 0, 5, "Where there is one, there were a thousand."],
	[&"moon_eel", "Moon Eel", 2, 20, "It holds a little of last night's light."],
	[&"mudwhisker", "Mudwhisker", 1, 10, "Tastes the whole marsh before it bites."],
	[&"cinderfin", "Cinderfin", 2, 30, "Hot to the touch. Hold it by the tail."],
	[&"salt_snapper", "Salt Snapper", 1, 20, "Red with temper."],
	[&"sweetwater_perch", "Sweetwater Perch", 1, 24, "Striped like the shade it lives in."],
	[&"blind_carp", "Blind Carp", 2, 50, "It has never seen the sun. It asks for no pity."],
]
## The Skerrows' own; their icons stand behind the rods'.
const SKERRY_FISH: Array[Array] = [
	[&"peat_trout", "Peat Trout", 0, 7, "Brown water, brown fish, bright mood."],
	[&"storm_cod", "Storm Cod", 1, 18, "It bites best when you should be at home."],
]
## Those that bite beside a water's main fish; their icons have the next row.
const MORE_FISH: Array[Array] = [
	[&"old_pike", "Old Pike", 2, 22, "Older than the wall, and twice as stubborn."],
	[&"dusk_loach", "Dusk Loach", 1, 8, "It comes out when the ducks go in."],
	[&"silver_sprat", "Silver Sprat", 0, 3, "One is a snack. A hundred is a sunrise."],
	[&"sand_flounder", "Sand Flounder", 1, 10, "Both eyes on you."],
	[&"ink_squid", "Ink Squid", 2, 24, "It writes one word, over and over."],
	[&"lantern_guppy", "Lantern Guppy", 1, 9, "Small light, big opinion."],
	[&"marsh_crayfish", "Marsh Crayfish", 0, 7, "It walked onto the hook by itself."],
	[&"reed_gar", "Reed Gar", 2, 32, "A log with teeth."],
	[&"ember_ray", "Ember Ray", 3, 60, "It flies through the lava like a kite."],
	[&"skerry_lobster", "Skerry Lobster", 1, 20, "Blue until the pot, furious until the end."],
	[&"thunder_skate", "Thunder Skate", 2, 38, "Don't hold it with wet hands."],
	[&"amber_shrimp", "Amber Shrimp", 0, 9, "The coast is made of these."],
	[&"sailback", "Sailback", 2, 50, "It jumps to look at who is pulling."],
	[&"sunscale", "Sunscale", 2, 55, "The palm pools' only coin."],
	[&"crown_carp", "Crowned Carp", 3, 110, "The others make way for it."],
]
## The Greenmaw's; their icons are in MAW_ROW, from MAW_CELL on.
const MAW_FISH: Array[Array] = [
	[&"snapleaf", "Snapleaf", 0, 9, "A leaf that bites. A bite that swims."],
	[&"petal_betta", "Petal Betta", 1, 16, "It dresses for the occasion."],
	[&"glass_catfish", "Glass Catfish", 1, 26, "You can read the bill through it."],
	[&"river_elder", "River Elder", 3, 95, "It was here before the stairs."],
]
const MAW_ROW: int = 209
const MAW_CELL: int = 12
## The Russet Marches', from the same column of MARCHES_ROW.
const MARCHES_FISH: Array[Array] = [
	[&"weir_salmon", "Weir Salmon", 1, 38, "It goes up. That's all it wants."],
	[&"leafback", "Leafback", 2, 70, "Half the leaves on that pond are watching you."],
	[&"moat_tench", "Moat Tench", 1, 50, "Loyal to whoever holds the bridge."],
	[&"herald_sturgeon", "Herald Sturgeon", 3, 180, "It announces itself. Hold on to the rod."],
]
const MARCHES_ROW: int = 265
## The Rimelands', from the same column of RIME_ROW.
const RIME_FISH: Array[Array] = [
	[&"rime_char", "Rime Char", 1, 40, "Red as a nose. It isn't cold. It just looks it."],
	[
		&"glass_pike",
		"Glass Pike",
		1,
		54,
		"You can see what it had for lunch. It was a smaller pike."
	],
	[&"lamp_burbot", "Lamp Burbot", 2, 84, "It keeps the light on for somebody."],
	[&"old_frostbeard", "Old Frostbeard", 3, 200, "Older than the ice. It remembers a summer."],
]
const RIME_ROW: int = 313
## The Undertide's, from the same column of TIDE_ROW.
const TIDE_FISH: Array[Array] = [
	[
		&"reef_wrasse",
		"Reef Wrasse",
		1,
		50,
		"It changes color when you name it. Pick a name it likes."
	],
	[
		&"pearl_ray",
		"Pearl Ray",
		2,
		82,
		"It glides. Everything else in the bucket merely lies there."
	],
	[&"rust_grouper", "Rust Grouper", 2, 116, "Leaves orange fingerprints on whoever holds it."],
	[
		&"nobodys_supper",
		"Nobody's Supper",
		3,
		260,
		"It has caught more fishermen than the other way around."
	],
]
const TIDE_ROW: int = 343
const TIDE_CELL: int = 12
## The Duskmere's, from the first column of DUSK_ROW.
const DUSK_FISH: Array[Array] = [
	[&"lampfish", "Lampfish", 1, 140, "It carries its own light. It will not share it."],
	[&"mothcarp", "Mothcarp", 2, 170, "It rises to anything bright, and it is always sorry."],
	[&"glass_eel", "Glass Eel", 2, 220, "You can see right through it. It prefers you didn't."],
	[&"stillfin", "Stillfin", 3, 300, "It has never once made a splash. It isn't going to start."],
]
const DUSK_ROW: int = 402
## The Brass Reach's, from the first column of BRASS_ROW.
const BRASS_FISH: Array[Array] = [
	[&"canal_perch", "Canal Perch", 2, 200, "Green about the gills. Everything in the cuts is."],
	[&"soot_loach", "Soot Loach", 2, 240, "It lives in the warm runoff. It tastes of chimney."],
	[
		&"slickfin",
		"Slickfin",
		3,
		300,
		"It slides out of your hands, the net, the pan and the plate."
	],
	[&"scald_char", "Scald Char", 3, 380, "It swims where the water boils. It comes out cooked."],
]
const BRASS_ROW: int = 470
## Giantsfall's, from the first column of GIANT_ROW.
const GIANT_FISH: Array[Array] = [
	[&"rib_carp", "Rib Carp", 2, 230, "It grows in the rain that stands between the ribs. Bony."],
	[&"moor_eel", "Moor Eel", 2, 270, "Pink as marrow. It sleeps in the peat and dreams of eels."],
	[
		&"socket_trout",
		"Socket Trout",
		3,
		340,
		"From the dark water of the Eye. It looks back at you."
	],
	[&"pulsefin", "Pulsefin", 3, 420, "It swims in time with the heart. Everything here does."],
]
const GIANT_ROW: int = 186
## The Skyfold's, from column SKY_COLUMN of GIANT_ROW.
const SKY_FISH: Array[Array] = [
	[
		&"kitefin",
		"Kitefin",
		2,
		290,
		"Its fins are as wide as a kite's. In a high wind it leaves the pond."
	],
	[
		&"cloud_carp",
		"Cloud Carp",
		2,
		330,
		"White and soft and nearly see-through. It swims in rain that never fell."
	],
	[&"storm_pike", "Storm Pike", 3, 400, "It strikes like lightning, and it is charged like it."],
	[
		&"sunscale",
		"Sunscale",
		3,
		480,
		"Gold all over. It has never seen night and does not want to."
	],
]
const SKY_COLUMN: int = 16
## Water -> [fish, fishing level, xp, weight next to the main fish's 100, always fights,
## strength, only at night].
const ALSO: Dictionary[StringName, Array] = {
	&"fish_dace":
	[
		[&"silver_sprat", 1, 10, 25.0, false, 1.0, false],
		[&"dusk_loach", 3, 22, 45.0, false, 1.1, true],
		[&"old_pike", 5, 60, 7.0, true, 1.5, false],
	],
	&"fish_herring":
	[
		[&"silver_sprat", 2, 12, 45.0, false, 1.0, false],
		[&"sand_flounder", 4, 26, 28.0, false, 1.1, false],
		[&"ink_squid", 6, 55, 18.0, true, 1.4, true],
	],
	&"fish_moon_eel": [[&"lantern_guppy", 4, 26, 60.0, false, 1.0, true]],
	&"fish_trout":
	[
		[&"marsh_crayfish", 5, 24, 35.0, false, 1.0, false],
		[&"lantern_guppy", 4, 26, 40.0, false, 1.0, true],
		[&"reed_gar", 8, 80, 7.0, true, 1.7, false],
	],
	&"fish_mudwhisker":
	[
		[&"marsh_crayfish", 5, 28, 45.0, false, 1.0, false],
		[&"reed_gar", 8, 80, 10.0, true, 1.7, false],
	],
	&"fish_cinderfin": [[&"ember_ray", 9, 130, 8.0, true, 1.9, false]],
	&"fish_cod":
	[
		[&"skerry_lobster", 8, 60, 30.0, false, 1.5, false],
		[&"ink_squid", 7, 58, 18.0, true, 1.4, true],
		[&"thunder_skate", 10, 110, 9.0, true, 1.8, false],
	],
	&"fish_snapper":
	[
		[&"amber_shrimp", 8, 45, 50.0, false, 1.0, false],
		[&"sailback", 11, 140, 8.0, true, 1.9, false],
	],
	&"fish_perch":
	[
		[&"amber_shrimp", 10, 50, 25.0, false, 1.0, false],
		[&"sunscale", 12, 150, 8.0, true, 1.9, false],
	],
	&"fish_snapleaf":
	[
		[&"petal_betta", 7, 42, 30.0, false, 1.1, false],
		[&"lantern_guppy", 5, 28, 30.0, false, 1.0, true],
		[&"reed_gar", 9, 85, 6.0, true, 1.7, false],
	],
	&"fish_glasscat":
	[
		[&"marsh_crayfish", 8, 34, 30.0, false, 1.0, false],
		[&"river_elder", 12, 200, 8.0, true, 2.0, false],
	],
	&"fish_carp": [[&"crown_carp", 13, 240, 8.0, true, 2.1, false]],
	&"fish_salmon": [[&"leafback", 16, 170, 25.0, false, 1.5, false]],
	&"fish_tench":
	[
		[&"leafback", 16, 170, 15.0, false, 1.5, false],
		[&"herald_sturgeon", 21, 480, 8.0, true, 2.4, false],
	],
	&"fish_pike":
	[
		[&"lamp_burbot", 19, 210, 20.0, true, 1.7, false],
		[&"old_frostbeard", 22, 500, 7.0, false, 2.5, false],
	],
	&"fish_burbot": [[&"old_frostbeard", 22, 500, 12.0, false, 2.5, false]],
	&"fish_ray": [[&"reef_wrasse", 17, 165, 30.0, false, 1.6, false]],
	&"fish_grouper": [[&"nobodys_supper", 26, 540, 8.0, true, 2.6, false]],
	&"fish_supper": [[&"rust_grouper", 24, 300, 90.0, false, 1.8, false]],
	&"fish_mothcarp": [[&"lampfish", 22, 300, 30.0, false, 2.0, false]],
	&"fish_stillfin": [[&"glass_eel", 28, 430, 20.0, true, 2.4, true]],
}
## [id, name, rarity, value, speed, chance of one more, other finds, stands lava, text]
const RODS: Array[Array] = [
	[&"old_rod", "Old Rod", 0, 1, 1.0, 0.0, 1.0, false, "A stick, a string and some hope."],
	[&"ringed_rod", "Ringed Rod", 1, 22, 1.2, 0.0, 1.5, false, "Iron rings. The line runs free."],
	[
		&"steel_rod",
		"Steel Rod",
		2,
		65,
		1.35,
		0.1,
		2.0,
		false,
		"It bends, and it always comes back."
	],
	[&"obsidian_rod", "Obsidian Rod", 3, 150, 1.5, 0.2, 3.0, true, "Made to be held over a fire."],
	[
		&"red_gold_rod",
		"Red Gold Rod",
		3,
		400,
		1.65,
		0.3,
		4.0,
		true,
		"Fish come up just to look at it."
	],
	[
		&"kingsilver_rod",
		"Kingsilver Rod",
		3,
		780,
		1.8,
		0.4,
		5.0,
		true,
		"The line lands without a ripple. So does the fish."
	],
	[
		&"nadir_rod",
		"Nadir Rod",
		3,
		1600,
		1.95,
		0.5,
		6.0,
		true,
		"The hook finds the bottom by itself, and asks around."
	],
	[
		&"obdurite_rod",
		"Obdurite Rod",
		3,
		3200,
		2.1,
		0.6,
		7.0,
		true,
		"It does not bend. The fish does."
	],
]
## Drawn away from the others.
const ROD_ICONS: Dictionary[StringName, Vector2i] = {
	&"kingsilver_rod": Vector2i(13, 272),
	&"nadir_rod": Vector2i(13, 353),
	&"obdurite_rod": Vector2i(13, 471),
}
## For the forges: [output, blacksmithing level, gold, xp, {material: count}].
const HAVEN_RODS: Array[Array] = [
	[&"ringed_rod", 1, 10, 40, {&"iron_bar": 1, &"spider_silk": 4}],
	[&"steel_rod", 4, 40, 100, {&"steel_bar": 2, &"spider_silk": 6}],
	[&"obsidian_rod", 6, 130, 200, {&"obsidian_bar": 2, &"spider_silk": 8, &"garnet": 1}],
]
const PORT_RODS: Array[Array] = [
	[&"red_gold_rod", 11, 360, 500, {&"red_gold_bar": 2, &"spider_silk": 12, &"opal": 1}],
]
const BIG_CHANCE: float = 0.12
const HOME: Vector2i = Vector2i(4, 14)
const AMBER: Vector2i = Vector2i(25, 70)
const MARCHES: Vector2i = Vector2i(50, 120)
const RIME: Vector2i = Vector2i(55, 125)
const TIDE: Vector2i = Vector2i(80, 170)
const DUSK: Vector2i = Vector2i(100, 210)
const BRASS: Vector2i = Vector2i(130, 260)
const GIANT: Vector2i = Vector2i(150, 290)
const SKY: Vector2i = Vector2i(170, 320)
## [id, fish, fishing level, xp, chance of a fight, strength, gem, gold, bag, light]
const WATERS: Array[Array] = [
	[&"fish_dace", &"meadow_dace", 1, 10, BIG_CHANCE, 1.0, &"garnet", HOME, &"linen_pouch"],
	[&"fish_herring", &"strand_herring", 2, 13, BIG_CHANCE, 1.0, &"garnet", HOME, &"linen_pouch"],
	[&"fish_moon_eel", &"moon_eel", 4, 34, 1.0, 1.3, &"garnet", HOME, &"linen_pouch"],
	[&"fish_trout", &"peat_trout", 4, 22, BIG_CHANCE, 1.1, &"garnet", HOME, &"linen_pouch"],
	[&"fish_mudwhisker", &"mudwhisker", 5, 32, BIG_CHANCE, 1.2, &"garnet", HOME, &"linen_pouch"],
	[&"fish_cinderfin", &"cinderfin", 7, 66, 1.0, 1.6, &"garnet", HOME, &"travelers_satchel"],
	[&"fish_snapleaf", &"snapleaf", 5, 28, BIG_CHANCE, 1.1, &"garnet", HOME, &"linen_pouch"],
	[
		&"fish_glasscat",
		&"glass_catfish",
		9,
		66,
		BIG_CHANCE,
		1.4,
		&"opal",
		AMBER,
		&"travelers_satchel"
	],
	[&"fish_cod", &"storm_cod", 7, 55, 0.2, 1.5, &"garnet", HOME, &"travelers_satchel"],
	[
		&"fish_snapper",
		&"salt_snapper",
		8,
		55,
		BIG_CHANCE,
		1.4,
		&"opal",
		AMBER,
		&"travelers_satchel"
	],
	[
		&"fish_perch",
		&"sweetwater_perch",
		10,
		70,
		BIG_CHANCE,
		1.4,
		&"opal",
		AMBER,
		&"travelers_satchel"
	],
	[&"fish_carp", &"blind_carp", 11, 120, 1.0, 1.9, &"opal", AMBER, &"delvers_pack"],
	[&"fish_salmon", &"weir_salmon", 14, 120, 0.2, 1.6, &"jacinth", MARCHES, &"delvers_pack"],
	[&"fish_tench", &"moat_tench", 18, 180, BIG_CHANCE, 1.7, &"jacinth", MARCHES, &"delvers_pack"],
	[&"fish_char", &"rime_char", 14, 125, 0.2, 1.6, &"jacinth", RIME, &"delvers_pack"],
	[&"fish_pike", &"glass_pike", 17, 175, BIG_CHANCE, 1.8, &"jacinth", RIME, &"delvers_pack"],
	[&"fish_burbot", &"lamp_burbot", 20, 215, 0.25, 1.7, &"jacinth", RIME, &"delvers_pack"],
	[&"fish_wrasse", &"reef_wrasse", 16, 155, 0.2, 1.7, &"jacinth", TIDE, &"delvers_pack"],
	[&"fish_ray", &"pearl_ray", 19, 210, 0.2, 1.8, &"jacinth", TIDE, &"delvers_pack"],
	[&"fish_grouper", &"rust_grouper", 23, 290, 0.25, 1.9, &"aquamarine", TIDE, &"delvers_pack"],
	[&"fish_supper", &"nobodys_supper", 26, 560, 1.0, 2.6, &"aquamarine", TIDE, &"delvers_pack"],
	[&"fish_lampfish", &"lampfish", 22, 300, 0.2, 2.0, &"sunstone", DUSK, &"delvers_pack"],
	[&"fish_mothcarp", &"mothcarp", 25, 360, 0.25, 2.1, &"sunstone", DUSK, &"delvers_pack"],
	[&"fish_glasseel", &"glass_eel", 28, 430, 1.0, 2.4, &"sunstone", DUSK, &"delvers_pack"],
	[&"fish_stillfin", &"stillfin", 30, 520, 0.25, 2.6, &"sunstone", DUSK, &"delvers_pack"],
	[&"fish_canalperch", &"canal_perch", 25, 380, 0.2, 2.1, &"spinel", BRASS, &"delvers_pack"],
	[&"fish_sootloach", &"soot_loach", 28, 450, 0.25, 2.3, &"spinel", BRASS, &"delvers_pack"],
	[&"fish_slickfin", &"slickfin", 31, 540, 0.25, 2.5, &"spinel", BRASS, &"delvers_pack"],
	[&"fish_scaldchar", &"scald_char", 34, 640, 1.0, 2.8, &"spinel", BRASS, &"delvers_pack"],
	[&"fish_ribcarp", &"rib_carp", 28, 470, 0.2, 2.3, &"spinel", GIANT, &"delvers_pack"],
	[&"fish_mooreel", &"moor_eel", 31, 560, 0.25, 2.5, &"spinel", GIANT, &"delvers_pack"],
	[&"fish_sockettrout", &"socket_trout", 34, 660, 0.25, 2.7, &"spinel", GIANT, &"delvers_pack"],
	[&"fish_pulsefin", &"pulsefin", 37, 760, 1.0, 3.0, &"spinel", GIANT, &"delvers_pack"],
	[&"fish_kitefin", &"kitefin", 38, 860, 0.2, 3.1, &"spinel", SKY, &"delvers_pack"],
	[&"fish_cloudcarp", &"cloud_carp", 41, 960, 0.25, 3.3, &"spinel", SKY, &"delvers_pack"],
	[&"fish_stormpike", &"storm_pike", 44, 1060, 1.0, 3.5, &"windglass", SKY, &"delvers_pack"],
	[&"fish_sunscale", &"sunscale", 47, 1180, 0.25, 3.7, &"windglass", SKY, &"delvers_pack"],
]
## A soft light where it is dark: water -> color.
const GLOW: Dictionary[StringName, Color] = {
	&"fish_moon_eel": Color(0.6, 0.8, 1.0, 0.7),
	&"fish_carp": Color(0.6, 0.9, 1.0, 0.5),
	&"fish_lampfish": Color(1.0, 0.8, 0.45, 0.6),
}
const NIGHT_ONLY: Array[StringName] = [&"fish_moon_eel"]
const HOT: Array[StringName] = [&"fish_cinderfin", &"fish_scaldchar"]
const COLLECT: int = QuestObjective.Kind.COLLECT
const CRAFT: int = QuestObjective.Kind.CRAFT
const ANGLER: String = "Old Tarn"
## Same form as MiningContent.QUESTS.
const QUESTS: Dictionary[StringName, Array] = {
	&"angler_1_dace":
	[
		"Something for the Pan",
		ANGLER,
		[],
		[[COLLECT, &"meadow_dace", 4, "Meadow dace"]],
		[
			"Forty years I fished that pond. Now my knees say no.",
			"You have a rod, don't you? Cast where the water makes rings. West of town.",
			"When the float goes under, pull. Not before. Four dace, if you'd be so kind."
		],
		["Four dace. The pond is west, past the gate. Wait for the float to go under."],
		["Oh, look at them. Still angry. Here, my good rod. It should be out there, not here."],
		15,
		40,
		-1,
		1,
		{&"ringed_rod": 1}
	],
	&"angler_2_eel":
	[
		"The Moonpool at Night",
		ANGLER,
		[&"angler_1_dace"],
		[[COLLECT, &"moon_eel", 2, "Moon eels"]],
		[
			"There's a pool in Whisperwood that keeps the moon. I hooked an eel there, once.",
			"It fought me till dawn and won. They only come up at night.",
			"Pull when it's quiet. When it bolts, let go, or it takes your line. Two of them!"
		],
		["Two moon eels, from the Moonpool, at night. Fishing 4, or they'll laugh at you."],
		["Two. Two! I'll tell everyone I taught you. I did, didn't I?"],
		60,
		100,
		ItemData.Rarity.RARE,
		1,
		{&"garnet": 1}
	],
	&"torvi_3_trout":
	[
		"One for the Netters",
		"Peatwarden Torvi",
		[&"torvi_1_nets"],
		[[COLLECT, &"peat_trout", 4, "Peat trout"]],
		[
			"The netters left their nets and forgot what they were for. Fish, that was it.",
			"Catch me four peat trout from the moor pools. With a rod, like decent people."
		],
		["Four peat trout. Look for rings on the brown pools. Fishing 4."],
		["That's what the moor should smell of. Smoke and trout. Sit down, eat something."],
		45,
		90,
		ItemData.Rarity.UNCOMMON,
		1,
		{&"garnet": 1}
	],
	&"ilse_1_snapper":
	[
		"The Harbor's Supper",
		"Harbormaster Ilse",
		[&"elder_across"],
		[[COLLECT, &"salt_snapper", 5, "Salt snappers"]],
		[
			"The boats stay in while the wreckers are out, and Port Amber eats fish or nothing.",
			"Five salt snappers. The whole coast has them, if your Fishing is 8."
		],
		["Five salt snappers. Cast from the quay, if you like the company."],
		["Supper for the night watch. Take this. The boats won't miss it."],
		160,
		700,
		-1,
		2,
		{&"opal": 1}
	],
	&"ishka_1_carp":
	[
		"What Lives Below",
		"Wellwarden Ishka",
		[],
		[[COLLECT, &"blind_carp", 2, "Blind carp"]],
		[
			"If the carp are well, the water is well. That is the whole of my trade.",
			"Bring me two, alive if you can. They pull like a bucket full of stones."
		],
		["Two blind carp, from any pool down here. Fishing 11."],
		["Fat and rude. The water is good, then. Drink something, you look dreadful."],
		220,
		900,
		ItemData.Rarity.RARE,
		2,
		{}
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


## Adds the fish and the rods to `items` (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	var cell: int = 0
	for def: Array in FISH:
		_build_fish(items, def, cell)
		cell += 1
	for def: Array in RODS:
		var rod: ToolData = _fill(ToolData.new(), def, cell)
		rod.kind = &"rod"
		rod.speed = def[4]
		rod.bonus_yield = def[5]
		rod.luck = def[6]
		rod.heatproof = def[7]
		rod.description = def[8]
		if ROD_ICONS.has(rod.id):
			var at: Vector2i = ROD_ICONS[rod.id]
			rod.icon = _builder.call(&"_icon", at.x, at.y)
		else:
			cell += 1
		items[rod.id] = _save(rod, "res://data/items/%s.tres" % rod.id)
	for def: Array in SKERRY_FISH:
		_build_fish(items, def, cell)
		cell += 1
	for i: int in MORE_FISH.size():
		_build_fish(items, MORE_FISH[i], i, ROW + 2)
	for i: int in MAW_FISH.size():
		_build_fish(items, MAW_FISH[i], MAW_CELL + i, MAW_ROW)
	for i: int in MARCHES_FISH.size():
		_build_fish(items, MARCHES_FISH[i], MAW_CELL + i, MARCHES_ROW)
	for i: int in RIME_FISH.size():
		_build_fish(items, RIME_FISH[i], MAW_CELL + i, RIME_ROW)
	for i: int in TIDE_FISH.size():
		_build_fish(items, TIDE_FISH[i], TIDE_CELL + i, TIDE_ROW)
	for i: int in DUSK_FISH.size():
		_build_fish(items, DUSK_FISH[i], i, DUSK_ROW)
	for i: int in BRASS_FISH.size():
		_build_fish(items, BRASS_FISH[i], i, BRASS_ROW)
	for i: int in GIANT_FISH.size():
		_build_fish(items, GIANT_FISH[i], i, GIANT_ROW)
	for i: int in SKY_FISH.size():
		_build_fish(items, SKY_FISH[i], SKY_COLUMN + i, GIANT_ROW)


func build_waters(items: Dictionary[StringName, ItemData]) -> void:
	for def: Array in WATERS:
		var water: FishingData = FishingData.new()
		water.id = def[0]
		water.item = items[def[1]]
		water.display_name = water.item.display_name
		water.verb = "Fish"
		water.skill = &"fishing"
		water.tool = &"rod"
		water.skill_level = def[2]
		water.xp = def[3]
		water.max_yield = 1
		water.fight_chance = def[4]
		water.big_yield = 1 if def[4] >= 1.0 else 3
		water.strength = def[5]
		water.gem = items[def[6]]
		water.gold = def[7]
		water.bag = items[def[8]]
		water.night_only = water.id in NIGHT_ONLY
		water.hot = water.id in HOT
		for row: Array in ALSO.get(water.id, []):
			var kind: FishKind = FishKind.new()
			kind.item = items[row[0]]
			kind.skill_level = row[1]
			kind.xp = row[2]
			kind.weight = row[3]
			kind.fight_chance = 1.0 if row[4] else BIG_CHANCE
			kind.strength = row[5]
			kind.night_only = row[6]
			water.others.append(kind)
		water.glint = GLOW.get(water.id, Color(0, 0, 0, 0))
		_save(water, "res://data/gathering/%s.tres" % water.id)


func _build_fish(
	items: Dictionary[StringName, ItemData], def: Array, cell: int, row: int = ROW
) -> void:
	var fish: ItemData = _fill(ItemData.new(), def, cell, row)
	fish.stack_size = 99
	fish.description = def[4]
	items[fish.id] = _save(fish, "res://data/items/%s.tres" % fish.id)


func _fill(item: ItemData, def: Array, cell: int, row: int = ROW) -> ItemData:
	item.id = def[0]
	item.display_name = def[1]
	item.icon = _builder.call(&"_icon", cell, row)
	item.rarity = def[2]
	item.value = def[3]
	return item


func _save(resource: Resource, path: String) -> Resource:
	return _builder.call(&"_save", resource, path)
