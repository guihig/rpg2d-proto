extends RefCounted
## How every enemy fights, for tools/build_content.gd: its roles (EnemyData.roles:
## melee, ranged, caster, or two of them), the quick shots it fires and the spells
## it casts (data/spells/). Runs last, over the enemies the other builders saved.
##
## The rule: whoever is a caster has at least one spell the player can interrupt,
## and nobody else does, because the nameplate's color promises exactly that. A
## boss's heavy blows show a shielded bar instead.
##
## Balance: a quick shot winds up in 0.4-0.5 s and any hit stops it; a cast takes
## 1-2 s, ignores hits, and is worth stopping (a wide pattern, a heal, fire
## underfoot). Pure casters do nothing while their spells are locked. Interrupts
## are ready every 8-16 s (skill_content.gd), so not every cast can be broken.

const MELEE: int = EnemyData.MELEE
const RANGED: int = EnemyData.RANGED
const CASTER: int = EnemyData.CASTER
const BOLTS: SpellData.Kind = SpellData.Kind.BOLTS
const GROUND: SpellData.Kind = SpellData.Kind.GROUND
const MEND: SpellData.Kind = SpellData.Kind.MEND
const SPECIAL: SpellData.Kind = SpellData.Kind.SPECIAL

## Damage of a cast that gets through, against the same shots as a quick attack.
const SPELL_POWER: float = 2.2
const BOSS_POWER: float = 1.8
## And how many more bullets each of its waves has.
const SPELL_DENSITY: float = 1.35
## Circles or adds a boss's cast brings on top of its usual number.
const BOSS_EXTRA: int = 1

## An average basic attack of a hero of level 1 to 24 dressed for it (all classes, an
## uncommon weapon from level 3, rare gear from 8, crits counted, no skills); `hero_hit`
## goes on from there. From
## level 10 on: gear of the Amberlands, uncommon at first, rare from 13; from 16 on
## gear of the Russet Marches: uncommon, rare from 19, epic from 23.
const HERO_HIT: Array[float] = [
	7.0,
	8.5,
	12.0,
	13.6,
	15.4,
	16.8,
	18.5,
	28.8,
	30.3,
	33.0,
	36.0,
	39.0,
	43.0,
	46.0,
	49.0,
	51.0,
	55.0,
	60.0,
	67.0,
	72.0,
	76.0,
	81.0,
	88.0,
	95.0
]
## Growth per level past the table: what the gear of later lands should add up to. A
## plan, not a measurement: extend HERO_HIT with bot runs when a land gets its gear.
const HERO_HIT_GROWTH: float = 1.06
## Enemy id -> how many such attacks it takes from a hero of its own level. Nobody
## falls in two or three: even the smallest should get to do something.
const TOUGHNESS: Dictionary[StringName, int] = {
	&"cave_bat": 4,
	&"cave_spider": 4,
	&"gnawer": 5,
	&"dewling": 4,
	&"thornback_boar": 6,
	&"wisp": 5,
	&"barkling": 6,
	&"lampless_cutter": 7,
	&"lampless_chanter": 6,
	&"hollow_shade": 6,
	&"bog_lurker": 7,
	&"marsh_shade": 6,
	&"cinder_imp": 6,
	&"duskfang": 5,
	&"ashscale": 9,
	&"marrow_piper": 6,
	&"ashbound": 9,
	&"stone_sentinel": 11,
	&"gnawer_mound": 8,
	&"silk_clutch": 8,
	&"ember_clutch": 10,
	&"tide_crab": 9,
	&"wrecker": 8,
	&"palmcat": 9,
	&"frondling": 8,
	&"dune_skitter": 9,
	&"sand_wraith": 9,
	&"mesa_reaver": 12,
	&"sun_acolyte": 9,
	&"clay_colossus": 18,
	&"wrackling": 4,
	&"gull": 4,
	&"burrhorn": 6,
	&"netter": 6,
	&"kelpwife": 6,
	&"cliffjack": 8,
	&"tollshade": 6,
	&"galehound": 8,
	&"squall": 8,
	&"cairn": 17,
	&"gulper": 9,
	&"spoutling": 8,
	&"drowned_keeper": 9,
	&"spawn_clutch": 11,
	&"tomb_guard": 13,
	&"scarab": 7,
	&"dust_archer": 9,
	&"hour_priest": 10,
	&"scarab_urn": 12,
	&"bell_diver": 9,
	&"bell_louse": 6,
	&"glimmerjaw": 7,
	&"sunken_chorister": 7,
	&"barnacle_clutch": 10,
	&"bilge_hand": 10,
	&"powder_keeper": 8,
	&"gorge_leech": 7,
	&"brine_witch": 9,
	&"polyp_clutch": 11,
	&"mudsnout": 6,
	&"dartling": 5,
	&"snapfern": 7,
	&"honeyguard": 6,
	&"petalmoth": 6,
	&"rosemantis": 8,
	&"maskling": 8,
	&"drumhand": 8,
	&"idolcat": 12,
	&"stormquill": 8,
	&"sparktoad": 9,
	&"rootwarden": 18,
	&"combguard": 10,
	&"nectar_sot": 7,
	&"candlewife": 8,
	&"grubling": 6,
	&"brood_comb": 11,
	&"copper_sentry": 14,
	&"coilback": 9,
	&"stormwick": 10,
	&"knotling": 7,
	&"spark_knot": 12,
	&"kilnhand": 14,
	&"crackpot": 7,
	&"shard_slinger": 9,
	&"glazewright": 10,
	&"greenware": 12,
	&"bramblehog": 9,
	&"pipkin": 8,
	&"hedgewitch": 9,
	&"levyman": 10,
	&"volleyer": 9,
	&"bannerman": 10,
	&"gallowcrow": 8,
	&"strawman": 10,
	&"crowcaller": 10,
	&"crownhart": 10,
	&"kingless": 18,
	&"magister": 10,
}
## A tougher enemy is worth more XP, by this share of how much longer it lives.
const TOUGH_XP: float = 0.09

## Enemy id -> its roles.
const ROLES: Dictionary[StringName, int] = {
	&"cave_spider": MELEE,
	&"cave_bat": MELEE,
	&"thornback_boar": MELEE,
	&"gnawer": MELEE,
	&"bog_lurker": MELEE,
	&"duskfang": MELEE,
	&"ashscale": MELEE,
	&"stone_sentinel": MELEE,
	&"lampless_cutter": MELEE | RANGED,
	&"ashbound": MELEE | CASTER,
	&"barkling": RANGED,
	&"dewling": CASTER | RANGED,
	&"wisp": CASTER | RANGED,
	&"cinder_imp": CASTER | RANGED,
	&"lampless_chanter": CASTER,
	&"hollow_shade": CASTER,
	&"marsh_shade": CASTER,
	&"marrow_piper": CASTER,
	&"gnawer_mound": CASTER,
	&"silk_clutch": CASTER,
	&"ember_clutch": CASTER,
	&"tide_crab": MELEE,
	&"wrecker": RANGED,
	&"palmcat": MELEE,
	&"frondling": CASTER,
	&"dune_skitter": MELEE | RANGED,
	&"sand_wraith": CASTER,
	&"mesa_reaver": MELEE,
	&"sun_acolyte": CASTER,
	&"clay_colossus": MELEE,
	&"wrackling": MELEE,
	&"gull": MELEE,
	&"burrhorn": MELEE,
	&"netter": RANGED,
	&"kelpwife": CASTER,
	&"cliffjack": MELEE | RANGED,
	&"tollshade": CASTER,
	&"galehound": MELEE,
	&"squall": CASTER,
	&"cairn": MELEE,
	&"gulper": MELEE,
	&"spoutling": RANGED,
	&"drowned_keeper": CASTER,
	&"spawn_clutch": CASTER,
	&"tomb_guard": MELEE,
	&"scarab": MELEE,
	&"dust_archer": RANGED,
	&"hour_priest": CASTER,
	&"scarab_urn": CASTER,
	&"gnawjaw": MELEE,
	&"rootknot": CASTER,
	&"overburden": MELEE | CASTER,
	&"threadmother": MELEE | CASTER,
	&"lantern_eater": CASTER,
	&"drowned_bellringer": MELEE | CASTER,
	&"pale_regent": MELEE | CASTER,
	&"cinder_maw": CASTER | RANGED,
	&"ashen_vow": MELEE,
	&"marrow_choir": CASTER,
	&"hollow_warden": MELEE | CASTER,
	&"brassback": MELEE,
	&"lotus_matron": CASTER,
	&"cupbearer": MELEE | CASTER,
	&"sunroller": MELEE,
	&"glasswright": CASTER | RANGED,
	&"wrapped_captain": MELEE,
	&"king_of_hours": MELEE | CASTER,
	&"bell_diver": MELEE,
	&"bell_louse": MELEE,
	&"glimmerjaw": CASTER | RANGED,
	&"sunken_chorister": CASTER,
	&"barnacle_clutch": CASTER,
	&"bilge_hand": MELEE,
	&"powder_keeper": RANGED,
	&"gorge_leech": MELEE,
	&"brine_witch": CASTER,
	&"polyp_clutch": CASTER,
	&"mudsnout": MELEE,
	&"dartling": RANGED,
	&"snapfern": MELEE,
	&"honeyguard": RANGED,
	&"petalmoth": CASTER,
	&"rosemantis": MELEE,
	&"maskling": MELEE,
	&"drumhand": CASTER,
	&"idolcat": MELEE,
	&"stormquill": RANGED,
	&"sparktoad": CASTER,
	&"rootwarden": MELEE,
	&"combguard": MELEE,
	&"nectar_sot": RANGED,
	&"candlewife": CASTER,
	&"grubling": MELEE,
	&"brood_comb": CASTER,
	&"copper_sentry": MELEE,
	&"coilback": RANGED,
	&"stormwick": CASTER,
	&"knotling": MELEE,
	&"spark_knot": CASTER,
	&"kilnhand": MELEE,
	&"crackpot": MELEE,
	&"shard_slinger": RANGED,
	&"glazewright": CASTER,
	&"greenware": CASTER,
	&"bramblehog": MELEE,
	&"pipkin": RANGED,
	&"hedgewitch": CASTER,
	&"levyman": MELEE,
	&"volleyer": RANGED,
	&"bannerman": CASTER,
	&"gallowcrow": RANGED,
	&"strawman": MELEE,
	&"crowcaller": CASTER,
	&"crownhart": MELEE,
	&"kingless": MELEE,
	&"magister": CASTER,
	&"old_bellows": MELEE,
	&"sister_vitrine": CASTER | RANGED,
	&"twelfth_attempt": MELEE,
	&"caught_noon": MELEE | CASTER,
	&"waxwright": MELEE | CASTER,
	&"sugarpaw": MELEE,
	&"humming_queen": MELEE | CASTER,
	&"lockkeeper": MELEE,
	&"mother_static": MELEE | CASTER,
	&"twice_struck": MELEE | CASTER,
	&"taproot": MELEE | CASTER,
	&"clapperclaw": MELEE,
	&"drowned_organist": CASTER,
	&"thirteenth_bell": MELEE | CASTER,
	&"long_moray": MELEE,
	&"maiden_prow": MELEE | CASTER,
	&"ninth_mate": MELEE,
	&"old_hunger": MELEE | CASTER,
}
## Enemy id -> what it sounds like (EnemyVoice.MATERIALS).
const VOICES: Dictionary[StringName, StringName] = {
	&"cave_spider": &"critter",
	&"cave_bat": &"bat",
	&"thornback_boar": &"beast",
	&"gnawer": &"beast",
	&"bog_lurker": &"beast",
	&"duskfang": &"beast",
	&"ashscale": &"beast",
	&"stone_sentinel": &"stone",
	&"lampless_cutter": &"folk",
	&"ashbound": &"folk",
	&"barkling": &"plant",
	&"dewling": &"plant",
	&"wisp": &"spirit",
	&"cinder_imp": &"fire",
	&"lampless_chanter": &"folk",
	&"hollow_shade": &"spirit",
	&"marsh_shade": &"spirit",
	&"marrow_piper": &"folk",
	&"gnawer_mound": &"beast",
	&"silk_clutch": &"critter",
	&"ember_clutch": &"fire",
	&"tide_crab": &"critter",
	&"wrecker": &"folk",
	&"palmcat": &"beast",
	&"frondling": &"plant",
	&"dune_skitter": &"critter",
	&"sand_wraith": &"spirit",
	&"mesa_reaver": &"folk",
	&"sun_acolyte": &"folk",
	&"clay_colossus": &"stone",
	&"wrackling": &"plant",
	&"gull": &"bat",
	&"burrhorn": &"beast",
	&"netter": &"folk",
	&"kelpwife": &"folk",
	&"cliffjack": &"folk",
	&"tollshade": &"spirit",
	&"galehound": &"beast",
	&"squall": &"folk",
	&"cairn": &"stone",
	&"gulper": &"beast",
	&"spoutling": &"stone",
	&"drowned_keeper": &"folk",
	&"spawn_clutch": &"critter",
	&"tomb_guard": &"folk",
	&"scarab": &"critter",
	&"dust_archer": &"folk",
	&"hour_priest": &"spirit",
	&"scarab_urn": &"stone",
	&"gnawjaw": &"beast",
	&"rootknot": &"plant",
	&"overburden": &"stone",
	&"threadmother": &"critter",
	&"lantern_eater": &"spirit",
	&"drowned_bellringer": &"folk",
	&"pale_regent": &"folk",
	&"cinder_maw": &"fire",
	&"ashen_vow": &"stone",
	&"marrow_choir": &"spirit",
	&"hollow_warden": &"stone",
	&"brassback": &"beast",
	&"lotus_matron": &"beast",
	&"cupbearer": &"stone",
	&"sunroller": &"critter",
	&"glasswright": &"spirit",
	&"wrapped_captain": &"folk",
	&"king_of_hours": &"spirit",
	&"bell_diver": &"folk",
	&"bell_louse": &"critter",
	&"glimmerjaw": &"beast",
	&"sunken_chorister": &"folk",
	&"barnacle_clutch": &"stone",
	&"bilge_hand": &"folk",
	&"powder_keeper": &"folk",
	&"gorge_leech": &"critter",
	&"brine_witch": &"folk",
	&"polyp_clutch": &"plant",
	&"clapperclaw": &"critter",
	&"drowned_organist": &"folk",
	&"thirteenth_bell": &"stone",
	&"long_moray": &"beast",
	&"maiden_prow": &"spirit",
	&"ninth_mate": &"folk",
	&"old_hunger": &"beast",
	&"mudsnout": &"beast",
	&"dartling": &"critter",
	&"snapfern": &"plant",
	&"honeyguard": &"bat",
	&"petalmoth": &"bat",
	&"rosemantis": &"critter",
	&"maskling": &"folk",
	&"drumhand": &"folk",
	&"idolcat": &"stone",
	&"stormquill": &"bat",
	&"sparktoad": &"beast",
	&"rootwarden": &"plant",
	&"combguard": &"folk",
	&"nectar_sot": &"bat",
	&"candlewife": &"folk",
	&"grubling": &"critter",
	&"brood_comb": &"critter",
	&"copper_sentry": &"stone",
	&"coilback": &"critter",
	&"stormwick": &"spirit",
	&"knotling": &"plant",
	&"spark_knot": &"plant",
	&"kilnhand": &"folk",
	&"crackpot": &"stone",
	&"shard_slinger": &"folk",
	&"glazewright": &"folk",
	&"greenware": &"stone",
	&"bramblehog": &"beast",
	&"pipkin": &"plant",
	&"hedgewitch": &"folk",
	&"levyman": &"folk",
	&"volleyer": &"folk",
	&"bannerman": &"folk",
	&"gallowcrow": &"bat",
	&"strawman": &"plant",
	&"crowcaller": &"folk",
	&"crownhart": &"beast",
	&"kingless": &"stone",
	&"magister": &"folk",
	&"old_bellows": &"beast",
	&"sister_vitrine": &"spirit",
	&"twelfth_attempt": &"stone",
	&"caught_noon": &"fire",
	&"waxwright": &"folk",
	&"sugarpaw": &"beast",
	&"humming_queen": &"bat",
	&"lockkeeper": &"stone",
	&"mother_static": &"beast",
	&"twice_struck": &"spirit",
	&"taproot": &"plant",
}
## Enemy id -> the patterns (data/patterns/) of its quick shots.
const SHOTS: Dictionary[StringName, Array] = {
	&"lampless_cutter": ["cutter_knife"],
	&"barkling": ["barkling_seeds"],
	&"dewling": ["dewling_spit"],
	&"wisp": ["wisp_spread"],
	&"cinder_imp": ["cinder_burst"],
	&"wrecker": ["wrecker_harpoon"],
	&"dune_skitter": ["skitter_spines"],
	&"netter": ["netter_net"],
	&"cliffjack": ["jack_hook"],
	&"spoutling": ["spoutling_jet"],
	&"dust_archer": ["archer_volley"],
	&"glimmerjaw": ["glimmer_spit"],
	&"powder_keeper": ["powder_scatter"],
	&"dartling": ["dartling_darts"],
	&"honeyguard": ["honeyguard_sting"],
	&"stormquill": ["quill_fan"],
	&"nectar_sot": ["sot_spit"],
	&"coilback": ["coil_arcs"],
	&"shard_slinger": ["slinger_shards"],
	&"pipkin": ["pipkin_toss"],
	&"volleyer": ["volley_flight"],
	&"gallowcrow": ["crow_feathers"],
}
## Enemy id -> its spells, the most wanted first:
## [id, name, kind, cast seconds, own cooldown, {field: value}].
const SPELLS: Dictionary[StringName, Array] = {
	&"dewling": [["dew_burst", "Dew Burst", BOLTS, 1.6, 5.0, {"pattern": "dewling_ring"}]],
	&"wisp":
	[
		["kindle", "Kindle", MEND, 1.8, 9.0, {"heal_share": 0.6, "reach": 110.0}],
		["pale_ring", "Pale Ring", BOLTS, 1.4, 5.0, {"pattern": "wisp_ring"}],
	],
	&"cinder_imp": [["fire_coil", "Fire Coil", BOLTS, 1.2, 4.5, {"pattern": "cinder_spiral"}]],
	&"lampless_chanter":
	[
		["mending_verse", "Mending Verse", MEND, 2.0, 9.0, {"heal_share": 0.7, "reach": 140.0}],
		["dirge", "Dirge", BOLTS, 1.6, 6.0, {"pattern": "chanter_ring"}],
		["low_hymn", "Low Hymn", BOLTS, 1.0, 0.0, {"pattern": "chanter_hymn"}],
	],
	&"hollow_shade":
	[
		["hollow_spiral", "Hollow Spiral", BOLTS, 1.6, 6.0, {"pattern": "shade_spiral"}],
		["umbral_burst", "Umbral Burst", BOLTS, 1.0, 0.0, {"pattern": "shade_burst"}],
	],
	&"marsh_shade":
	[
		[
			"grasping_mire",
			"Grasping Mire",
			GROUND,
			1.5,
			9.0,
			{"count": 4, "lasts": 4.0, "slow": 0.45, "damage": 3, "tint": Color(0.45, 0.9, 0.55)}
		],
		["fen_spiral", "Fen Spiral", BOLTS, 1.4, 0.0, {"pattern": "marsh_spiral"}],
	],
	&"marrow_piper":
	[
		["marrow_round", "Marrow Round", BOLTS, 1.7, 6.0, {"pattern": "piper_round"}],
		["bone_scale", "Bone Scale", BOLTS, 1.0, 0.0, {"pattern": "piper_scale"}],
	],
	&"ashbound":
	[
		[
			"ash_eruption",
			"Ash Eruption",
			GROUND,
			1.4,
			9.0,
			{"count": 6, "damage": 7, "spread": 44.0, "reach": 140.0}
		]
	],
	&"frondling":
	[
		["green_mending", "Green Mending", MEND, 2.0, 9.0, {"heal_share": 0.6, "reach": 130.0}],
		["seed_rain", "Seed Rain", BOLTS, 1.4, 0.0, {"pattern": "frondling_seeds"}],
	],
	&"sand_wraith":
	[
		[
			"quicksand",
			"Quicksand",
			GROUND,
			1.4,
			9.0,
			{"count": 4, "lasts": 4.0, "slow": 0.5, "damage": 8, "tint": Color(0.95, 0.75, 0.35)}
		],
		["sandstorm", "Sandstorm", BOLTS, 1.6, 6.0, {"pattern": "wraith_storm"}],
		["dry_gust", "Dry Gust", BOLTS, 1.0, 0.0, {"pattern": "wraith_gust"}],
	],
	&"sun_acolyte":
	[
		[
			"high_noon",
			"High Noon",
			GROUND,
			1.6,
			9.0,
			{
				"count": 6,
				"damage": 17,
				"spread": 46.0,
				"reach": 145.0,
				"tint": Color(1.0, 0.85, 0.3)
			}
		],
		["blinding_ring", "Blinding Ring", BOLTS, 1.5, 6.0, {"pattern": "acolyte_ring"}],
		["glare", "Glare", BOLTS, 1.0, 0.0, {"pattern": "acolyte_glare"}],
	],
	&"kelpwife":
	[
		["low_lullaby", "Low Tide Lullaby", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 130.0}],
		[
			"kelp_snare",
			"Kelp Snare",
			GROUND,
			1.4,
			7.0,
			{"count": 4, "lasts": 4.0, "slow": 0.45, "damage": 3, "tint": Color(0.35, 0.8, 0.6)}
		],
		["brack_spit", "Brack Spit", BOLTS, 1.0, 0.0, {"pattern": "kelpwife_brack"}],
	],
	&"tollshade":
	[
		["third_bell", "The Third Bell", BOLTS, 1.7, 6.5, {"pattern": "toll_ring"}],
		["undertoll", "Undertoll", BOLTS, 1.0, 0.0, {"pattern": "toll_echo"}],
	],
	&"squall":
	[
		[
			"stormcall",
			"Stormcall",
			GROUND,
			1.6,
			9.0,
			{
				"count": 6,
				"damage": 13,
				"spread": 46.0,
				"reach": 145.0,
				"tint": Color(0.6, 0.85, 1.0)
			}
		],
		["howling_gale", "Howling Gale", BOLTS, 1.5, 6.0, {"pattern": "squall_howl"}],
		["sleet", "Sleet", BOLTS, 1.0, 0.0, {"pattern": "squall_sleet"}],
	],
	&"petalmoth":
	[
		[
			"drowsy_pollen",
			"Drowsy Pollen",
			GROUND,
			1.5,
			8.0,
			{"count": 4, "lasts": 4.0, "slow": 0.5, "damage": 5, "tint": Color(1.0, 0.7, 0.8)}
		],
		["petal_storm", "Petal Storm", BOLTS, 1.6, 6.0, {"pattern": "moth_storm"}],
		["flutter", "Flutter", BOLTS, 1.0, 0.0, {"pattern": "moth_flutter"}],
	],
	&"drumhand":
	[
		["heartbeat", "Heartbeat", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 135.0}],
		["deep_drum", "The Deep Drum", BOLTS, 1.6, 6.0, {"pattern": "drum_ring"}],
		["drumroll", "Drumroll", BOLTS, 1.0, 0.0, {"pattern": "drum_roll"}],
	],
	&"sparktoad":
	[
		[
			"call_the_sky",
			"Call the Sky",
			GROUND,
			1.6,
			9.0,
			{
				"count": 6,
				"damage": 17,
				"spread": 46.0,
				"reach": 145.0,
				"tint": Color(0.55, 0.8, 1.0)
			}
		],
		["arc", "Round the Pond", BOLTS, 1.5, 6.0, {"pattern": "toad_arc"}],
		["static", "Static", BOLTS, 1.0, 0.0, {"pattern": "toad_static"}],
	],
	&"drowned_keeper":
	[
		["still_water", "Still Water", MEND, 2.0, 9.0, {"heal_share": 0.6, "reach": 135.0}],
		["rising_ring", "Rising Ring", BOLTS, 1.6, 6.0, {"pattern": "keeper_ring"}],
		["cold_bolt", "Cold Bolt", BOLTS, 1.0, 0.0, {"pattern": "keeper_bolt"}],
	],
	&"hour_priest":
	[
		[
			"stolen_minute",
			"Stolen Minute",
			GROUND,
			1.5,
			9.0,
			{"count": 5, "lasts": 3.5, "slow": 0.5, "damage": 11, "tint": Color(0.8, 0.55, 1.0)}
		],
		["last_bell", "Last Bell", BOLTS, 1.6, 6.0, {"pattern": "priest_ring"}],
		["counting", "Counting Down", BOLTS, 1.0, 0.0, {"pattern": "priest_minutes"}],
	],
	&"spawn_clutch": [["spawn_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"scarab_urn": [["urn_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"gnawer_mound": [["dig_out", "Digging Out", SPECIAL, 1.8, 0.0, {}]],
	&"silk_clutch": [["silk_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"ember_clutch": [["ember_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"glimmerjaw": [["false_light", "False Light", BOLTS, 1.5, 6.0, {"pattern": "glimmer_lure"}]],
	&"sunken_chorister":
	[
		["evensong", "Evensong", MEND, 2.0, 9.0, {"heal_share": 0.6, "reach": 135.0}],
		[
			"rising_damp",
			"Rising Damp",
			GROUND,
			1.5,
			8.0,
			{"count": 4, "lasts": 3.0, "slow": 0.35, "damage": 6, "tint": Color(0.4, 0.8, 0.95)}
		],
		["low_verse", "Low Verse", BOLTS, 1.0, 0.0, {"pattern": "chorister_verse"}],
	],
	&"brine_witch":
	[
		[
			"undertow",
			"Undertow",
			GROUND,
			1.5,
			9.0,
			{"count": 5, "lasts": 3.5, "slow": 0.5, "damage": 11, "tint": Color(0.4, 0.9, 0.85)}
		],
		["salt_ring", "Salt Ring", BOLTS, 1.6, 6.0, {"pattern": "witch_ring"}],
		["brine_bolt", "Brine Bolt", BOLTS, 1.0, 0.0, {"pattern": "witch_bolt"}],
	],
	&"barnacle_clutch": [["barnacle_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"polyp_clutch": [["polyp_hatching", "Budding", SPECIAL, 1.8, 0.0, {}]],
	&"candlewife":
	[
		["relight", "Relight", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 130.0}],
		["halo", "Halo", BOLTS, 1.5, 6.0, {"pattern": "wife_halo"}],
		["tallow_dart", "Tallow Dart", BOLTS, 1.0, 0.0, {"pattern": "wife_flames"}],
	],
	&"stormwick":
	[
		[
			"grounding",
			"Grounding",
			GROUND,
			1.4,
			8.0,
			{"count": 5, "lasts": 2.6, "slow": 0.35, "damage": 14, "tint": Color(0.5, 0.82, 1.0)}
		],
		["surge", "Surge", BOLTS, 1.5, 6.0, {"pattern": "wick_surge"}],
		["flicker", "Flicker", BOLTS, 1.0, 0.0, {"pattern": "wick_flicker"}],
	],
	&"brood_comb": [["comb_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"spark_knot": [["knot_hatching", "Shedding", SPECIAL, 1.8, 0.0, {}]],
	&"glazewright":
	[
		["second_firing", "Second Firing", MEND, 2.0, 9.0, {"heal_share": 0.6, "reach": 135.0}],
		[
			"hot_glaze",
			"Hot Glaze",
			GROUND,
			1.5,
			8.0,
			{"count": 5, "lasts": 2.8, "slow": 0.4, "damage": 13, "tint": Color(0.55, 1.0, 0.92)}
		],
		["crackle", "Crackle", BOLTS, 1.5, 6.0, {"pattern": "wright_crackle"}],
		["drip", "Drip", BOLTS, 1.0, 0.0, {"pattern": "wright_drip"}],
	],
	&"greenware": [["green_hatching", "Standing Up", SPECIAL, 1.8, 0.0, {}]],
	&"hedgewitch":
	[
		[
			"fruit_rot",
			"Fruit Rot",
			GROUND,
			1.5,
			8.0,
			{"count": 5, "lasts": 3.5, "slow": 0.5, "damage": 13, "tint": Color(0.85, 0.75, 0.3)}
		],
		["leaf_dance", "Leaf Dance", BOLTS, 1.5, 6.0, {"pattern": "hedge_leaves"}],
		["pinch", "Pinch", BOLTS, 1.0, 0.0, {"pattern": "hedge_pinch"}],
	],
	&"bannerman":
	[
		["hold_the_line", "Hold the Line", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["rally", "Rally", BOLTS, 1.6, 6.0, {"pattern": "banner_ring"}],
		["bark", "Marching Order", BOLTS, 1.0, 0.0, {"pattern": "banner_bark"}],
	],
	&"crowcaller":
	[
		["murder", "Murder", BOLTS, 1.6, 6.0, {"pattern": "caller_murder"}],
		[
			"pecking_order",
			"Pecking Order",
			GROUND,
			1.5,
			9.0,
			{
				"count": 6,
				"damage": 24,
				"spread": 48.0,
				"reach": 150.0,
				"tint": Color(0.75, 0.5, 1.0)
			}
		],
		["caw", "Caw", BOLTS, 1.0, 0.0, {"pattern": "caller_caw"}],
	],
	&"magister":
	[
		[
			"new_law",
			"New Law",
			GROUND,
			1.6,
			9.0,
			{
				"count": 7,
				"damage": 28,
				"spread": 50.0,
				"reach": 155.0,
				"tint": Color(1.0, 0.85, 0.35)
			}
		],
		["regalia", "Regalia", BOLTS, 1.6, 6.0, {"pattern": "magister_regalia"}],
		["objection", "Objection", BOLTS, 1.0, 0.0, {"pattern": "magister_shard"}],
	],
}
## Boss id -> its attacks with a cast bar: [attack, name, cast seconds, breakable].
const BOSS_CASTS: Dictionary[StringName, Array] = {
	&"gnawjaw": [["slam", "Ground Crush", 0.9, false]],
	&"rootknot": [["ring", "Thorn Chorus", 1.3, true], ["spiral", "Strangling Bloom", 1.5, true]],
	&"overburden": [["hazard", "Cave-In", 1.4, true], ["slam", "Timber Fall", 0.95, false]],
	&"threadmother": [["hazard", "Web Weaving", 1.3, true], ["summon", "Brood Call", 1.5, true]],
	&"lantern_eater":
	[["ring", "Swallowed Light", 1.3, true], ["spiral", "Dark Between", 1.5, true]],
	&"drowned_bellringer":
	[["ring", "Drowned Toll", 1.4, true], ["slam", "Anvil Swing", 0.9, false]],
	&"pale_regent":
	[
		["ring", "Lamps Out", 1.4, true],
		["spiral", "Pale Decree", 1.6, true],
		["slam", "Scepter Fall", 0.8, false]
	],
	&"cinder_maw": [["ring", "Molten Breath", 1.3, true], ["spiral", "Cinder Coil", 1.5, true]],
	&"ashen_vow": [["slam", "Oathbreaker", 0.7, false]],
	&"marrow_choir": [["ring", "Bone Chord", 1.3, true], ["spiral", "Marrow Canon", 1.6, true]],
	&"hollow_warden":
	[
		["spiral", "Hollow Litany", 1.5, true],
		["summon", "Wake the Ashbound", 1.6, true],
		["slam", "Warden's Weight", 0.8, false]
	],
	&"brassback": [["slam", "Shell Drop", 0.85, false]],
	&"lotus_matron":
	[
		["ring", "Lotus Hymn", 1.3, true],
		["spiral", "Pollen Whirl", 1.5, true],
		["summon", "Spawning Song", 1.5, true]
	],
	&"cupbearer":
	[
		["ring", "Overflow", 1.4, true],
		["hazard", "The Long Pour", 1.5, true],
		["slam", "Full Jar", 0.85, false]
	],
	&"sunroller": [["slam", "Sunfall", 0.8, false]],
	&"glasswright": [["ring", "Shatterlight", 1.3, true], ["spiral", "Molten Thread", 1.5, true]],
	&"wrapped_captain": [["slam", "Last Watch", 0.7, false]],
	&"king_of_hours":
	[
		["ring", "Twelve Strokes", 1.4, true],
		["spiral", "The Hands Turn", 1.6, true],
		["hazard", "Running Out", 1.5, true],
		["slam", "Midnight", 0.85, false]
	],
	&"clapperclaw": [["slam", "Tenor Drop", 0.85, false]],
	&"drowned_organist":
	[
		["ring", "Full Organ", 1.3, true],
		["spiral", "Drowned Fugue", 1.5, true],
		["hazard", "Pedal Point", 1.4, true]
	],
	&"thirteenth_bell":
	[
		["ring", "The Thirteenth Stroke", 1.4, true],
		["hazard", "Ring Them Down", 1.5, true],
		["slam", "Dead Weight", 0.85, false]
	],
	&"long_moray": [["slam", "Death Roll", 0.75, false]],
	&"maiden_prow":
	[
		["spiral", "Song of Landfall", 1.6, true],
		["hazard", "Come Closer", 1.4, true],
		["slam", "Bow Wave", 0.85, false]
	],
	&"ninth_mate": [["slam", "Anchor Away", 0.75, false], ["hazard", "Clear the Deck", 1.2, false]],
	&"old_hunger":
	[
		["spiral", "The Lantern Turns", 1.6, true],
		["hazard", "It Comes Back Up", 1.5, true],
		["slam", "Swallow", 0.85, false]
	],
	&"waxwright":
	[
		["hazard", "The Long Pour", 1.4, true],
		["ring", "All Candles Lit", 1.3, true],
		["spiral", "Guttering", 1.5, true],
		["slam", "Seal of the House", 0.85, false]
	],
	&"sugarpaw": [["slam", "Pot Lid", 0.8, false]],
	&"humming_queen":
	[
		["spiral", "The Hum", 1.6, true],
		["ring", "Court Is Called", 1.4, true],
		["hazard", "Let It Run", 1.4, true],
		["slam", "Curtsy", 0.8, false]
	],
	&"lockkeeper": [["slam", "Lockdown", 0.8, false], ["hazard", "Trip the Wards", 1.2, false]],
	&"mother_static":
	[
		["ring", "Discharge", 1.3, true],
		["spiral", "Dynamo", 1.5, true],
		["hazard", "Wet Floor", 1.4, true],
		["slam", "Belly Flop", 0.85, false]
	],
	&"twice_struck":
	[
		["spiral", "Third Strike", 1.5, true],
		["hazard", "Call It Down", 1.2, true],
		["slam", "Ground Wire", 0.75, false]
	],
	&"old_bellows": [["slam", "Stamp", 0.8, false], ["hazard", "Banked Coals", 1.2, false]],
	&"sister_vitrine":
	[
		["ring", "Rose Window", 1.4, true],
		["spiral", "Drawn Thread", 1.5, true],
		["hazard", "Wet Glaze", 1.4, true],
		["slam", "Mind the Glass", 0.8, false]
	],
	&"twelfth_attempt": [["slam", "Press Mold", 0.85, false]],
	&"caught_noon":
	[
		["spiral", "The Longest Day", 1.6, true],
		["ring", "High Noon", 1.4, true],
		["hazard", "Boil the Sand", 1.5, true],
		["slam", "Zenith", 0.9, false]
	],
	&"taproot":
	[
		["spiral", "The Eye Opens", 1.6, true],
		["ring", "A Thousand Storms", 1.4, true],
		["hazard", "Upheaval", 1.5, true],
		["slam", "Take Root", 0.9, false]
	],
}

var _builder: Object


func _init(builder: Object) -> void:
	_builder = builder


func apply() -> void:
	_build_shots()
	for id: StringName in ROLES:
		var path: String = "res://data/enemies/%s.tres" % id
		var data: EnemyData = load(path)
		data.roles = ROLES[id]
		data.voice = VOICES[id]
		data.patterns.clear()
		for shot: String in SHOTS.get(id, []):
			data.patterns.append(_pattern(shot))
		data.spells.clear()
		for row: Array in SPELLS.get(id, []):
			data.spells.append(_spell(row[0], row[1], row[2], row[3], row[4], row[5]))
		if TOUGHNESS.has(id):
			_toughen(data, TOUGHNESS[id])
		if data is BossData:
			(data as BossData).casts = _boss_casts(id)
		_builder.call(&"_save", data, path)


## A basic attack of a hero of `level`: HERO_HIT, and the plan past its end.
static func hero_hit(level: int) -> float:
	var known: int = mini(level, HERO_HIT.size())
	return HERO_HIT[known - 1] * pow(HERO_HIT_GROWTH, level - known)


## Gives `data` the HP for `hits` attacks. The skill XP a whole kill gives stays
## what it was (it is counted per damage).
func _toughen(data: EnemyData, hits: int) -> void:
	var before: float = data.stats.max_hp
	var hit: float = DamageCalc.mitigate(1000, data.stats.defense) / 1000.0
	data.stats.max_hp = roundi(hits * hero_hit(data.level) * hit)
	var longer: float = data.stats.max_hp / before
	data.skill_xp_scale = snappedf(1.0 / longer, 0.01)
	data.xp = roundi(data.xp * (1.0 + TOUGH_XP * (longer - 1.0)))


## Quick shots nobody had before.
func _build_shots() -> void:
	var shots: Dictionary[String, Dictionary] = {
		"dewling_spit": {"speed": 70.0, "damage": 2, "windup": 0.5},
		"cutter_knife": {"speed": 135.0, "damage": 4, "windup": 0.4, "lifetime": 1.2},
	}
	for id: String in shots:
		var pattern: Resource = _builder.call(&"_pattern", shots[id])
		_builder.call(&"_save", pattern, "res://data/patterns/%s.tres" % id)


func _boss_casts(boss: StringName) -> Dictionary[StringName, SpellData]:
	var casts: Dictionary[StringName, SpellData] = {}
	for row: Array in BOSS_CASTS[boss]:
		casts[StringName(row[0])] = _spell(
			"%s_%s" % [boss, row[0]], row[1], SPECIAL, row[2], 0.0, {"interruptible": row[3]}
		)
	return casts


func _spell(
	id: String, title: String, kind: SpellData.Kind, seconds: float, wait: float, more: Dictionary
) -> SpellData:
	var spell: SpellData = SpellData.new()
	spell.id = StringName(id)
	spell.display_name = title
	spell.kind = kind
	spell.cast_time = seconds
	spell.cooldown = wait
	if kind == BOLTS or kind == GROUND:
		spell.power = SPELL_POWER
		spell.density = SPELL_DENSITY
	elif kind == SPECIAL and more.get("interruptible", false):
		spell.power = BOSS_POWER
		spell.density = SPELL_DENSITY
		spell.extra = BOSS_EXTRA
	for field: String in more:
		spell.set(field, _pattern(more[field]) if field == "pattern" else more[field])
	return _builder.call(&"_save", spell, "res://data/spells/%s.tres" % id)


func _pattern(id: String) -> BulletPattern:
	return load("res://data/patterns/%s.tres" % id)
