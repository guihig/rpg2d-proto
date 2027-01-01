class_name Lands
extends RefCounted
## The lands of the world (docs/OPEN_WORLD.md, "Lands"): each is one seamless
## map with a scene and a map picture of its own, built by tools/build_world.gd
## from its layout. Ships sail between their harbors (Ferry, SeaChartScreen);
## waystones only reach inside one land. The hero's is Character.land.

const HOME: StringName = &"hearthlands"
## Where a new hero can start (the creator's Home row): land -> [town, one line about it].
const HOMES: Dictionary[StringName, Array] = {
	&"hearthlands": ["Haven", "Haven, a walled town between meadow and wood"],
	&"skerrows": ["Driftholm", "Driftholm, a harbor on the windy islands"],
}
## The harbor city where all ships meet: every harbor has a ship to it, and it has
## ships to every land.
const HUB: StringName = &"midwater"
## The spawn marker where a ship puts you ashore, in every land.
const HARBOR: StringName = &"Harbor"
const CHART_PICTURE: String = "res://assets/sprites/chart/%s.png"
## id -> name, scene, map picture, `port` (where its ships land), `levels` (0, 0 = safe),
## `chart` (its middle on the sea chart, in px) and `near`: lands it has a direct ship to.
const ALL: Dictionary[StringName, Dictionary] = {
	&"hearthlands":
	{
		"name": "The Hearthlands",
		"scene": "res://src/world/overworld/overworld.tscn",
		"picture": "res://assets/sprites/world_map.png",
		"port": "the old ferry, east of Haven",
		"levels": Vector2i(1, 9),
		"chart": Vector2(70, 92),
		"near": [&"skerrows", &"amberlands", &"duskmere"],
	},
	&"skerrows":
	{
		"name": "The Skerrows",
		"scene": "res://src/world/overworld/skerrows.tscn",
		"picture": "res://assets/sprites/world_map_skerrows.png",
		"port": "Driftholm",
		"levels": Vector2i(1, 12),
		"chart": Vector2(66, 34),
		"near": [&"hearthlands", &"greenmaw"],
	},
	&"greenmaw":
	{
		"name": "The Greenmaw",
		"scene": "res://src/world/overworld/greenmaw.tscn",
		"picture": "res://assets/sprites/world_map_greenmaw.png",
		"port": "Vinewharf",
		"levels": Vector2i(4, 16),
		"chart": Vector2(210, 36),
		"near": [&"skerrows", &"russet_marches", &"rimelands", &"undertide", &"giantsfall"],
	},
	&"amberlands":
	{
		"name": "The Amberlands",
		"scene": "res://src/world/overworld/amberlands.tscn",
		"picture": "res://assets/sprites/world_map_amberlands.png",
		"port": "Port Amber",
		"levels": Vector2i(9, 15),
		"chart": Vector2(212, 153),
		"near": [&"hearthlands", &"russet_marches", &"undertide", &"skyfold"],
	},
	&"russet_marches":
	{
		"name": "The Russet Marches",
		"scene": "res://src/world/overworld/russet_marches.tscn",
		"picture": "res://assets/sprites/world_map_russet_marches.png",
		"port": "Windfall",
		"levels": Vector2i(13, 25),
		"chart": Vector2(142, 158),
		"near": [&"amberlands", &"greenmaw", &"rimelands", &"duskmere"],
	},
	&"rimelands":
	{
		"name": "The Rimelands",
		"scene": "res://src/world/overworld/rimelands.tscn",
		"picture": "res://assets/sprites/world_map_rimelands.png",
		"port": "Thawmouth",
		"levels": Vector2i(14, 25),
		"chart": Vector2(142, 32),
		"near": [&"russet_marches", &"greenmaw"],
	},
	&"undertide":
	{
		"name": "The Undertide",
		"scene": "res://src/world/overworld/undertide.tscn",
		"picture": "res://assets/sprites/world_map_undertide.png",
		"port": "Hangwater",
		"levels": Vector2i(16, 29),
		"chart": Vector2(250, 94),
		"near": [&"greenmaw", &"amberlands", &"brass_reach", &"giantsfall"],
	},
	&"duskmere":
	{
		"name": "The Duskmere",
		"scene": "res://src/world/overworld/duskmere.tscn",
		"picture": "res://assets/sprites/world_map_duskmere.png",
		"port": "Lampwick",
		"levels": Vector2i(22, 32),
		"chart": Vector2(70, 160),
		"near": [&"russet_marches", &"hearthlands", &"brass_reach"],
	},
	&"brass_reach":
	{
		"name": "The Brass Reach",
		"scene": "res://src/world/overworld/brass_reach.tscn",
		"picture": "res://assets/sprites/world_map_brass_reach.png",
		"port": "Tinwhistle",
		"levels": Vector2i(25, 37),
		"chart": Vector2(196, 90),
		"near": [&"undertide", &"duskmere", &"giantsfall", &"skyfold"],
	},
	&"giantsfall":
	{
		"name": "Giantsfall",
		"scene": "res://src/world/overworld/giantsfall.tscn",
		"picture": "res://assets/sprites/world_map_giantsfall.png",
		"port": "Knucklebay",
		"levels": Vector2i(28, 40),
		"chart": Vector2(266, 30),
		"near": [&"greenmaw", &"undertide", &"brass_reach", &"skyfold"],
	},
	&"skyfold":
	{
		"name": "The Skyfold",
		"scene": "res://src/world/overworld/skyfold.tscn",
		"picture": "res://assets/sprites/world_map_skyfold.png",
		"port": "Kitewharf",
		"levels": Vector2i(32, 50),
		"chart": Vector2(262, 184),
		"near": [&"giantsfall", &"amberlands", &"brass_reach"],
	},
	&"midwater":
	{
		"name": "Midwater",
		"scene": "res://src/world/overworld/midwater.tscn",
		"picture": "res://assets/sprites/world_map_midwater.png",
		"port": "the harbor city",
		"levels": Vector2i.ZERO,
		"chart": Vector2(142, 97),
		"near": [],
	},
}


## `id` if there is such a land, else the first one (saves from another version).
static func known(id: StringName) -> StringName:
	return id if ALL.has(id) else HOME


static func title(id: StringName) -> String:
	return ALL[known(id)].name


static func scene(id: StringName) -> String:
	return ALL[known(id)].scene


static func picture(id: StringName) -> String:
	return ALL[known(id)].picture


static func levels(id: StringName) -> Vector2i:
	return ALL[known(id)].levels


## Where the ships of land `from` sail: the hub first, then its neighbors; from the hub
## to every land, lowest levels first.
static func routes(from: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if from != HUB:
		out.append(HUB)
		out.append_array(ALL[known(from)].near)
		return out
	for id: StringName in ALL:
		if id != HUB:
			out.append(id)
	out.sort_custom(
		func(a: StringName, b: StringName) -> bool:
			var x: Vector2i = levels(a)
			var y: Vector2i = levels(b)
			return x.x < y.x or (x.x == y.x and x.y < y.y)
	)
	return out
