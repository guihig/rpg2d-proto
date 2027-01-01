extends RefCounted
## The set each class's legendary gear makes up (see set_content.gd for the
## format). A class has a main weapon, a ranged one and two armor pieces in its set:
## the first bonus comes with any two of them and the last with any three.
##
## The later raids' legendaries (tombs_items.gd, kiln_items.gd, winter_items.gd,
## lantern_items.gd, dark_items.gd, gyre_items.gd) count too.
##
## The two-piece bonus keeps you alive (legendaries hit harder than epics but
## are not tougher), except the warrior's, who is tough enough: it adds speed.
## The three-piece bonus feeds the class's own way to fight.

const DEFS: Dictionary[StringName, Array] = {
	&"oath_of_the_sun":
	[
		"Oath of the Sun",
		&"warrior",
		[
			&"dawnkeeper",
			&"mountainfall",
			&"noonbreaker",
			&"final_word",
			&"sundown_verdict",
			&"sunforged_helm",
			&"sunforged_plate",
			&"zenith_helm",
			&"zenith_plate",
			&"first_thaw",
			&"door_slam",
			&"thawbreaker_helm",
			&"thawbreaker_plate",
			&"last_word",
			&"heartstopper",
			&"closing_time",
			&"flatline",
			&"dawnless_helm",
			&"lastbeat_helm",
			&"dawnless_plate",
			&"lastbeat_plate",
			&"eyewall_helm",
			&"eyewall_plate",
			&"landfall",
			&"dead_calm"
		],
		[
			[2, [[&"max_hp", 5], [&"move_speed", 0, 0.05]]],
			[
				3,
				[],
				{&"charge_time": -0.2, &"charged_power": 0.1},
				"Charged attacks are ready 20% sooner and hit 10% harder."
			],
		]
	],
	&"flight_of_the_gale":
	[
		"Flight of the Gale",
		&"ranger",
		[
			&"skysplinter",
			&"horizons_edge",
			&"windwhistle",
			&"long_afternoon",
			&"galewoven_jerkin",
			&"galewing_cloak",
			&"highwind_jerkin",
			&"kitewing_cloak",
			&"north_of_north",
			&"wild_geese",
			&"snowline_jerkin",
			&"goosewing_cloak",
			&"bright_line",
			&"falling_star",
			&"lodestar",
			&"skys_edge",
			&"farsight_jerkin",
			&"skyfall_jerkin",
			&"beamcatcher_cloak",
			&"starlit_cloak",
			&"headwind_jerkin",
			&"longwind_cloak",
			&"jetstream",
			&"prevailing_wind"
		],
		[
			[2, [[&"max_hp", 10], [&"defense", 4]]],
			[
				3,
				[],
				{&"extra_charged_shots": 1.0, &"charge_time": -0.2},
				"Charged volleys are ready 20% sooner and fire one more shot."
			],
		]
	],
	&"the_quiet_stars":
	[
		"The Quiet Stars",
		&"mage",
		[
			&"skyglass_staff",
			&"glass_meridian",
			&"first_light_quill",
			&"thirteenth_ray",
			&"starbrim_hat",
			&"quiet_stars_robe",
			&"perihelion_hat",
			&"perihelion_robe",
			&"six_sided_silence",
			&"crystal_clear",
			&"stillpoint_hat",
			&"stillpoint_robe",
			&"pharos",
			&"fever_pitch",
			&"lamp_black",
			&"spark_of_life",
			&"lamplit_hat",
			&"fevered_hat",
			&"lamplit_robe",
			&"fevered_robe",
			&"stormcellar_hat",
			&"stormcellar_robe",
			&"cloudburst",
			&"first_drop"
		],
		[
			[2, [[&"max_hp", 10], [&"defense", 5]]],
			[
				3,
				[],
				{&"skill_cooldown": -0.15, &"mana_regen": 0.2},
				"Skills are ready 15% sooner and mana comes back 20% faster."
			],
		]
	],
	&"the_nameless_hour":
	[
		"The Nameless Hour",
		&"rogue",
		[
			&"hushfang",
			&"thornkiss",
			&"minutes_mercy",
			&"whisperlatch",
			&"no_shadow",
			&"nameless_cowl",
			&"nightweave_leathers",
			&"shadowless_cowl",
			&"shadowless_leathers",
			&"cold_shoulder",
			&"black_ice",
			&"lastlight_cowl",
			&"lastlight_leathers",
			&"lights_out",
			&"skipped_beat",
			&"blind_spot",
			&"arrhythmia",
			&"snuffer_cowl",
			&"skipped_cowl",
			&"snuffer_leathers",
			&"skipped_leathers",
			&"downdraft_cowl",
			&"downdraft_leathers",
			&"ill_wind",
			&"sudden_squall"
		],
		[
			[2, [[&"max_hp", 10], [&"move_speed", 0, 0.04]]],
			[
				3,
				[],
				{&"dash_guard": 0.2, &"heal_on_kill": 0.02},
				"Shadowstep shields you longer and kills heal 2% of your health."
			],
		]
	],
	&"choir_of_many":
	[
		"Choir of Many",
		&"summoner",
		[
			&"choirbound_rod",
			&"procession",
			&"soulthread_wand",
			&"roll_call",
			&"lanternhorn_circlet",
			&"many_voices_vestment",
			&"thousandface_circlet",
			&"thousandface_vestment",
			&"full_house",
			&"guest_list",
			&"namesake_circlet",
			&"namesake_vestment",
			&"vigil",
			&"homeward",
			&"night_shift",
			&"ticket_home",
			&"logbook_circlet",
			&"passengers_circlet",
			&"logbook_vestment",
			&"passengers_vestment",
			&"kitecaller_circlet",
			&"kitecaller_vestment",
			&"homecoming",
			&"loose_string"
		],
		[
			[2, [[&"max_hp", 10], [&"defense", 5]]],
			[
				3,
				[],
				{&"minion_power": 0.2, &"mana_regen": 0.2},
				"Spirits deal 20% more damage and mana comes back 20% faster."
			],
		]
	],
	&"the_eldertide":
	[
		"The Eldertide",
		&"druid",
		[
			&"eldest_root",
			&"oldest_rain",
			&"springwake",
			&"first_shade",
			&"eldertide_crown",
			&"heartgrove_robe",
			&"rainroot_crown",
			&"rainroot_robe",
			&"green_under_it",
			&"april",
			&"snowdrop_crown",
			&"snowdrop_robe",
			&"ember_heart",
			&"heartroot_totem",
			&"first_light",
			&"first_beat",
			&"ember_crown",
			&"heartroot_crown",
			&"ember_robe",
			&"heartroot_robe",
			&"rainbearer_crown",
			&"rainbearer_robe",
			&"petrichor",
			&"soft_rain"
		],
		[
			[2, [[&"max_hp", 10], [&"max_mp", 10]]],
			[3, [[&"power", 0, 0.12]], {&"bloom_heal": 0.25}, "Bloom heals 25% more."],
		]
	],
}
