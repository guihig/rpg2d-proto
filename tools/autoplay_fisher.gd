extends RefCounted
## The fishing of tools/autoplay.gd ("fish"): walks to where a ripple can be reached,
## casts, hooks a quarter of a second into the bite, and pulls a big one until the line
## is half gone or the fish bolts.

## Bite time left when it pulls (of 0.7 s).
const HOOK_AT: float = 0.45
const NEAR: float = 7.0
## Strain at which it lets go, and at which it pulls again.
const LET_GO: float = 0.8
const PULL_AGAIN: float = 0.55
const BITE: int = 2
const FIGHT: int = 3

## Fish (and other finds) landed.
var caught: int = 0
var _bot: Object
var _pulling: bool = false


func _init(bot: Object) -> void:
	_bot = bot


## Lava takes a better rod than the one everybody starts with.
func outfit(character: Object, zone_level: int) -> void:
	if zone_level < 7:
		return
	var bag: Object = character.get(&"inventory")
	bag.call(&"add", load("res://data/items/obsidian_rod.tres"), 1)
	character.get(&"belt").call(&"equip_from", bag.call(&"find", &"obsidian_rod"))


func watch(ripple: Node2D) -> void:
	if not ripple.is_connected(&"harvested", _count):
		ripple.connect(&"harvested", _count)


func go(player: Node2D, ripple: Node2D) -> void:
	var state: Node = player.get(&"state_machine").get(&"current")
	if state.name != &"Fish":
		hold_line(false)
		var stand: Vector2 = ripple.get(&"stand")
		if stand.distance_to(player.global_position) > NEAR:
			_bot.call(&"_set_move", _bot.call(&"_steer", player, stand))
			return
		_bot.call(&"_set_move", Vector2.ZERO)
		if _bot.get(&"_interact_wait") <= 0.0:
			_bot.set(&"_interact_wait", 0.4)
			_bot.call(&"_tap", &"interact")
		return
	_bot.set(&"_gather_timer", 0.0)
	match state.get(&"phase"):
		BITE:
			if state.get(&"_left") < HOOK_AT:
				hold_line(true)
		FIGHT:
			var fight: Object = state.get(&"_fight")
			var most: float = LET_GO if _pulling else PULL_AGAIN
			hold_line(not fight.get(&"bolting") and fight.get(&"strain") < most)
		_:
			hold_line(false)


func hold_line(down: bool) -> void:
	if _pulling != down:
		_pulling = down
		_bot.call(&"_hold", &"interact", down)


func _count() -> void:
	caught += 1
