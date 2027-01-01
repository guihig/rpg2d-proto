extends GutTest
## Seeing the hero and enemies: the light rim in the dark and short key names.


func after_each() -> void:
	HitFeedback.rim = 0.0
	InputNames.pad = false


func test_actors_get_a_light_rim_only_where_it_is_dark() -> void:
	assert_eq(HitFeedback.rim_for(Color.WHITE), 0.0, "no rim by day")
	assert_eq(HitFeedback.rim_for(Color(0.9, 0.9, 0.95)), 0.0, "none under a light tint")
	assert_eq(HitFeedback.rim_for(DayNight.NIGHT_SKY), 1.0, "a full rim at night")
	var dusk: float = HitFeedback.rim_for(Color(0.62, 0.62, 0.7))
	assert_between(dusk, 0.1, 0.99, "some in the dusk")


func test_new_actors_take_the_rim_that_is_on() -> void:
	HitFeedback.set_rim(get_tree(), 1.0, DayNight.NIGHT_SKY)
	var sprite: Sprite2D = Sprite2D.new()
	var feedback: HitFeedback = HitFeedback.new()
	feedback.sprite = sprite
	add_child_autofree(sprite)
	sprite.add_child(feedback)
	var material: ShaderMaterial = sprite.material
	assert_eq(material.get_shader_parameter(&"rim"), 1.0)
	HitFeedback.set_rim(get_tree(), 0.0, Color.WHITE)
	assert_eq(material.get_shader_parameter(&"rim"), 0.0, "and lose it in daylight")


func test_hud_slots_show_short_key_names() -> void:
	assert_eq(InputNames.short(&"quick_potion"), "Q")
	assert_eq(InputNames.short(&"dodge"), "Spa", "cut to three letters")
	InputNames.pad = true
	assert_eq(InputNames.short(&"skill_3"), "RT")


func test_a_tree_in_front_of_the_hero_turns_see_through() -> void:
	var layer: SeeThroughProps = SeeThroughProps.new()
	layer.tile_set = load("res://assets/tilesets/world_tiles.tres")
	add_child_autofree(layer)
	var source: TileSetAtlasSource = layer.tile_set.get_source(SeeThroughProps.SCENERY_SOURCE)
	var tree: Vector2i = Vector2i(-1, -1)
	for i: int in source.get_tiles_count():
		var slot: Vector2i = source.get_tile_id(i)
		var tall: Vector2i = source.get_tile_size_in_atlas(slot)
		if tall.y >= 4 and tall.x >= 3:
			tree = slot
			break
	assert_ne(tree, Vector2i(-1, -1), "the sheet has tall pictures")
	var foot: Vector2i = Vector2i(10, 10)
	layer.set_cell(foot, SeeThroughProps.SCENERY_SOURCE, tree)
	var behind: Vector2 = layer.map_to_local(foot + Vector2i(0, -2))
	assert_true(layer.covering(behind).has(foot), "behind the crown: faded")
	var before: Vector2 = layer.map_to_local(foot + Vector2i(0, 2))
	assert_false(layer.covering(before).has(foot), "in front of it: solid")
	var aside: Vector2 = layer.map_to_local(foot + Vector2i(6, -2))
	assert_false(layer.covering(aside).has(foot), "beside it: solid")
