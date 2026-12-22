extends RefCounted
## Draws the world map picture for tools/build_world.gd: one pixel per map
## cell over the whole world rect, saved as assets/sprites/world_map.png (the
## M screen, WorldMapScreen, shows it). Generated: never hand-edit the PNG.

const PATH: String = "res://assets/sprites/world_map.png"
const HAVEN_RECT: Rect2i = Rect2i(0, 0, 30, 20)
const ROCK: Color = Color("24402f")
const ROCK_EDGE: Color = Color("172a22")
const PATH_COLOR: Color = Color("a37b58")
const TOWN: Color = Color("8a87a0")
const TOWN_WALL: Color = Color("45435a")
const TREE: Color = Color("1b3a2a")
const FIELD: Color = Color("c9a57a")
## Ground and water per zone id (others: the meadow's).
const GROUND: Dictionary[StringName, Color] = {
	&"hearthmeadow": Color("4f8f43"),
	&"whisperwood": Color("356a3c"),
	&"mirefen": Color("5a6e3e"),
	&"ashen_ridge": Color("6b6680"),
}
const WATER: Dictionary[StringName, Color] = {
	&"hearthmeadow": Color("2f62b0"),
	&"whisperwood": Color("2a559a"),
	&"mirefen": Color("24585a"),
	&"ashen_ridge": Color("c0453b"),
}


## `b` is the world builder: its world, zones and cell sets (rock, water,
## path, cobbles, field, trees).
func save(b: Object) -> Error:
	var world: Rect2i = b.get(&"world")
	var image: Image = Image.create_empty(world.size.x, world.size.y, false, Image.FORMAT_RGBA8)
	for y: int in range(world.position.y, world.end.y):
		for x: int in range(world.position.x, world.end.x):
			var cell: Vector2i = Vector2i(x, y)
			image.set_pixelv(cell - world.position, _color(b, cell))
	return image.save_png(PATH)


func _color(b: Object, cell: Vector2i) -> Color:
	if HAVEN_RECT.has_point(cell):
		return TOWN if HAVEN_RECT.grow(-1).has_point(cell) else TOWN_WALL
	var rock: Dictionary = b.get(&"rock")
	var trees: Dictionary = b.get(&"trees")
	if rock.has(cell):
		if not rock.has(cell + Vector2i.DOWN):
			return ROCK_EDGE
		return TREE if trees.has(cell) else ROCK
	var zone: StringName = _zone_id(b, cell)
	var color: Color = GROUND.get(zone, GROUND[&"hearthmeadow"])
	# Later checks win: trees, fields, paths, then water.
	for entry: Array in [
		[trees, TREE],
		[b.get(&"field"), FIELD],
		[b.get(&"cobbles"), PATH_COLOR],
		[b.get(&"path"), PATH_COLOR],
		[b.get(&"water"), WATER.get(zone, WATER[&"hearthmeadow"])],
	]:
		if (entry[0] as Dictionary).has(cell):
			color = entry[1]
	return color


func _zone_id(b: Object, cell: Vector2i) -> StringName:
	for zone: Dictionary in b.get(&"zones"):
		if (zone.rect as Rect2i).has_point(cell):
			return zone.id
	return &""
