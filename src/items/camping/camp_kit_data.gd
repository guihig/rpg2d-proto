class_name CampKitData
extends ItemData
## Something a hero can camp with (tools/content/camp_content.gd): firewood for a bare
## fire, the tent kit, the camp kit. Using one shows an outline to place (PlayerCamping);
## what stands is Character.camp (HomeCamp), and packing up gives the kit back.

enum Size { FIRE, TENT, FULL }

@export var size: Size = Size.TENT
## What is on the map, and the ground it needs, both around the fire.
@export var picture: Texture2D
@export var picture_at: Vector2 = Vector2.ZERO
@export var ground: Rect2 = Rect2(-20, -14, 48, 32)


func is_usable() -> bool:
	return true


## Firewood is a material too (recipes want it), so it lives in the pouch.
func is_material() -> bool:
	return size == Size.FIRE


func get_type_label() -> String:
	return "Material" if size == Size.FIRE else "Camp"


## What the tooltip promises.
func describe() -> String:
	match size:
		Size.FIRE:
			return "Use it outdoors for a campfire to cook and rest at. Every rest burns one."
		Size.TENT:
			return (
				"A tent and a fire, almost anywhere outdoors. Rest in it for %d%% more experience."
				% roundi(HomeCamp.RESTED_XP * 100.0)
			)
	return "A tent, a fire, a chest, and a rack that makes meals eaten there last half as long again."
