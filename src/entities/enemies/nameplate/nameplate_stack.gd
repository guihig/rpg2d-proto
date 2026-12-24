class_name NameplateStack
extends RefCounted
## Keeps nameplates from covering each other: from the lowest on the screen up,
## a plate that would overlap one already placed moves up over it.

const GAP: float = 1.0
## Never farther from its enemy than this.
const MAX_LIFT: float = 44.0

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
