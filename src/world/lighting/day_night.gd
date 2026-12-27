class_name DayNight
extends Node
## Day and night outdoors (open world phase 7), driven by the world clock
## (WorldClock.daylight). Gives the sky color the Overworld multiplies into
## its zone tint, lights the player's lantern as the sun goes down, turns
## fires and glows up at night (FlickerLight.dim) and says when night falls
## or day breaks. Enemy camps and moonpetals read the clock themselves.

signal night_changed(night: bool)

## The light outdoors at the darkest hour (multiplied with the zone's tint).
const NIGHT_SKY: Color = Color(0.36, 0.4, 0.66)
## The lantern is a bit wider outdoors than in caves (no walls to light up).
const LANTERN_RADIUS: int = 112
## Fires and glows by day (fraction of their night strength).
const DAY_DIM: float = 0.45

var night: bool = false
## How far the sun is kept down here whatever the hour (ZoneData.dusk, mixed by the
## Overworld): 1 holds the light at the darkest hour.
var dusk: float = 0.0
var _lantern: PointLight2D
var _daylight: float = 1.0


static func sky_at(daylight: float) -> Color:
	return NIGHT_SKY.lerp(Color.WHITE, clampf(daylight, 0.0, 1.0))


func _ready() -> void:
	var clock: WorldClock = GameState.ensure_character().clock
	night = clock.is_night()
	update()


## The sky color now.
func sky() -> Color:
	return sky_at(_daylight)


func daylight() -> float:
	return _daylight


func _physics_process(_delta: float) -> void:
	update()


## Reads the clock and sets the lantern and lights (every physics frame).
func update() -> void:
	var clock: WorldClock = GameState.ensure_character().clock
	_daylight = clock.daylight() * (1.0 - clampf(dusk, 0.0, 1.0))
	var dark: float = 1.0 - _daylight
	_update_lantern(dark)
	var dim: float = lerpf(DAY_DIM, 1.0, dark)
	for node: Node in get_tree().get_nodes_in_group(FlickerLight.GROUP):
		(node as FlickerLight).dim = dim
	if clock.is_night() != night:
		night = not night
		night_changed.emit(night)


func _update_lantern(dark: float) -> void:
	if _lantern == null or not is_instance_valid(_lantern):
		var player: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
		if player == null:
			return
		_lantern = CaveLighting.make_light(
			LANTERN_RADIUS, CaveLighting.LANTERN_COLOR, CaveLighting.LANTERN_ENERGY
		)
		_lantern.name = "Lantern"
		player.add_child(_lantern)
	_lantern.energy = CaveLighting.LANTERN_ENERGY * dark
	_lantern.visible = dark > 0.02
