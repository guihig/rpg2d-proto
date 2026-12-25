extends SceneTree
## Builds the game's art from text sources:
##   assets/tilesets/world_atlas.png   tiles, props, items, enemies (16×172 grid of 16 px)
##   assets/tilesets/scenery.png       trees, bushes, rocks, cave mouths, cliffs
##   assets/sprites/projectiles.png  the bullets (tools/content/art_projectiles.gd)
##   assets/ui/hud.png                 the HUD's wood and brass (tools/content/art_hud.gd)
##   assets/sprites/home.png           the hero's house (tools/content/art_home.gd)
##   assets/ui/book.png                the menus' book (tools/content/art_book.gd)
##   assets/sprites/characters.png     heroes and townsfolk, one HeroSheet row each
## Sources:
##   - tools/content/art_scenery.gd + assets/_source/scenery.gpl: the scenery sheet;
##   - assets/_source/palette.gpl: the project palette. The first word of each
##     color's name is its key ("k outline" -> 'k'). '.' is transparent.
##   - procedural ground (here) and blended terrain transitions
##     (tools/content/art_terrain.gd), seeded, so every run gives the same pixels;
##   - pixel maps in assets/_source/art/*.txt:
##       = <name> <col> <row> [<w>x<h>] [outline] [over] [from=<name>] [swap=ab,cd]
##     outline: add a 1 px outline tinted from the color it touches (leave a 1 px
##     margin). over: keep the tile underneath. from + swap: copy another sprite,
##     swapping keys (a->b, c->d), e.g. a recolor or an animation frame.
##   - heroes and townsfolk: pixel pieces in assets/_source/heroes/*.txt put
##     together by HeroSheet (src/entities/appearance/); tools/content/art_puppets.gd
##     lists the prebaked rows and paints the armor icons (atlas rows 20+).
## See docs/ART_PIPELINE.md for the style rules and the slot map.
##   godot --headless -s tools/build_art.gd
## Re-running OVERWRITES the PNGs. Edit the sources instead.

const ArtTerrain = preload("res://tools/content/art_terrain.gd")
const ArtEnemies = preload("res://tools/content/art_enemies.gd")
const ArtPuppets = preload("res://tools/content/art_puppets.gd")
const ArtOutdoor = preload("res://tools/content/art_outdoor.gd")
const ArtScenery = preload("res://tools/content/art_scenery.gd")
const ArtProjectiles = preload("res://tools/content/art_projectiles.gd")
const ArtHud = preload("res://tools/content/art_hud.gd")
const ArtBook = preload("res://tools/content/art_book.gd")
const ArtHome = preload("res://tools/content/art_home.gd")
const HomeArtSheet = preload("res://src/home/home_sheet.gd")
const BookArtSheet = preload("res://src/ui/book/book_sheet.gd")
const HudArtSheet = preload("res://src/ui/hud/hud_sheet.gd")
const ScenerySheet = preload("res://tools/content/scenery_sheet.gd")
const PALETTE_PATH: String = "res://assets/_source/palette.gpl"
const ART_DIR: String = "res://assets/_source/art/"
const OUT_PATH: String = "res://assets/tilesets/world_atlas.png"
const HEROES_PATH: String = "res://assets/sprites/characters.png"
const TILE: int = 16
const SHEET: Vector2i = Vector2i(16, 178)
const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const SHADOW: Color = Color(0.08, 0.04, 0.12)

var image: Image
var palette: Dictionary[String, Color] = {}
var errors: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _sprites: Array[Dictionary] = []
var _by_name: Dictionary[String, Dictionary] = {}


func _init() -> void:
	_load_palette(PALETTE_PATH)
	_load_palette(ArtScenery.PALETTE_PATH)
	image = Image.create_empty(SHEET.x * TILE, SHEET.y * TILE, false, Image.FORMAT_RGBA8)
	_paint_tiles()
	ArtTerrain.new(self).paint()
	ArtOutdoor.new(self).paint()
	for file: String in DirAccess.get_files_at(ART_DIR):
		if file.ends_with(".txt"):
			_parse(ART_DIR + file)
	for sprite: Dictionary in _sprites:
		_draw_sprite(sprite)
	_door_frames()
	var puppets: RefCounted = ArtPuppets.new()
	var icons: int = puppets.paint_icons(image)
	var err: Error = image.save_png(ProjectSettings.globalize_path(OUT_PATH))
	if err == OK:
		var scenery: Image = ArtScenery.new().build_sheet()
		err = scenery.save_png(ProjectSettings.globalize_path(ScenerySheet.PATH))
	if err == OK:
		var bullets: RefCounted = ArtProjectiles.new(self)
		var shots: Image = bullets.build_sheet()
		err = shots.save_png(ProjectSettings.globalize_path(ProjectileLooks.PATH))
		errors += bullets.errors
	if err == OK:
		var hud: Image = ArtHud.new(self).build_sheet()
		err = hud.save_png(ProjectSettings.globalize_path(HudArtSheet.PATH))
	if err == OK:
		var book: Image = ArtBook.new(self).build_sheet()
		err = book.save_png(ProjectSettings.globalize_path(BookArtSheet.PATH))
	if err == OK:
		var home: Image = ArtHome.new().build_sheet()
		err = home.save_png(ProjectSettings.globalize_path(HomeArtSheet.PATH))
	if err == OK:
		var enemies: RefCounted = ArtEnemies.new()
		err = enemies.build_enemies().save_png(ProjectSettings.globalize_path(EnemySheet.PATH))
		if err == OK:
			var pets: Image = enemies.build_companions()
			err = pets.save_png(ProjectSettings.globalize_path(EnemySheet.COMPANION_PATH))
		errors += enemies.errors
	var heroes: Image = puppets.build_sheet()
	DirAccess.make_dir_recursive_absolute(HEROES_PATH.get_base_dir())
	var hero_err: Error = heroes.save_png(ProjectSettings.globalize_path(HEROES_PATH))
	print(
		(
			"Art: %d sprites, %d armor icons, %d characters, %d errors, save %s / %s"
			% [
				_sprites.size(),
				icons,
				heroes.get_height() / HeroSheet.H,
				errors,
				error_string(err),
				error_string(hero_err)
			]
		)
	)
	quit(0 if err == OK and hero_err == OK and errors == 0 else 1)


# --- Palette and pixels (also used by the helpers) ----------------------------


func _load_palette(path: String) -> void:
	var text: String = FileAccess.get_file_as_string(path)
	for line: String in text.split("\n"):
		var words: PackedStringArray = line.replace("\t", " ").split(" ", false)
		if words.size() < 4 or not words[0].is_valid_int():
			continue
		palette[words[3]] = Color8(int(words[0]), int(words[1]), int(words[2]))


func color(key: String) -> Color:
	if key == ".":
		return Color(0, 0, 0, 0)
	if not palette.has(key):
		push_error("Art: unknown palette key '%s'" % key)
		errors += 1
		return Color.MAGENTA
	return palette[key]


func put(slot: Vector2i, x: int, y: int, key: String) -> void:
	image.set_pixel(slot.x * TILE + x, slot.y * TILE + y, color(key))


func put_color(slot: Vector2i, x: int, y: int, value: Color) -> void:
	image.set_pixel(slot.x * TILE + x, slot.y * TILE + y, value)


func pixel(slot: Vector2i, x: int, y: int) -> Color:
	return image.get_pixel(slot.x * TILE + x, slot.y * TILE + y)


## Smooth noise that repeats every 16 px in both directions (-1..1), so tiles
## built from it join without seams. `salt` picks a different pattern.
func wave(x: float, y: float, salt: int) -> float:
	_rng.seed = 7919 * (salt + 1)
	var total: float = 0.0
	for i: int in 3:
		var fx: int = _rng.randi_range(-2, 2)
		var fy: int = _rng.randi_range(-2, 2)
		if fx == 0 and fy == 0:
			fx = 1
		var phase: float = _rng.randf() * TAU
		total += sin(TAU * (fx * x + fy * y) / TILE + phase) / (i + 1.0)
	return total / 1.83


## Ordered-dither threshold (0..1) for pixel (x, y): turns smooth values into
## soft pixel patterns instead of noise.
func dither(x: int, y: int) -> float:
	return (BAYER[(y % 4) * 4 + (x % 4)] + 0.5) / 16.0


## Picks one of `ramp` (dark..light) for a 0..1 value. Dithered between steps
## by default; `clusters` rounds instead, giving clean patches of each tone.
func ramp_key(ramp: String, value: float, x: int, y: int, clusters: bool = false) -> String:
	var scaled: float = clampf(value, 0.0, 0.999) * (ramp.length() - 1)
	var index: int = int(scaled)
	if scaled - index > (0.5 if clusters else dither(x, y)):
		index += 1
	return ramp[mini(index, ramp.length() - 1)]


## A stable 0..1 hash per pixel.
func hash01(x: int, y: int, salt: int) -> float:
	var h: int = (x * 73856093) ^ (y * 19349663) ^ (salt * 668265263)
	h = ((h >> 13) ^ h) * 1274126177 & 0x7fffffff
	return float(h % 10007) / 10007.0


# --- Base tiles ------------------------------------------------------------------


func _paint_tiles() -> void:
	# Rock between rooms (solid; mostly hidden under the blended rock layer).
	for variant: int in 3:
		_rock(Vector2i(0, variant), variant)
	# Town wall tops: the side that faces the town gets a lit lip.
	_cap(Vector2i(1, 0), [], [Vector2i(1, 1)])
	_cap(Vector2i(2, 0), [Vector2i.DOWN], [])
	_cap(Vector2i(3, 0), [], [Vector2i(-1, 1)])
	_cap(Vector2i(1, 1), [Vector2i.RIGHT], [])
	_cap(Vector2i(2, 1), [], [])
	_cap(Vector2i(3, 1), [Vector2i.LEFT], [])
	_cap(Vector2i(1, 2), [], [Vector2i(1, -1)])
	_cap(Vector2i(2, 2), [Vector2i.UP], [])
	_cap(Vector2i(3, 2), [], [Vector2i(-1, -1)])
	# Town wall fronts (the banner is drawn over (5, 2) by a pixel map).
	_bricks(Vector2i(4, 3))
	_bricks(Vector2i(5, 2))
	# Floors: plain, with pebbles, in the shadow of a wall.
	_floor(Vector2i(0, 4), 0, 11)
	_floor(Vector2i(1, 4), 3, 12)
	_floor(Vector2i(2, 4), 0, 11)
	_shade_top(Vector2i(2, 4))
	_cobbles(Vector2i(6, 3))


func _rock(slot: Vector2i, variant: int) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var v: float = 0.35 + 0.3 * wave(x, y, 20 + variant)
			put(slot, x, y, ramp_key("KK1", v, x, y, true))


## Top of a town wall seen from above: dark slate, a lit lip toward the town.
func _cap(slot: Vector2i, lips: Array[Vector2i], corners: Array[Vector2i]) -> void:
	for y: int in TILE:
		for x: int in TILE:
			put(slot, x, y, ramp_key("123", 0.45 + 0.25 * wave(x, y, 30), x, y))
	for lip: Vector2i in lips:
		for i: int in TILE:
			for depth: int in 3:
				var at: Vector2i = _edge_pixel(lip, i, depth)
				put(slot, at.x, at.y, ["5", "4", "3"][depth])
	for corner: Vector2i in corners:
		var cx: int = 15 if corner.x > 0 else 0
		var cy: int = 15 if corner.y > 0 else 0
		put(slot, cx, cy, "5")
		put(slot, cx - corner.x, cy, "4")
		put(slot, cx, cy - corner.y, "4")
		put(slot, cx - corner.x, cy - corner.y, "3")


## Pixel `i` along the edge facing `side`, `depth` pixels in from it.
func _edge_pixel(side: Vector2i, i: int, depth: int) -> Vector2i:
	if side == Vector2i.DOWN:
		return Vector2i(i, 15 - depth)
	if side == Vector2i.UP:
		return Vector2i(i, depth)
	if side == Vector2i.RIGHT:
		return Vector2i(15 - depth, i)
	return Vector2i(depth, i)


## Town wall front: 4 px brick courses, offset every other row, soft shading.
func _bricks(slot: Vector2i) -> void:
	for y: int in TILE:
		var row: int = y / 4
		var in_row: int = y % 4
		var offset: int = 4 if row % 2 == 1 else 0
		for x: int in TILE:
			var bx: int = (x + offset) % 8
			var brick: int = (x + offset) / 8 + row * 3
			var tone: float = 0.45 + 0.2 * hash01(brick, row, 5) - 0.12 * in_row
			var key: String = ramp_key("2345", tone, x, y)
			if in_row == 3 or bx == 7:
				key = "1"
			elif in_row == 0:
				key = "4" if bx > 0 else "3"
			put(slot, x, y, key)
	# Darker foot and a soft shadow line where the wall meets the floor.
	for x: int in TILE:
		put(slot, x, 15, "1")
		put(slot, x, 14, ramp_key("12", 0.5, x, 14))


## Packed earth: soft dithered patches, a few pebbles.
func _floor(slot: Vector2i, pebbles: int, salt: int) -> void:
	for y: int in TILE:
		for x: int in TILE:
			var v: float = 0.5 + 0.3 * wave(x, y, salt) + 0.12 * wave(x * 2, y * 2, salt + 50)
			put(slot, x, y, ramp_key("789", v, x, y, true))
	_rng.seed = slot.x * 31 + slot.y * 7 + 1
	for i: int in pebbles:
		var at: Vector2i = Vector2i(_rng.randi_range(1, 12), _rng.randi_range(1, 12))
		put(slot, at.x, at.y, "0")
		put(slot, at.x + 1, at.y, "9")
		put(slot, at.x, at.y + 1, "9")
		put(slot, at.x + 1, at.y + 1, "8")
		put(slot, at.x + 1, at.y + 2, "7")


## Shadow cast by the town wall above: a soft dark gradient over the floor.
func _shade_top(slot: Vector2i) -> void:
	for y: int in 7:
		var strength: float = 0.55 * (1.0 - y / 7.0)
		for x: int in TILE:
			var under: Color = pixel(slot, x, y)
			put_color(slot, x, y, under.lerp(SHADOW, strength))


## Cobblestones: irregular warm stones from a wrapping Voronoi pattern.
func _cobbles(slot: Vector2i) -> void:
	for y: int in TILE:
		for x: int in TILE:
			put(slot, x, y, cobble_key(x, y))


## Cobble pixel at (x, y) (wraps every 16 px). Also used by the blended layer.
func cobble_key(x: int, y: int) -> String:
	var edge: Callable = func(px: int, py: int) -> bool: return _cobble_edge(px, py)
	if edge.call(x, y):
		return "7"
	if edge.call(x, y - 1) or edge.call(x - 1, y):
		return "0"
	if edge.call(x, y + 1) or edge.call(x + 1, y):
		return "8"
	return ramp_key("89", 0.6 + 0.3 * wave(x, y, 40), x, y)


func _cobble_edge(x: int, y: int) -> bool:
	x = posmod(x, TILE)
	y = posmod(y, TILE)
	_rng.seed = 6303
	var best: float = INF
	var second: float = INF
	for i: int in 5:
		var c: Vector2 = Vector2(_rng.randf_range(0, TILE), _rng.randf_range(0, TILE))
		var d: Vector2 = (Vector2(x + 0.5, y + 0.5) - c).abs()
		d = Vector2(minf(d.x, TILE - d.x), minf(d.y, TILE - d.y))
		var dist: float = d.length()
		if dist < best:
			second = best
			best = dist
		elif dist < second:
			second = dist
	return second - best < 0.9


# --- Door frames -----------------------------------------------------------------


## The double door (10, 3)-(11, 3) opening in 4 frames at row 15, cols 0-7: the
## two leaves slide apart and the dark doorway shows through.
func _door_frames() -> void:
	var closed: Image = image.get_region(Rect2i(10 * TILE, 3 * TILE, 2 * TILE, TILE))
	for frame: int in 4:
		var origin: Vector2i = Vector2i(frame * 2 * TILE, 15 * TILE)
		var gap: int = [0, 4, 8, 11][frame]
		for y: int in TILE:
			for x: int in 2 * TILE:
				var source: Color = closed.get_pixel(x, y)
				var leaf: bool = x >= 4 and x < 28 and y >= 3 and y < 14
				if leaf:
					var from_x: int = x + gap if x < 16 else x - gap
					var inside: bool = (x < 16 and from_x < 16) or (x >= 16 and from_x >= 16)
					source = closed.get_pixel(from_x, y) if inside else color("K")
					if not inside and y >= 10:
						source = color("1")
				image.set_pixelv(origin + Vector2i(x, y), source)


# --- Pixel maps --------------------------------------------------------------------


func _parse(path: String) -> void:
	var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("\n")
	var current: Dictionary = {}
	for raw: String in lines:
		var line: String = raw.strip_edges()
		if line.begins_with("#"):
			continue
		if line.begins_with("="):
			current = _header(line, path)
			_sprites.append(current)
			_by_name[current.name] = current
		elif not line.is_empty() and not current.is_empty():
			(current.rows as Array).append(line)


func _header(line: String, path: String) -> Dictionary:
	var words: PackedStringArray = line.substr(1).split(" ", false)
	var sprite: Dictionary = {
		"name": words[0],
		"slot": Vector2i.ZERO,
		"size": Vector2i.ONE,
		"outline": false,
		"over": false,
		"from": "",
		"swap": {},
		"rows": [],
		"file": path.get_file(),
	}
	sprite.slot = Vector2i(int(words[1]), int(words[2]))
	for word: String in words.slice(3):
		if word.contains("x") and word.split("x")[0].is_valid_int():
			sprite.size = Vector2i(int(word.split("x")[0]), int(word.split("x")[1]))
		elif word == "outline" or word == "over":
			sprite[word] = true
		elif word.begins_with("from="):
			sprite.from = word.substr(5)
		elif word.begins_with("swap="):
			for pair: String in word.substr(5).split(","):
				sprite.swap[pair[0]] = pair[1]
	return sprite


func _draw_sprite(sprite: Dictionary) -> void:
	var rows: Array = sprite.rows
	if sprite.from != "":
		var source: Dictionary = _by_name.get(sprite.from, {})
		if source.is_empty():
			fail(sprite, "unknown from=%s" % sprite.from)
			return
		rows = source.rows
		if not sprite.outline:
			sprite.outline = source.outline
	var size: Vector2i = (sprite.size as Vector2i) * TILE
	if rows.size() != size.y:
		fail(sprite, "has %d rows, needs %d" % [rows.size(), size.y])
		return
	var keys: Array[String] = []
	for y: int in size.y:
		var row: String = rows[y]
		if row.length() != size.x:
			fail(sprite, "row %d is %d wide, needs %d" % [y, row.length(), size.x])
			return
		for x: int in size.x:
			keys.append(sprite.swap.get(row[x], row[x]))
	var slot: Vector2i = sprite.slot
	var target: Rect2i = Rect2i(slot * TILE, size)
	for y: int in size.y:
		for x: int in size.x:
			var key: String = keys[y * size.x + x]
			if key != "." or not sprite.over:
				image.set_pixelv(target.position + Vector2i(x, y), color(key))
	if sprite.outline:
		outline(image, target)


## 1 px outline around every shape inside `rect`: each empty pixel next to a
## filled one (4-way) takes a dark shade of that neighbor's color, so edges
## stay soft (a "selective" outline) instead of flat black.
func outline(target: Image, rect: Rect2i) -> void:
	var filled: Array[bool] = []
	filled.resize(rect.size.x * rect.size.y)
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			filled[y * rect.size.x + x] = (
				target.get_pixel(rect.position.x + x, rect.position.y + y).a > 0.5
			)
	var dark: Color = color("k")
	for y: int in rect.size.y:
		for x: int in rect.size.x:
			if filled[y * rect.size.x + x]:
				continue
			for d: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
				var n: Vector2i = Vector2i(x, y) + d
				if n.x < 0 or n.y < 0 or n.x >= rect.size.x or n.y >= rect.size.y:
					continue
				if filled[n.y * rect.size.x + n.x]:
					var touched: Color = target.get_pixelv(rect.position + n)
					target.set_pixelv(rect.position + Vector2i(x, y), dark.lerp(touched, 0.28))
					break


func fail(sprite: Dictionary, why: String) -> void:
	push_error("Art: %s (%s) %s" % [sprite.name, sprite.file, why])
	errors += 1
