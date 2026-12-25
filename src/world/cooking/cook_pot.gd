class_name CookPot
extends Node2D
## A pot by a fire: opens the campfire recipes (Cooking). Every RestSpot puts one beside
## its fire, so anything that brings a fire brings a kitchen.

const RECIPES: String = "res://data/crafting/campfire.tres"
const TEXTURE: Texture2D = preload("res://assets/tilesets/world_atlas.png")
const REGION: Rect2 = Rect2(0, 2400, 16, 16)

var _screen: CraftScreen


func _ready() -> void:
	add_to_group(&"cook_pots")
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = TEXTURE
	atlas.region = REGION
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = atlas
	sprite.offset = Vector2(0, -6)
	add_child(sprite)
	var spot: Interactable = Interactable.new()
	spot.title = "Cooking Pot"
	spot.prompt = "Cook"
	spot.radius = 24.0
	spot.prompt_offset = Vector2(0, -18)
	spot.interacted.connect(func(_player: Node2D) -> void: open())
	add_child(spot)


## The screen is made the first time someone cooks here.
func open() -> bool:
	if _screen == null:
		_screen = CraftScreen.new()
		_screen.name = "CookScreen"
		add_child(_screen)
	return _screen.open_book(load(RECIPES))
