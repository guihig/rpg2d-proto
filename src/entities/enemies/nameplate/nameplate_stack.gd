class_name NameplateStack
extends RefCounted
## Keeps nameplates from covering each other: from the lowest on the screen up,
## a plate that would overlap one already placed moves up over it. In a pack only
## the nearest of each kind shows its name; the rest keep level and bar.

const GAP: float = 1.0
## Never farther from its enemy than this.
const MAX_LIFT: float = 44.0
## A plate that shows its name keeps it until another of its kind is this much
## nearer (px), so names don't flick between two enemies side by side.
const NAME_HOLD: float = 16.0

static var _frame: int = -1


## Once per frame, whichever plate asks first.
static func arrange(tree: SceneTree) -> void:
	var frame: int = Engine.get_process_frames()
	if frame == _frame:
		return
	_frame = frame
	var plates: Array[Nameplate] = []
	for node: Node in tree.get_nodes_in_group(Nameplate.GROUP):
		if (node as Nameplate).visible:
			plates.append(node)
	_pick_names(plates, tree.get_first_node_in_group(Player.GROUP) as Node2D)
	plates.sort_custom(
		func(a: Nameplate, b: Nameplate) -> bool: return a.global_position.y > b.global_position.y
	)
	var anchors: PackedVector2Array = []
	var sizes: PackedVector2Array = []
	for plate: Nameplate in plates:
		anchors.append(plate.global_position)
		sizes.append(plate.size())
	var lifts: PackedFloat32Array = lifts_for(anchors, sizes)
	for i: int in plates.size():
		plates[i].wanted_lift = lifts[i]


## Names on the plates near `player`, one per kind (the nearest).
static func _pick_names(plates: Array[Nameplate], player: Node2D) -> void:
	var nearest: Dictionary[String, Nameplate] = {}
	var reach: Dictionary[Nameplate, float] = {}
	for plate: Nameplate in plates:
		var had: bool = plate.show_name
		plate.show_name = false
		if player == null:
			continue
		var far: float = player.global_position.distance_to(plate.enemy().global_position)
		if far >= Nameplate.NAME_RANGE:
			continue
		if had:
			far -= NAME_HOLD
		reach[plate] = far
		var kind: String = plate.enemy().data.display_name
		if not nearest.has(kind) or far < reach[nearest[kind]]:
			nearest[kind] = plate
	for plate: Nameplate in nearest.values():
		plate.show_name = true


## How far each plate moves up. `anchors` (bottom middle) come lowest first.
static func lifts_for(anchors: PackedVector2Array, sizes: PackedVector2Array) -> PackedFloat32Array:
	var lifts: PackedFloat32Array = []
	var placed: Array[Rect2] = []
	for i: int in anchors.size():
		var corner: Vector2 = anchors[i] - Vector2(sizes[i].x / 2.0, sizes[i].y)
		var box: Rect2 = Rect2(corner, sizes[i])
		var moved: bool = true
		while moved:
			moved = false
			for other: Rect2 in placed:
				if box.intersects(other):
					box.position.y = other.position.y - box.size.y - GAP
					moved = true
		if corner.y - box.position.y > MAX_LIFT:
			box.position.y = corner.y - MAX_LIFT
		lifts.append(corner.y - box.position.y)
		placed.append(box)
	return lifts
