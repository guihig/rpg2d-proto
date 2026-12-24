extends GutTest
## Character sprites: HeroPieces put together by HeroSheet in HeroMotion poses,
## and FrameAnimator picking the view that fits the direction.

const VIEWS: Array[int] = [HeroPieces.FRONT, HeroPieces.BACK, HeroPieces.SIDE]


func _bald() -> Appearance:
	return Appearance.create(1, Appearance.HAIR_STYLES.find("Bald"), 0, 0, 0)


func _looks(ids: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	out.assign(ids)
	return out


## Columns of the eye pixels in the standing frame of `view`.
func _eye_columns(view: int) -> Array[int]:
	var hero: HeroSheet = HeroSheet.create(_bald(), _looks([]))
	var image: Image = hero.frame(view, HeroMotion.poses(view)[0])
	var out: Array[int] = []
	for x: int in HeroSheet.W:
		if image.get_pixel(x, HeroSheet.EYE_ROW).is_equal_approx(PuppetRenderer.palette_color("k")):
			out.append(x)
	return out


func test_sheet_is_cached_and_follows_the_gear() -> void:
	var body: Appearance = Appearance.new()
	var helm: ImageTexture = HeroSheet.texture_for(body, _looks([&"squire_helm"]))
	assert_eq(helm.get_size(), Vector2(HeroSheet.W * HeroSheet.FRAMES, HeroSheet.H))
	assert_same(HeroSheet.texture_for(body, _looks([&"squire_helm"])), helm)
	var bare: ImageTexture = HeroSheet.texture_for(body, _looks([]))
	assert_ne(bare.get_image().get_data(), helm.get_image().get_data())


func test_the_face_shows_which_way_they_look() -> void:
	assert_eq(_eye_columns(HeroPieces.FRONT).size(), 2, "both eyes walking toward the camera")
	assert_eq(_eye_columns(HeroPieces.BACK).size(), 0, "no face walking away")
	var side: Array[int] = _eye_columns(HeroPieces.SIDE)
	assert_eq(side.size(), 1, "a profile has one eye")
	assert_gt(side[0], HeroSheet.W / 2, "on the side they walk to (sheets face right)")


func test_strike_reaches_where_they_look() -> void:
	var hero: HeroSheet = HeroSheet.create(_bald(), _looks([]))
	var side: Array[HeroMotion.Pose] = HeroMotion.poses(HeroPieces.SIDE)
	var idle: Rect2i = hero.frame(HeroPieces.SIDE, side[0]).get_used_rect()
	var strike: Rect2i = (
		hero.frame(HeroPieces.SIDE, side[HeroMotion.ATTACK_FIRST + 1]).get_used_rect()
	)
	assert_gt(strike.end.x, idle.end.x + 1, "the hand reaches out in front")
	var back: HeroMotion.Pose = HeroMotion.poses(HeroPieces.BACK)[HeroMotion.ATTACK_FIRST + 1]
	assert_lt(back.hand_right.y, -2, "striking away from the camera raises the hand")


func test_every_item_look_is_drawn_from_all_sides() -> void:
	for id: StringName in GearLooks.item_looks():
		var look: Dictionary = GearLooks.find(id)
		if look.has("boots") or look.has("legs"):
			continue  # drawn as strokes
		var views: Dictionary = {}
		for slot: String in HeroPieces.GEAR_SLOTS:
			for view: int in VIEWS:
				if HeroPieces.has("%s.%s" % [slot, id], view):
					views[view] = true
		assert_eq(views.size(), VIEWS.size(), "%s has front, back and side pieces" % id)
	for style: String in Appearance.HAIR_STYLES:
		for view: int in VIEWS:
			if style != "Bald":
				assert_true(HeroPieces.has("hair." + style, view), "%s hair" % style)


func test_frames_leave_room_for_the_outline() -> void:
	var outfits: Array[Array] = [[]]
	for id: StringName in GearLooks.item_looks():
		outfits.append([id])
	outfits.append([&"merchant_cap", &"merchant_apron"])
	outfits.append([&"elder_shawl", &"elder_dress"])
	for i: int in outfits.size():
		var body: Appearance = Appearance.create(0, i % Appearance.HAIR_STYLES.size(), 0, 0, 0)
		var hero: HeroSheet = HeroSheet.create(body, _looks(outfits[i]))
		var inner: Rect2i = Rect2i(1, 1, HeroSheet.W - 2, HeroSheet.H - 2)
		for view: int in VIEWS:
			var poses: Array[HeroMotion.Pose] = HeroMotion.poses(view)
			assert_eq(poses.size(), HeroMotion.FRAMES)
			for n: int in poses.size():
				var used: Rect2i = hero.frame(view, poses[n]).get_used_rect()
				if not inner.encloses(used):
					fail_test(
						"%s view %d frame %d touches the edge: %s" % [outfits[i], view, n, used]
					)


func test_feet_never_leave_the_ground_together() -> void:
	for view: int in VIEWS:
		var poses: Array[HeroMotion.Pose] = HeroMotion.poses(view)
		for i: int in HeroMotion.WALK_COUNT:
			var pose: HeroMotion.Pose = poses[HeroMotion.WALK_FIRST + i]
			assert_eq(maxi(pose.foot_left.y, pose.foot_right.y), 0, "one foot carries them")


func test_animator_turns_to_the_direction() -> void:
	var sprite: Sprite2D = Sprite2D.new()
	FrameAnimator.use_sheet(sprite, HeroSheet.texture_for(_bald(), _looks([])), 1)
	add_child_autofree(sprite)
	var animator: FrameAnimator = FrameAnimator.new()
	animator.sprite = sprite
	add_child_autofree(animator)
	animator.play_idle()
	animator.face(Vector2.DOWN)
	assert_eq(sprite.frame / HeroMotion.FRAMES, HeroPieces.FRONT)
	animator.face(Vector2(1, 1).normalized())
	assert_eq(animator.view, HeroPieces.FRONT, "a diagonal keeps the current view")
	animator.face(Vector2.LEFT)
	assert_eq(sprite.frame / HeroMotion.FRAMES, HeroPieces.SIDE)
	assert_true(sprite.flip_h, "left is the mirrored side view")
	animator.face(Vector2(1, -1).normalized())
	assert_eq(animator.view, HeroPieces.SIDE)
	assert_false(sprite.flip_h)
	animator.face(Vector2.UP)
	assert_eq(sprite.frame / HeroMotion.FRAMES, HeroPieces.BACK)
	assert_false(sprite.flip_h, "front and back are never mirrored")


func test_spiky_hair_lies_flat_under_a_hat() -> void:
	var spiky: int = Appearance.HAIR_STYLES.find("Spiky")
	var short: int = Appearance.HAIR_STYLES.find("Short")
	var hats: Array[StringName] = [&"scholars_cap"]
	var under: Image = HeroSheet.create(Appearance.create(0, spiky, 1, 0, 0), hats).sheet()
	var plain: Image = HeroSheet.create(Appearance.create(0, short, 1, 0, 0), hats).sheet()
	assert_eq(under.get_data(), plain.get_data())


func test_copied_pieces_swap_colors_and_keep_their_shape() -> void:
	for view: int in 3:
		var source: Image = HeroPieces.image_of("torso.squire_mail", view)
		var copy: Image = HeroPieces.image_of("torso.sunforged_plate", view)
		assert_eq(copy.get_used_rect(), source.get_used_rect())
		assert_ne(copy.get_data(), source.get_data())
