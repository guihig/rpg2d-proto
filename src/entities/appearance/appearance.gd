class_name Appearance
extends RefCounted
## How a character's body looks, chosen at creation: skin, hair, eyes, face.
## Everything else about the look comes from worn armor (GearLooks). Saved
## with the Character. Values are indexes into the option lists below.

## Skin ramps (palette keys, dark -> light; see assets/_source/palette.gpl).
const SKINS: Array[String] = ["eEE", "sSS", "dDD", "fFF"]
const SKIN_NAMES: Array[String] = ["Fair", "Warm", "Bronze", "Deep"]
const HAIR_STYLES: Array[String] = ["Short", "Long", "Bun", "Spiky", "Ponytail", "Bald"]
## Hair ramps (palette keys, dark -> light).
const HAIR_COLORS: Array[String] = ["nml", "K12", "yYz", "rRq", "345", "tTu", "pPv", "gGh"]
const HAIR_COLOR_NAMES: Array[String] = [
	"Brown", "Black", "Blond", "Red", "Silver", "Spirit", "Violet", "Moss"
]
## Eye colors (one palette key each).
const EYES: Array[String] = ["k", "b", "g", "m", "p", "t"]
const EYE_NAMES: Array[String] = ["Dark", "Blue", "Green", "Brown", "Violet", "Teal"]
const FACES: Array[String] = ["Plain", "Blush", "Freckles", "Moustache", "Beard"]

var skin: int = 1
var hair_style: int = 0
var hair_color: int = 0
var eyes: int = 0
var face: int = 1


static func create(
	p_skin: int, p_hair: int, p_hair_color: int, p_eyes: int, p_face: int
) -> Appearance:
	var look: Appearance = Appearance.new()
	look.skin = p_skin
	look.hair_style = p_hair
	look.hair_color = p_hair_color
	look.eyes = p_eyes
	look.face = p_face
	look.clamp_values()
	return look


## Number of choices for each option, by name (for the creator's arrows).
static func option_count(option: StringName) -> int:
	match option:
		&"skin":
			return SKINS.size()
		&"hair_style":
			return HAIR_STYLES.size()
		&"hair_color":
			return HAIR_COLORS.size()
		&"eyes":
			return EYES.size()
		&"face":
			return FACES.size()
	return 1


## Display name of the current choice for `option`.
func option_label(option: StringName) -> String:
	match option:
		&"skin":
			return SKIN_NAMES[skin]
		&"hair_style":
			return HAIR_STYLES[hair_style]
		&"hair_color":
			return HAIR_COLOR_NAMES[hair_color]
		&"eyes":
			return EYE_NAMES[eyes]
		&"face":
			return FACES[face]
	return ""


## Steps `option` by `delta`, wrapping around.
func cycle(option: StringName, delta: int) -> void:
	set(option, posmod(int(get(option)) + delta, option_count(option)))


## Picks every option at random (cosmetic, so plain randi()).
func randomize_all() -> void:
	for option: StringName in [&"skin", &"hair_style", &"hair_color", &"eyes", &"face"]:
		set(option, randi() % option_count(option))


func clamp_values() -> void:
	skin = clampi(skin, 0, SKINS.size() - 1)
	hair_style = clampi(hair_style, 0, HAIR_STYLES.size() - 1)
	hair_color = clampi(hair_color, 0, HAIR_COLORS.size() - 1)
	eyes = clampi(eyes, 0, EYES.size() - 1)
	face = clampi(face, 0, FACES.size() - 1)


func duplicate_look() -> Appearance:
	return Appearance.from_dict(to_dict())


## A short string that is equal for equal appearances (render cache key).
func key() -> String:
	return "%d.%d.%d.%d.%d" % [skin, hair_style, hair_color, eyes, face]


func to_dict() -> Dictionary:
	return {
		"skin": skin, "hair_style": hair_style, "hair_color": hair_color, "eyes": eyes, "face": face
	}


static func from_dict(d: Dictionary) -> Appearance:
	return Appearance.create(
		int(d.get("skin", 1)),
		int(d.get("hair_style", 0)),
		int(d.get("hair_color", 0)),
		int(d.get("eyes", 0)),
		int(d.get("face", 1))
	)
