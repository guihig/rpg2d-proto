extends Node
## Run/character state that outlives scenes. Single source of randomness so runs,
## loot and tests are reproducible: always use GameState.rng, never randi()/randf().

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var seed_value: int = 0
var hardcore: bool = false
var inventory: Inventory = Inventory.new(24)


func _ready() -> void:
	reseed()


## Reseed the RNG. Pass a seed for reproducible runs; 0 picks a random one.
func reseed(new_seed: int = 0) -> void:
	seed_value = (
		new_seed if new_seed != 0 else int(Time.get_unix_time_from_system() * 1000.0) ^ randi()
	)
	rng.seed = seed_value
