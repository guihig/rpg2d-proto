extends Node
## Run/character state that outlives scenes. Single source of randomness so runs,
## loot and tests are reproducible: always use GameState.rng, never randi()/randf().

const CLASSES: Dictionary[StringName, String] = {
	&"warrior": "res://data/classes/warrior.tres",
	&"ranger": "res://data/classes/ranger.tres",
	&"mage": "res://data/classes/mage.tres",
	&"rogue": "res://data/classes/rogue.tres",
	&"summoner": "res://data/classes/summoner.tres",
	&"druid": "res://data/classes/druid.tres",
}
const DEFAULT_CLASS: StringName = &"warrior"
const HUB_SCENE: String = "res://src/world/hub/hub.tscn"
const SIDE_SCENE: String = "res://src/sideview/levels/side_caverns.tscn"
const SIDE_DEN_SCENE: String = "res://src/sideview/levels/side_den.tscn"
## Set when the side-view player reaches the Den (Continue starts there).
const SIDE_DEN_FLAG: StringName = &"side_den_reached"
const TITLE_SCENE: String = "res://src/ui/title/title_screen.tscn"

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var seed_value: int = 0
var hardcore: bool = false
## The current character. Use ensure_character() when a scene needs one.
var character: Character
## Marker under the next level's Spawns node where the player appears.
var spawn_point: StringName = &"Default"
## Side-view prototype mode: own save slot, own levels (see src/sideview/).
var side_view: bool = false
## Last side-view checkpoint touched (Vector2.INF = level start). Not saved.
var side_checkpoint: Vector2 = Vector2.INF
## The level (scene path) side_checkpoint belongs to.
var side_checkpoint_level: String = ""

## Shortcut kept for systems that only care about the bag.
var inventory: Inventory:
	get:
		return ensure_character().inventory


func _ready() -> void:
	reseed()


## Reseed the RNG. Pass a seed for reproducible runs; 0 picks a random one.
func reseed(new_seed: int = 0) -> void:
	seed_value = (
		new_seed if new_seed != 0 else int(Time.get_unix_time_from_system() * 1000.0) ^ randi()
	)
	rng.seed = seed_value


func get_class_data(class_id: StringName) -> ClassData:
	if not CLASSES.has(class_id):
		return null
	return load(CLASSES[class_id]) as ClassData


func all_classes() -> Array[ClassData]:
	var result: Array[ClassData] = []
	for class_id: StringName in CLASSES:
		result.append(get_class_data(class_id))
	return result


func new_character(class_id: StringName) -> Character:
	character = Character.create(get_class_data(class_id))
	return character


## Returns the current character, creating a default one if there is none
## (e.g. when a level scene is run directly from the editor or a test).
func ensure_character() -> Character:
	if character == null:
		new_character(DEFAULT_CLASS)
	return character


## Where a new or loaded game starts for the current mode.
func start_scene() -> String:
	if not side_view:
		return HUB_SCENE
	if character != null and character.has_flag(SIDE_DEN_FLAG):
		return SIDE_DEN_SCENE
	return SIDE_SCENE


## Switches between the top-down game and the side-view prototype, each with
## its own save file.
func set_side_view(enabled: bool) -> void:
	side_view = enabled
	side_checkpoint = Vector2.INF
	SaveManager.slot = "side_1" if enabled else "slot_1"
