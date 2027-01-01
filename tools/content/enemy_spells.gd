extends RefCounted
## What casters cast and what bosses do with a cast bar: the tables of enemy_roles.gd,
## which turns them into data/spells/ and explains the rules.

const BossCasts = preload("res://tools/content/boss_casts.gd")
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
	&"bonesetter":
	[
		["set_the_bone", "Set the Bone", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 145.0}],
		["splints", "Splints", BOLTS, 1.6, 6.0, {"pattern": "setter_splints"}],
		["chip", "Chip", BOLTS, 1.0, 0.0, {"pattern": "setter_chip"}],
	],
	&"sleepwalker":
	[
		["lullaby", "Lullaby", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["murmur", "Murmur", BOLTS, 1.6, 6.0, {"pattern": "sleeper_murmur"}],
		["sigh", "Sigh", BOLTS, 1.0, 0.0, {"pattern": "sleeper_sigh"}],
	],
	&"thoughtkeeper":
	[
		["forget_it", "Forget It", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["notion", "Notion", BOLTS, 1.6, 6.0, {"pattern": "keeper_notion"}],
		["whisper", "Whisper", BOLTS, 1.0, 0.0, {"pattern": "keeper_whisper"}],
	],
	&"pulsecaller":
	[
		["quicken", "Quicken", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["beat", "Beat", BOLTS, 1.6, 6.0, {"pattern": "pulse_beat"}],
		["throb", "Throb", BOLTS, 1.0, 0.0, {"pattern": "pulse_throb"}],
	],
	&"windwright":
	[
		["retie", "Retie", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 145.0}],
		["gusts", "Gusts", BOLTS, 1.6, 6.0, {"pattern": "wright_gusts"}],
		["wright_chip", "Chip", BOLTS, 1.0, 0.0, {"pattern": "wright_chip"}],
	],
	&"bloomwarden":
	[
		["pollinate", "Pollinate", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["pollen", "Pollen", BOLTS, 1.6, 6.0, {"pattern": "bloom_pollen"}],
		["bloom_sigh", "Sigh", BOLTS, 1.0, 0.0, {"pattern": "bloom_sigh"}],
	],
	&"rodkeeper":
	[
		["ground_it", "Ground It", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["static", "Static", BOLTS, 1.6, 6.0, {"pattern": "rod_static"}],
		["spark", "Spark", BOLTS, 1.0, 0.0, {"pattern": "rod_spark"}],
	],
	&"windcaller":
	[
		["second_wind", "Second Wind", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 150.0}],
		["gale", "Gale", BOLTS, 1.6, 6.0, {"pattern": "caller_gale"}],
		["caller_gust", "Gust", BOLTS, 1.0, 0.0, {"pattern": "caller_gust"}],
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
	&"dreamspeaker":
	[
		["sweet_dreams", "Sweet Dreams", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["dreamfall", "Dreamfall", BOLTS, 1.6, 6.0, {"pattern": "dream_bloom"}],
		["sleeptalk", "Sleeptalk", BOLTS, 1.0, 0.0, {"pattern": "dream_murmur"}],
	],
	&"marrow_bud": [["bud_bursting", "Bursting", SPECIAL, 1.8, 0.0, {}]],
	&"stormsinger":
	[
		["calm_weather", "Calm Weather", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["squall", "Squall", BOLTS, 1.6, 6.0, {"pattern": "singer_squall"}],
		["storm_hum", "Hum", BOLTS, 1.0, 0.0, {"pattern": "storm_hum"}],
	],
	&"moon_clerk":
	[
		[
			"balance_the_books",
			"Balance the Books",
			MEND,
			1.9,
			9.0,
			{"heal_share": 0.6, "reach": 140.0}
		],
		["high_tide", "High Tide", BOLTS, 1.6, 6.0, {"pattern": "clerk_tide"}],
		["tally", "Tally", BOLTS, 1.0, 0.0, {"pattern": "clerk_tally"}],
	],
	&"forecaster":
	[
		["brighter_later", "Brighter Later", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["heavy_weather", "Heavy Weather", BOLTS, 1.6, 6.0, {"pattern": "forecaster_downpour"}],
		["drizzle", "Drizzle", BOLTS, 1.0, 0.0, {"pattern": "forecaster_drizzle"}],
	],
	&"lost_heap": [["something_stirs", "Something Stirs", SPECIAL, 1.8, 0.0, {}]],
	&"bundled_night": [["string_slipping", "String Slipping", SPECIAL, 1.8, 0.0, {}]],
	&"storm_jar": [["jar_cracking", "Cracking", SPECIAL, 1.8, 0.0, {}]],
	&"memory_monk":
	[
		["fond_memory", "Fond Memory", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["recall", "Recall", BOLTS, 1.6, 6.0, {"pattern": "monk_recall"}],
		["monk_murmur", "Murmur", BOLTS, 1.0, 0.0, {"pattern": "monk_murmur"}],
	],
	&"half_thought": [["thought_splitting", "Splitting", SPECIAL, 1.8, 0.0, {}]],
	&"pulse_singer":
	[
		["steady_beat", "Steady Beat", MEND, 1.9, 9.0, {"heal_share": 0.6, "reach": 140.0}],
		["lull", "Lull", BOLTS, 1.6, 6.0, {"pattern": "singer_lull"}],
		["hum", "Hum", BOLTS, 1.0, 0.0, {"pattern": "singer_hum"}],
	],
	&"bleeding_vein": [["vein_welling", "Welling", SPECIAL, 1.8, 0.0, {}]],
}
## Boss id -> its attacks with a cast bar: boss_casts.gd.
const BOSS_CASTS: Dictionary[StringName, Array] = BossCasts.BOSS_CASTS
