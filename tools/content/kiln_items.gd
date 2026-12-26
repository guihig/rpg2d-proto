extends RefCounted
## What the four bosses of the Kiln drop (dungeon_gear.gd reads this): three sets of
## five, a cloak and eleven weapons, all epic and tier 2. The Caught Noon also holds
## the Amberlands' legendary armor (at the end of ARMOR) and ranged weapons (LEGENDS):
## three things for each class, with small weights.
##
## Balance: the raid of tier 2, so its epics are a step over the Hourglass Tombs' and
## the Rootvault's. A legendary is on par with them, plus its power.

const TIER: int = 2
## Icons of the weapons: atlas cell of the first; the rest follow, in WEAPONS order.
const WEAPON_ICONS: Vector2i = Vector2i(0, 254)
## The same for RANGED and LEGENDS.
const RANGED_ICONS: Vector2i = Vector2i(8, 254)
const LEGEND_ICONS: Vector2i = Vector2i(8, 244)
## Boss id -> name.
const BOSSES: Dictionary[StringName, String] = {
	&"old_bellows": "Old Bellows",
	&"sister_vitrine": "Sister Vitrine",
	&"twelfth_attempt": "the Twelfth Attempt",
	&"caught_noon": "the Caught Noon",
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description, boss]
const ARMOR: Dictionary[StringName, Array] = {
	&"kilnforged_helm":
	[
		"Kilnforged Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 13]],
		"The door shuts from the inside. That was the hard part.",
		&"sister_vitrine",
	],
	&"kilnforged_pauldrons":
	[
		"Kilnforged Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 8], [&"attack", 2], [&"max_hp", 8]],
		"Lean on them and you smell bread.",
		&"caught_noon",
	],
	&"kilnforged_plate":
	[
		"Kilnforged Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 16], [&"attack", 3], [&"max_hp", 18]],
		"Bricked up at the front, and still warm.",
		&"caught_noon",
	],
	&"kilnforged_greaves":
	[
		"Kilnforged Greaves",
		"LEGS",
		"EPIC",
		[[&"defense", 9], [&"max_hp", 12]],
		"Somebody has written THIS WAY UP on the left one.",
		&"twelfth_attempt",
	],
	&"kilnforged_sabatons":
	[
		"Kilnforged Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 11]],
		"Grates in the soles, to let the ash out.",
		&"old_bellows",
	],
	&"cinderglass_hood":
	[
		"Cinderglass Hood",
		"HEAD",
		"EPIC",
		[[&"crit_chance", 0.06], [&"crit_multiplier", 0.2], [&"defense", 3]],
		"Mind your fingers. Everybody else already does.",
		&"sister_vitrine",
	],
	&"cinderglass_spaulders":
	[
		"Cinderglass Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 6], [&"crit_chance", 0.05], [&"attack", 1]],
		"What the fire left, and then the wind.",
		&"caught_noon",
	],
	&"cinderglass_jerkin":
	[
		"Cinderglass Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 9], [&"attack", 4], [&"crit_chance", 0.06]],
		"It only shows in certain light. So do you.",
		&"caught_noon",
	],
	&"cinderglass_leggings":
	[
		"Cinderglass Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 6], [&"crit_chance", 0.04], [&"max_hp", 8]],
		"Lined twice, for good reason.",
		&"twelfth_attempt",
	],
	&"cinderglass_boots":
	[
		"Cinderglass Boots",
		"FEET",
		"EPIC",
		[[&"defense", 4], [&"move_speed", 0, 0.08]],
		"You leave footprints you can see through.",
		&"old_bellows",
	],
	&"noonglaze_cowl":
	[
		"Noonglaze Cowl",
		"HEAD",
		"EPIC",
		[[&"magic", 5], [&"max_mp", 15]],
		"One coat for the shine, a second for the silence.",
		&"sister_vitrine",
	],
	&"noonglaze_mantle":
	[
		"Noonglaze Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 5], [&"max_hp", 8]],
		"The red came out by accident. They never got it again.",
		&"caught_noon",
	],
	&"noonglaze_robe":
	[
		"Noonglaze Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 8], [&"defense", 6], [&"max_hp", 14]],
		"There is no shadow in any of its folds.",
		&"caught_noon",
	],
	&"noonglaze_leggings":
	[
		"Noonglaze Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 4], [&"max_mp", 12]],
		"They whistle a little as they cool.",
		&"twelfth_attempt",
	],
	&"noonglaze_slippers":
	[
		"Noonglaze Slippers",
		"FEET",
		"EPIC",
		[[&"max_mp", 14], [&"move_speed", 0, 0.05]],
		"For a floor you would rather not touch for long.",
		&"old_bellows",
	],
	&"ashfall_cloak":
	[
		"Ashfall Cloak",
		"CLOAK",
		"EPIC",
		[[&"defense", 7], [&"max_hp", 16], [&"attack", 1]],
		"A hundred years of it came down softly on this.",
		&"caught_noon",
	],
	# Legendary. After the boss: class, specials, what they do.
	&"zenith_helm":
	[
		"Zenith Helm",
		"HEAD",
		"LEGENDARY",
		[[&"defense", 9], [&"attack", 3], [&"max_hp", 10]],
		"There is a moment when it casts no shadow. Hit something then.",
		&"caught_noon",
		&"warrior",
		{&"unhurt_foes": 0.12},
		"You deal 12% more damage to foes at full health.",
	],
	&"zenith_plate":
	[
		"Zenith Plate",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 16], [&"attack", 3], [&"max_hp", 18]],
		"The sun has to stop somewhere.",
		&"caught_noon",
		&"warrior",
		{&"low_hp_defense": 14.0},
		"Below half health: +14 defense.",
	],
	&"highwind_jerkin":
	[
		"Highwind Jerkin",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 8], [&"attack", 5], [&"move_speed", 0, 0.05]],
		"Stitched from the inside of a gust.",
		&"caught_noon",
		&"ranger",
		{&"moving_power": 0.1},
		"You deal 10% more damage while you move.",
	],
	&"kitewing_cloak":
	[
		"Kitewing Cloak",
		"CLOAK",
		"LEGENDARY",
		[[&"defense", 5], [&"attack", 4], [&"crit_chance", 0.05]],
		"Hold two corners and jump. Or do not, it is a good cloak either way.",
		&"caught_noon",
		&"ranger",
		{&"far_foes": 0.12},
		"You deal 12% more damage to far foes.",
	],
	&"perihelion_hat":
	[
		"Perihelion Hat",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 6], [&"max_mp", 14]],
		"Something small and bright goes round it, and is never late.",
		&"caught_noon",
		&"mage",
		{&"skill_cooldown": -0.12},
		"Skills are ready 12% sooner.",
	],
	&"perihelion_robe":
	[
		"Perihelion Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 9], [&"defense", 5], [&"max_mp", 16]],
		"As close as you can stand, and one step closer.",
		&"caught_noon",
		&"mage",
		{&"charge_time": -0.15, &"charged_power": 0.1},
		"Charged attacks are ready 15% sooner and hit 10% harder.",
	],
	&"shadowless_cowl":
	[
		"Shadowless Cowl",
		"HEAD",
		"LEGENDARY",
		[[&"attack", 4], [&"crit_multiplier", 0.2], [&"defense", 3]],
		"Nobody looks for a thief at noon.",
		&"caught_noon",
		&"rogue",
		{&"unhurt_foes": 0.15},
		"You deal 15% more damage to foes at full health.",
	],
	&"shadowless_leathers":
	[
		"Shadowless Leathers",
		"CHEST",
		"LEGENDARY",
		[[&"defense", 8], [&"attack", 4], [&"crit_chance", 0.07]],
		"You left it somewhere. It will find its own way home.",
		&"caught_noon",
		&"rogue",
		{&"close_foes": 0.1},
		"You deal 10% more damage to foes beside you.",
	],
	&"thousandface_circlet":
	[
		"Thousandface Circlet",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 6], [&"max_mp", 14]],
		"They take turns.",
		&"caught_noon",
		&"summoner",
		{&"extra_minions": 1.0},
		"You can keep one more spirit.",
	],
	&"thousandface_vestment":
	[
		"Thousandface Vestment",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 9], [&"defense", 5], [&"max_mp", 15]],
		"Every one of them thinks that it is wearing you.",
		&"caught_noon",
		&"summoner",
		{&"minion_haste": 0.15},
		"Spirits attack 15% faster.",
	],
	&"rainroot_crown":
	[
		"Rainroot Crown",
		"HEAD",
		"LEGENDARY",
		[[&"magic", 5], [&"defense", 5], [&"max_hp", 11]],
		"One drop, kept for a hundred dry years.",
		&"caught_noon",
		&"druid",
		{&"heal_power": 0.2},
		"Your heals are 20% stronger.",
	],
	&"rainroot_robe":
	[
		"Rainroot Robe",
		"CHEST",
		"LEGENDARY",
		[[&"magic", 8], [&"defense", 8], [&"max_hp", 16]],
		"The desert looks at it and remembers something.",
		&"caught_noon",
		&"druid",
		{&"mana_regen": 0.3},
		"Mana comes back 30% faster.",
	],
}
## id -> [name, type, rarity, modifiers, description, boss]
const WEAPONS: Dictionary[StringName, Array] = {
	&"fire_rake":
	[
		"Fire Rake",
		&"spear",
		"EPIC",
		[[&"attack", 12], [&"crit_chance", 0.05], [&"max_hp", 8]],
		"For turning the coals. And the tables.",
		&"old_bellows",
	],
	&"bellowsmaw":
	[
		"Bellowsmaw",
		&"axe",
		"EPIC",
		[[&"attack", 13], [&"max_hp", 14]],
		"It breathes in on the way back.",
		&"old_bellows",
	],
	&"shardfang":
	[
		"Shardfang",
		&"dagger",
		"EPIC",
		[[&"attack", 11], [&"crit_chance", 0.1]],
		"She broke it off the same day she stopped smiling.",
		&"sister_vitrine",
	],
	&"annealed_edge":
	[
		"Annealed Edge",
		&"sword",
		"EPIC",
		[[&"attack", 12], [&"crit_chance", 0.06], [&"defense", 3]],
		"Cooled for a year, very slowly, by somebody very patient.",
		&"sister_vitrine",
	],
	&"pontil":
	[
		"The Pontil",
		&"rod",
		"EPIC",
		[[&"magic", 12], [&"max_mp", 20]],
		"You breathe in at this end. Never at the other.",
		&"sister_vitrine",
	],
	&"thumbprint_idol":
	[
		"Thumbprint Idol",
		&"totem",
		"EPIC",
		[[&"magic", 12], [&"defense", 5], [&"max_hp", 16]],
		"The first one they made. It was only this big, and it was kind.",
		&"twelfth_attempt",
	],
	&"unfinished_sword":
	[
		"Unfinished Sword",
		&"sword",
		"EPIC",
		[[&"attack", 13], [&"max_hp", 16]],
		"Nobody told it that it was clay.",
		&"twelfth_attempt",
	],
	&"held_noon":
	[
		"The Held Noon",
		&"staff",
		"EPIC",
		[[&"magic", 13], [&"max_mp", 14], [&"crit_chance", 0.03]],
		"Put it down and it is suddenly evening.",
		&"caught_noon",
	],
}
## Bows, crossbows and wands, in the format of WEAPONS; &"shot" as in ranged_content.gd.
const RANGED: Dictionary[StringName, Array] = {
	&"flueshot":
	[
		"Flueshot",
		&"crossbow",
		"EPIC",
		[[&"shot", 8], [&"crit_multiplier", 0.2], [&"max_hp", 8]],
		"Clears a chimney from the far end.",
		&"old_bellows",
	],
	&"drawn_glass":
	[
		"Drawn Glass",
		&"bow",
		"EPIC",
		[[&"shot", 8], [&"crit_chance", 0.08]],
		"Pulled in one breath from one drop. Do not drop it.",
		&"sister_vitrine",
	],
	&"meniscus":
	[
		"Meniscus",
		&"wand",
		"EPIC",
		[[&"shot", 8], [&"max_mp", 16]],
		"The light at the top of a full cup.",
		&"caught_noon",
	],
}
## The legendary ranged weapons, one per class: after the boss come the class, the
## specials and what they do.
const LEGENDS: Dictionary[StringName, Array] = {
	&"sundown_verdict":
	[
		"Sundown Verdict",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 9], [&"crit_multiplier", 0.25], [&"max_hp", 12]],
		"One bolt, one word, and then it is evening.",
		&"caught_noon",
		&"warrior",
		{&"boss_foes": 0.12},
		"You deal 12% more damage to bosses.",
	],
	&"long_afternoon":
	[
		"The Long Afternoon",
		&"bow",
		"LEGENDARY",
		[[&"shot", 9], [&"crit_chance", 0.08], [&"move_speed", 0, 0.03]],
		"There is always time for one more.",
		&"caught_noon",
		&"ranger",
		{&"extra_pierce": 1.0},
		"Your arrows pass through one more foe.",
	],
	&"thirteenth_ray":
	[
		"The Thirteenth Ray",
		&"wand",
		"LEGENDARY",
		[[&"shot", 9], [&"max_mp", 18]],
		"Twelve go out in all directions. This one goes where you point it.",
		&"caught_noon",
		&"mage",
		{&"bullet_reach": 0.25, &"high_mana_power": 0.1},
		"Your bolts fly 25% farther. Above 80% mana: +10% magic.",
	],
	&"no_shadow":
	[
		"No Shadow",
		&"crossbow",
		"LEGENDARY",
		[[&"shot", 9], [&"crit_chance", 0.09]],
		"They look down to see where you are standing.",
		&"caught_noon",
		&"rogue",
		{&"crit_hits": 0.12},
		"Critical hits deal 12% more damage.",
	],
	&"roll_call":
	[
		"Roll Call",
		&"wand",
		"LEGENDARY",
		[[&"shot", 9], [&"max_mp", 18]],
		"It says a name, and something answers.",
		&"caught_noon",
		&"summoner",
		{&"minion_power": 0.12},
		"Spirits deal 12% more damage.",
	],
	&"first_shade":
	[
		"The First Shade",
		&"wand",
		"LEGENDARY",
		[[&"shot", 9], [&"max_mp", 12], [&"max_hp", 10]],
		"Somebody planted a tree in the desert, and sat down.",
		&"caught_noon",
		&"druid",
		{&"bloom_heal": 0.3},
		"Bloom heals 30% more.",
	],
}
## The sets, in the format of set_content.gd. Any class may wear any of them.
const SETS: Dictionary[StringName, Array] = {
	&"kilnforged":
	[
		"Kilnforged",
		&"",
		[
			&"kilnforged_helm",
			&"kilnforged_pauldrons",
			&"kilnforged_plate",
			&"kilnforged_greaves",
			&"kilnforged_sabatons"
		],
		[
			[2, [[&"max_hp", 24], [&"defense", 7]]],
			[
				4,
				[[&"attack", 0, 0.1]],
				{&"damage_taken": -0.12, &"heal_on_kill": 0.02},
				"You take 12% less damage and kills heal 2% of your health.",
			],
		],
	],
	&"cinderglass":
	[
		"Cinderglass",
		&"",
		[
			&"cinderglass_hood",
			&"cinderglass_spaulders",
			&"cinderglass_jerkin",
			&"cinderglass_leggings",
			&"cinderglass_boots"
		],
		[
			[2, [[&"crit_chance", 0.06], [&"max_hp", 14]]],
			[
				4,
				[[&"crit_multiplier", 0.35]],
				{&"attack_speed": 0.1, &"dodge_cooldown": -0.15},
				"Melee attacks are 10% faster and dodges are ready 15% sooner.",
			],
		],
	],
	&"noonglaze":
	[
		"Noonglaze",
		&"",
		[
			&"noonglaze_cowl",
			&"noonglaze_mantle",
			&"noonglaze_robe",
			&"noonglaze_leggings",
			&"noonglaze_slippers"
		],
		[
			[2, [[&"max_mp", 20], [&"power", 0, 0.06]]],
			[
				4,
				[[&"max_hp", 18]],
				{&"skill_cooldown": -0.15, &"charged_power": 0.15},
				"Skills are ready 15% sooner and charged attacks hit 15% harder.",
			],
		],
	],
}
