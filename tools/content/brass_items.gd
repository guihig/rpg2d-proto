extends RefCounted
## The gear of the Brass Reach (levels 25-37) for tools/build_content.gd: tier 5, the first
## of its kind, for the levels 33-41. 36 weapons (each kind uncommon, rare and epic) and 43
## pieces of armor, with a table of their own (gear_brass). No legendaries yet: those wait
## for Giantsfall's raid. Icons: assets/_source/art/brass_gear.txt (rows ICON_ROW+, in this
## order; written by .tmp/brass4/art.py); looks: GearLooksBrass.
##
## Balance: tier 5 starts (uncommon, main stat 38) a step above tier 4's epics (37), like
## every tier before: rare 47, epic 58; shots 21, 25, 30; armor about 1.55 times tier 4 of
## the same rarity, and a quarter more of the percent stats. Written by .tmp/brass4/items.py.

const TIER: int = 5
const ICON_ROW: int = 472
const ICON_COLUMNS: int = 16
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description].
const WEAPONS: Dictionary[StringName, Array] = {
	&"shift_blade":
	[
		"Shift Blade",
		&"sword",
		"UNCOMMON",
		[[&"attack", 38]],
		"Long enough for an eight-hour cut. Sharpened at the start of every one."
	],
	&"boilermakers_axe":
	[
		"Boilermaker's Axe",
		&"axe",
		"UNCOMMON",
		[[&"attack", 41], [&"move_speed", 0, -0.025]],
		"For cutting plate. It does not see why you should be any different."
	],
	&"rivet_hammer":
	[
		"Rivet Hammer",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 38], [&"max_hp", 25]],
		"Every swing is a rivet set. The works counted them, once."
	],
	&"gauge_pick":
	[
		"Gauge Pick",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 35], [&"crit_chance", 0.037]],
		"For clearing a blocked gauge. Or a blocked anybody."
	],
	&"pushrod":
	[
		"Pushrod",
		&"spear",
		"UNCOMMON",
		[[&"attack", 38]],
		"It came out of an engine still pushing. It has not stopped."
	],
	&"steam_pipe":
	[
		"Steam Pipe",
		&"staff",
		"UNCOMMON",
		[[&"magic", 38]],
		"Still warm in the middle. Do not look down it."
	],
	&"feeler_gauge":
	[
		"Feeler Gauge",
		&"rod",
		"UNCOMMON",
		[[&"magic", 38], [&"max_mp", 19]],
		"Thin leaves of brass, each a hair thick. They feel the gap in a spell."
	],
	&"tin_soldier":
	[
		"Tin Soldier",
		&"totem",
		"UNCOMMON",
		[[&"magic", 38], [&"defense", 8]],
		"A wind-up guard. It still salutes when you turn the key."
	],
	&"manhole_cover":
	[
		"Manhole Cover",
		&"shield",
		"UNCOMMON",
		[[&"defense", 30]],
		"Heavy, round and stamped with a maker's mark nobody can read."
	],
	&"spring_bow":
	[
		"Spring Bow",
		&"bow",
		"UNCOMMON",
		[[&"shot", 21], [&"crit_chance", 0.025]],
		"No string to wear out: a coil of the Reach's steel does the pulling."
	],
	&"rivet_gun":
	[
		"Rivet Gun",
		&"crossbow",
		"UNCOMMON",
		[[&"shot", 21], [&"max_hp", 19]],
		"Built to fix things. It has opinions on what needs fixing."
	],
	&"filament":
	[
		"Filament",
		&"wand",
		"UNCOMMON",
		[[&"shot", 21], [&"max_mp", 19]],
		"A wire from a lamp of the works. It glows when it is angry."
	],
	&"overtime":
	[
		"Overtime",
		&"sword",
		"RARE",
		[[&"attack", 47], [&"crit_chance", 0.05]],
		"It does not stop when the whistle goes. Nor do you."
	],
	&"smokecleaver":
	[
		"Smokecleaver",
		&"axe",
		"RARE",
		[[&"attack", 51], [&"max_hp", 30]],
		"Swing it through the smog and the smog stays parted for a breath."
	],
	&"drop_forge":
	[
		"Drop Forge",
		&"hammer",
		"RARE",
		[[&"attack", 47], [&"defense", 13]],
		"The head was once a press that fell forty times a minute. It misses that."
	],
	&"escapement":
	[
		"Escapement",
		&"dagger",
		"RARE",
		[[&"attack", 44], [&"crit_chance", 0.075]],
		"The part of a clock that lets time out a tick at a time. Now it lets out other things."
	],
	&"gantry_hook":
	[
		"Gantry Hook",
		&"spear",
		"RARE",
		[[&"attack", 47], [&"crit_multiplier", 0.25]],
		"It lifted boilers. It will lift you, if you stand on the wrong end."
	],
	&"flue_brush":
	[
		"Flue Brush",
		&"staff",
		"RARE",
		[[&"magic", 47], [&"crit_multiplier", 0.25]],
		"A sweep's brush, gone hard with a hundred years of soot."
	],
	&"governor":
	[
		"Governor",
		&"rod",
		"RARE",
		[[&"magic", 47], [&"max_hp", 35]],
		"Two brass balls that spin and keep an engine from going too fast. It keeps you right."
	],
	&"windup_owl":
	[
		"Wind-Up Owl",
		&"totem",
		"RARE",
		[[&"magic", 44], [&"defense", 16], [&"max_hp", 25]],
		"It turns its head all the way round, then a little more."
	],
	&"boiler_door":
	[
		"Boiler Door",
		&"shield",
		"RARE",
		[[&"defense", 41], [&"max_hp", 35]],
		"Still riveted shut. Whatever is on the other side has stopped knocking."
	],
	&"clockspring":
	[
		"Clockspring",
		&"bow",
		"RARE",
		[[&"shot", 25], [&"crit_chance", 0.062]],
		"Wound once, eighty years ago. It is still letting go."
	],
	&"pressure_bolt":
	[
		"Pressure Bolt",
		&"crossbow",
		"RARE",
		[[&"shot", 25], [&"defense", 13]],
		"Fires on steam. The steam comes from somewhere you would rather not know."
	],
	&"red_needle":
	[
		"Red Needle",
		&"wand",
		"RARE",
		[[&"shot", 25], [&"crit_chance", 0.05]],
		"Off a gauge that went past the red and kept going. It points at trouble."
	],
	&"end_of_shift":
	[
		"End of Shift",
		&"sword",
		"EPIC",
		[[&"attack", 58], [&"crit_chance", 0.075], [&"max_hp", 35]],
		"The last thing a long day sees."
	],
	&"makers_mistake":
	[
		"The Makers' Mistake",
		&"axe",
		"EPIC",
		[[&"attack", 62], [&"crit_multiplier", 0.312]],
		"They made it wrong on purpose, to see what would happen. This did."
	],
	&"perpetual_motion":
	[
		"Perpetual Motion",
		&"hammer",
		"EPIC",
		[[&"attack", 58], [&"max_hp", 58], [&"defense", 13]],
		"Swung once, it does not quite stop. You only have to keep up."
	],
	&"last_tooth":
	[
		"Last Tooth",
		&"dagger",
		"EPIC",
		[[&"attack", 55], [&"crit_chance", 0.1], [&"crit_multiplier", 0.25]],
		"The last tooth of the Great Wheel. The Wheel turns backwards without it."
	],
	&"mainshaft":
	[
		"Mainshaft",
		&"spear",
		"EPIC",
		[[&"attack", 58], [&"move_speed", 0, 0.037], [&"crit_chance", 0.05]],
		"It once turned half of Cogwater. Now it turns whatever it hits."
	],
	&"safety_valve":
	[
		"Safety Valve",
		&"staff",
		"EPIC",
		[[&"magic", 58], [&"max_mp", 49], [&"crit_chance", 0.05]],
		"It lets the pressure out. Where it goes is somebody else's problem."
	],
	&"pendulum":
	[
		"Pendulum",
		&"rod",
		"EPIC",
		[[&"magic", 58], [&"max_hp", 44], [&"max_mp", 35]],
		"It keeps time. It also keeps count."
	],
	&"clockwork_heart":
	[
		"Clockwork Heart",
		&"totem",
		"EPIC",
		[[&"magic", 55], [&"defense", 24], [&"max_hp", 44]],
		"Small, warm and ticking. Nobody remembers whose it was."
	],
	&"blast_plate":
	[
		"Blast Plate",
		&"shield",
		"EPIC",
		[[&"defense", 54], [&"max_hp", 68]],
		"From the front of the Boiler. It has stood in front of worse than you."
	],
	&"long_coil":
	[
		"Long Coil",
		&"bow",
		"EPIC",
		[[&"shot", 30], [&"crit_chance", 0.075], [&"crit_multiplier", 0.25]],
		"A bow wound so tight that the arrows leave before you ask them to."
	],
	&"boilershot":
	[
		"Boilershot",
		&"crossbow",
		"EPIC",
		[[&"shot", 30], [&"crit_multiplier", 0.438]],
		"Each bolt is a hiss and then a hole."
	],
	&"whistle_stop":
	[
		"Whistle Stop",
		&"wand",
		"EPIC",
		[[&"shot", 30], [&"max_mp", 49], [&"crit_chance", 0.062]],
		"Point it and the world goes quiet for a moment. Then very loud."
	],
}
## id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const ARMOR: Dictionary[StringName, Array] = {
	&"rivetplate_helm":
	[
		"Rivetplate Helm",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 20]],
		"Riveted on, and not meant to come off."
	],
	&"rivetplate_pauldrons":
	[
		"Rivetplate Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 17]],
		"Each rivet a little head of brass, all watching the same way."
	],
	&"rivetplate_plate":
	[
		"Rivetplate Plate",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 36], [&"max_hp", 19]],
		"Off a boiler's belly. It still holds pressure, from the inside."
	],
	&"rivetplate_greaves":
	[
		"Rivetplate Greaves",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 20]],
		"They clank. Everybody in the yards clanks. It is how you know who is coming."
	],
	&"rivetplate_boots":
	[
		"Rivetplate Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 17]],
		"Steel toes, steel heels, steel everything else."
	],
	&"stoker_cap":
	[
		"Stoker's Cap",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 9], [&"attack", 5], [&"crit_chance", 0.025]],
		"Black with soot, and the soot is the only thing holding it together."
	],
	&"stoker_mantle":
	[
		"Stoker's Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 9], [&"attack", 5], [&"max_hp", 12]],
		"Leather over the shoulders, for the shovel."
	],
	&"stoker_apron":
	[
		"Stoker's Apron",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 20], [&"attack", 8], [&"max_hp", 19]],
		"Scorched all over the front. Spotless at the back."
	],
	&"stoker_trousers":
	[
		"Stoker's Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 12], [&"attack", 5], [&"max_hp", 14]],
		"Patched at the knee, where stokers kneel to look into the fire."
	],
	&"stoker_boots":
	[
		"Stoker's Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 9], [&"attack", 3], [&"move_speed", 0, 0.025]],
		"The soles are thick enough to walk on hot coal. You will need that."
	],
	&"soot_cloak":
	[
		"Soot Cloak",
		"CLOAK",
		"UNCOMMON",
		[[&"defense", 8], [&"max_hp", 19]],
		"Grey once. Now the color of the sky over the flats."
	],
	&"gaugeplate_helm":
	[
		"Gaugeplate Helm",
		"HEAD",
		"RARE",
		[[&"defense", 25], [&"max_hp", 25]],
		"A pressure gauge sits on the brow. It reads how cross you are."
	],
	&"gaugeplate_pauldrons":
	[
		"Gaugeplate Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 23], [&"attack", 5]],
		"Brass, polished every morning by somebody who is no longer there."
	],
	&"gaugeplate_plate":
	[
		"Gaugeplate Plate",
		"CHEST",
		"RARE",
		[[&"defense", 45], [&"attack", 8], [&"max_hp", 34]],
		"There are dials on the front. Do not let the needles reach the red."
	],
	&"gaugeplate_greaves":
	[
		"Gaugeplate Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 28], [&"max_hp", 25]],
		"They hiss a little at the knee. That is normal. Probably."
	],
	&"gaugeplate_sabatons":
	[
		"Gaugeplate Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 23], [&"max_hp", 19]],
		"They leave the same print the machines of the works do."
	],
	&"sootwalker_hood":
	[
		"Sootwalker Hood",
		"HEAD",
		"RARE",
		[[&"defense", 16], [&"attack", 8], [&"crit_chance", 0.05]],
		"Worn by the sweeps who climb the stacks, and come down again."
	],
	&"sootwalker_mantle":
	[
		"Sootwalker Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 16], [&"attack", 9], [&"crit_chance", 0.025]],
		"Soft leather that does not catch on the bricks."
	],
	&"sootwalker_leathers":
	[
		"Sootwalker Leathers",
		"CHEST",
		"RARE",
		[[&"defense", 33], [&"attack", 12], [&"max_hp", 25]],
		"Black. Then the soot made it blacker."
	],
	&"sootwalker_leggings":
	[
		"Sootwalker Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 20], [&"attack", 8], [&"crit_chance", 0.025]],
		"For climbing. Every stack in the Reach is taller than it looks."
	],
	&"sootwalker_boots":
	[
		"Sootwalker Boots",
		"FEET",
		"RARE",
		[[&"defense", 16], [&"attack", 5], [&"move_speed", 0, 0.05]],
		"They grip brick, iron and the edge of a chimney in a high wind."
	],
	&"draftsman_hat":
	[
		"Draftsman's Hat",
		"HEAD",
		"RARE",
		[[&"magic", 8], [&"max_mp", 25]],
		"A wide brim for keeping the drips off the drawings."
	],
	&"draftsman_mantle":
	[
		"Draftsman's Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 8], [&"defense", 12]],
		"Ink on one shoulder, chalk on the other."
	],
	&"draftsman_coat":
	[
		"Draftsman's Coat",
		"CHEST",
		"RARE",
		[[&"magic", 16], [&"defense", 25], [&"max_hp", 29]],
		"Every pocket full of pencils, and every pencil chewed."
	],
	&"draftsman_hose":
	[
		"Draftsman's Hose",
		"LEGS",
		"RARE",
		[[&"magic", 8], [&"defense", 16], [&"max_hp", 14]],
		"Blue, and ruled in faint lines, like the paper."
	],
	&"draftsman_shoes":
	[
		"Draftsman's Shoes",
		"FEET",
		"RARE",
		[[&"magic", 5], [&"defense", 8], [&"move_speed", 0, 0.037]],
		"Quiet. The works did not like to be disturbed while it was being drawn."
	],
	&"smokesignal_cape":
	[
		"Smokesignal Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 16], [&"max_hp", 29]],
		"Red, so that somebody on the Tall Stack can see you through the smog."
	],
	&"colossus_helm":
	[
		"Colossus Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 33], [&"max_hp", 43]],
		"A plate off an idle colossus's face. It still has the look."
	],
	&"colossus_pauldrons":
	[
		"Colossus Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 29], [&"attack", 9], [&"max_hp", 25]],
		"Big enough to carry a boiler on. They did."
	],
	&"colossus_plate":
	[
		"Colossus Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 62], [&"attack", 12], [&"max_hp", 57]],
		"The chest of a machine that got up again. It wants to keep going."
	],
	&"colossus_legplates":
	[
		"Colossus Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 37], [&"max_hp", 43]],
		"They walk on their own, a little, if you stand still."
	],
	&"colossus_sabatons":
	[
		"Colossus Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 29], [&"max_hp", 39]],
		"Each step is a small earthquake. The Reach is used to them."
	],
	&"springheel_hood":
	[
		"Springheel Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 20], [&"attack", 9], [&"crit_chance", 0.062]],
		"Two little lenses at the eyes. The world through them is slightly faster."
	],
	&"springheel_spaulders":
	[
		"Springheel Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 20], [&"attack", 12], [&"crit_chance", 0.025]],
		"Coils sewn into the leather. They push back."
	],
	&"springheel_jerkin":
	[
		"Springheel Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 43], [&"attack", 17], [&"max_hp", 43]],
		"Wound up every morning. It lasts all day, if you do."
	],
	&"springheel_leggings":
	[
		"Springheel Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 28], [&"attack", 9], [&"crit_chance", 0.037]],
		"The knees have springs in. Do not kneel in church."
	],
	&"springheel_boots":
	[
		"Springheel Boots",
		"FEET",
		"EPIC",
		[[&"defense", 20], [&"attack", 8], [&"move_speed", 0, 0.062]],
		"There is a spring in each heel, and it is always ready."
	],
	&"clockwright_hood":
	[
		"Clockwright Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 12], [&"defense", 9], [&"crit_chance", 0.037]],
		"A clock on the brow, keeping someone else's time."
	],
	&"clockwright_mantle":
	[
		"Clockwright Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 12], [&"defense", 12], [&"max_mp", 39]],
		"Small gears stitched into the hem. They turn when you think hard."
	],
	&"clockwright_robe":
	[
		"Clockwright Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 22], [&"defense", 36], [&"max_hp", 48]],
		"Made by the Makers' own tailors, who were also clocks."
	],
	&"clockwright_leggings":
	[
		"Clockwright Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 12], [&"defense", 20], [&"max_hp", 25]],
		"Ticking, softly, at the knee."
	],
	&"clockwright_slippers":
	[
		"Clockwright Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 8], [&"defense", 16], [&"move_speed", 0, 0.05]],
		"Every step lands on the tick. None on the tock."
	],
	&"steamveil_cape":
	[
		"Steamveil Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 23], [&"max_hp", 43], [&"crit_chance", 0.025]],
		"It is always a little damp, and always a little warm, and it always hides you."
	],
}
## Sold by Pell Sprocket in Tinwhistle, after the potions and arrows.
const SHOP: Array[StringName] = [
	&"shift_blade",
	&"gauge_pick",
	&"pushrod",
	&"steam_pipe",
	&"tin_soldier",
	&"spring_bow",
	&"filament",
	&"rivetplate_helm",
	&"stoker_apron",
	&"soot_cloak",
]
const YARD: Dictionary = {&"galvan_bar": 3, &"cogwork": 4, &"nadir_bar": 1}
const WORKS: Dictionary = {&"galvan_bar": 4, &"cogwork": 6, &"obdurite_bar": 1}
const HEART: Dictionary = {&"obdurite_bar": 4, &"mainspring": 1, &"spinel": 1}
## Orsa's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"boilermakers_axe", 29, 1900, 2600, YARD],
	[&"gauge_pick", 29, 1900, 2600, YARD],
	[&"steam_pipe", 29, 1900, 2600, YARD],
	[&"tin_soldier", 29, 1900, 2600, YARD],
	[&"spring_bow", 29, 1900, 2600, YARD],
	[&"filament", 29, 1900, 2600, YARD],
	[&"rivetplate_helm", 29, 1900, 2600, YARD],
	[&"rivetplate_pauldrons", 29, 1900, 2600, YARD],
	[&"rivetplate_plate", 29, 1900, 2600, YARD],
	[&"rivetplate_greaves", 29, 1900, 2600, YARD],
	[&"rivetplate_boots", 29, 1900, 2600, YARD],
	[&"overtime", 31, 2600, 3200, WORKS],
	[&"smokecleaver", 31, 2600, 3200, WORKS],
	[&"drop_forge", 31, 2600, 3200, WORKS],
	[&"escapement", 31, 2600, 3200, WORKS],
	[&"gantry_hook", 31, 2600, 3200, WORKS],
	[&"flue_brush", 31, 2600, 3200, WORKS],
	[&"governor", 31, 2600, 3200, WORKS],
	[&"windup_owl", 31, 2600, 3200, WORKS],
	[&"boiler_door", 31, 2600, 3200, WORKS],
	[&"clockspring", 31, 2600, 3200, WORKS],
	[&"pressure_bolt", 31, 2600, 3200, WORKS],
	[&"red_needle", 31, 2600, 3200, WORKS],
	[&"gaugeplate_helm", 31, 2600, 3200, WORKS],
	[&"gaugeplate_pauldrons", 31, 2600, 3200, WORKS],
	[&"gaugeplate_plate", 31, 2600, 3200, WORKS],
	[&"gaugeplate_greaves", 31, 2600, 3200, WORKS],
	[&"gaugeplate_sabatons", 31, 2600, 3200, WORKS],
	[&"end_of_shift", 34, 4400, 4600, HEART],
	[&"makers_mistake", 34, 4400, 4600, HEART],
	[&"perpetual_motion", 34, 4400, 4600, HEART],
	[&"last_tooth", 34, 4400, 4600, HEART],
	[&"mainshaft", 34, 4400, 4600, HEART],
	[&"safety_valve", 34, 4400, 4600, HEART],
	[&"pendulum", 34, 4400, 4600, HEART],
	[&"clockwork_heart", 34, 4400, 4600, HEART],
	[&"blast_plate", 34, 4400, 4600, HEART],
	[&"long_coil", 34, 4400, 4600, HEART],
	[&"boilershot", 34, 4400, 4600, HEART],
	[&"whistle_stop", 34, 4400, 4600, HEART],
	[&"colossus_helm", 34, 4400, 4600, HEART],
	[&"colossus_pauldrons", 34, 4400, 4600, HEART],
	[&"colossus_plate", 34, 4400, 4600, HEART],
	[&"colossus_legplates", 34, 4400, 4600, HEART],
	[&"colossus_sabatons", 34, 4400, 4600, HEART],
]
## Tam's: the light armor.
const BENCH: Array[Array] = [
	[&"stoker_cap", 30, 1900, 2600, {&"soot_hound_hide": 3, &"cogwork": 3}],
	[&"stoker_mantle", 30, 1900, 2600, {&"soot_hound_hide": 3, &"cogwork": 3}],
	[&"stoker_apron", 30, 1900, 2600, {&"soot_hound_hide": 3, &"cogwork": 3}],
	[&"stoker_trousers", 30, 1900, 2600, {&"soot_hound_hide": 3, &"cogwork": 3}],
	[&"stoker_boots", 30, 1900, 2600, {&"soot_hound_hide": 3, &"cogwork": 3}],
	[&"soot_cloak", 30, 1900, 2600, {&"soot_hound_hide": 3, &"cogwork": 3}],
	[&"sootwalker_hood", 32, 2600, 3200, {&"soot_hound_hide": 5, &"galvan_bar": 1}],
	[&"sootwalker_mantle", 32, 2600, 3200, {&"soot_hound_hide": 5, &"galvan_bar": 1}],
	[&"sootwalker_leathers", 32, 2600, 3200, {&"soot_hound_hide": 5, &"galvan_bar": 1}],
	[&"sootwalker_leggings", 32, 2600, 3200, {&"soot_hound_hide": 5, &"galvan_bar": 1}],
	[&"sootwalker_boots", 32, 2600, 3200, {&"soot_hound_hide": 5, &"galvan_bar": 1}],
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
