extends RefCounted
## The gear of the Undertide (levels 16-29) for tools/build_content.gd, in two tiers. The
## Coral Steps and the Pearlfields drop tier 3 with the Russet Marches and the Rimelands:
## twelve rare weapons and three rare suits of here join that table. From Wreckwall on it
## is tier 4, the first of its kind: 36 weapons (each kind uncommon, rare and epic) and 43
## pieces of armor, with a table of its own (gear_tide). It has no legendary pieces yet:
## those wait for a raid. Icons: assets/_source/art/undertide.txt (rows ICON_ROW+, in this
## order); looks: GearLooksTide.
##
## Balance: the rare pieces of tier 3 are as strong as rime_items.gd's. Tier 4 starts
## (uncommon, main stat 24) where the epics of tier 3 stop (23), like every tier before:
## rare 30, epic 37; shots 13, 16, 19; armor about 1.6 times tier 3 of the same rarity.

const RangedContent = preload("res://tools/content/ranged_content.gd")

const TIER: int = 4
const COAST_TIER: int = 3
const ICON_ROW: int = 355
const ICON_COLUMNS: int = 16
const SHOT: StringName = RangedContent.SHOT
## Weights in the tier 4 drop table: uncommon, rare, epic, and the (older) legendaries.
const TABLE: Array[int] = [520, 340, 130, 10]
## id -> [name, type, rarity, [[stat, flat, percent?], ...], description]. The first
## COAST_WEAPONS are of tier 3.
const COAST_WEAPONS: int = 12
const WEAPONS: Dictionary[StringName, Array] = {
	&"reefcutter":
	[
		"Reefcutter",
		&"sword",
		"RARE",
		[[&"attack", 18], [&"crit_chance", 0.04]],
		"The edge grows back. Overnight, if you leave it in a bucket."
	],
	&"bivalve":
	[
		"Bivalve",
		&"axe",
		"RARE",
		[[&"attack", 19], [&"max_hp", 12]],
		"Opens for anyone. Closes on them, too."
	],
	&"barnacled_mallet":
	[
		"Barnacled Mallet",
		&"hammer",
		"RARE",
		[[&"attack", 18], [&"defense", 5]],
		"The barnacles are staying. They have a lease."
	],
	&"puffer_spine":
	[
		"Puffer Spine",
		&"dagger",
		"RARE",
		[[&"attack", 17], [&"crit_chance", 0.06]],
		"Taken from a puffer that was only trying to make a point."
	],
	&"pearl_gaff":
	[
		"Pearl Gaff",
		&"spear",
		"RARE",
		[[&"attack", 18], [&"crit_multiplier", 0.2]],
		"For reaching what is just out of reach, and pulling."
	],
	&"conch_staff":
	[
		"Conch Staff",
		&"staff",
		"RARE",
		[[&"magic", 18], [&"crit_multiplier", 0.2]],
		"Hold it to your ear and you hear the sea, asking where everybody went."
	],
	&"reef_branch":
	[
		"Reef Branch",
		&"rod",
		"RARE",
		[[&"magic", 18], [&"max_hp", 14]],
		"Still growing. You will want to trim the handle in spring."
	],
	&"sulking_clam":
	[
		"Sulking Clam",
		&"totem",
		"RARE",
		[[&"magic", 17], [&"defense", 6], [&"max_hp", 10]],
		"It has something nice in there. It will not say what. It is waiting to be asked."
	],
	&"mother_of_pearl":
	[
		"Mother-of-Pearl",
		&"shield",
		"RARE",
		[[&"defense", 16], [&"max_hp", 14]],
		"You can see yourself in it, and you look rather good."
	],
	&"seahorse_bow":
	[
		"Seahorse Bow",
		&"bow",
		"RARE",
		[[SHOT, 10], [&"crit_chance", 0.05]],
		"Curls up at both ends when it is happy."
	],
	&"pincer_crossbow":
	[
		"Pincer Crossbow",
		&"crossbow",
		"RARE",
		[[SHOT, 10], [&"defense", 5]],
		"It already knew how to let go suddenly."
	],
	&"bubble_wand":
	[
		"Bubble Wand",
		&"wand",
		"RARE",
		[[SHOT, 10], [&"crit_chance", 0.04]],
		"Harmless, it says on the box. It doesn't say to whom."
	],
	&"boarding_cutlass":
	[
		"Boarding Cutlass",
		&"sword",
		"UNCOMMON",
		[[&"attack", 24]],
		"Bring a rope, a friend, and an excuse."
	],
	&"wrights_adze":
	[
		"Wright's Adze",
		&"axe",
		"UNCOMMON",
		[[&"attack", 26], [&"move_speed", 0, -0.02]],
		"It has built forty ships. It would like to try the other thing."
	],
	&"caulking_mallet":
	[
		"Caulking Mallet",
		&"hammer",
		"UNCOMMON",
		[[&"attack", 24], [&"max_hp", 16]],
		"Keeps the water out. Most of the water. Out of most of the ship."
	],
	&"splicing_fid":
	[
		"Splicing Fid",
		&"dagger",
		"UNCOMMON",
		[[&"attack", 22], [&"crit_chance", 0.03]],
		"Opens a rope gently. You are not a rope."
	],
	&"boathook":
	[
		"Boathook",
		&"spear",
		"UNCOMMON",
		[[&"attack", 24]],
		'Seven feet of "no, you stay over there".'
	],
	&"broken_mast":
	[
		"Broken Mast",
		&"staff",
		"UNCOMMON",
		[[&"magic", 24]],
		"The top third. It remembers the view."
	],
	&"belaying_pin":
	[
		"Belaying Pin",
		&"rod",
		"UNCOMMON",
		[[&"magic", 24], [&"max_mp", 12]],
		"The oldest argument on any ship."
	],
	&"ships_cat":
	[
		"Ship's Cat",
		&"totem",
		"UNCOMMON",
		[[&"magic", 24], [&"defense", 5]],
		"Stuffed, one hopes. The tail moved."
	],
	&"hatch_cover":
	[
		"Hatch Cover",
		&"shield",
		"UNCOMMON",
		[[&"defense", 19]],
		"Somebody is still knocking. Let them."
	],
	&"rigging_bow":
	[
		"Rigging Bow",
		&"bow",
		"UNCOMMON",
		[[SHOT, 13], [&"crit_chance", 0.02]],
		"Strung with a line that once held a mainsail in a gale."
	],
	&"signal_crossbow":
	[
		"Signal Crossbow",
		&"crossbow",
		"UNCOMMON",
		[[SHOT, 13], [&"max_hp", 12]],
		"Red means danger. All the bolts are red."
	],
	&"bosuns_whistle":
	[
		"Bosun's Whistle",
		&"wand",
		"UNCOMMON",
		[[SHOT, 13], [&"max_mp", 12]],
		"Everybody within a mile stands up straight."
	],
	&"captains_argument":
	[
		"Captain's Argument",
		&"sword",
		"RARE",
		[[&"attack", 30], [&"crit_chance", 0.04]],
		"It has never been answered twice."
	],
	&"mastfeller":
	[
		"Mastfeller",
		&"axe",
		"RARE",
		[[&"attack", 32], [&"max_hp", 19]],
		"One good swing, and it isn't a sailing ship any more."
	],
	&"gunners_rammer":
	[
		"Gunner's Rammer",
		&"hammer",
		"RARE",
		[[&"attack", 30], [&"defense", 8]],
		"Push it all in, count to four, step aside."
	],
	&"inkletter":
	[
		"Inkletter",
		&"dagger",
		"RARE",
		[[&"attack", 28], [&"crit_chance", 0.06]],
		"Signs things. The other party rarely reads the terms."
	],
	&"pointing_finger":
	[
		"The Pointing Finger",
		&"spear",
		"RARE",
		[[&"attack", 30], [&"crit_multiplier", 0.2]],
		"Off a figurehead. It is still pointing at somebody, and now you know who."
	],
	&"logkeepers_quill":
	[
		"Logkeeper's Quill",
		&"staff",
		"RARE",
		[[&"magic", 30], [&"crit_multiplier", 0.2]],
		"Whatever it writes down has happened."
	],
	&"spyglass":
	[
		"Spyglass",
		&"rod",
		"RARE",
		[[&"magic", 30], [&"max_hp", 22]],
		"You see them coming from very far away. You see them leaving from nearer."
	],
	&"unsent_message":
	[
		"Unsent Message",
		&"totem",
		"RARE",
		[[&"magic", 28], [&"defense", 10], [&"max_hp", 16]],
		"The bottle is still corked. Nobody wants to be the one who reads it."
	],
	&"porthole":
	[
		"Porthole",
		&"shield",
		"RARE",
		[[&"defense", 26], [&"max_hp", 22]],
		"You can look out. It is not always wise."
	],
	&"shroudstring":
	[
		"Shroudstring",
		&"bow",
		"RARE",
		[[SHOT, 16], [&"crit_chance", 0.05]],
		"It sings before a storm. It has been singing a lot."
	],
	&"swivel_gun":
	[
		"Swivel Gun",
		&"crossbow",
		"RARE",
		[[SHOT, 16], [&"defense", 8]],
		"Meant to be bolted to something. You will have to do."
	],
	&"compass_needle":
	[
		"Compass Needle",
		&"wand",
		"RARE",
		[[SHOT, 16], [&"crit_chance", 0.04]],
		"It points at what you should be pointing at."
	],
	&"last_fathom":
	[
		"The Last Fathom",
		&"sword",
		"EPIC",
		[[&"attack", 37], [&"crit_chance", 0.06], [&"max_hp", 22]],
		"Below this one they stopped counting."
	],
	&"ten_thousand_feet":
	[
		"Ten Thousand Feet",
		&"axe",
		"EPIC",
		[[&"attack", 39], [&"crit_multiplier", 0.25]],
		"That is how far it fell before it was picked up."
	],
	&"nobodys_anchor":
	[
		"Nobody's Anchor",
		&"hammer",
		"EPIC",
		[[&"attack", 37], [&"max_hp", 37], [&"defense", 8]],
		"It came down one night, and no ship ever asked for it."
	],
	&"gulpjaw_tooth":
	[
		"Gulpjaw Tooth",
		&"dagger",
		"EPIC",
		[[&"attack", 35], [&"crit_chance", 0.08], [&"crit_multiplier", 0.2]],
		"There are two hundred more, and they are all behind you."
	],
	&"plumbline":
	[
		"Plumbline",
		&"spear",
		"EPIC",
		[[&"attack", 37], [&"move_speed", 0, 0.03], [&"crit_chance", 0.04]],
		"Straight down. That is all it knows, and all it needs to."
	],
	&"wardens_lamp":
	[
		"Warden's Lamp",
		&"staff",
		"EPIC",
		[[&"magic", 37], [&"max_mp", 31], [&"crit_chance", 0.04]],
		"It was hung out for someone, and it is still not too late."
	],
	&"small_light":
	[
		"A Small Light",
		&"rod",
		"EPIC",
		[[&"magic", 37], [&"max_hp", 28], [&"max_mp", 22]],
		"Follow it. No. Don't. Well, now you have."
	],
	&"something_below":
	[
		"Something Below",
		&"totem",
		"EPIC",
		[[&"magic", 35], [&"defense", 15], [&"max_hp", 28]],
		"It has too many arms to be a doll and too much patience to be alive."
	],
	&"bulkhead":
	[
		"Bulkhead",
		&"shield",
		"EPIC",
		[[&"defense", 34], [&"max_hp", 43]],
		"The whole sea leaned on it once. It leaned back."
	],
	&"long_lure":
	[
		"The Long Lure",
		&"bow",
		"EPIC",
		[[SHOT, 19], [&"crit_chance", 0.06], [&"crit_multiplier", 0.2]],
		"The pretty part is at one end. You are at the other. Enjoy that."
	],
	&"depth_charge":
	[
		"Depth Charge",
		&"crossbow",
		"EPIC",
		[[SHOT, 19], [&"crit_multiplier", 0.35]],
		"Set it for the depth you are at, and then be at another."
	],
	&"blink":
	[
		"Blink",
		&"wand",
		"EPIC",
		[[SHOT, 19], [&"max_mp", 31], [&"crit_chance", 0.05]],
		"On, off. On. It is nearer when it's on."
	],
}
## Tier 3. id -> [name, slot, rarity, [[stat, flat, percent?], ...], description]
const COAST_ARMOR: Dictionary[StringName, Array] = {
	&"reefwarden_helm":
	[
		"Reefwarden Helm",
		"HEAD",
		"RARE",
		[[&"defense", 10], [&"max_hp", 10]],
		"The antlers weren't there when you bought it."
	],
	&"reefwarden_pauldrons":
	[
		"Reefwarden Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 9], [&"attack", 2]],
		"Two small fish live in the left one. Mind them."
	],
	&"reefwarden_plate":
	[
		"Reefwarden Plate",
		"CHEST",
		"RARE",
		[[&"defense", 18], [&"attack", 3], [&"max_hp", 14]],
		"It is not heavy. It is settled."
	],
	&"reefwarden_greaves":
	[
		"Reefwarden Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 11], [&"max_hp", 10]],
		"They grow a ring a year, like trees, or like waistlines."
	],
	&"reefwarden_sabatons":
	[
		"Reefwarden Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 9], [&"max_hp", 8]],
		"You leave little gardens where you stand too long."
	],
	&"pufferskin_cap":
	[
		"Pufferskin Cap",
		"HEAD",
		"RARE",
		[[&"defense", 6], [&"attack", 3], [&"crit_chance", 0.04]],
		"Don't startle it. It is on your head."
	],
	&"pufferskin_mantle":
	[
		"Pufferskin Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 6], [&"attack", 4], [&"crit_chance", 0.02]],
		"Gives you twice the shoulders the moment you are insulted."
	],
	&"pufferskin_vest":
	[
		"Pufferskin Vest",
		"CHEST",
		"RARE",
		[[&"defense", 13], [&"attack", 5], [&"max_hp", 10]],
		"Nobody hugs you, but nobody bites you either."
	],
	&"pufferskin_leggings":
	[
		"Pufferskin Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 8], [&"attack", 3], [&"crit_chance", 0.02]],
		"Sitting down is a decision now."
	],
	&"pufferskin_boots":
	[
		"Pufferskin Boots",
		"FEET",
		"RARE",
		[[&"defense", 6], [&"attack", 2], [&"move_speed", 0, 0.04]],
		"They squeak when you sneak. Everybody assumes it was a gull."
	],
	&"nacre_crown":
	[
		"Nacre Crown",
		"HEAD",
		"RARE",
		[[&"magic", 3], [&"max_mp", 10]],
		"Something irritated a clam for sixty years, and here it is."
	],
	&"nacre_mantle":
	[
		"Nacre Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 3], [&"defense", 5]],
		"Pink from the left, green from the right, priceless from the front."
	],
	&"nacre_robe":
	[
		"Nacre Robe",
		"CHEST",
		"RARE",
		[[&"magic", 6], [&"defense", 10], [&"max_hp", 12]],
		"Layer upon layer upon layer, out of spite. It is beautiful."
	],
	&"nacre_hose":
	[
		"Nacre Hose",
		"LEGS",
		"RARE",
		[[&"magic", 3], [&"defense", 6], [&"max_hp", 6]],
		"They shimmer. You will be asked about them."
	],
	&"nacre_slippers":
	[
		"Nacre Slippers",
		"FEET",
		"RARE",
		[[&"magic", 2], [&"defense", 3], [&"move_speed", 0, 0.03]],
		"For walking on pearls. Badly."
	],
}
## Tier 4, in the same form.
const ARMOR: Dictionary[StringName, Array] = {
	&"hullplate_helm":
	[
		"Hullplate Helm",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 13]],
		"There is a number painted on the back. It is how deep you may go."
	],
	&"hullplate_pauldrons":
	[
		"Hullplate Pauldrons",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 11]],
		"Port and starboard. Do not mix them up."
	],
	&"hullplate_coat":
	[
		"Hullplate Coat",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 23], [&"max_hp", 12]],
		"It kept the sea out for thirty years. Mostly."
	],
	&"hullplate_greaves":
	[
		"Hullplate Greaves",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 13]],
		"A little rust. It is only sentimental."
	],
	&"hullplate_boots":
	["Hullplate Boots", "FEET", "UNCOMMON", [[&"defense", 11]], "Below the waterline."],
	&"shipwright_bandana":
	[
		"Shipwright Bandana",
		"HEAD",
		"UNCOMMON",
		[[&"defense", 6], [&"attack", 3], [&"crit_chance", 0.02]],
		"The pencil has been behind that ear since the keel was laid."
	],
	&"shipwright_mantle":
	[
		"Shipwright Mantle",
		"SHOULDERS",
		"UNCOMMON",
		[[&"defense", 6], [&"attack", 3], [&"max_hp", 8]],
		"Sawdust. You will never get it all out."
	],
	&"shipwright_vest":
	[
		"Shipwright Vest",
		"CHEST",
		"UNCOMMON",
		[[&"defense", 13], [&"attack", 5], [&"max_hp", 12]],
		"Eleven pockets, nine of them full of nails."
	],
	&"shipwright_trousers":
	[
		"Shipwright Trousers",
		"LEGS",
		"UNCOMMON",
		[[&"defense", 8], [&"attack", 3], [&"max_hp", 9]],
		"Tarred at the knee, twice."
	],
	&"shipwright_boots":
	[
		"Shipwright Boots",
		"FEET",
		"UNCOMMON",
		[[&"defense", 6], [&"attack", 2], [&"move_speed", 0, 0.02]],
		"They have never been dry, and they have made their peace with it."
	],
	&"sailcloth_cloak":
	[
		"Sailcloth Cloak",
		"CLOAK",
		"UNCOMMON",
		[[&"defense", 5], [&"max_hp", 12]],
		"In a good wind you arrive before you decided to go."
	],
	&"broadside_helm":
	[
		"Broadside Helm",
		"HEAD",
		"RARE",
		[[&"defense", 16], [&"max_hp", 16]],
		"You will not hear a thing. You weren't going to, after today."
	],
	&"broadside_pauldrons":
	[
		"Broadside Pauldrons",
		"SHOULDERS",
		"RARE",
		[[&"defense", 15], [&"attack", 3]],
		"Cast from the same gun."
	],
	&"broadside_plate":
	[
		"Broadside Plate",
		"CHEST",
		"RARE",
		[[&"defense", 29], [&"attack", 5], [&"max_hp", 22]],
		"There is a dent in it the size of a cannonball. That is what the dent is."
	],
	&"broadside_greaves":
	[
		"Broadside Greaves",
		"LEGS",
		"RARE",
		[[&"defense", 18], [&"max_hp", 16]],
		"Braced for the recoil, forever."
	],
	&"broadside_sabatons":
	[
		"Broadside Sabatons",
		"FEET",
		"RARE",
		[[&"defense", 15], [&"max_hp", 12]],
		"Stand fast, they said. So they did. So they are."
	],
	&"inkrunner_hood":
	[
		"Inkrunner Hood",
		"HEAD",
		"RARE",
		[[&"defense", 10], [&"attack", 5], [&"crit_chance", 0.04]],
		"It is always a little bit later in there."
	],
	&"inkrunner_mantle":
	[
		"Inkrunner Mantle",
		"SHOULDERS",
		"RARE",
		[[&"defense", 10], [&"attack", 6], [&"crit_chance", 0.02]],
		"The stain moves when nobody is looking. So it moves a lot."
	],
	&"inkrunner_leathers":
	[
		"Inkrunner Leathers",
		"CHEST",
		"RARE",
		[[&"defense", 21], [&"attack", 8], [&"max_hp", 16]],
		"A name was written on the inside. It has run."
	],
	&"inkrunner_leggings":
	[
		"Inkrunner Leggings",
		"LEGS",
		"RARE",
		[[&"defense", 13], [&"attack", 5], [&"crit_chance", 0.02]],
		"Three nights in the inkwell, and one good shake."
	],
	&"inkrunner_boots":
	[
		"Inkrunner Boots",
		"FEET",
		"RARE",
		[[&"defense", 10], [&"attack", 3], [&"move_speed", 0, 0.04]],
		"Leave a full stop with every step."
	],
	&"purser_hat":
	[
		"Purser's Hat",
		"HEAD",
		"RARE",
		[[&"magic", 5], [&"max_mp", 16]],
		"Three corners. One for each set of books."
	],
	&"purser_mantle":
	[
		"Purser's Mantle",
		"SHOULDERS",
		"RARE",
		[[&"magic", 5], [&"defense", 8]],
		"Everything that went down is on a list. The list is in here."
	],
	&"purser_coat":
	[
		"Purser's Coat",
		"CHEST",
		"RARE",
		[[&"magic", 10], [&"defense", 16], [&"max_hp", 19]],
		"Forty-one buttons. He knew exactly."
	],
	&"purser_hose":
	[
		"Purser's Hose",
		"LEGS",
		"RARE",
		[[&"magic", 5], [&"defense", 10], [&"max_hp", 9]],
		"White, pressed, and at the bottom of the sea. Standards."
	],
	&"purser_shoes":
	[
		"Purser's Shoes",
		"FEET",
		"RARE",
		[[&"magic", 3], [&"defense", 5], [&"move_speed", 0, 0.03]],
		"The buckles were an expense. It was noted."
	],
	&"signal_cape":
	[
		"Signal Cape",
		"CLOAK",
		"RARE",
		[[&"defense", 10], [&"max_hp", 19]],
		'Waved once, slowly, it means "I am in difficulty". You are not. They are.'
	],
	&"bellwrought_helm":
	[
		"Bellwrought Helm",
		"HEAD",
		"EPIC",
		[[&"defense", 21], [&"max_hp", 28]],
		"The world sounds far away and full of water. It is."
	],
	&"bellwrought_pauldrons":
	[
		"Bellwrought Pauldrons",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 19], [&"attack", 6], [&"max_hp", 16]],
		"Bolted on from the outside, by someone who wished you luck."
	],
	&"bellwrought_plate":
	[
		"Bellwrought Plate",
		"CHEST",
		"EPIC",
		[[&"defense", 40], [&"attack", 8], [&"max_hp", 37]],
		"Down here, the only thing pushing harder than you is everything."
	],
	&"bellwrought_legplates":
	[
		"Bellwrought Legplates",
		"LEGS",
		"EPIC",
		[[&"defense", 24], [&"max_hp", 28]],
		"You do not walk. You are lowered."
	],
	&"bellwrought_sabatons":
	[
		"Bellwrought Sabatons",
		"FEET",
		"EPIC",
		[[&"defense", 19], [&"max_hp", 25]],
		"Lead soles. You will know where the ground is."
	],
	&"gulpjaw_hood":
	[
		"Gulpjaw Hood",
		"HEAD",
		"EPIC",
		[[&"defense", 13], [&"attack", 6], [&"crit_chance", 0.05]],
		"The last thing a lot of fish saw. The view from inside is better."
	],
	&"gulpjaw_spaulders":
	[
		"Gulpjaw Spaulders",
		"SHOULDERS",
		"EPIC",
		[[&"defense", 13], [&"attack", 8], [&"crit_chance", 0.02]],
		"They unhinge. Try not to think about when."
	],
	&"gulpjaw_jerkin":
	[
		"Gulpjaw Jerkin",
		"CHEST",
		"EPIC",
		[[&"defense", 28], [&"attack", 11], [&"max_hp", 28]],
		"It stretches to fit whatever you have had for dinner."
	],
	&"gulpjaw_leggings":
	[
		"Gulpjaw Leggings",
		"LEGS",
		"EPIC",
		[[&"defense", 18], [&"attack", 6], [&"crit_chance", 0.03]],
		"Cold, black, and faster than they look."
	],
	&"gulpjaw_boots":
	[
		"Gulpjaw Boots",
		"FEET",
		"EPIC",
		[[&"defense", 13], [&"attack", 5], [&"move_speed", 0, 0.05]],
		"They swallow each step."
	],
	&"glimmerveil_hood":
	[
		"Glimmerveil Hood",
		"HEAD",
		"EPIC",
		[[&"magic", 8], [&"defense", 6], [&"crit_chance", 0.03]],
		"It pulses when you think. It goes quite bright sometimes."
	],
	&"glimmerveil_mantle":
	[
		"Glimmerveil Mantle",
		"SHOULDERS",
		"EPIC",
		[[&"magic", 8], [&"defense", 8], [&"max_mp", 25]],
		"Weighs nothing. Stings a little. Beautiful things do."
	],
	&"glimmerveil_robe":
	[
		"Glimmerveil Robe",
		"CHEST",
		"EPIC",
		[[&"magic", 14], [&"defense", 23], [&"max_hp", 31]],
		"Whatever used to live in it left the lights on."
	],
	&"glimmerveil_leggings":
	[
		"Glimmerveil Leggings",
		"LEGS",
		"EPIC",
		[[&"magic", 8], [&"defense", 13], [&"max_hp", 16]],
		"They drift a moment after you have stopped."
	],
	&"glimmerveil_slippers":
	[
		"Glimmerveil Slippers",
		"FEET",
		"EPIC",
		[[&"magic", 5], [&"defense", 10], [&"move_speed", 0, 0.04]],
		"You touch the ground out of courtesy."
	],
	&"nightwater_cape":
	[
		"Nightwater Cape",
		"CLOAK",
		"EPIC",
		[[&"defense", 15], [&"max_hp", 28], [&"crit_chance", 0.02]],
		"A piece of the dark from right at the bottom. There was plenty."
	],
}
## Sold by Ottoline in Hangwater, after her potions and arrows.
const SHOP: Array[StringName] = [
	&"boarding_cutlass",
	&"splicing_fid",
	&"boathook",
	&"broken_mast",
	&"ships_cat",
	&"rigging_bow",
	&"bosuns_whistle",
	&"hullplate_helm",
	&"shipwright_vest",
	&"sailcloth_cloak",
]
const REEF: Dictionary = {&"kingsilver_bar": 2, &"wolfram_bar": 2, &"nacre_lily": 4}
const DOCK: Dictionary = {&"tideiron_bar": 2, &"rustweed": 3}
const DECK: Dictionary = {&"tideiron_bar": 4, &"rustweed": 4, &"kingsilver_bar": 1}
const DEEP: Dictionary = {&"nadir_bar": 4, &"glowkelp": 5, &"aquamarine": 1}
## Dorrit's own recipes: [output, smithing level, gold, xp, {material: count}].
const RECIPES: Array[Array] = [
	[&"reefcutter", 17, 700, 820, REEF],
	[&"bivalve", 17, 700, 820, REEF],
	[&"barnacled_mallet", 17, 700, 820, REEF],
	[&"puffer_spine", 17, 700, 820, REEF],
	[&"pearl_gaff", 17, 700, 820, REEF],
	[&"conch_staff", 17, 700, 820, REEF],
	[&"reef_branch", 17, 700, 820, REEF],
	[&"sulking_clam", 17, 700, 820, REEF],
	[&"mother_of_pearl", 17, 700, 820, REEF],
	[&"seahorse_bow", 17, 700, 820, REEF],
	[&"pincer_crossbow", 17, 700, 820, REEF],
	[&"bubble_wand", 17, 700, 820, REEF],
	[&"reefwarden_helm", 17, 700, 820, REEF],
	[&"reefwarden_pauldrons", 17, 700, 820, REEF],
	[&"reefwarden_plate", 17, 700, 820, REEF],
	[&"reefwarden_greaves", 17, 700, 820, REEF],
	[&"reefwarden_sabatons", 17, 700, 820, REEF],
	[&"wrights_adze", 21, 900, 1300, DOCK],
	[&"caulking_mallet", 21, 900, 1300, DOCK],
	[&"belaying_pin", 21, 900, 1300, DOCK],
	[&"hatch_cover", 21, 900, 1300, DOCK],
	[&"signal_crossbow", 21, 900, 1300, DOCK],
	[&"hullplate_helm", 21, 900, 1300, DOCK],
	[&"hullplate_pauldrons", 21, 900, 1300, DOCK],
	[&"hullplate_coat", 21, 900, 1300, DOCK],
	[&"hullplate_greaves", 21, 900, 1300, DOCK],
	[&"hullplate_boots", 21, 900, 1300, DOCK],
	[&"captains_argument", 23, 1500, 2000, DECK],
	[&"mastfeller", 23, 1500, 2000, DECK],
	[&"gunners_rammer", 23, 1500, 2000, DECK],
	[&"inkletter", 23, 1500, 2000, DECK],
	[&"pointing_finger", 23, 1500, 2000, DECK],
	[&"logkeepers_quill", 23, 1500, 2000, DECK],
	[&"spyglass", 23, 1500, 2000, DECK],
	[&"unsent_message", 23, 1500, 2000, DECK],
	[&"porthole", 23, 1500, 2000, DECK],
	[&"shroudstring", 23, 1500, 2000, DECK],
	[&"swivel_gun", 23, 1500, 2000, DECK],
	[&"compass_needle", 23, 1500, 2000, DECK],
	[&"broadside_helm", 23, 1500, 2000, DECK],
	[&"broadside_pauldrons", 23, 1500, 2000, DECK],
	[&"broadside_plate", 23, 1500, 2000, DECK],
	[&"broadside_greaves", 23, 1500, 2000, DECK],
	[&"broadside_sabatons", 23, 1500, 2000, DECK],
	[&"last_fathom", 27, 3200, 3400, DEEP],
	[&"ten_thousand_feet", 27, 3200, 3400, DEEP],
	[&"nobodys_anchor", 27, 3200, 3400, DEEP],
	[&"gulpjaw_tooth", 27, 3200, 3400, DEEP],
	[&"plumbline", 27, 3200, 3400, DEEP],
	[&"wardens_lamp", 27, 3200, 3400, DEEP],
	[&"small_light", 27, 3200, 3400, DEEP],
	[&"something_below", 27, 3200, 3400, DEEP],
	[&"bulkhead", 27, 3200, 3400, DEEP],
	[&"long_lure", 27, 3200, 3400, DEEP],
	[&"depth_charge", 27, 3200, 3400, DEEP],
	[&"blink", 27, 3200, 3400, DEEP],
	[&"bellwrought_helm", 27, 3200, 3400, DEEP],
	[&"bellwrought_pauldrons", 27, 3200, 3400, DEEP],
	[&"bellwrought_plate", 28, 4200, 4200, {&"nadir_bar": 7, &"glowkelp": 8, &"aquamarine": 2}],
	[&"bellwrought_legplates", 27, 3200, 3400, DEEP],
	[&"bellwrought_sabatons", 27, 3200, 3400, DEEP],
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
			"tier": COAST_TIER if index < COAST_WEAPONS else TIER,
			"mods": def[3],
			"affixes": affixes,
			"text": def[4],
		}
		items[id] = builder.call(
			&"_save", builder.call(&"_item", values), "res://data/items/%s.tres" % id
		)
		index += 1
