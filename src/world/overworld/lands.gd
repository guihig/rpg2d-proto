class_name Lands
extends RefCounted
## The lands of the world (docs/OPEN_WORLD.md, "Lands"): each is one seamless
## map with a scene and a map picture of its own, built by tools/build_world.gd
## from its layout. Ships sail between their harbors; waystones only reach
## inside one land. The hero's is Character.land.

const HOME: StringName = &"hearthlands"
## id -> [name, scene, map picture].
const ALL: Dictionary[StringName, Array] = {
	&"hearthlands":
	[
		"The Hearthlands",
		"res://src/world/overworld/overworld.tscn",
		"res://assets/sprites/world_map.png",
	],
	&"amberlands":
	[
		"The Amberlands",
		"res://src/world/overworld/amberlands.tscn",
		"res://assets/sprites/world_map_amberlands.png",
	],
}


## `id` if there is such a land, else the first one (saves from another version).
static func known(id: StringName) -> StringName:
	return id if ALL.has(id) else HOME


static func title(id: StringName) -> String:
	return ALL[known(id)][0]


static func scene(id: StringName) -> String:
	return ALL[known(id)][1]


static func picture(id: StringName) -> String:
	return ALL[known(id)][2]
