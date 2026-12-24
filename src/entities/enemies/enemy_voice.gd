class_name EnemyVoice
extends Node2D
## What an enemy sounds like: the blows it takes, the growl before it strikes, the
## hum of its casts (cut short when they break) and its end. EnemyData.voice says
## which family it belongs to. Every Enemy makes one.

## Voice -> what hitting it sounds like (hit_<material>).
const MATERIALS: Dictionary[StringName, StringName] = {
	&"beast": &"flesh",
	&"critter": &"flesh",
	&"bat": &"flesh",
	&"folk": &"flesh",
	&"plant": &"wood",
	&"spirit": &"spirit",
	&"stone": &"stone",
	&"fire": &"spirit",
}
## Bosses are the same creatures, bigger: lower and louder.
const BOSS_PITCH: float = 0.72
const BOSS_LOUDER: float = 4.0

var enemy: Enemy
var _cast: AudioStreamPlayer2D
var _pitch: float = 1.0
var _louder: float = 0.0


func _ready() -> void:
	if enemy is Boss:
		_pitch = BOSS_PITCH
		_louder = BOSS_LOUDER
	_cast = Audio.make_placed()
	add_child(_cast)
	enemy.hurtbox.hurt.connect(_on_hurt)
	enemy.health.died.connect(_on_died)
	enemy.acted.connect(_on_acted)
	enemy.caster.started.connect(_on_cast_started)
	enemy.caster.ended.connect(_on_cast_ended)


## Quick casts hum higher.
static func cast_pitch(spell: SpellData) -> float:
	return clampf(1.5 / spell.cast_time, 0.85, 1.3)


func _on_hurt(info: DamageInfo) -> void:
	Audio.play_at(StringName("hit_%s" % MATERIALS[enemy.data.voice]), global_position)
	if info.is_crit:
		Audio.play_at(&"hit_crit", global_position)


func _on_acted(action: StringName, _seconds: float) -> void:
	if action == &"windup" or action == &"rear":
		Audio.play_at(StringName("alert_%s" % enemy.data.voice), global_position, _louder, _pitch)


func _on_died() -> void:
	_cast.stop()
	if not enemy is Boss:  # those get a bigger one (SoundCues)
		Audio.play_at(StringName("die_%s" % enemy.data.voice), global_position)


func _on_cast_started(spell: SpellData) -> void:
	var id: StringName = &"cast_magic" if spell.interruptible else &"cast_heavy"
	Audio.start(_cast, Audio.BANK.find(id), 0.0, cast_pitch(spell))


func _on_cast_ended(spell: SpellData, completed: bool) -> void:
	_cast.stop()
	if completed:
		var mends: bool = spell.kind == SpellData.Kind.MEND
		Audio.play_at(&"mend" if mends else &"cast_done", global_position)
