extends RefCounted
## The rigs of the lands from the Duskmere on, for enemy_rigs.gd, which explains them and
## draws them.

const RIGS: Dictionary = {
	# The Duskmere (duskmere.txt).
	&"wickthief": {"kind": "folk", "sleeve": "123", "hand": "tT", "legs": "K1", "boots": "nm"},
	&"blindgull": {"kind": "bat"},
	&"snuffer":
	{"kind": "folk", "motes": "45", "sleeve": "K12", "hand": "ia", "legs": "K1", "boots": "K1"},
	&"motheaten":
	{
		"kind": "beast",
		"legs": "nml",
		"hip": 17,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [15, false, true], [5, false, false], [13, true, false]]
		],
	},
	&"lampmoth": {"kind": "bat"},
	&"veilspinner":
	{"kind": "folk", "motes": "5w", "sleeve": "45w", "hand": "nm", "legs": "45", "boots": "nm"},
	&"reflection": {"kind": "folk", "sleeve": "Bcu", "hand": "cu", "legs": "1B", "boots": "b1"},
	&"shardling": {"kind": "blob"},
	&"glazier":
	{"kind": "folk", "motes": "cu", "sleeve": "nml", "hand": "ia", "legs": "12", "boots": "nm"},
	&"hushhound":
	{
		"kind": "beast",
		"legs": "234",
		"hip": 18,
		"feet":
		[
			[[8, true, false], [15, false, false]],
			[[8, false, false], [15, true, false]],
			[[7, true, true], [15, false, true], [5, false, false], [13, true, false]]
		],
	},
	&"standstill": {"kind": "folk", "sleeve": "345", "hand": "34", "legs": "23", "boots": "23"},
	&"shusher":
	{"kind": "folk", "motes": "5w", "sleeve": "234", "hand": "5w", "legs": "23", "boots": "12"},
	&"longshadow":
	{
		"kind": "folk",
		"sleeve": "Kb1",
		"hand": "1P",
		"legs": "Kb",
		"boots": "Kb",
		"leg": 3,
		"arm": 3,
		"shoulder_r": [Vector2i(4, 15), Vector2i(18, 15), Vector2i(10, 15)],
		"shoulder_l": [Vector2i(18, 15), Vector2i(4, 15), Vector2i(13, 15)],
		"hip_r": [Vector2i(8, 18), Vector2i(14, 18), Vector2i(9, 18)],
		"hip_l": [Vector2i(14, 18), Vector2i(8, 18), Vector2i(13, 18)],
	},
}
