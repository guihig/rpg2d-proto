extends RefCounted
## What casters cast and what bosses do with a cast bar: the tables of enemy_roles.gd,
## which turns them into data/spells/ and explains the rules.

const BOLTS: SpellData.Kind = SpellData.Kind.BOLTS
const GROUND: SpellData.Kind = SpellData.Kind.GROUND
const MEND: SpellData.Kind = SpellData.Kind.MEND
const SPECIAL: SpellData.Kind = SpellData.Kind.SPECIAL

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
	&"hoarsinger":
	[
		[
			"black_ice",
			"Black Ice",
			GROUND,
			1.5,
			8.0,
			{"count": 5, "lasts": 3.5, "slow": 0.45, "damage": 14, "tint": Color(0.6, 0.9, 1.0)}
		],
		["hoar_hymn", "Hoar Hymn", BOLTS, 1.5, 6.0, {"pattern": "hoar_hymn"}],
		["nip", "Nip", BOLTS, 1.0, 0.0, {"pattern": "hoar_pinch"}],
	],
	&"lampwidow":
	[
		["come_home", "Come Home", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["wick_ring", "Trimmed Wick", BOLTS, 1.6, 6.0, {"pattern": "widow_ring"}],
		["lamp_spark", "Lamplight", BOLTS, 1.0, 0.0, {"pattern": "widow_spark"}],
	],
	&"bellmonk":
	[
		[
			"avalanche",
			"Avalanche",
			GROUND,
			1.6,
			9.0,
			{
				"count": 7,
				"damage": 26,
				"spread": 50.0,
				"reach": 150.0,
				"tint": Color(0.95, 0.97, 1.0)
			}
		],
		["peal", "Peal", BOLTS, 1.6, 6.0, {"pattern": "monk_peal"}],
		["chime", "Chime", BOLTS, 1.0, 0.0, {"pattern": "monk_chime"}],
	],
	&"skyweaver":
	[
		[
			"falling_sky",
			"Falling Sky",
			GROUND,
			1.6,
			9.0,
			{
				"count": 7,
				"damage": 29,
				"spread": 50.0,
				"reach": 155.0,
				"tint": Color(0.5, 1.0, 0.75)
			}
		],
		["curtain", "Curtain", BOLTS, 1.6, 6.0, {"pattern": "weaver_curtain"}],
		["loose_thread", "Loose Thread", BOLTS, 1.0, 0.0, {"pattern": "weaver_bolt"}],
	],
	&"reefsinger":
	[
		[
			"undertow",
			"Undertow",
			GROUND,
			1.5,
			8.0,
			{"count": 5, "lasts": 3.5, "slow": 0.45, "damage": 18, "tint": Color(1.0, 0.6, 0.65)}
		],
		["turned_hymn", "Hymn for a Turned Tide", BOLTS, 1.5, 6.0, {"pattern": "singer_hymn"}],
		["quaver", "Quaver", BOLTS, 1.0, 0.0, {"pattern": "singer_note"}],
	],
	&"pearlkeeper":
	[
		["safekeeping", "Safekeeping", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["string_of_pearls", "String of Pearls", BOLTS, 1.6, 6.0, {"pattern": "keeper_string"}],
		["glint", "Glint", BOLTS, 1.0, 0.0, {"pattern": "keeper_glint"}],
	],
	&"logkeeper":
	[
		[
			"blot",
			"Blot",
			GROUND,
			1.6,
			9.0,
			{
				"count": 7,
				"damage": 31,
				"spread": 50.0,
				"reach": 150.0,
				"tint": Color(0.6, 0.4, 0.95)
			}
		],
		["dead_reckoning", "Dead Reckoning", BOLTS, 1.6, 6.0, {"pattern": "log_reckoning"}],
		["ditto", "Ditto", BOLTS, 1.0, 0.0, {"pattern": "log_ditto"}],
	],
	&"depthspeaker":
	[
		[
			"ten_fathoms",
			"Ten Fathoms",
			GROUND,
			1.6,
			9.0,
			{
				"count": 8,
				"damage": 38,
				"spread": 54.0,
				"reach": 155.0,
				"tint": Color(0.35, 0.65, 1.0)
			}
		],
		["soundings", "Soundings", BOLTS, 1.6, 6.0, {"pattern": "speaker_sounding"}],
		["ping", "Ping", BOLTS, 1.0, 0.0, {"pattern": "speaker_ping"}],
	],
	&"dimmer":
	[
		["banked_embers", "Banked Embers", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["lights_out", "Lights Out", BOLTS, 1.6, 6.0, {"pattern": "dimmer_gutter"}],
		["snuff", "Snuff", BOLTS, 1.0, 0.0, {"pattern": "dimmer_snuff"}],
	],
	&"cocoon_widow":
	[
		[
			"spun_ground",
			"Spun Ground",
			GROUND,
			1.5,
			8.0,
			{"count": 5, "lasts": 3.5, "slow": 0.45, "damage": 22, "tint": Color(0.9, 0.88, 0.8)}
		],
		["spinning", "Spinning", BOLTS, 1.5, 6.0, {"pattern": "widow_spinning"}],
		["thread", "Thread", BOLTS, 1.0, 0.0, {"pattern": "widow_thread"}],
	],
	&"glassblower":
	[
		[
			"sunfall",
			"Sunfall",
			GROUND,
			1.6,
			9.0,
			{"count": 8, "damage": 40, "spread": 54.0, "reach": 155.0, "tint": Color(1.0, 0.7, 0.3)}
		],
		["blown_rings", "Blown Rings", BOLTS, 1.6, 6.0, {"pattern": "blower_rings"}],
		["bead", "Bead", BOLTS, 1.0, 0.0, {"pattern": "blower_bead"}],
	],
	&"mute_choir":
	[
		["amen", "Amen", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["silence", "Silence", BOLTS, 1.6, 6.0, {"pattern": "choir_silence"}],
		["breath", "Breath", BOLTS, 1.0, 0.0, {"pattern": "choir_breath"}],
	],
	&"oilwright":
	[
		["oil_the_joints", "Oil the Joints", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["slick", "Slick", BOLTS, 1.6, 6.0, {"pattern": "oil_slick_ring"}],
		["squirt", "Squirt", BOLTS, 1.0, 0.0, {"pattern": "oil_squirt"}],
	],
	&"coalheaver":
	[
		[
			"hot_coals",
			"Hot Coals",
			GROUND,
			1.6,
			9.0,
			{"count": 8, "damage": 42, "spread": 54.0, "reach": 155.0, "tint": Color(1.0, 0.5, 0.2)}
		],
		["shovelful", "Shovelful", BOLTS, 1.5, 6.0, {"pattern": "heaver_shovel"}],
		["spark", "Spark", BOLTS, 1.0, 0.0, {"pattern": "heaver_spark"}],
	],
	&"foreman":
	[
		["wind_up", "Wind Up", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["quota", "Quota", BOLTS, 1.6, 6.0, {"pattern": "foreman_quota"}],
		["memo", "Memo", BOLTS, 1.0, 0.0, {"pattern": "foreman_memo"}],
	],
	&"whistler":
	[
		["end_of_shift", "End of Shift", BOLTS, 1.7, 6.0, {"pattern": "whistle_shriek"}],
		[
			"blowdown",
			"Blowdown",
			GROUND,
			1.5,
			9.0,
			{"count": 5, "lasts": 3.5, "slow": 0.45, "damage": 26, "tint": Color(0.95, 0.95, 1.0)}
		],
		["peep", "Peep", BOLTS, 1.0, 0.0, {"pattern": "whistle_peep"}],
	],
	&"mourner":
	[
		["get_up", "Get Up, Love", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["wail", "Wail", BOLTS, 1.5, 6.0, {"pattern": "mourner_wail"}],
		["sob", "Sob", BOLTS, 1.0, 0.0, {"pattern": "mourner_sob"}],
	],
	&"unsorted_heap": [["heap_hatching", "Sorting", SPECIAL, 1.8, 0.0, {}]],
	&"courtier":
	[
		[
			"red_or_red",
			"Red or Red?",
			GROUND,
			1.5,
			8.0,
			{"count": 6, "lasts": 3.0, "slow": 0.4, "damage": 22, "tint": Color(1.0, 0.42, 0.55)}
		],
		["gossip", "Gossip", BOLTS, 1.5, 6.0, {"pattern": "courtier_gossip"}],
		["toast", "A Toast", BOLTS, 1.0, 0.0, {"pattern": "courtier_toast"}],
	],
	&"stacked_chairs": [["chairs_hatching", "Unstacking", SPECIAL, 1.8, 0.0, {}]],
	&"breathkeeper":
	[
		["lend_breath", "Lend a Breath", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["exhale", "Exhale", BOLTS, 1.5, 6.0, {"pattern": "keeper_exhale"}],
		["hiccup", "Hiccup", BOLTS, 1.0, 0.0, {"pattern": "keeper_hiccup"}],
	],
	&"frozen_roe": [["roe_hatching", "Hatching", SPECIAL, 1.8, 0.0, {}]],
	&"draught":
	[
		[
			"left_ajar",
			"Left Ajar",
			GROUND,
			1.5,
			8.0,
			{"count": 6, "lasts": 3.0, "slow": 0.5, "damage": 23, "tint": Color(0.7, 0.92, 1.0)}
		],
		["whistle", "Under the Door", BOLTS, 1.5, 6.0, {"pattern": "draught_whistle"}],
		["cold_nip", "Cold Nip", BOLTS, 1.0, 0.0, {"pattern": "draught_nip"}],
	],
	&"lost_property": [["property_hatching", "Turning Up", SPECIAL, 1.8, 0.0, {}]],
	&"bandsman":
	[
		["play_on", "Play On", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["last_waltz", "The Last Waltz", BOLTS, 1.6, 6.0, {"pattern": "bandsman_waltz"}],
		["toot", "Toot", BOLTS, 1.0, 0.0, {"pattern": "bandsman_toot"}],
	],
	&"rat_trunk": [["trunk_hatching", "Unpacking", SPECIAL, 1.8, 0.0, {}]],
	&"valve_keeper":
	[
		[
			"let_off_steam",
			"Let Off Steam",
			GROUND,
			1.5,
			8.0,
			{
				"count": 8,
				"damage": 37,
				"spread": 52.0,
				"reach": 155.0,
				"tint": Color(1.0, 0.95, 0.88)
			}
		],
		["scald", "Scald", BOLTS, 1.6, 6.0, {"pattern": "valve_scald"}],
		["tender_hiss", "Hiss", BOLTS, 1.0, 0.0, {"pattern": "valve_hiss"}],
	],
	&"old_clog": [["clog_hatching", "Backing Up", SPECIAL, 1.8, 0.0, {}]],
	&"dust_reader":
	[
		["read_the_wings", "Read the Wings", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["dustfall", "Dustfall", BOLTS, 1.6, 6.0, {"pattern": "reader_dustfall"}],
		["scales", "Loose Scales", BOLTS, 1.0, 0.0, {"pattern": "reader_scales"}],
	],
	&"silk_cocoon": [["cocoon_hatching", "Splitting", SPECIAL, 1.8, 0.0, {}]],
	&"sunwatcher":
	[
		["borrowed_noon", "Borrowed Noon", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["glare", "Glare", BOLTS, 1.6, 6.0, {"pattern": "watcher_glare"}],
		["rays", "Rays", BOLTS, 1.0, 0.0, {"pattern": "watcher_rays"}],
	],
	&"glow_seam": [["seam_hatching", "Cracking Open", SPECIAL, 1.8, 0.0, {}]],
	&"dimsayer":
	[
		["borrowed_dark", "Borrowed Dark", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["dimming", "Dimming", BOLTS, 1.6, 6.0, {"pattern": "dimsayer_dimming"}],
		["hush", "Hush", BOLTS, 1.0, 0.0, {"pattern": "dimsayer_hush"}],
	],
	&"dark_well": [["well_rising", "Welling Up", SPECIAL, 1.8, 0.0, {}]],
	&"inspector":
	[
		["passed_fit", "Passed Fit", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["rubber_stamp", "Rubber Stamp", BOLTS, 1.6, 6.0, {"pattern": "inspector_stamp"}],
		["flashbulb", "Flashbulb", BOLTS, 1.0, 0.0, {"pattern": "inspector_flash"}],
	],
	&"parts_bin": [["bin_spilling", "Spilling Over", SPECIAL, 1.8, 0.0, {}]],
	&"valve_tender":
	[
		["topped_up", "Topped Up", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["blow_off", "Blow Off", BOLTS, 1.6, 6.0, {"pattern": "tender_blowoff"}],
		["tender_hiss", "Hiss", BOLTS, 1.0, 0.0, {"pattern": "tender_hiss"}],
	],
	&"coal_scuttle": [["scuttle_tipping", "Tipping Over", SPECIAL, 1.8, 0.0, {}]],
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
	&"sergeant_tally":
	[
		["ring", "Present Arms", 1.2, true],
		["summon", "Roll Call", 1.5, true],
		["slam", "Halt", 0.75, false]
	],
	&"both_sides":
	[
		["ring", "Rally to Me", 1.4, true],
		["spiral", "Come Undone", 1.5, true],
		["hazard", "No Quarter", 1.4, true],
		["slam", "Plant the Flag", 0.8, false]
	],
	&"unburied_war":
	[
		["ring", "The Long Drum", 1.5, true],
		["spiral", "Every Name", 1.6, true],
		["hazard", "Up, and at Them", 1.5, true],
		["slam", "Last Push", 0.85, false]
	],
	&"master_sippet":
	[
		["spiral", "Refill", 1.5, true],
		["hazard", "Spillage", 1.4, true],
		["slam", "Bottoms Up", 0.85, false]
	],
	&"herald_of_nobody":
	[
		["ring", "Hear Ye", 1.3, true],
		["spiral", "The Full Title", 1.6, true],
		["summon", "Be Seated", 1.5, true]
	],
	&"family_portrait":
	[
		["ring", "Hold Still", 1.4, true],
		["hazard", "Wet Paint", 1.5, true],
		["slam", "Out of Frame", 0.9, false]
	],
	&"nobody_first":
	[
		["ring", "Coronation", 1.4, true],
		["spiral", "All Rise", 1.6, true],
		["hazard", "Kneel", 1.4, true],
		["slam", "The Weight of It", 0.85, false]
	],
	&"skipper_below":
	[
		["ring", "Hard About", 1.4, true],
		["spiral", "Carry On", 1.6, true],
		["summon", "All Hands", 1.5, true],
		["slam", "Drop Anchor", 0.85, false]
	],
	&"got_away":
	[
		["ring", "This Big", 1.3, true],
		["hazard", "Old Hooks", 1.4, true],
		["slam", "Belly Flop", 0.8, false]
	],
	&"slow_breather":
	[
		["ring", "And Out", 1.5, true],
		["spiral", "In", 1.6, true],
		["hazard", "Ice Teeth", 1.4, true],
		["slam", "Turn Over", 0.9, false]
	],
	&"white_hound": [["ring", "Howl", 1.3, true], ["slam", "Pounce", 0.75, false]],
	&"kind_host":
	[
		["spiral", "One More Cup", 1.6, true],
		["hazard", "Mind, It's Hot", 1.4, true],
		["slam", "See to the Fire", 0.85, false]
	],
	&"quarter_to_spring":
	[
		["ring", "Strike Twelve", 1.4, true],
		["spiral", "Lost Time", 1.6, true],
		["hazard", "Loose Seconds", 1.4, true],
		["slam", "The Weights Drop", 0.85, false]
	],
	&"winter_guest":
	[
		["spiral", "Whiteout", 1.6, true],
		["ring", "The Long Night", 1.4, true],
		["hazard", "Frost on the Glass", 1.4, true],
		["summon", "Ring for the Staff", 1.5, true],
		["slam", "I'll Stay", 0.9, false]
	],
	&"old_clinker":
	[
		["ring", "Blowback", 1.4, true],
		["hazard", "Rake the Fires", 1.4, true],
		["slam", "Shut the Door", 0.85, false]
	],
	&"madame_encore":
	[
		["spiral", "The Long Note", 1.6, true],
		["ring", "Everybody, Now", 1.4, true],
		["hazard", "Not a Dry Eye", 1.4, true],
		["slam", "Take a Bow", 0.8, false]
	],
	&"captain_who_stayed":
	[
		["spiral", "Hard Over", 1.6, true],
		["ring", "Women and Children", 1.4, true],
		["hazard", "A Little Water", 1.4, true],
		["summon", "All Hands", 1.5, true],
		["slam", "She Cannot Sink", 0.9, false]
	],
	&"the_stopper": [["ring", "Plop", 1.4, true], ["slam", "Plug the Hole", 0.9, false]],
	&"mother_limescale":
	[
		["spiral", "On the Boil", 1.6, true],
		["ring", "Boil Over", 1.4, true],
		["hazard", "Furring Up", 1.4, true],
		["slam", "Drop by Drop", 0.85, false]
	],
	&"the_tangle":
	[
		["ring", "Shake It Out", 1.3, true],
		["hazard", "Slow to Drain", 1.4, true],
		["summon", "Something Surfaces", 1.5, true],
		["slam", "Hold On", 0.8, false]
	],
	&"long_thirst":
	[
		["spiral", "Down the Hole", 1.7, true],
		["ring", "Undertow", 1.4, true],
		["hazard", "The Floor Drinks", 1.4, true],
		["summon", "Turn the Taps", 1.5, true],
		["slam", "Cupped Hands", 0.9, false]
	],
	&"dame_dustwing":
	[
		["ring", "Shake the Dust", 1.4, true],
		["spiral", "Round the Lamp", 1.6, true],
		["hazard", "Sleeping Dust", 1.4, true],
		["summon", "Lay", 1.5, true]
	],
	&"candle_thief":
	[
		["ring", "Turn Out the Coat", 1.3, true],
		["hazard", "Drip", 1.3, true],
		["slam", "Snuff", 0.8, false]
	],
	&"the_unhatched":
	[
		["ring", "Pulse", 1.5, true],
		["spiral", "Corona", 1.6, true],
		["hazard", "First Warmth", 1.4, true],
		["summon", "Siblings", 1.5, true],
		["slam", "Turn Over", 0.9, false]
	],
	&"the_gaffer":
	[
		["ring", "Blow a Bubble", 1.4, true],
		["spiral", "Spin the Pipe", 1.6, true],
		["hazard", "Pour", 1.4, true],
		["slam", "Marver", 0.85, false]
	],
	&"lady_facet":
	[
		["ring", "Halo", 1.4, true],
		["spiral", "Spectrum", 1.6, true],
		["hazard", "Caught Light", 1.3, true]
	],
	&"the_last_spark":
	[
		["ring", "Shake Off", 1.2, true],
		["hazard", "Live Coals", 1.3, true],
		["summon", "Kindling", 1.4, true],
		["slam", "Pounce", 0.75, false]
	],
	&"high_noon":
	[
		["ring", "Flare", 1.5, true],
		["spiral", "The Wheel Turns", 1.6, true],
		["hazard", "Sunspots", 1.4, true],
		["summon", "Embers Fall", 1.5, true],
		["slam", "Midday", 0.9, false]
	],
	&"the_shutter":
	[
		["ring", "Open the Slats", 1.4, true],
		["spiral", "Turn the Light", 1.6, true],
		["hazard", "Spill the Oil", 1.4, true],
		["slam", "Slam Shut", 0.85, false]
	],
	&"night_watch":
	[
		["ring", "The Bell", 1.4, true],
		["spiral", "Rounds", 1.6, true],
		["hazard", "Who Goes There", 1.3, true]
	],
	&"the_unlit":
	[
		["ring", "Every Eye Opens", 1.2, true],
		["hazard", "Pool", 1.3, true],
		["summon", "Shed", 1.4, true],
		["slam", "Fall In", 0.75, false]
	],
	&"last_flame":
	[
		["ring", "Flare Up", 1.5, true],
		["spiral", "The Lamp Turns", 1.6, true],
		["hazard", "Drip", 1.4, true],
		["summon", "Let In the Dark", 1.5, true],
		["slam", "Gutter", 0.9, false]
	],
	&"mother_press":
	[
		["ring", "Stamp", 1.4, true],
		["spiral", "Flywheel", 1.6, true],
		["hazard", "Oil the Bed", 1.4, true],
		["slam", "Come Down", 0.9, false]
	],
	&"the_timekeeper":
	[
		["ring", "On the Hour", 1.4, true],
		["spiral", "Overtime", 1.6, true],
		["hazard", "Late Stamp", 1.3, true]
	],
	&"the_prototype":
	[
		["ring", "Throw a Gear", 1.5, true],
		["spiral", "Let Off Steam", 1.6, true],
		["hazard", "Leak", 1.4, true],
		["summon", "Spare Parts", 1.5, true],
		["slam", "First Step", 0.9, false]
	],
	&"the_bellows":
	[
		["ring", "Exhale", 1.4, true],
		["spiral", "Draught", 1.6, true],
		["hazard", "Rake the Ash", 1.4, true],
		["slam", "Bear Down", 0.85, false]
	],
	&"sister_valve":
	[
		["ring", "Blow Off", 1.4, true],
		["spiral", "Whistle", 1.6, true],
		["hazard", "Let Off Steam", 1.3, true]
	],
	&"flue_wyrm":
	[
		["ring", "Uncoil", 1.2, true],
		["hazard", "Hot Ash", 1.3, true],
		["summon", "Clinker", 1.4, true],
		["slam", "Strike", 0.75, false]
	],
	&"the_mainspring":
	[
		["ring", "Unwind", 1.5, true],
		["spiral", "Wind", 1.6, true],
		["hazard", "Vent", 1.4, true],
		["summon", "Shake Loose", 1.5, true],
		["slam", "Let Go", 0.9, false]
	],
}
