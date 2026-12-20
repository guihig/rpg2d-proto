class_name EchoData
extends EquipmentData
## An Echo: a bound spirit any class can equip in the Echo slot. Gives its
## `modifiers` as a passive, and an active power (the `echo` action) that costs
## mana and has a cooldown. The burst is a player-team BulletPattern that
## scales with the wearer's class attack stat.

@export var power_name: String = ""
@export_multiline var power_description: String = ""
@export var mana_cost: int = 8
@export var cooldown: float = 6.0
@export var burst_pattern: BulletPattern
## Invulnerability while the power goes off (seconds).
@export var guard_time: float = 0.4


func get_type_label() -> String:
	return "Echo"
