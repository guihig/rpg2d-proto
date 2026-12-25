class_name TrophyWall
extends RefCounted
## The bosses a hero has beaten, and which of them hang on the frames of the trophy hall
## (Homestead.trophies). They are kept from the first fight on, with or without a house.

const FRAMES: int = 6

## In the order they fell.
var beaten: Array[StringName] = []
## The boss on each frame (&"" = empty).
var frames: Array[StringName] = []


func _init() -> void:
	frames.resize(FRAMES)
	frames.fill(&"")


## A boss fell. Its trophy goes on the first empty frame. True the first time.
func beat(boss: StringName) -> bool:
	if boss in beaten:
		return false
	beaten.append(boss)
	var free: int = frames.find(&"")
	if free >= 0:
		frames[free] = boss
	return true


## The next trophy on frame `index`: those on no other frame, then empty.
func turn(index: int) -> StringName:
	var choices: Array[StringName] = [&""]
	for boss: StringName in beaten:
		if boss not in frames or frames[index] == boss:
			choices.append(boss)
	frames[index] = choices[(choices.find(frames[index]) + 1) % choices.size()]
	return frames[index]


func to_dict() -> Dictionary:
	var names: Callable = func(n: StringName) -> String: return String(n)
	return {"beaten": beaten.map(names), "frames": frames.map(names)}


func load_dict(d: Dictionary) -> void:
	beaten.clear()
	for boss: Variant in d.get("beaten", []):
		beaten.append(StringName(str(boss)))
	var hung: Array = d.get("frames", [])
	for i: int in FRAMES:
		frames[i] = StringName(str(hung[i])) if i < hung.size() else &""
