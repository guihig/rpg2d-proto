class_name SideHazard
extends Area2D
## Spikes: touching them hurts (a share of max HP, ignores i-frames from
## attacks but not a dash) and puts the player back on the last safe ground.

const GROUP: StringName = &"side_hazards"
const BASE_DAMAGE: int = 2
const MAX_HP_SHARE: float = 0.12


func _ready() -> void:
	add_to_group(GROUP)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var player: SidePlayer = body as SidePlayer
	if player == null or player.health.is_dead():
		return
	var amount: int = BASE_DAMAGE + int(player.health.max_health * MAX_HP_SHARE)
	player.health.take_damage(amount, DamageInfo.create(amount, &"enemy"))
	if not player.health.is_dead():
		player.call_deferred(&"return_to_safe_ground")
