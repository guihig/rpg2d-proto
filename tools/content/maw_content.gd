extends "res://tools/content/land_content.gd"
## The Greenmaw (levels 4-16) for tools/build_content.gd: twelve enemies with their shots
## and loot, the jungle's herbs and what is brewed from them, Vinewharf's shop, forge,
## cauldron and workbench, and the quests. The gear is in maw_items.gd, the land itself in
## maw_layout.gd, roles and spells in enemy_roles.gd (which also sets the final HP and
## XP); the tables' formats are in land_content.gd.
##
## Balance: levels 4-9 are as strong as Whisperwood to Ashen Ridge, 10-16 as strong as
## the Amberlands and a little past them.
##   Mudsnout 4      a long charge out of a wallow
##   Dartling 5      keeps away and blows two quick darts
##   Snapfern 6      sits still, then snaps from close by
##   Honeyguard 8    three stings, fast and flat
##   Petalmoth 8     drowsy pollen underfoot, petals all around; break the pollen
##   Rosemantis 9    looks like a flower until it doesn't; very short windup
##   Maskling 10     spear in hand, always with friends
##   Drumhand 11     mends the others with a beat and shakes the ground in rings
##   Idolcat 12      a stone cat: hard to hurt, hard to push
##   Stormquill 13   a fan of quills from far off
##   Sparktoad 14    calls lightning down on you; the cast to break in Thunderroot
##   Rootwarden 15   the elite: a tree that has been hit often enough to hit back

const MawItems = preload("res://tools/content/maw_items.gd")

const KILL: QuestObjective.Kind = QuestObjective.Kind.KILL
const COLLECT: QuestObjective.Kind = QuestObjective.Kind.COLLECT
const EXPLORE: QuestObjective.Kind = QuestObjective.Kind.EXPLORE
const CRAFT: QuestObjective.Kind = QuestObjective.Kind.CRAFT
const UNCOMMON: int = ItemData.Rarity.UNCOMMON
const RARE: int = ItemData.Rarity.RARE
const EPIC: int = ItemData.Rarity.EPIC
const NO_GEAR: int = -1

const PATTERNS: Dictionary[String, Dictionary] = {
	"dartling_darts":
	{"count": 1, "speed": 140.0, "damage": 3, "waves": 2, "wave_delay": 0.2, "windup": 0.45},
	"honeyguard_sting":
	{"count": 3, "spread_degrees": 26.0, "speed": 128.0, "damage": 5, "windup": 0.45},
	"moth_storm":
	{
		"count": 3,
		"spread_degrees": 360.0,
		"speed": 62.0,
		"damage": 5,
		"waves": 7,
		"wave_delay": 0.15,
		"rotation_per_wave_degrees": 20.0,
	},
	"moth_flutter":
	{
		"count": 2,
		"spread_degrees": 22.0,
		"speed": 90.0,
		"damage": 5,
		"waves": 2,
		"wave_delay": 0.22
	},
	"drum_ring":
	{
		"count": 12,
		"spread_degrees": 360.0,
		"speed": 70.0,
		"damage": 6,
		"waves": 3,
		"wave_delay": 0.4,
		"rotation_per_wave_degrees": 15.0,
	},
	"drum_roll":
	{
		"count": 1,
		"speed": 118.0,
		"damage": 6,
		"waves": 4,
		"wave_delay": 0.14,
	},
	"quill_fan": {"count": 3, "spread_degrees": 20.0, "speed": 160.0, "damage": 8, "windup": 0.45},
	"toad_arc":
	{
		"count": 3,
		"spread_degrees": 360.0,
		"speed": 84.0,
		"damage": 8,
		"waves": 8,
		"wave_delay": 0.13,
		"rotation_per_wave_degrees": 26.0,
	},
	"toad_static":
	{
		"count": 3,
		"spread_degrees": 30.0,
		"speed": 122.0,
		"damage": 7,
		"waves": 2,
		"wave_delay": 0.2
	},
}
const ENEMIES: Dictionary[StringName, Array] = {
	&"mudsnout":
	[
		"Mudsnout",
		4,
		8,
		{&"attack": 2, &"defense": 1, &"move_speed": 50.0},
		{
			"steady": true,
			"aggro_range": 105.0,
			"leash_range": 220.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.7
		},
		[2, 5, 0.35],
		[20, 1, {&"iron_ore": 1}],
	],
	&"dartling":
	[
		"Dartling",
		5,
		10,
		{&"attack": 1, &"defense": 1, &"move_speed": 44.0},
		{
			"aggro_range": 140.0,
			"leash_range": 240.0,
			"attack_range": 128.0,
			"attack_cooldown": 1.6,
			"preferred_distance": 90.0
		},
		[3, 7, 0.45],
		[16, 2, {&"spider_silk": 3, &"fiddlehead": 2}],
	],
	&"snapfern":
	[
		"Snapfern",
		6,
		13,
		{&"attack": 3, &"defense": 2, &"move_speed": 40.0},
		{"aggro_range": 78.0, "leash_range": 200.0, "attack_range": 64.0, "attack_cooldown": 1.3},
		[3, 8, 0.4],
		[16, 2, {&"spider_silk": 2, &"shade_essence": 1}],
	],
	&"honeyguard":
	[
		"Honeyguard",
		8,
		17,
		{&"attack": 2, &"defense": 2, &"move_speed": 52.0},
		{
			"aggro_range": 145.0,
			"leash_range": 250.0,
			"attack_range": 130.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 85.0
		},
		[4, 9, 0.4],
		[15, 2, {&"nectarcup": 1, &"shade_essence": 1}],
	],
	&"petalmoth":
	[
		"Petalmoth",
		8,
		18,
		{&"attack": 1, &"defense": 2, &"move_speed": 40.0},
		{
			"aggro_range": 145.0,
			"leash_range": 245.0,
			"attack_range": 135.0,
			"attack_cooldown": 1.7,
			"preferred_distance": 95.0
		},
		[5, 11, 0.45],
		[14, 2, {&"shade_essence": 3, &"spirit_shard": 1, &"spider_silk": 2}],
	],
	&"rosemantis":
	[
		"Rosemantis",
		9,
		20,
		{&"attack": 5, &"defense": 3, &"move_speed": 66.0},
		{
			"steady": true,
			"aggro_range": 95.0,
			"leash_range": 250.0,
			"attack_range": 72.0,
			"attack_cooldown": 1.2
		},
		[5, 11, 0.45],
		[15, 2, {&"shade_essence": 2, &"nectarcup": 1}],
	],
	&"maskling":
	[
		"Maskling",
		10,
		20,
		{&"attack": 9, &"defense": 4, &"move_speed": 66.0},
		{
			"steady": true,
			"aggro_range": 140.0,
			"leash_range": 255.0,
			"attack_range": 70.0,
			"attack_cooldown": 1.2
		},
		[6, 13, 0.5],
		[14, 2, {&"raw_amber": 1, &"spirit_shard": 1}],
	],
	&"drumhand":
	[
		"Drumhand",
		11,
		26,
		{&"attack": 4, &"defense": 4, &"move_speed": 38.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 138.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[8, 16, 0.55],
		[12, 2, {&"spirit_shard": 2, &"hushcap": 1}],
	],
	&"idolcat":
	[
		"Idolcat",
		12,
		29,
		{&"attack": 14, &"defense": 12, &"move_speed": 58.0},
		{
			"steady": true,
			"aggro_range": 110.0,
			"leash_range": 240.0,
			"attack_range": 84.0,
			"attack_cooldown": 1.5
		},
		[9, 18, 0.5],
		[12, 3, {&"raw_amber": 2, &"obsidian": 1}],
	],
	&"stormquill":
	[
		"Stormquill",
		13,
		29,
		{&"attack": 6, &"defense": 5, &"move_speed": 56.0},
		{
			"aggro_range": 160.0,
			"leash_range": 270.0,
			"attack_range": 146.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 105.0
		},
		[10, 20, 0.45],
		[13, 3, {&"raw_amber": 1, &"spider_silk": 1}],
	],
	&"sparktoad":
	[
		"Sparktoad",
		14,
		34,
		{&"attack": 7, &"defense": 6, &"move_speed": 36.0},
		{
			"aggro_range": 155.0,
			"leash_range": 260.0,
			"attack_range": 145.0,
			"attack_cooldown": 1.5,
			"preferred_distance": 100.0
		},
		[12, 24, 0.5],
		[12, 3, {&"spirit_shard": 2, &"stormroot": 1}],
	],
	&"rootwarden":
	[
		"Rootwarden",
		15,
		66,
		{&"attack": 24, &"defense": 14, &"move_speed": 36.0},
		{
			"steady": true,
			"aggro_range": 115.0,
			"leash_range": 235.0,
			"attack_range": 78.0,
			"attack_cooldown": 1.7
		},
		[28, 50, 0.85],
		[5, 6, {&"raw_amber": 3, &"opal": 1}],
		true,
	],
}

const MATERIALS: Array[Array] = [
	[
		&"fiddlehead",
		"Fiddlehead",
		Vector2i(4, 209),
		0,
		5,
		"Rolled up tight. It will open when it's ready, not before."
	],
	[&"nectarcup", "Nectarcup", Vector2i(5, 209), 1, 9, "Carry it level."],
	[&"hushcap", "Hushcap", Vector2i(6, 209), 1, 15, "It swallows every sound around it."],
	[&"stormroot", "Stormroot", Vector2i(7, 209), 2, 24, "It still ticks."],
	[&"mudsnout_hide", "Mudsnout Hide", Vector2i(10, 209), 0, 8, "Wash twice. Then twice more."],
	[&"sparktoad_skin", "Sparktoad Skin", Vector2i(11, 209), 1, 34, "Touch it with one hand only."],
]
const POTIONS: Array[Array] = [
	[&"nectar_draught", "Nectar Draught", Vector2i(8, 209), 2, 50, 80],
	[&"stormroot_tonic", "Stormroot Tonic", Vector2i(9, 209), 3, 150, 180],
]
## One herb per region, a region's worth of Herbalism apart.
const NODES: Array[Array] = [
	[&"fiddlehead", "Fiddlehead", "Pick", &"fiddlehead", 3, 25, Vector2i(0, 209), 120.0],
	[&"nectarcup", "Nectarcup", "Pick", &"nectarcup", 6, 45, Vector2i(1, 209), 120.0],
	[&"hushcap", "Hushcap", "Pick", &"hushcap", 10, 80, Vector2i(2, 209), 120.0],
	[&"stormroot", "Stormroot", "Dig up", &"stormroot", 14, 130, Vector2i(3, 209), 120.0],
]
const BREWS: Array[Array] = [
	[&"health_potion", 1, 2, 25, {&"fiddlehead": 1}, 2],
	[&"greater_potion", 3, 5, 40, {&"fiddlehead": 3}, 2],
	[&"superior_potion", 5, 10, 60, {&"fiddlehead": 2, &"nectarcup": 1}, 2],
	[&"nectar_draught", 6, 18, 80, {&"nectarcup": 3}, 2],
	[&"palmheart_cordial", 11, 45, 160, {&"hushcap": 3, &"nectarcup": 1}, 2],
	[&"stormroot_tonic", 13, 65, 210, {&"stormroot": 3, &"hushcap": 1}],
]
const KNIVES: Array[Array] = [
	[&"steel_knife", 4, 40, 100, {&"steel_bar": 2, &"mudsnout_hide": 3}],
	[&"obsidian_knife", 7, 130, 200, {&"obsidian_bar": 2, &"mudsnout_hide": 5, &"garnet": 1}],
	[&"red_gold_knife", 11, 360, 500, {&"red_gold_bar": 2, &"sparktoad_skin": 1, &"opal": 1}],
]
const BENCH: Array[Array] = [
	[&"linen_pouch", 1, 5, 35, {&"mudsnout_hide": 2}],
	[&"travelers_satchel", 2, 20, 60, {&"mudsnout_hide": 4, &"fiddlehead": 3}],
	[&"tent_kit", 2, 15, 60, {&"mudsnout_hide": 3, &"spider_silk": 3, &"firewood": 2}],
	[&"camp_kit", 5, 80, 160, {&"tent_kit": 1, &"mudsnout_hide": 8, &"nectarcup": 3, &"coal": 3}],
	[&"hide_quiver", 3, 40, 90, {&"mudsnout_hide": 5, &"spider_silk": 3}],
	[&"delvers_pack", 4, 60, 120, {&"mudsnout_hide": 8, &"spider_silk": 6}],
	[&"fernweave_hood", 3, 25, 70, {&"mudsnout_hide": 1, &"fiddlehead": 4}],
	[&"fernweave_mantle", 3, 25, 70, {&"mudsnout_hide": 1, &"fiddlehead": 4}],
	[&"fernweave_robe", 4, 35, 95, {&"mudsnout_hide": 2, &"fiddlehead": 7}],
	[&"fernweave_leggings", 4, 30, 80, {&"mudsnout_hide": 2, &"fiddlehead": 5}],
	[&"fernweave_sandals", 3, 20, 60, {&"mudsnout_hide": 1, &"fiddlehead": 3}],
	[&"petalfall_cloak", 7, 150, 190, {&"nectarcup": 5, &"spider_silk": 6}],
	[&"drumhide_mask", 9, 130, 240, {&"mudsnout_hide": 8, &"hushcap": 3, &"raw_amber": 2}],
	[&"drumhide_spaulders", 9, 130, 240, {&"mudsnout_hide": 8, &"hushcap": 3, &"raw_amber": 2}],
	[&"drumhide_vest", 10, 220, 330, {&"mudsnout_hide": 12, &"hushcap": 5, &"raw_amber": 4}],
	[&"drumhide_kilt", 10, 140, 260, {&"mudsnout_hide": 10, &"hushcap": 3, &"raw_amber": 2}],
	[&"drumhide_boots", 9, 120, 240, {&"mudsnout_hide": 6, &"hushcap": 3, &"raw_amber": 2}],
	[&"thunderhide_cape", 13, 420, 540, {&"sparktoad_skin": 6, &"stormroot": 4, &"opal": 1}],
]
## What Korrin makes the way the smiths of the other towns do.
const COMMON_FORGE: Array[StringName] = [
	&"iron_bar",
	&"steel_bar",
	&"obsidian_bar",
	&"steel_pickaxe",
	&"obsidian_pickaxe",
	&"steel_rod",
	&"obsidian_rod",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
]
const AMBER_FORGE: Array[StringName] = [&"red_gold_bar", &"red_gold_pickaxe", &"red_gold_rod"]
const STOCK: Array[StringName] = [
	&"health_potion",
	&"greater_potion",
	&"superior_potion",
	&"brine_tonic",
	&"plain_arrow",
	&"barbed_arrow",
	&"ember_arrow",
	&"iron_ore",
	&"spider_silk",
	&"linen_pouch",
	&"travelers_satchel",
]
const QUESTS: Dictionary[StringName, Array] = {
	&"oyelle_1_mud":
	[
		"Something in the Garden",
		"Harbormother Oyelle",
		[],
		[[KILL, &"mudsnout", 6, "Mudsnouts driven off"]],
		[
			"You're dry. So you came by ship, and nobody has warned you yet. Good.",
			"Mudsnouts root up everything we plant. Six fewer would be six gardens more.",
			"They lower the head, they scrape, they come. Be somewhere else by then.",
		],
		["Six mudsnouts, east of the wharf. Step aside when they scrape."],
		["Quiet as Sunday out there. We'll eat greens this week. We always eat greens."],
		45,
		90,
		UNCOMMON,
		1,
		[],
	],
	&"oyelle_2_road":
	[
		"The Road Moved",
		"Harbormother Oyelle",
		[&"oyelle_1_mud"],
		[[EXPLORE, &"fiddlehead", 1, "Follow the road to Fiddlehead"]],
		[
			"We lay the Root Road every spring. By autumn the jungle has had other ideas.",
			"Walk it to Fiddlehead and tell me where it goes this year.",
		],
		["East along the Root Road. Fiddlehead is under the tallest ferns."],
		["Still there? Both of them? Then somebody down there is listening to me."],
		35,
		70,
		NO_GEAR,
		1,
		[&"greater_potion", &"greater_potion"],
	],
	&"korrin_1_rust":
	[
		"Rust Never Rests",
		"Korrin Dewhammer",
		[],
		[[COLLECT, &"iron_ore", 6, "Iron ore"]],
		[
			"See this? A hammer, yesterday. Today it's a rumor.",
			"I need ore faster than the damp eats it. Six pieces, from the broken steps.",
		],
		["Six iron ore. Look for rusty lumps where the old stone sticks out."],
		["Beautiful. I give it a week. You, I give a good blade."],
		50,
		90,
		UNCOMMON,
		1,
		[],
	],
	&"papo_1_hides":
	[
		"Skin and Manners",
		"Papo Softhide",
		[],
		[[COLLECT, &"mudsnout_hide", 5, "Mudsnout hides"]],
		[
			"A mudsnout is a very good coat being worn by somebody very rude.",
			"Bring me five hides and I'll introduce you to the coat.",
		],
		["Five mudsnout hides. Skin them where they fall. A knife helps."],
		["Hm. Hm! You wash a hide like my mother did. Here, this one's for you."],
		55,
		110,
		RARE,
		1,
		[],
	],
	&"mirelle_1_ferns":
	[
		"Unrolled",
		"Mirelle Sapwell",
		[],
		[[COLLECT, &"fiddlehead", 6, "Fiddleheads"]],
		[
			"Ferns. Picked while they're still rolled up, or they're only salad.",
			"Six fiddleheads, please. Herbalism 3 will do. They grow by every road here.",
		],
		["Six fiddleheads, tightly rolled. If it waves at you, you're too late."],
		["Perfect. You can hear them creak if you hold them to your ear. Go on, try."],
		45,
		90,
		NO_GEAR,
		1,
		[&"superior_potion"],
	],
	&"mirelle_2_nectar":
	[
		"Carry It Level",
		"Mirelle Sapwell",
		[&"mirelle_1_ferns"],
		[
			[COLLECT, &"nectarcup", 5, "Nectarcups"],
			[CRAFT, &"nectar_draught", 2, "Draughts brewed"]
		],
		[
			"In Blossomdeep there's a flower that fills itself like a cup. Bring five.",
			"Then brew two draughts at my cauldron. Three cups each. Don't lick the spoon.",
		],
		["Five nectarcups from Blossomdeep, and two draughts from my cauldron."],
		["You licked the spoon. No, no. Everyone does. That's how I know it's right."],
		110,
		260,
		NO_GEAR,
		1,
		[&"nectar_draught", &"nectar_draught"],
	],
	&"idris_1_darts":
	[
		"Pins and Needles",
		"Fernkeeper Idris",
		[],
		[[KILL, &"dartling", 8, "Dartlings chased up a tree"]],
		[
			"Ow. There. That's the ninth today. Would you pull it out? Thank you.",
			"Dartlings. They aren't angry. They're practicing. On me.",
			"Chase off eight. Two darts at a time, so step twice.",
		],
		["Eight dartlings, all through the ferns. Get close, they hate close."],
		["I sat down today without looking first. What a luxury."],
		75,
		150,
		UNCOMMON,
		1,
		[],
	],
	&"idris_2_stair":
	[
		"The Green Stair",
		"Fernkeeper Idris",
		[&"idris_1_darts"],
		[
			[EXPLORE, &"green_stair", 1, "Find the Green Stair"],
			[KILL, &"snapfern", 6, "Snapferns cut back"],
		],
		[
			"South-east of here is a stair as tall as the trees. Somebody built it.",
			"The jungle ate the somebody. It still can't quite swallow the stair.",
			"Go and see if it's winning. And cut back six snapferns, they sit on the steps.",
		],
		["The Green Stair, south-east. A fern that doesn't sway in the wind isn't a fern."],
		["Forty steps? There were forty-one. ...It's chewing."],
		110,
		240,
		RARE,
		1,
		[],
	],
	&"amaro_1_honey":
	[
		"The Tax on Honey",
		"Beekeeper Amaro",
		[],
		[[KILL, &"honeyguard", 8, "Honeyguards sent home"]],
		[
			"A bee this long. A sting this long. I left them a note. They stung the note.",
			"Honeyguards used to guard honey. Now they guard the road, the sky and my hat.",
			"Eight, please. The stings come three at once, so slip between them.",
		],
		["Eight honeyguards, around Petalfold. Between the stings, not away from them."],
		["Peace! And look, they left a comb on the doorstep. That's an apology, or rent."],
		140,
		340,
		RARE,
		1,
		[],
	],
	&"amaro_2_corolla":
	[
		"What the Flower Heard",
		"Beekeeper Amaro",
		[&"amaro_1_honey"],
		[
			[EXPLORE, &"great_corolla", 1, "Find the Great Corolla"],
			[KILL, &"petalmoth", 6, "Petalmoths grounded"],
		],
		[
			"The Great Corolla is older than bees. It leans toward you when you talk.",
			"Lately it leans the other way. Go and see. North-east, over the hill.",
			"Mind the petalmoths. When one starts to shed, stop it, or you'll nap for good.",
		],
		["The Great Corolla, north-east. Interrupt the moths' pollen."],
		["Leaning south? There's only one thing south of it, and I'd rather it weren't."],
		170,
		440,
		RARE,
		1,
		[&"nectar_draught"],
	],
	&"amaro_3_door":
	[
		"The Honeyed Door",
		"Beekeeper Amaro",
		[&"amaro_2_corolla"],
		[
			[EXPLORE, &"honeyed_door", 1, "Find the Honeyed Door"],
			[KILL, &"rosemantis", 6, "Rosemantises pruned"],
		],
		[
			"There's a hole in the ground, warm as bread, that smells of honey.",
			"No bee of mine made it. And flowers around it that weren't there last week.",
			"Prune six of them. The ones with elbows. Then tell me what hums down there.",
		],
		["South-east of Petalfold, by the shore. A flower with elbows is a rosemantis."],
		["Humming in time? Bees never hum in time. ...We'll need more than a hat."],
		210,
		560,
		EPIC,
		1,
		[],
	],
	&"mirelle_3_hush":
	[
		"The Quiet Kind",
		"Mirelle Sapwell",
		[&"mirelle_2_nectar"],
		[[COLLECT, &"hushcap", 5, "Hushcaps"]],
		[
			"Over the Long Swallow grows a mushroom that eats noise. Hushcap.",
			"Five of them. Herbalism 10. You'll know the place, you'll hear nothing at all.",
		],
		["Five hushcaps from Drumhollow, on the leaf mould under the old trees."],
		["...Sorry, I had the jar open. I said thank you. Twice."],
		170,
		430,
		NO_GEAR,
		2,
		[&"palmheart_cordial", &"palmheart_cordial"],
	],
	&"suri_1_masks":
	[
		"Borrowed Faces",
		"Listener Suri",
		[],
		[[KILL, &"maskling", 8, "Masklings unmasked"]],
		[
			"Softly. They carve a face for everyone they hear. Then they wear it.",
			"I saw mine on Thursday. It had my scar. It was looking for my house.",
			"Unmask eight. They fight in twos and threes, so bring your back to a tree.",
		],
		["Eight masklings, all over Drumhollow. Listen for wood on wood."],
		["There's nobody under them? Nobody at all? ...I'd hoped you'd say children."],
		210,
		560,
		RARE,
		2,
		[],
	],
	&"suri_2_talking":
	[
		"The Talking Ground",
		"Listener Suri",
		[&"suri_1_masks"],
		[
			[EXPLORE, &"talking_ground", 1, "Find the Talking Ground"],
			[KILL, &"drumhand", 6, "Drumhands silenced"],
			[KILL, &"idolcat", 4, "Idolcats broken"],
		],
		[
			"North-east, three great drums. The masked ones ask, and the ground answers.",
			"Last night it answered twice. Silence six of the drummers. Mid-beat, if you can.",
			"And the stone cats that sleep there don't sleep. Break four.",
		],
		["North-east to the Talking Ground. Interrupt the beat that heals them."],
		["It stopped. ...No. It moved. It's coming from the west now. From the storm."],
		290,
		760,
		EPIC,
		2,
		[],
	],
	&"mirelle_4_storm":
	[
		"With a Wooden Spoon",
		"Mirelle Sapwell",
		[&"mirelle_3_hush"],
		[[COLLECT, &"stormroot", 5, "Stormroot"]],
		[
			"There's one root I've only read about. It grows where the lightning lands.",
			"Stormroot, on the upper jaw. Herbalism 14. Five. Take my spoon. It's wooden.",
		],
		["Five stormroots from Thunderroot. Count to ten after the thunder, then dig."],
		["Your hair! No, leave it, it suits you. Here. One of these woke my grandmother."],
		280,
		760,
		NO_GEAR,
		2,
		[&"stormroot_tonic", &"stormroot_tonic"],
	],
	&"edda_1_quills":
	[
		"Rule One",
		"Rodkeeper Edda",
		[],
		[[KILL, &"stormquill", 8, "Stormquills plucked"]],
		[
			"Rods up, heads down. The lightning wants something tall, so we give it iron.",
			"Stormquills steal the rods for their nests. Shiny. Tall. You see the problem.",
			"Pluck eight. They shoot from far off, three quills in a fan.",
		],
		["Eight stormquills. Close in between two volleys."],
		["Eleven rods back, and one with an egg on it. I'm keeping the egg."],
		310,
		800,
		RARE,
		2,
		[],
	],
	&"edda_2_vault":
	[
		"Under the Giant",
		"Rodkeeper Edda",
		[&"edda_1_quills"],
		[
			[EXPLORE, &"struck_giant", 1, "Reach the Struck Giant"],
			[EXPLORE, &"the_rootvault", 1, "Find the Rootvault"],
			[KILL, &"sparktoad", 6, "Sparktoads grounded"],
			[KILL, &"rootwarden", 3, "Rootwardens felled"],
		],
		[
			"A thousand strikes and the Giant still stands. Ask yourself where it all goes.",
			"Down. Something under those roots has been drinking lightning for an age.",
			"Go past the Giant, to the Rootvault. The toads call the sky down: don't let them.",
			"And the wardens at the door used to be trees. Three of them. Be kind, be quick.",
		],
		["West to the Struck Giant, then on to the Rootvault. Interrupt the toads."],
		["It's awake? Then the rods won't do. ...I'll need a taller hat, and you'll need friends."],
		450,
		1050,
		EPIC,
		2,
		[&"stormroot_tonic"],
	],
}


## Herbs, hides and potions (saved to data/items/).
func build_items(items: Dictionary[StringName, ItemData]) -> void:
	make_items(MATERIALS + POTIONS, items)


func build_enemies() -> void:
	make_patterns(PATTERNS)
	make_enemies(ENEMIES)


func build_shop(items: Dictionary[StringName, ItemData]) -> void:
	var shop: ShopData = ShopData.new()
	shop.id = &"maw_merchant"
	shop.display_name = "Tansy's Round Stall"
	shop.greeting = "Fresh today. If it moves, it's extra."
	for id: StringName in STOCK + MawItems.SHOP:
		shop.stock.append(items[id])
	save(shop, "res://data/shops/maw_merchant.tres")


## Gathering nodes, Korrin's forge, Mirelle's cauldron and Papo's workbench. Needs the
## forges of Haven and Port Amber.
func build_crafting(items: Dictionary[StringName, ItemData]) -> void:
	make_nodes(NODES, items)
	var pot: RecipeBook = _book(&"maw_cauldron", "Mirelle's Cauldron", &"alchemy")
	pot.greeting = "Stir until it stops arguing."
	for def: Array in BREWS:
		pot.recipes.append(make_recipe(items, "maw_brew_", &"alchemy", def))
	save(pot, "res://data/crafting/maw_cauldron.tres")

	var forge: RecipeBook = _book(&"maw_forge", "Korrin's Forge", &"smithing")
	forge.greeting = "Quick, before it rusts. What'll it be?"
	forge.recipes.append_array(borrow_recipes("haven_forge", COMMON_FORGE))
	forge.recipes.append_array(borrow_recipes("amber_forge", AMBER_FORGE))
	for def: Array in KNIVES + MawItems.RECIPES:
		forge.recipes.append(make_recipe(items, "maw_", &"smithing", def))
	save(forge, "res://data/crafting/maw_forge.tres")

	var bench: RecipeBook = _book(&"maw_workbench", "Papo's Workbench", &"leatherworking")
	bench.greeting = "Sit, sit. The damp is good for the leather. Bad for the chair."
	for def: Array in BENCH:
		bench.recipes.append(make_recipe(items, "maw_", &"leatherworking", def))
	save(bench, "res://data/crafting/maw_workbench.tres")


func build_quests(items: Dictionary[StringName, ItemData]) -> void:
	make_quests(QUESTS, items)


func _book(id: StringName, title: String, skill: StringName) -> RecipeBook:
	var book: RecipeBook = RecipeBook.new()
	book.id = id
	book.display_name = title
	book.skill = skill
	return book
