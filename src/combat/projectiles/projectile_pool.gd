class_name ProjectilePool
extends Node2D
## Pre-instantiated projectiles, reused instead of instancing per shot (bullet
## patterns can spawn dozens per second). One pool per level scene; emitters
## find it through the "projectile_pool" group.

const GROUP: StringName = &"projectile_pool"
const PROJECTILE_SCENE: PackedScene = preload("res://src/combat/projectiles/projectile.tscn")

@export var size: int = 640

var _free: Array[Projectile] = []


static func find(tree: SceneTree) -> ProjectilePool:
	return tree.get_first_node_in_group(GROUP) as ProjectilePool


func _ready() -> void:
	add_to_group(GROUP)
	for i: int in size:
		var projectile: Projectile = PROJECTILE_SCENE.instantiate()
		projectile.pool = self
		add_child(projectile)
		projectile.park()
		_free.append(projectile)


## Returns null (and warns) if the pool is exhausted.
func spawn(
	pos: Vector2,
	velocity: Vector2,
	team: StringName,
	damage: int,
	hurtbox_mask: int,
	lifetime: float
) -> Projectile:
	if _free.is_empty():
		push_warning("ProjectilePool exhausted (size %d)" % size)
		return null
	var projectile: Projectile = _free.pop_back()
	projectile.launch(pos, velocity, team, damage, hurtbox_mask, lifetime)
	return projectile


func release(projectile: Projectile) -> void:
	_free.append(projectile)


func free_count() -> int:
	return _free.size()


## Recycles `team`'s projectiles within `radius` of `center` and inside `arc`
## radians around `facing` (TAU: all around). Melee swings cut bullets this
## way; sturdy ones stay. Returns where the cut projectiles were.
func cut(
	center: Vector2, facing: Vector2, radius: float, arc: float, team: StringName
) -> PackedVector2Array:
	var spots: PackedVector2Array = []
	for child: Node in get_children():
		var projectile: Projectile = child as Projectile
		if projectile == null or not projectile.active or projectile.team != team:
			continue
		if projectile.sturdy:
			continue
		if in_arc(projectile.global_position, center, facing, radius, arc):
			spots.append(projectile.global_position)
			projectile.recycle()
	return spots


## True when `point` is within `radius` of `center` and inside `arc` radians
## around `facing` (points right on the center always count).
static func in_arc(
	point: Vector2, center: Vector2, facing: Vector2, radius: float, arc: float
) -> bool:
	var offset: Vector2 = point - center
	if offset.length() > radius:
		return false
	return arc >= TAU or offset.length() < 4.0 or absf(facing.angle_to(offset)) <= arc / 2.0


## Recycles every active projectile (e.g. on player death or room clear).
func clear() -> void:
	for child: Node in get_children():
		if child is Projectile:
			(child as Projectile).recycle()
