class_name BossLair
extends EncounterRoom
## The arena of one boss in an OpenDungeon. The boss waits, unhurt, until the
## player steps in; then the ways out close and the fight starts. Only the
## boss has to die: its helpers don't keep the room shut.

## The fight started (the bars are down).
signal engaged(boss: Boss)

var boss: Boss


func _ready() -> void:
	for node: Node in $Enemies.get_children():
		if node is Boss:
			boss = node
			boss.held = true
			boss.arena = room_rect
	super._ready()


## The boss was killed earlier in this run: the lair is empty and open.
func set_done() -> void:
	if boss != null:
		boss.queue_free()
		boss.get_parent().remove_child(boss)
		boss = null
	is_cleared = true


func living_enemies() -> int:
	return 1 if is_instance_valid(boss) and not boss.health.is_dead() else 0


func _set_locked(value: bool) -> void:
	super._set_locked(value)
	if value and is_instance_valid(boss):
		engaged.emit(boss)
		boss.held = false
		boss.wake()
