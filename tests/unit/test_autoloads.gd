extends GutTest


func test_autoloads_present() -> void:
	assert_not_null(get_node_or_null(^"/root/EventBus"))
	assert_not_null(get_node_or_null(^"/root/GameState"))
	assert_not_null(get_node_or_null(^"/root/SceneRouter"))
