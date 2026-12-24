extends GutTest
## The character creator: options change the body, Begin hands it over.

const MAGE: ClassData = preload("res://data/classes/mage.tres")

var _result: Array = []


func _on_confirmed(class_id: StringName, body: Appearance, home: StringName) -> void:
	_result = [class_id, body, home]


func test_creator_starts_from_class_default_and_confirms_changes() -> void:
	var creator: CharacterCreator = CharacterCreator.new()
	add_child_autofree(creator)
	creator.confirmed.connect(_on_confirmed)
	creator.open(MAGE)
	assert_eq(creator.body.to_dict(), MAGE.default_appearance)
	var start: int = creator.body.hair_color
	creator._change(1, 2)  # hair color
	assert_eq(creator.body.hair_color, (start + 1) % Appearance.HAIR_COLORS.size())
	assert_string_contains(creator._rows[2].text, creator.body.option_label(&"hair_color"))
	creator._confirm()
	assert_eq(_result[0], &"mage")
	assert_eq((_result[1] as Appearance).hair_color, creator.body.hair_color)
	assert_false(creator.visible)


func test_new_game_uses_the_created_body() -> void:
	var body: Appearance = Appearance.create(0, 3, 6, 5, 2)
	var character: Character = GameState.new_character(&"mage", body)
	assert_eq(character.appearance.key(), body.key())
	assert_has(character.looks(), &"apprentice_robe")
