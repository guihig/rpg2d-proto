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
}
