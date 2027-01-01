extends RefCounted
## The Duskmere's enemies' rigs (assets/_source/enemies/duskmere.txt), for enemy_rigs.gd,
## which explains the fields. Kept apart so that file stays under the length limit.

const RIGS: Dictionary = {
	&"wickwalker": {"kind": "folk", "sleeve": "12K", "hand": "aA", "legs": "12", "boots": "K1"},
	&"saltghast": {"kind": "spirit", "motes": "5w", "claws": "", "tail": 1.0},
	&"dimmer":
	{"kind": "folk", "motes": "pv", "sleeve": "KpP", "hand": "12", "legs": "Kp", "boots": "Kp"},
	&"palestag":
	{
		"kind": "beast",
		"legs": "345",
		"hip": 19,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [14, false, true], [5, false, false], [12, true, false]]
		],
	},
	&"dustmoth": {"kind": "spirit", "motes": "5v", "claws": "", "tail": 1.0},
	&"cocoonwidow":
	{"kind": "folk", "motes": "wA", "sleeve": "aAw", "hand": "Aw", "legs": "aA", "boots": "aA"},
	&"shardling": {"kind": "crab", "legs": "bBc", "wide": 9},
	&"prismeye": {"kind": "spirit", "motes": "zw", "claws": "", "tail": 1.0},
	&"glassblower":
	{"kind": "folk", "motes": "zY", "sleeve": "6d7", "hand": "SD", "legs": "67", "boots": "nm"},
	&"sunfallgolem":
	{
		"kind": "folk",
		"sleeve": "pPv",
		"hand": "Yz",
		"legs": "pP",
		"boots": "34z",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"hush": {"kind": "spirit", "claws": "", "tail": 1.0},
	&"unbell": {"kind": "blob"},
	&"mutechoir":
	{"kind": "folk", "motes": "5w", "sleeve": "345", "hand": "EA", "legs": "34", "boots": "23"},
	# The Chrysalis (chrysalis.txt)
	&"silktender": {"kind": "folk", "sleeve": "3Aw", "hand": "SD", "legs": "34", "boots": "23"},
	&"wickthief":
	{"kind": "folk", "motes": "zY", "sleeve": "K12", "hand": "eE", "legs": "K1", "boots": "Kn"},
	&"dustreader":
	{"kind": "folk", "motes": "vA", "sleeve": "345", "hand": "SD", "legs": "34", "boots": "23"},
	&"glowgrub": {"kind": "blob"},
	# Noonfall (noonfall.txt)
	&"shardminer": {"kind": "folk", "sleeve": "098", "hand": "dD", "legs": "09", "boots": "1K"},
	&"glintslinger":
	{"kind": "folk", "motes": "Yz", "sleeve": "K12", "hand": "eE", "legs": "K1", "boots": "Kn"},
	&"sunwatcher":
	{"kind": "folk", "motes": "zw", "sleeve": "K1y", "hand": "dD", "legs": "K1", "boots": "Ky"},
	&"cinderling": {"kind": "blob"},
	# The Last Lantern (lantern.txt)
	&"wickwarden": {"kind": "folk", "sleeve": "Bcb", "hand": "dD", "legs": "K1", "boots": "Kn"},
	&"sootshot":
	{"kind": "folk", "motes": "qY", "sleeve": "K12", "hand": "12", "legs": "K1", "boots": "K1"},
	&"dimsayer":
	{"kind": "folk", "motes": "pv", "sleeve": "234", "hand": "SD", "legs": "23", "boots": "12"},
	&"shadowmite": {"kind": "blob"},
	# The Brass Reach (brass.txt)
	&"cogling": {"kind": "crab", "legs": "nyY", "wide": 9},
	&"sluicer": {"kind": "folk", "sleeve": "tTu", "hand": "yY", "legs": "nt", "boots": "Kn"},
	&"oilwright":
	{"kind": "folk", "motes": "K1", "sleeve": "K12", "hand": "yY", "legs": "K1", "boots": "Kn"},
	&"soothound":
	{
		"kind": "beast",
		"legs": "K12",
		"hip": 15,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"smogwisp": {"kind": "spirit", "motes": "2q", "claws": "", "tail": 1.0},
	&"coalheaver":
	{"kind": "folk", "motes": "qY", "sleeve": "K12", "hand": "34", "legs": "K1", "boots": "K1"},
	&"rustjack":
	{
		"kind": "folk",
		"sleeve": "678",
		"hand": "8d",
		"legs": "678",
		"boots": "78d",
		"leg": 5,
		"arm": 4,
		"arm_length": 6,
		"shoulder_r": [Vector2i(1, 10), Vector2i(19, 10), Vector2i(9, 10)],
		"shoulder_l": [Vector2i(19, 10), Vector2i(1, 10), Vector2i(12, 10)],
		"hip_r": [Vector2i(6, 15), Vector2i(13, 15), Vector2i(8, 15)],
		"hip_l": [Vector2i(13, 15), Vector2i(6, 15), Vector2i(12, 15)],
	},
	&"riveter": {"kind": "blob"},
	&"foreman":
	{"kind": "folk", "motes": "Yz", "sleeve": "nml", "hand": "yY", "legs": "Kn", "boots": "K1"},
	&"idlecolossus":
	{
		"kind": "folk",
		"sleeve": "678",
		"hand": "qR",
		"legs": "67",
		"boots": "12R",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"scaldling": {"kind": "blob"},
	&"redline": {"kind": "spirit", "motes": "Rq", "claws": "", "tail": 1.0},
	&"whistler":
	{"kind": "folk", "motes": "4w", "sleeve": "nyY", "hand": "yY", "legs": "Kn", "boots": "K1"},
	# The Assembly (assembly.txt)
	&"linehand": {"kind": "folk", "sleeve": "2BB", "hand": "yY", "legs": "BB", "boots": "12"},
	&"rivetgunner": {"kind": "folk", "sleeve": "nm2", "hand": "34", "legs": "12", "boots": "Kn"},
	&"inspector":
	{"kind": "folk", "motes": "cu", "sleeve": "K11", "hand": "yY", "legs": "K1", "boots": "K1"},
	&"scrapmite": {"kind": "blob"},
	# The Firebox (firebox.txt)
	&"ashraker": {"kind": "folk", "sleeve": "1mm", "hand": "dD", "legs": "K1", "boots": "Kn"},
	&"sparkthrower":
	{"kind": "folk", "motes": "qY", "sleeve": "122", "hand": "eE", "legs": "K1", "boots": "Kn"},
	&"valvetender":
	{"kind": "folk", "motes": "45", "sleeve": "K11", "hand": "rR", "legs": "K1", "boots": "K1"},
	&"clinkerling": {"kind": "blob"},
	# Giantsfall (giant.txt)
	&"bonepicker": {"kind": "folk", "sleeve": "nmm", "hand": "45", "legs": "K12", "boots": "Kn"},
	&"ribwing": {"kind": "bat"},
	&"marrowtick": {"kind": "crab", "legs": "rRq", "wide": 9},
	&"bonesetter":
	{"kind": "folk", "motes": "5w", "sleeve": "345", "hand": "SD", "legs": "34", "boots": "23"},
	&"gristlehound":
	{
		"kind": "beast",
		"legs": "fdD",
		"hip": 15,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"dreamwisp": {"kind": "spirit", "motes": "vw", "claws": "", "tail": 1.0},
	&"sleepwalker":
	{"kind": "folk", "motes": "vE", "sleeve": "pPv", "hand": "Ev", "legs": "pP", "boots": "nm"},
	&"brow_ram":
	{
		"kind": "beast",
		"legs": "123",
		"hip": 17,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [14, false, true], [5, false, false], [12, true, false]]
		]
	},
	&"skullcrow": {"kind": "bat"},
	&"thoughtkeeper":
	{"kind": "folk", "motes": "5w", "sleeve": "234", "hand": "DS", "legs": "23", "boots": "K2"},
	&"skullwarden":
	{
		"kind": "folk",
		"sleeve": "345",
		"hand": "5w",
		"legs": "34",
		"boots": "345",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"clotling": {"kind": "blob"},
	&"bloodmote": {"kind": "spirit", "motes": "qE", "claws": "", "tail": -1.0},
	&"pulsecaller":
	{"kind": "folk", "motes": "qS", "sleeve": "rRR", "hand": "RR", "legs": "K1", "boots": "rR"},
	# The Marrow Well (well.txt)
	&"deepsleeper": {"kind": "folk", "sleeve": "900", "hand": "eE", "legs": "89", "boots": "78"},
	&"splinterthrower":
	{"kind": "folk", "motes": "aA", "sleeve": "nmm", "hand": "eE", "legs": "Kn", "boots": "Kn"},
	&"dreamspeaker":
	{"kind": "folk", "motes": "vw", "sleeve": "Kpp", "hand": "eE", "legs": "Kp", "boots": "Kp"},
	&"marrowmite": {"kind": "blob"},
	# Behind the Eye (eye.txt)
	&"sutureguard": {"kind": "folk", "sleeve": "433", "hand": "45", "legs": "23", "boots": "12"},
	&"tearslinger":
	{"kind": "folk", "motes": "cu", "sleeve": "433", "hand": "45", "legs": "23", "boots": "23"},
	&"memorymonk":
	{"kind": "folk", "motes": "vw", "sleeve": "344", "hand": "45", "legs": "3p", "boots": "3p"},
	&"straynotion": {"kind": "blob"},
	# The Beating Dark (dark.txt)
	&"valvewarden": {"kind": "folk", "sleeve": "rRR", "hand": "eE", "legs": "kr", "boots": "kr"},
	&"clotslinger":
	{"kind": "folk", "motes": "Rq", "sleeve": "rRR", "hand": "eE", "legs": "kr", "boots": "kr"},
	&"pulsesinger":
	{"kind": "folk", "motes": "qE", "sleeve": "900", "hand": "eE", "legs": "rR", "boots": "rR"},
	&"clotmite": {"kind": "blob"},
	# The Skyfold (sky.txt)
	&"kite_reaver": {"kind": "folk", "sleeve": "bBB", "hand": "45", "legs": "K12", "boots": "Kb"},
	&"gustwing": {"kind": "bat"},
	&"thistle_beetle": {"kind": "crab", "legs": "gGh", "wide": 9},
	&"windwright":
	{"kind": "folk", "motes": "uw", "sleeve": "Bcu", "hand": "SD", "legs": "Bc", "boots": "2B"},
	&"mistfox":
	{
		"kind": "beast",
		"legs": "345",
		"hip": 15,
		"feet":
		[
			[[8, true, false], [14, false, false]],
			[[8, false, false], [14, true, false]],
			[[7, true, true], [15, false, true], [4, false, false], [13, true, false]],
		],
	},
	&"cloudling": {"kind": "spirit", "motes": "ww", "claws": "", "tail": 1.0},
	&"bloomwarden":
	{"kind": "folk", "motes": "hH", "sleeve": "gGh", "hand": "Hh", "legs": "gG", "boots": "nm"},
	&"storm_goat":
	{
		"kind": "beast",
		"legs": "112",
		"hip": 17,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [14, false, true], [5, false, false], [12, true, false]]
		]
	},
	&"stormcrow": {"kind": "bat"},
	&"rodkeeper":
	{"kind": "folk", "motes": "3w", "sleeve": "212", "hand": "DS", "legs": "21", "boots": "K2"},
	&"sunmite": {"kind": "blob"},
	&"gildhawk": {"kind": "bat"},
	&"sunwarden":
	{
		"kind": "folk",
		"sleeve": "yYz",
		"hand": "zA",
		"legs": "yY",
		"boots": "yYz",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
	&"zephyr": {"kind": "spirit", "motes": "cu", "claws": "", "tail": -1.0},
	&"driftray": {"kind": "bat"},
	&"windcaller":
	{"kind": "folk", "motes": "cu", "sleeve": "bBB", "hand": "BB", "legs": "b1", "boots": "bB"},
	# The Stormloft (loft.txt)
	&"coilwarden": {"kind": "folk", "sleeve": "ljj", "hand": "eE", "legs": "ml", "boots": "7m"},
	&"sparkslinger":
	{"kind": "folk", "motes": "zw", "sleeve": "bBB", "hand": "eE", "legs": "Kb", "boots": "Kb"},
	&"stormsinger":
	{"kind": "folk", "motes": "cw", "sleeve": "K22", "hand": "eE", "legs": "K2", "boots": "K2"},
	&"gustlet": {"kind": "blob"},
	# The Hundred Nights (nights.txt)
	&"nightporter": {"kind": "folk", "sleeve": "bBB", "hand": "ww", "legs": "Kb", "boots": "KK"},
	&"starpitcher":
	{"kind": "folk", "motes": "zw", "sleeve": "pPP", "hand": "34", "legs": "pP", "boots": "34"},
	&"moonclerk":
	{"kind": "folk", "motes": "wu", "sleeve": "KbB", "hand": "Aw", "legs": "Kb", "boots": "KK"},
	&"nightcap": {"kind": "blob"},
	# The Eye of the Storm (gyre.txt)
	&"vanerooster": {"kind": "blob"},
	&"hailmonger": {"kind": "folk", "sleeve": "bBB", "hand": "sS", "legs": "K1", "boots": "Kn"},
	&"forecaster":
	{"kind": "folk", "motes": "uw", "sleeve": "tTT", "hand": "ww", "legs": "Kt", "boots": "KK"},
	&"strayumbrella": {"kind": "blob"},
}
