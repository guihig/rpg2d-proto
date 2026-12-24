class_name DungeonProp
extends Node2D
## A piece of scenery bigger than a tile (a house, a tent, a giant mushroom) from
## the atlas, standing on this node's position: it sorts with characters, blocks
## the way with a low box at its foot and may glow. Placed by
## tools/content/open_dungeon_builder.gd.

const SHEET: Texture2D = preload("res://assets/tilesets/world_atlas.png")

@export var region: Rect2 = Rect2(0, 0, 16, 16)
## Frames side by side (they loop).
@export var frames: int = 1
## Size of the box that blocks the way (0 = walk through).
@export var solid: Vector2 = Vector2.ZERO
## Lies flat on the ground: always drawn under characters.
@export var flat: bool = false
@export var glow_radius: int = 0
@export var glow_tint: Color = Color(1.0, 0.75, 0.45)
@export var glow_strength: float = 0.8
## Where the light sits above the foot.
@export var glow_height: float = 12.0

var _sprite: Sprite2D
var _time: float = 0.0


func _ready() -> void:
	_sprite = Sprite2D.new()
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2(region.position, region.size * Vector2(frames, 1))
	_sprite.texture = atlas
	_sprite.hframes = frames
	_sprite.offset = Vector2(0, 0 if flat else -region.size.y / 2.0 + 2.0)
	if flat:
		z_index = -1
	add_child(_sprite)
	if solid != Vector2.ZERO:
		_add_body()
	if glow_radius > 0:
		var light: FlickerLight = FlickerLight.new()
		light.radius = glow_radius
		light.tint = glow_tint
		light.strength = glow_strength
		light.flicker = 0.08
		light.position = Vector2(0, -glow_height)
		add_child(light)
	set_process(frames > 1)
	_time = randf() * 10.0


func _process(delta: float) -> void:
	_time += delta
	_sprite.frame = int(_time * 5.0) % frames


func _add_body() -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape: CollisionShape2D = CollisionShape2D.new()
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = solid
	shape.shape = box
	shape.position = Vector2(0, -solid.y / 2.0 + 1.0)
	body.add_child(shape)
	add_child(body)
