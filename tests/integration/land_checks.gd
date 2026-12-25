extends RefCounted
## Checks on a loaded land (Overworld) shared by the tests of each land.


## Everything placed in `world` that can't be walked to from cell `start`: spawns,
## camps and their routes, landmarks, herbs, fires and people. `seen` collects how
## many places were looked at.
static func unreached(
	world: Overworld, start: Vector2i, seen_places: Array[String]
) -> Array[String]:
	var walked: Dictionary[Vector2i, bool] = _walk(world, start)
	var places: Dictionary[String, Vector2] = {}
	for marker: Node in world.get_node(^"Spawns").get_children():
		places[marker.name] = (marker as Node2D).global_position
	for group: StringName in [&"camps", &"landmarks", &"gather_nodes", &"rest_spots"]:
		for node: Node in world.get_tree().get_nodes_in_group(group):
			if node is Ripple:
				continue
			places[node.name] = (node as Node2D).global_position
			if node is Camp:
				for i: int in (node as Camp).route.size():
					places["%s stop %d" % [node.name, i]] = (node as Camp).route[i]
	for node: Node in world.get_node(^"World").get_children():
		if node is Npc or node is TravelGate:
			places[node.name] = (node as Node2D).global_position
	# A ripple moves about: every place to stand by the water has to be reached.
	for node: Node in world.find_children("*", "FishingWater", true, false):
		var water: FishingWater = node as FishingWater
		for i: int in water.stands.size():
			places["%s stand %d" % [water.name, i]] = water.stands[i]
	var out: Array[String] = []
	for place: String in places:
		seen_places.append(place)
		var cell: Vector2i = world.cell_at(places[place])
		var near: Array[Vector2i] = [
			Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN
		]
		if not near.any(func(d: Vector2i) -> bool: return walked.has(cell + d)):
			out.append("%s at %s" % [place, cell])
	return out


static func _walk(world: Overworld, start: Vector2i) -> Dictionary[Vector2i, bool]:
	var solid: Dictionary[Vector2i, bool] = {}
	for node: Node in world.map.find_children("*", "TileMapLayer", true, false):
		var layer: TileMapLayer = node as TileMapLayer
		for cell: Vector2i in layer.get_used_cells():
			var data: TileData = layer.get_cell_tile_data(cell)
			if data != null and data.get_collision_polygons_count(0) > 0:
				solid[world.cell_at(layer.to_global(layer.map_to_local(cell)))] = true
	var land: Rect2i = (world.map.get_node(^"Ground") as TileMapLayer).get_used_rect()
	var seen: Dictionary[Vector2i, bool] = {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if land.has_point(next) and not solid.has(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen


## Camps whose level doesn't fit the region they are in.
static func misplaced_camps(world: Overworld) -> Array[String]:
	var out: Array[String] = []
	for node: Node in world.get_tree().get_nodes_in_group(&"camps"):
		var camp: Camp = node as Camp
		var zone: ZoneData = world.zone_at(camp.global_position)
		if camp.level < zone.level_min - 1 or camp.level > zone.level_max + 1:
			out.append("%s (level %d) in %s" % [camp.name, camp.level, zone.id])
	return out
