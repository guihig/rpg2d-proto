class_name Waystone
extends Node2D
## An open-world waystone. Walking up to one discovers it (saved as the flag
## "waystone_<id>"): it lights up, the game saves, and from then on you can
## come back to it when you die (the nearest discovered one; see Overworld).
## Its spawn marker is Spawns/Waystone<Id> in the overworld scene.

const TEXTURE: Texture2D = preload("res://assets/tilesets/world_atlas.png")
## The 4-frame pulsing waystone strip (atlas row 15, cols 8–11).
const REGION: Rect2 = Rect2(128, 240, 64, 16)
const TOUCH_RADIUS: float = 28.0
const GLOW_COLOR: Color = Color(0.45, 1.0, 0.9)
const FPS: float = 5.0

@export var id: StringName
@export var title: String = "Waystone"
## Found from the start (Haven's).
@export var known_from_start: bool = false

var _sprite: Sprite2D
var _glow: PointLight2D
var _time: float = 0.0


static func flag_for(waystone_id: StringName) -> StringName:
	return StringName("waystone_%s" % waystone_id)


static func marker_for(waystone_id: StringName) -> StringName:
	return StringName("Waystone%s" % String(waystone_id).to_pascal_case())


## Spawn marker of the discovered waystone nearest to `at` (`fallback` if none).
static func nearest_marker(tree: SceneTree, at: Vector2, fallback: StringName) -> StringName:
	var best: Waystone = null
	for node: Node in tree.get_nodes_in_group(&"waystones"):
		var stone: Waystone = node as Waystone
		if stone == null or not stone.is_discovered():
			continue
		if (
			best == null
			or at.distance_to(stone.global_position) < at.distance_to(best.global_position)
		):
			best = stone
	return fallback if best == null else marker_for(best.id)


func _ready() -> void:
	add_to_group(&"waystones")
	_sprite = Sprite2D.new()
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = TEXTURE
	atlas.region = REGION
	_sprite.texture = atlas
	_sprite.hframes = 4
	_sprite.offset = Vector2(0, -4)
	add_child(_sprite)
	_glow = CaveLighting.make_light(40, GLOW_COLOR, 0.8)
	_glow.position = Vector2(0, -8)
	add_child(_glow)
	_show_state()


func is_discovered() -> bool:
	return known_from_start or GameState.ensure_character().has_flag(flag_for(id))


func discover() -> void:
	if is_discovered():
		return
	GameState.ensure_character().set_flag(flag_for(id))
	Fx.float_text(get_parent(), global_position + Vector2(0, -26), "%s found" % title, GLOW_COLOR)
	Audio.play(&"waystone")
	_show_state()
	SaveManager.save_game()


func _process(delta: float) -> void:
	var lit: bool = is_discovered()
	if lit:
		_time += delta
		_sprite.frame = int(_time * FPS) % 4
	var player: Node2D = get_tree().get_first_node_in_group(Player.GROUP) as Node2D
	if (
		not lit
		and player != null
		and player.global_position.distance_to(global_position) < TOUCH_RADIUS
	):
		discover()


func _show_state() -> void:
	var lit: bool = is_discovered()
	_glow.enabled = lit
	_sprite.modulate = Color.WHITE if lit else Color(0.55, 0.55, 0.65)
	_sprite.frame = 0
