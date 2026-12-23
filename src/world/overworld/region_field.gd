class_name RegionField
extends RefCounted
## How much of each outdoor region (ZoneData) a map cell belongs to
## (docs/OPEN_WORLD.md, "One land"). Regions have no edges: each one is a few
## overlapping circles (ZoneData.hearts), bent by noise, and every cell gets a
## weight per region that fades out over a wide band. The world builder mixes
## ground, trees and plants by these weights; the Overworld mixes light and fog.
## Pure and seeded, so the game and the builder always agree.

const SEED: int = 11
## Width of the fade between regions, in cells (bigger = softer).
const BLEND: float = 11.0
## Weights below this are dropped, so a region's middle is purely itself.
const CUTOFF: float = 0.06
## How far noise bends the borders, in cells: broad bays, then small wiggles.
const BEND: float = 22.0
const WIGGLE: float = 5.0

var regions: Array[ZoneData] = []
var _broad: FastNoiseLite = FastNoiseLite.new()
var _fine: FastNoiseLite = FastNoiseLite.new()


## Regions without hearts (walled towns, found by their rect) are left out.
func _init(zones: Array[ZoneData]) -> void:
	for zone: ZoneData in zones:
		if not zone.hearts.is_empty():
			regions.append(zone)
	_broad.seed = SEED
	_broad.frequency = 0.018
	_fine.seed = SEED + 1
	_fine.frequency = 0.06


## The weight of each region (same order as `regions`; they add up to 1) at a
## map position in cells (fractions welcome: the light fades as you walk).
func weights(at: Vector2) -> PackedFloat32Array:
	var bent: Vector2 = at + _bend(at)
	var distances: PackedFloat32Array = []
	var nearest: float = INF
	for region: ZoneData in regions:
		var distance: float = INF
		for heart: Vector3 in region.hearts:
			distance = minf(distance, bent.distance_to(Vector2(heart.x, heart.y)) - heart.z)
		distances.append(distance)
		nearest = minf(nearest, distance)
	var out: PackedFloat32Array = []
	var total: float = 0.0
	for distance: float in distances:
		var weight: float = maxf(0.0, exp((nearest - distance) / BLEND) - CUTOFF)
		out.append(weight)
		total += weight
	for i: int in out.size():
		out[i] /= total
	return out


## Index of the strongest region at a map position.
func strongest(at: Vector2) -> int:
	var all: PackedFloat32Array = weights(at)
	var best: int = 0
	for i: int in all.size():
		if all[i] > all[best]:
			best = i
	return best


func _bend(at: Vector2) -> Vector2:
	return (
		Vector2(_broad.get_noise_2dv(at), _broad.get_noise_2d(at.x + 500.0, at.y - 500.0)) * BEND
		+ Vector2(_fine.get_noise_2dv(at), _fine.get_noise_2d(at.x - 300.0, at.y + 300.0)) * WIGGLE
	)
