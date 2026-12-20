class_name StatBlock
extends Resource
## Base stats for a class or enemy. Instances live in data/ as .tres files.

@export var max_hp: int = 10
@export var max_mp: int = 0
@export var attack: int = 1
@export var defense: int = 0
@export var magic: int = 0
## Pixels per second.
@export var move_speed: float = 80.0
@export_range(0.0, 1.0) var crit_chance: float = 0.05
@export var crit_multiplier: float = 1.5
