class_name SideCheckpoint
extends Area2D
## A glowing shrine: touching it heals fully, refills mana, saves, and makes it
## the respawn point after a death (GameState.side_checkpoint).

const LIT: Color = Color(1.0, 1.0, 1.0)
const UNLIT: Color = Color(0.45, 0.45, 0.55)

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(&"side_checkpoints")
	body_entered.connect(_on_body_entered)
	sprite.modulate = LIT if is_active() else UNLIT


func is_active() -> bool:
	return (
		GameState.side_checkpoint_level == _level_path()
		and GameState.side_checkpoint.distance_to(global_position) < 1.0
	)


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null or player.health.is_dead():
		return
	player.health.heal(player.health.max_health)
	player.mana = player.max_mana()
	if is_active():
		return
	for other: Node in get_tree().get_nodes_in_group(&"side_checkpoints"):
		(other as SideCheckpoint).sprite.modulate = UNLIT
	GameState.side_checkpoint = global_position
	GameState.side_checkpoint_level = _level_path()
	sprite.modulate = LIT
	Fx.float_text(get_parent(), global_position + Vector2(0, -24), "Checkpoint", Color("8ff7d8"))
	SaveManager.save_game()


func _level_path() -> String:
	var scene: Node = owner if owner != null else get_tree().current_scene
	return scene.scene_file_path if scene != null else ""
