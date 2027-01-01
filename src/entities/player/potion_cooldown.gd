class_name PotionCooldown
extends RefCounted
## The wait after drinking a potion, shared by every potion (Q or from the bag).
## Without it a hero could drink their whole stack in one breath: a boss's hardest
## hit was never a threat while potions lasted.

## Game seconds between two potions.
const SECONDS: float = 10.0

var _left: float = 0.0


func tick(delta: float) -> void:
	_left = maxf(0.0, _left - delta)


func is_ready() -> bool:
	return _left <= 0.0


func start() -> void:
	_left = SECONDS


func left() -> float:
	return _left


## 1 just drunk … 0 ready (the HUD's shade).
func ratio() -> float:
	return clampf(_left / SECONDS, 0.0, 1.0)
