extends PlayerState
## A DASH skill (ClassSkills): rush SkillData.distance px along facing
## (backwards if negative) in DURATION, hitting everything on the way with the
## spin hitbox at SkillData.power (none if power is 0). Walls stop the rush.
## data: {"skill": SkillData, "slot": int}

const DURATION: float = 0.22

var _time: float = 0.0
var _skill: SkillData
var _slot: int = 0
var _velocity: Vector2 = Vector2.ZERO
var _hitting: bool = false
var _power_before: float = 1.0


func enter(_previous: StringName, data: Dictionary) -> void:
	var skill: SkillData = data.get("skill") as SkillData
	_skill = skill
	_slot = data.get("slot", 0)
	_time = 0.0
	_velocity = player.facing * (skill.distance / DURATION)
	_hitting = skill.power > 0.0
	if _hitting:
		_power_before = player.spin_hitbox.power
		player.spin_hitbox.power = skill.power
		player.spin_hitbox.activate()
		player.abilities.hold(EquipmentData.Slot.WEAPON)
		player.weapon_sprite.visible = player.weapon_sprite.texture != null
		player.weapon_pivot.rotation = player.facing.angle()
	player.movement.set_velocity(_velocity)
	player.sprite.modulate = skill.color
	if player.animator != null:
		player.animator.play_attack(DURATION)


func exit() -> void:
	if _hitting:
		player.spin_hitbox.deactivate()
		player.spin_hitbox.power = _power_before
	player.weapon_sprite.visible = false
	player.movement.set_velocity(_velocity * 0.2)
	if not player.hurtbox.invulnerable:
		player.sprite.modulate = Color.WHITE


func physics_update(delta: float) -> void:
	_time += delta
	player.movement.set_velocity(_velocity)
	player.movement.move(player)
	if _time >= DURATION:
		player.skills.fire_extra(_slot, _skill)
		player.skills.guard_step(_skill.color)
		transition_to(&"Move" if player.get_input_vector() != Vector2.ZERO else &"Idle")
