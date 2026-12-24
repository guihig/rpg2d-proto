extends GutTest
## Art v2: frame animation, dual-grid terrain masks, and the generated sheets.

const Terrain = preload("res://tools/content/terrain_painter.gd")
const ATLAS: String = "res://assets/tilesets/world_atlas.png"
const HEROES: String = "res://assets/sprites/characters.png"
const CLASSES: Array[StringName] = [&"warrior", &"ranger", &"mage", &"rogue", &"summoner", &"druid"]


func _sprite_with_frames(frames: int) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load(ATLAS)
	sprite.hframes = frames
	add_child_autofree(sprite)
	return sprite


func test_frame_animator_cycles_with_game_time() -> void:
	var sprite: Sprite2D = _sprite_with_frames(8)
	var frames: FrameAnimator = FrameAnimator.new()
	frames.sprite = sprite
	frames.first = 2
	frames.count = 3
	frames.fps = 10.0
	add_child_autofree(frames)
	assert_eq(sprite.frame, 2)
	frames._process(0.1)
	assert_eq(sprite.frame, 3)
	frames._process(0.2)
	assert_eq(sprite.frame, 2, "wraps after `count` frames")


func test_frame_animator_play_switches_range_once() -> void:
	var sprite: Sprite2D = _sprite_with_frames(24)
	var frames: FrameAnimator = FrameAnimator.new()
	frames.sprite = sprite
	frames.row_offset = 6
	add_child_autofree(frames)
	frames.play_walk()
	frames._process(0.15)
	var mid_walk: int = sprite.frame
	frames.play_walk()
	assert_eq(sprite.frame, mid_walk, "replaying the same range doesn't restart it")
	frames.play_idle()
	assert_eq(sprite.frame, 6 + HeroMotion.IDLE_FIRST)


func test_hero_sheet_has_a_row_per_class() -> void:
	var sheet: Texture2D = load(HEROES)
	assert_eq(sheet.get_width(), FrameAnimator.HERO_FRAMES * FrameAnimator.HERO_SIZE.x)
	for id: StringName in CLASSES:
		var data: ClassData = load("res://data/classes/%s.tres" % id)
		assert_gte(data.sheet_row, 0, "%s has a sheet row" % id)
		assert_lt((data.sheet_row + 1) * FrameAnimator.HERO_SIZE.y, sheet.get_height() + 1)
		assert_eq(data.sprite.get_size(), Vector2(FrameAnimator.HERO_SIZE))


func test_walk_frames_differ_from_idle() -> void:
	var image: Image = (load(HEROES) as Texture2D).get_image()
	var size: Vector2i = FrameAnimator.HERO_SIZE
	var idle: Image = image.get_region(Rect2i(Vector2i.ZERO, size))
	for frame: int in [HeroMotion.WALK_FIRST, HeroMotion.WALK_FIRST + 4]:
		var walk: Image = image.get_region(Rect2i(Vector2i(frame * size.x, 0), size))
		assert_ne(walk.get_data(), idle.get_data(), "walk frame %d moves" % frame)


func test_terrain_mask_reads_the_four_corners() -> void:
	var cells: Dictionary = {Vector2i(0, 0): true, Vector2i(1, 1): true}
	assert_eq(Terrain.mask_at(cells, Vector2i(1, 1)), 1 | 8)
	assert_eq(Terrain.mask_at(cells, Vector2i(0, 0)), 8)
	assert_eq(Terrain.mask_at(cells, Vector2i(2, 2)), 1)
	assert_eq(Terrain.mask_at(cells, Vector2i(5, 5)), 0)


func test_terrain_tiles_meet_without_seams() -> void:
	# Along every edge shared by two transition tiles whose masks agree on that
	# edge's corners, the edge pixels match, so the blend never shows a seam.
	var image: Image = (load(ATLAS) as Texture2D).get_image()
	var row: int = Terrain.ROCK_ROW
	for a: int in 16:
		for b: int in 16:
			# a's right edge touches b's left edge when a's TR/BR = b's TL/BL.
			var a_right: int = ((a >> 1) & 1) | (((a >> 3) & 1) << 1)
			var b_left: int = (b & 1) | (((b >> 2) & 1) << 1)
			if a_right != b_left or a_right == 0 or a_right == 3:
				continue
			for y: int in 16:
				var left: Color = image.get_pixel(a * 16 + 15, row * 16 + y)
				var right: Color = image.get_pixel(b * 16, row * 16 + y)
				if left.a > 0.9 and right.a > 0.9:
					continue
				assert_eq(left.a > 0.9, right.a > 0.9, "mask %d -> %d row %d" % [a, b, y])


func test_light_texture_is_banded_and_cached() -> void:
	var texture: Texture2D = CaveLighting.light_texture(32)
	assert_eq(texture.get_width(), 64)
	assert_same(CaveLighting.light_texture(32), texture, "one texture per radius")
	var gradient: Gradient = (texture as GradientTexture2D).gradient
	assert_eq(gradient.interpolation_mode, Gradient.GRADIENT_INTERPOLATE_CONSTANT)


func test_unshaded_reaches_children_unless_asked_not_to() -> void:
	var parent: Node2D = Node2D.new()
	var child: Sprite2D = Sprite2D.new()
	parent.add_child(child)
	add_child_autofree(parent)
	CaveLighting.unshaded(parent)
	var material: CanvasItemMaterial = parent.material
	assert_eq(material.light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED)
	assert_true(child.use_parent_material)
	var boss_like: Node2D = Node2D.new()
	var body: Sprite2D = Sprite2D.new()
	boss_like.add_child(body)
	add_child_autofree(boss_like)
	CaveLighting.unshaded(boss_like, false)
	assert_false(body.use_parent_material, "the body stays lit by the scene")


func test_rock_tiles_block_light_and_cliff_rock_only_its_top_half() -> void:
	var tile_set: TileSet = load("res://assets/tilesets/world_tiles.tres")
	var source: TileSetAtlasSource = tile_set.get_source(0)
	assert_eq(tile_set.get_occlusion_layers_count(), 1)
	var rock: TileData = source.get_tile_data(Vector2i(0, 0), 0)
	assert_eq(rock.get_occluder_polygons_count(0), 1)
	var cliff: OccluderPolygon2D = source.get_tile_data(Vector2i(0, 1), 0).get_occluder_polygon(
		0, 0
	)
	for point: Vector2 in cliff.polygon:
		assert_lte(point.y, 0.0, "cliff rock leaves its lower half (the cliff face) lit")
	var floor_tile: TileData = source.get_tile_data(Vector2i(0, 4), 0)
	assert_eq(floor_tile.get_occluder_polygons_count(0), 0)


func test_cave_lights_cast_shadows() -> void:
	var light: PointLight2D = CaveLighting.make_light(16, Color.WHITE, 1.0)
	assert_true(light.shadow_enabled)
	light.free()
	var torch: FlickerLight = FlickerLight.new()
	add_child_autofree(torch)
	assert_true(torch.shadow_enabled)
