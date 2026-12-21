class_name CaveLighting
extends CanvasModulate
## Darkens a level (the HUD is on its own CanvasLayer, so it stays bright) and
## gives the player a small lantern. Placed in dungeon maps by
## tools/build_dungeons.gd, next to the torches' FlickerLights. Things that must always
## read in the dark (bullets, damage numbers, prompts, loot, boss telegraphs)
## call `CaveLighting.unshaded(self)`.

const GROUP: StringName = &"cave_lighting"
## Darkness away from any light.
const DARK: Color = Color(0.45, 0.41, 0.56)
const LANTERN_RADIUS: float = 96.0
const LANTERN_COLOR: Color = Color(1.0, 0.9, 0.75)
const LANTERN_ENERGY: float = 0.7
## Ring steps in the light falloff: banded like pixel art, not a smooth blur.
const BANDS: int = 5

static var _textures: Dictionary[int, Texture2D] = {}
static var _unshaded: CanvasItemMaterial

## Darkness away from any light (set per level by tools/build_dungeons.gd; the
## boss arena is much darker).
@export var dark: Color = DARK


## A round, banded light texture `radius` px across its half.
static func light_texture(radius: int) -> Texture2D:
	if _textures.has(radius):
		return _textures[radius]
	var gradient: Gradient = Gradient.new()
	gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	gradient.offsets = PackedFloat32Array()
	gradient.colors = PackedColorArray()
	for i: int in BANDS:
		var t: float = float(i) / BANDS
		gradient.add_point(t, Color(1, 1, 1, pow(1.0 - t, 1.6)))
	gradient.add_point(1.0, Color(1, 1, 1, 0))
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = radius * 2
	texture.height = radius * 2
	_textures[radius] = texture
	return texture


## Makes `item` ignore lights and darkness (always drawn at full color), and
## with `children` its CanvasItem children too (they inherit the material).
static func unshaded(item: CanvasItem, children: bool = true) -> void:
	if _unshaded == null:
		_unshaded = CanvasItemMaterial.new()
		_unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	item.material = _unshaded
	if not children:
		return
	for child: Node in item.get_children():
		if child is CanvasItem and (child as CanvasItem).material == null:
			(child as CanvasItem).use_parent_material = true


## A point light of `radius` px that casts shadows from the rock's occluders.
static func make_light(radius: int, tint: Color, energy: float) -> PointLight2D:
	var light: PointLight2D = PointLight2D.new()
	light.texture = light_texture(radius)
	light.color = tint
	light.energy = energy
	cast_shadows(light)
	return light


## Rock occluders (tile occlusion layer, see tools/build_test_room.gd) stop
## this light: hard-edged shadows, to match the banded light.
static func cast_shadows(light: Light2D) -> void:
	light.shadow_enabled = true
	light.shadow_filter = Light2D.SHADOW_FILTER_NONE
	light.shadow_color = Color(0, 0, 0, 1)


func _ready() -> void:
	add_to_group(GROUP)
	color = dark
	_add_lantern.call_deferred()


func _add_lantern() -> void:
	var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null or player.has_node(^"Lantern"):
		return
	var lantern: PointLight2D = make_light(int(LANTERN_RADIUS), LANTERN_COLOR, LANTERN_ENERGY)
	lantern.name = "Lantern"
	player.add_child(lantern)
