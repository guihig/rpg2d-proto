extends PlayerState
## Fishing at a Ripple: the cast, the wait, the bite (press `interact` in time) and,
## with a big one, the fight (hold to pull, let go when the line strains). Walking
## off, fighting or being hit ends it. So does pulling up before a fish bites.
## data: {"ripple": Ripple}

enum Phase { CAST, WAIT, BITE, FIGHT, LAND }

const CAST_TIME: float = 0.4
## How long the float stays under.
const BITE_WINDOW: float = 0.7
const LAND_TIME: float = 0.45
## Before a bite the float may tremble. That is not a bite yet.
const NIBBLE_CHANCE: float = 0.45
const NIBBLE_TIME: float = 0.18
## From the hero's middle to the rod's tip.
const TIP: float = 17.0
const TIP_UP: Vector2 = Vector2(0, -9)
const HEAD: Vector2 = Vector2(0, -22)
const ARC: float = 26.0
const BIG_COLOR: Color = Color("ffd860")
const MISS_COLOR: Color = Color(0.8, 0.8, 0.8)
const REEL_EVERY: float = 0.14

var phase: Phase = Phase.CAST
var _ripple: Ripple
var _water: FishingData
var _line: FishingLine
var _left: float = 0.0
var _nibble_at: float = -1.0
var _age: float = 0.0
var _bite: FishingData.Bite
var _fight: FishFight
var _reel_left: float = 0.0
var _fish: Sprite2D


func enter(_previous: StringName, data: Dictionary) -> void:
	_ripple = data.get("ripple")
	_water = _ripple.data
	_age = 0.0
	_bite = null
	_fight = null
	player.movement.set_velocity(Vector2.ZERO)
	player.update_facing(_ripple.global_position - player.global_position)
	var rod: ToolData = player.character.belt.tool(_water.tool)
	player.weapon_sprite.texture = rod.icon
	player.weapon_sprite.rotation = ClassAbilities.WEAPON_TURN
	player.weapon_sprite.visible = true
	player.weapon_pivot.rotation = player.facing.angle()
	if player.animator != null:
		player.animator.play_attack(CAST_TIME)
	_line = FishingLine.new()
	_line.tip = _tip()
	_line.bob = _tip()
	_line.head = player.global_position + HEAD
	player.get_parent().add_child(_line)
	Audio.play(&"fish_cast")
	_go(Phase.CAST, CAST_TIME)


func exit() -> void:
	player.weapon_sprite.visible = false
	player.weapon_sprite.position.y = 0.0
	if is_instance_valid(_line):
		_line.queue_free()
	if is_instance_valid(_fish):
		_fish.queue_free()


func physics_update(delta: float) -> void:
	player.movement.move(player)
	if phase != Phase.LAND and _is_over():
		transition_to(&"Idle")
		return
	_age += delta
	_left -= delta
	match phase:
		Phase.CAST:
			_cast()
		Phase.WAIT:
			_wait()
		Phase.BITE:
			_float_under()
			if _left <= 0.0:
				_lose("It got away")
		Phase.FIGHT:
			_pull(delta)
		Phase.LAND:
			_fly()


func handle_input(event: InputEvent) -> void:
	if not event.is_action(&"interact"):
		if phase != Phase.LAND:
			player.handle_action_input(self, event)
	elif event.is_action_pressed(&"interact"):
		if phase == Phase.WAIT:
			_lose("Too soon")
		elif phase == Phase.BITE:
			_hook()


func _is_over() -> bool:
	return (
		not is_instance_valid(_ripple)
		or not _ripple.is_ready()
		or player.get_input_vector() != Vector2.ZERO
	)


func _go(next: Phase, seconds: float) -> void:
	phase = next
	_left = seconds


func _cast() -> void:
	var t: float = clampf(1.0 - _left / CAST_TIME, 0.0, 1.0)
	_line.bob = _arc(_tip(), _ripple.global_position, t)
	_line.tight = 1.0 - t
	if _left > 0.0:
		return
	Audio.play_at(&"fish_plop", _ripple.global_position)
	var bite: float = _water.bite_time(player.character, GameState.rng)
	_nibble_at = bite * randf_range(0.25, 0.6) if randf() < NIBBLE_CHANCE else -1.0
	_go(Phase.WAIT, bite)


func _wait() -> void:
	_line.tight = 0.0
	_line.bob = _ripple.global_position + Vector2(0, roundf(sin(_age * 2.6)))
	if _left < _nibble_at and _left > _nibble_at - NIBBLE_TIME:
		_line.bob.y += 1.0 + roundf(sin(_age * 40.0))
	if _left > 0.0:
		return
	_bite = _water.bite(player.character, GameState.rng, _ripple.is_night())
	_line.dipped = true
	_line.alert = true
	Audio.play_at(&"fish_bite", _ripple.global_position)
	_go(Phase.BITE, BITE_WINDOW)


func _float_under() -> void:
	_line.tight = 0.5
	_line.bob = _ripple.global_position + Vector2(roundf(sin(_age * 30.0)), 2)


func _hook() -> void:
	_line.alert = false
	if not _bite.big:
		_land()
		return
	_fight = _water.new_fight(player.character, GameState.rng, _bite)
	_line.fight = _fight
	var cry: String = "It fights!" if _bite.always else "A big one!"
	Fx.float_text(player.get_parent(), player.global_position + HEAD, cry, BIG_COLOR)
	_go(Phase.FIGHT, 0.0)


func _pull(delta: float) -> void:
	var held: bool = Input.is_action_pressed(&"interact")
	var result: FishFight.Result = _fight.step(delta, held)
	_line.tight = 1.0 if held else 0.55
	var way: Vector2 = player.global_position - _ripple.global_position
	var swing: float = sin(_age * (17.0 if _fight.bolting else 6.0))
	_line.bob = _ripple.global_position + way * 0.3 * _fight.pulled
	_line.bob += way.normalized().orthogonal() * swing * (5.0 if _fight.bolting else 2.0)
	player.weapon_sprite.position.y = randf_range(-1.0, 1.0) * _fight.strain
	_reel_left -= delta
	if held and _reel_left <= 0.0:
		_reel_left = REEL_EVERY
		Audio.play(&"fish_reel", 0.0, 0.9 + 0.5 * _fight.strain)
	if result == FishFight.Result.LANDED:
		_land()
	elif result == FishFight.Result.SNAPPED:
		_lose("The line snapped")


## The catch flies to the hero; it is theirs at once.
func _land() -> void:
	_line.fight = null
	_line.dipped = false
	var from: Vector2 = _line.bob
	var haul: FishingData.Haul = _ripple.land(player.character, _bite)
	if haul == null:
		transition_to(&"Idle")
		return
	if haul.item != null:
		_fish = Sprite2D.new()
		_fish.texture = haul.item.icon
		_fish.z_index = 5
		_fish.global_position = from
		player.get_parent().add_child(_fish)
	if player.animator != null:
		player.animator.play_attack(LAND_TIME)
	_line.set_meta(&"from", from)
	_go(Phase.LAND, LAND_TIME)


func _fly() -> void:
	var t: float = clampf(1.0 - _left / LAND_TIME, 0.0, 1.0)
	_line.bob = _arc(_line.get_meta(&"from"), player.global_position, t)
	_line.tight = 1.0
	if _fish != null:
		_fish.global_position = _line.bob
		_fish.rotation = t * TAU
	if _left <= 0.0:
		transition_to(&"Idle")


func _lose(why: String) -> void:
	Audio.play(&"fish_lost")
	Fx.float_text(player.get_parent(), player.global_position + HEAD, why, MISS_COLOR)
	transition_to(&"Idle")


func _tip() -> Vector2:
	return player.global_position + player.facing * TIP + TIP_UP


static func _arc(from: Vector2, to: Vector2, t: float) -> Vector2:
	return from.lerp(to, t) + Vector2(0, -sin(t * PI) * ARC)
