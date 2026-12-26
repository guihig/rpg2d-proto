extends RefCounted
## The gear of the Russet Marches (levels 13-24) for tools/build_content.gd: the first of
## tier 3, 36 weapons (each kind uncommon, rare and epic) and 43 pieces of armor. It has no
## legendary pieces yet: those wait for a raid. Icons: assets/_source/art/marches.txt
## (rows ICON_ROW+, in this order); looks: GearLooksMarches.
##
## Balance: main stats of 14, 18 and 23 where tier 2 has 6, 8 and 11; a suit of rare armor
## has about 57 defense in plate, 39 and 17 attack in leather, 24 and 17 magic in cloth.
## TABLE: chances of uncommon, rare, epic (and a legendary of tier 1, for its power).

const RangedContent = preload("res://tools/content/ranged_content.gd")

const TIER: int = 3
const TABLE: Array[int] = [520, 340, 130, 10]
const ICON_ROW: int = 269
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]
const WEAPONS: Dictionary[StringName, Array] = {
	&"ciderblade":
	[
		"Ciderblade",
		&"sword",
		"UNCOMMON",
		[[&"attack", 14]],
		"Cuts apples in half and arguments short."
	],
	&"pruning_axe":
	[
		"Pruning Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 15], [&"move_speed", 0, -0.02]],
		"For branches. Everyone's a branch if you're patient."
	],
	&"presser_maul":
	[
		"Presser's Maul",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 14], [&"max_hp", 10]],
		"It has only ever done one thing."
	],
	&"grafting_knife":
	[
		"Grafting Knife",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 13], [&"crit_chance", 0.03]],
		"Joins two trees. Works less well on people."
	],
	&"levy_spear":
	[
		"Levy Spear",
		&"spear",
		"UNCOMMON",
		[[&"attack", 14]],
		"Issued by the hundred, lost by the dozen."
	],
	&"applewood_staff":
	[
		"Applewood Staff",
		&"staff",
		"UNCOMMON",
		[[&"magic", 14]],
		"It still tries to blossom every spring. There is no spring."
	],
	&"goldenrod_switch":
	[
		"Goldenrod Switch",
		&"rod",
		"UNCOMMON",
		[[&"magic", 14], [&"max_mp", 8]],
		"Spirits sneeze and do as they are told."
	],
	&"pumpkin_totem":
	[
		"Lantern Pumpkin",
		&"totem",
		"UNCOMMON",
		[[&"magic", 14], [&"defense", 3]],
		"The grin was already there."
	],
	&"barrelhead_shield":
	["Barrelhead Shield", &"shield", "UNCOMMON", [[&"defense", 12]], "Smells of a good year."],
	&"orchard_bow":
	[
		"Orchard Bow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 8], [&"crit_chance", 0.02]],
		"Shoots straight, drops like fruit."
	],
	&"levy_crossbow":
	[
		"Levy Crossbow",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 8], [&"max_hp", 8]],
		"Point this end at the other flag."
	],
	&"applecore_wand":
	[
		"Applecore Wand",
		&"wand",
		"UNCOMMON",
		[[SHOT, 8], [&"max_mp", 8]],
		"Somebody ate the good part."
	],
	&"oathkeeper_sword":
	[
		"Oathkeeper",
		&"sword",
		"RARE",
		[[&"attack", 18], [&"crit_chance", 0.04]],
		"The oath is worn off. The edge is not."
	],
	&"parley_axe":
	[
		"Parley Axe",
		&"axe",
		"RARE",
		[[&"attack", 19], [&"max_hp", 12]],
		"Two blades, so both sides feel heard."
	],
	&"truce_breaker":
	[
		"Trucebreaker",
		&"hammer",
		"RARE",
		[[&"attack", 18], [&"defense", 5]],
		"There was a treaty. It was very quiet."
	],
	&"featherknife":
	[
		"Featherknife",
		&"dagger",
		"RARE",
		[[&"attack", 17], [&"crit_chance", 0.06]],
		"A crow's whole opinion, on a handle."
	],
	&"last_line_pike":
	[
		"Pike of the Last Line",
		&"spear",
		"RARE",
		[[&"attack", 18], [&"crit_multiplier", 0.2]],
		"The ribbon counts the years. It's a long ribbon."
	],
	&"gallows_staff":
	[
		"Gallows Staff",
		&"staff",
		"RARE",
		[[&"magic", 18], [&"crit_multiplier", 0.2]],
		"Cut from the tree everybody walks around."
	],
	&"crowcall_rod":
	[
		"Crowcall",
		&"rod",
		"RARE",
		[[&"magic", 18], [&"max_hp", 14]],
		"Say a name into it. Somebody comes."
	],
	&"strawhead_totem":
	[
		"Strawhead",
		&"totem",
		"RARE",
		[[&"magic", 17], [&"defense", 6], [&"max_hp", 10]],
		"It nods when nobody is looking."
	],
	&"lastline_shield":
	[
		"Two-Banner Shield",
		&"shield",
		"RARE",
		[[&"defense", 16], [&"max_hp", 14]],
		"Red on the left, blue on the right, dents all over."
	],
	&"crowfeather_bow":
	[
		"Crowfeather Bow",
		&"bow",
		"RARE",
		[[SHOT, 10], [&"crit_chance", 0.05]],
		"The string hums the same two notes. Caw, it says."
	],
	&"siege_crossbow":
	[
		"Siege Crossbow",
		&"crossbow",
		"RARE",
		[[SHOT, 10], [&"defense", 5]],
		"Made for walls. Overqualified for you."
	],
	&"poppy_wand":
	[
		"Poppy Wand",
		&"wand",
		"RARE",
		[[SHOT, 10], [&"crit_chance", 0.04]],
		"Point it, and they get very, very calm."
	],
	&"kingless_blade":
	[
		"Kingless Blade",
		&"sword",
		"EPIC",
		[[&"attack", 23], [&"crit_chance", 0.06], [&"max_hp", 14]],
		"It was drawn for the king. It is still waiting to be put away."
	],
	&"abdication":
	[
		"Abdication",
		&"axe",
		"EPIC",
		[[&"attack", 24], [&"crit_multiplier", 0.25]],
		"A short speech."
	],
	&"crownfall_maul":
	[
		"Crownfall",
		&"hammer",
		"EPIC",
		[[&"attack", 23], [&"max_hp", 24], [&"defense", 5]],
		"The big piece landed here."
	],
	&"heirs_dagger":
	[
		"The Heir's Dagger",
		&"dagger",
		"EPIC",
		[[&"attack", 22], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"Every heir had one. That was the problem."
	],
	&"hartshorn_spear":
	[
		"Hartshorn",
		&"spear",
		"EPIC",
		[[&"attack", 23], [&"move_speed", 0, 0.03], [&"crit_chance", 0.04]],
		"Shed once a year, always at full gallop."
	],
	&"regents_staff":
	[
		"Regent's Staff",
		&"staff",
		"EPIC",
		[[&"magic", 23], [&"max_mp", 20], [&"crit_chance", 0.04]],
		"Holding it makes you taller. Only for now, it says."
	],
	&"empty_court_rod":
	[
		"Rod of the Empty Court",
		&"rod",
		"EPIC",
		[[&"magic", 23], [&"max_hp", 18], [&"max_mp", 14]],
		"Announce someone. They will be there."
	],
	&"last_king_totem":
	[
		"The Last Likeness",
		&"totem",
		"EPIC",
		[[&"magic", 22], [&"defense", 9], [&"max_hp", 18]],
		"Nobody remembers his face. It's nearly like this."
	],
	&"vacant_throne_shield":
	[
		"Vacant Seat",
		&"shield",
		"EPIC",
		[[&"defense", 21], [&"max_hp", 28]],
		"Somebody sawed the back off a throne. It was in the way."
	],
	&"antler_bow":
	[
		"Antlerbough",
		&"bow",
		"EPIC",
		[[SHOT, 12], [&"crit_chance", 0.06], [&"crit_multiplier", 0.2]],
		"Gilded where it broke. Twice as strong there."
	],
	&"interregnum":
	[
		"Interregnum",
		&"crossbow",
		"EPIC",
		[[SHOT, 12], [&"crit_multiplier", 0.35]],
		"The long quiet between one bolt and the next."
	],
	&"crownshard_wand":
	[
		"Crownshard Wand",
		&"wand",
		"EPIC",
		[[SHOT, 12], [&"max_mp", 20], [&"crit_chance", 0.05]],
		"The pieces still circle, looking for a head."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"orchardhand_hat":
	[
		"Orchardhand Hat",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 4], [&"attack", 2], [&"crit_chance", 0.02]],
		"The apple is for later."
	],
	&"orchardhand_spaulders":
	[
		"Orchardhand Spaulders",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 4], [&"attack", 2], [&"max_hp", 5]],
		"For carrying ladders."
	],
	&"orchardhand_jerkin":
	[
		"Orchardhand Jerkin",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 8], [&"attack", 3], [&"max_hp", 8]],
		"Green, so the wasps leave you be."
	],
	&"orchardhand_trousers":
	[
		"Orchardhand Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 5], [&"attack", 2], [&"max_hp", 6]],
		"Knees by three generations."
	],
	&"orchardhand_boots":
	[
		"Orchardhand Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 4], [&"attack", 1], [&"move_speed", 0, 0.02]],
		"Windfalls never slip twice."
	],
	&"levy_kettle":
	["Levy Kettle", "HEAD", "UNCOMMON", [[&"defense", 8]], "You can cook in it. Most did."],
	&"levy_pauldrons":
	[
		"Levy Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 7]],
		"Quilted. The quilting is the brave part."
	],
	&"levy_gambeson":
	[
		"Levy Gambeson",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 14], [&"max_hp", 8]],
		"Property of the Crown. Return when done."
	],
	&"levy_hose":
	["Levy Hose", "LEGS", "UNCOMMON", [[&"defense", 8]], "Blue. Or red, once. Or blue."],
	&"levy_boots":
	["Levy Boots", "FEET", "UNCOMMON", [[&"defense", 7]], "They only know how to march."],
	&"leaffall_cloak":
	[
		"Leaffall Cloak",
		"CLOAK",
		"UNCOMMON",
		[[&"defense", 3], [&"max_hp", 8]],
		"Every step, one leaf. Never fewer."
	],
	&"bannerguard_helm":
	[
		"Bannerguard Helm",
		"HEAD",
		"RARE",
		[[&"defense", 10], [&"max_hp", 10]],
		"The crest shows them where to aim. That was the job."
	],
	&"bannerguard_pauldrons":
	[
		"Bannerguard Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 9], [&"attack", 2]],
		"A banner on each side, in case."
	],
	&"bannerguard_surcoat":
	[
		"Bannerguard Surcoat",
		"CHEST",
		"RARE",
		[[&"defense", 18], [&"attack", 3], [&"max_hp", 14]],
		"Mended with the thread of the other flag."
	],
	&"bannerguard_greaves":
	[
		"Bannerguard Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 11], [&"max_hp", 10]],
		"Kneeling was not on the drill."
	],
	&"bannerguard_sabatons":
	[
		"Bannerguard Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 9], [&"max_hp", 8]],
		"Stand here. That was the whole order."
	],
	&"crowfeather_hood":
	[
		"Crowfeather Hood",
		"HEAD",
		"RARE",
		[[&"defense", 6], [&"attack", 3], [&"crit_chance", 0.04]],
		"You can see behind you. Try not to think about how."
	],
	&"crowfeather_mantle":
	[
		"Crowfeather Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 6], [&"attack", 4], [&"crit_chance", 0.02]],
		"Ruffles itself when lied to."
	],
	&"crowfeather_vest":
	[
		"Crowfeather Vest",
		"CHEST",
		"RARE",
		[[&"defense", 13], [&"attack", 5], [&"max_hp", 10]],
		"Black by day. By night, not there."
	],
	&"crowfeather_leggings":
	[
		"Crowfeather Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 8], [&"attack", 3], [&"crit_chance", 0.02]],
		"Good for perching."
	],
	&"crowfeather_boots":
	[
		"Crowfeather Boots",
		"FEET",
		"RARE",
		[[&"defense", 6], [&"attack", 2], [&"move_speed", 0, 0.04]],
		"You land more softly than you jumped."
	],
	&"magister_cap":
	["Magister Cap", "HEAD", "RARE", [[&"magic", 3], [&"max_mp", 10]], "The tassel votes."],
	&"magister_mantle":
	[
		"Magister Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 3], [&"defense", 5]],
		"White fur, black spots, somebody's whole career."
	],
	&"magister_robe":
	[
		"Magister Robe",
		"CHEST",
		"RARE",
		[[&"magic", 6], [&"defense", 10], [&"max_hp", 12]],
		"Long sleeves, for long meetings."
	],
	&"magister_hose":
	[
		"Magister Hose",
		"LEGS",
		"RARE",
		[[&"magic", 3], [&"defense", 6], [&"max_hp", 6]],
		"Nobody has ever seen these."
	],
	&"magister_slippers":
	[
		"Magister Slippers",
		"FEET",
		"RARE",
		[[&"magic", 2], [&"defense", 3], [&"move_speed", 0, 0.03]],
		"You can hear the marble."
	],
	&"truce_cape":
	[
		"Truce Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 6], [&"max_hp", 12]],
		"Red outside, blue inside. Turn as needed."
	],
	&"crownsteel_helm":
	[
		"Crownsteel Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 13], [&"max_hp", 18]],
		"Half a crown is still quite a hat."
	],
	&"crownsteel_pauldrons":
	[
		"Crownsteel Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 12], [&"attack", 4], [&"max_hp", 10]],
		"Two gold studs for two kings. One was early."
	],
	&"crownsteel_plate":
	[
		"Crownsteel Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 25], [&"attack", 5], [&"max_hp", 24]],
		"Kingsilver: it remembers the shape of whoever wore it best."
	],
	&"crownsteel_legplates":
	[
		"Crownsteel Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 15], [&"max_hp", 18]],
		"Ceremonial. The ceremony was a siege."
	],
	&"crownsteel_sabatons":
	[
		"Crownsteel Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 12], [&"max_hp", 16]],
		"They ring on stone like a small bell."
	],
	&"harthide_hood":
	[
		"Harthide Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 8], [&"attack", 4], [&"crit_chance", 0.05]],
		"The antlers catch on doors. Go around."
	],
	&"harthide_spaulders":
	[
		"Harthide Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 8], [&"attack", 5], [&"crit_chance", 0.02]],
		"Warm, as if it were still running."
	],
	&"harthide_jerkin":
	[
		"Harthide Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 17], [&"attack", 7], [&"max_hp", 18]],
		"No arrow found it the first time."
	],
	&"harthide_leggings":
	[
		"Harthide Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 11], [&"attack", 4], [&"crit_chance", 0.03]],
		"For jumping what others climb."
	],
	&"harthide_boots":
	[
		"Harthide Boots",
		"FEET",
		"EPIC",
		[[&"defense", 8], [&"attack", 3], [&"move_speed", 0, 0.05]],
		"Quiet on leaves. Think about that."
	],
	&"leafcourt_crown":
	[
		"Leafcourt Crown",
		"HEAD",
		"EPIC",
		[[&"magic", 5], [&"defense", 4], [&"crit_chance", 0.03]],
		"It is never the same leaves. It is always the same crown."
	],
	&"leafcourt_mantle":
	[
		"Leafcourt Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 5], [&"defense", 5], [&"max_mp", 16]],
		"Falls beautifully. It has had practice."
	],
	&"leafcourt_robe":
	[
		"Leafcourt Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 9], [&"defense", 14], [&"max_hp", 20]],
		"Ninety autumns, one on top of the other."
	],
	&"leafcourt_leggings":
	[
		"Leafcourt Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 5], [&"defense", 8], [&"max_hp", 10]],
		"They crunch, a little, when you sit."
	],
	&"leafcourt_slippers":
	[
		"Leafcourt Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 3], [&"defense", 6], [&"move_speed", 0, 0.04]],
		"The path clears itself."
	],
	&"regent_cape":
	[
		"Regent's Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 18], [&"crit_chance", 0.02]],
		"Only for now, she said, and put it on."
	],
}
## Sold by Tilda in Windfall, after her potions and arrows.
const SHOP: Array[StringName] = [
	&"ciderblade",
	&"grafting_knife",
	&"levy_spear",
	&"applewood_staff",
	&"pumpkin_totem",
	&"orchard_bow",
	&"applecore_wand",
	&"levy_kettle",
	&"orchardhand_jerkin",
	&"leaffall_cloak",
]
const LEVY: Dictionary = {&"wolfram_bar": 2, &"goldenrod": 3}
const BANNER: Dictionary = {&"wolfram_bar": 4, &"sentry_poppy": 4, &"red_gold_bar": 1}
const CROWN: Dictionary = {&"kingsilver_bar": 4, &"crownleaf": 5, &"jacinth": 1}
## Hessa's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"pruning_axe", 13, 320, 420, LEVY],
	[&"presser_maul", 13, 320, 420, LEVY],
	[&"goldenrod_switch", 13, 320, 420, LEVY],
	[&"barrelhead_shield", 13, 320, 420, LEVY],
	[&"levy_crossbow", 13, 320, 420, LEVY],
	[&"levy_kettle", 13, 320, 420, LEVY],
	[&"levy_pauldrons", 13, 320, 420, LEVY],
	[&"levy_gambeson", 13, 320, 420, LEVY],
	[&"levy_hose", 13, 320, 420, LEVY],
	[&"levy_boots", 13, 320, 420, LEVY],
	[&"oathkeeper_sword", 15, 560, 680, BANNER],
	[&"parley_axe", 15, 560, 680, BANNER],
	[&"truce_breaker", 15, 560, 680, BANNER],
	[&"featherknife", 15, 560, 680, BANNER],
	[&"last_line_pike", 15, 560, 680, BANNER],
	[&"gallows_staff", 15, 560, 680, BANNER],
	[&"crowcall_rod", 15, 560, 680, BANNER],
	[&"strawhead_totem", 15, 560, 680, BANNER],
	[&"lastline_shield", 15, 560, 680, BANNER],
	[&"crowfeather_bow", 15, 560, 680, BANNER],
	[&"siege_crossbow", 15, 560, 680, BANNER],
	[&"poppy_wand", 15, 560, 680, BANNER],
	[&"bannerguard_helm", 15, 560, 680, BANNER],
	[&"bannerguard_pauldrons", 15, 560, 680, BANNER],
	[&"bannerguard_surcoat", 15, 560, 680, BANNER],
	[&"bannerguard_greaves", 15, 560, 680, BANNER],
	[&"bannerguard_sabatons", 15, 560, 680, BANNER],
	[&"kingless_blade", 19, 1300, 1200, CROWN],
	[&"abdication", 19, 1300, 1200, CROWN],
	[&"crownfall_maul", 19, 1300, 1200, CROWN],
	[&"heirs_dagger", 19, 1300, 1200, CROWN],
	[&"hartshorn_spear", 19, 1300, 1200, CROWN],
	[&"regents_staff", 19, 1300, 1200, CROWN],
	[&"empty_court_rod", 19, 1300, 1200, CROWN],
	[&"last_king_totem", 19, 1300, 1200, CROWN],
	[&"vacant_throne_shield", 19, 1300, 1200, CROWN],
	[&"antler_bow", 19, 1300, 1200, CROWN],
	[&"interregnum", 19, 1300, 1200, CROWN],
	[&"crownshard_wand", 19, 1300, 1200, CROWN],
	[&"crownsteel_helm", 19, 1300, 1200, CROWN],
	[&"crownsteel_pauldrons", 19, 1300, 1200, CROWN],
	[&"crownsteel_plate", 20, 1700, 1500, {&"kingsilver_bar": 7, &"crownleaf": 8, &"jacinth": 2}],
	[&"crownsteel_legplates", 19, 1300, 1200, CROWN],
	[&"crownsteel_sabatons", 19, 1300, 1200, CROWN],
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
			"icon": Vector2i(index % ICON_COLUMNS, ICON_ROW + index / ICON_COLUMNS),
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
