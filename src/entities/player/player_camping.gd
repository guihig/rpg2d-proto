class_name PlayerCamping
extends Node
## Camping for the Player: starts placing a kit out of the bag, puts the camp up where they
## choose, and lets the good of a night in a tent wear off. Rules: CampGround (where) and
## HomeCamp (what it takes).

const SAY_COLOR: Color = Color("ffcd75")

var player: Player
var _placer: SitePlacer


func _physics_process(delta: float) -> void:
	var camp: HomeCamp = player.character.camp
	if camp.rested_left > 0.0:
		camp.tick(delta)
		if camp.rested_left <= 0.0:
			_say("No longer well rested")


func is_placing() -> bool:
	return is_instance_valid(_placer) and not _placer.is_queued_for_deletion()


## Whether the hero is safe in their camp: enemies leave them alone until they fight.
func is_sheltered() -> bool:
	return player.meals.is_calm() and CampSite.around(get_tree(), player.global_position) != null


## Why `kit` can't be used now ("" = it can).
func problem(kit: CampKitData) -> String:
	if _land() == null:
		return "You can only camp outdoors"
	if player.health.is_dead():
		return "Too late for that"
	if not player.meals.is_calm():
		return "Not during a fight"
	if not player.character.camp.can_pitch(player.character, kit):
		return "The fire needs firewood"
	return ""


## Shows the outline of `kit`. False if it can't be used here.
func begin(kit: CampKitData) -> bool:
	if problem(kit) != "":
		Audio.play(&"denied")
		return false
	var ground: CampGround = CampGround.new(_land())
	var placer: SitePlacer = SitePlacer.new()
	placer.name = "SitePlacer"
	placer.picture = kit.picture
	placer.picture_at = kit.picture_at
	placer.ground = kit.ground
	placer.verb = "Camp here"
	placer.judge = func(at: Vector2) -> String: return ground.problem(kit.ground, at)
	placer.placed.connect(func(at: Vector2) -> void: pitch(kit, at))
	hold(placer)
	return true


## Shows the outline of a camp or of furniture (HomeInterior), instead of any other.
func hold(placer: SitePlacer) -> void:
	if is_placing():
		_placer.queue_free()
	_placer = placer
	placer.player = player
	player.get_parent().add_child(placer)


## Puts the camp up at `at`.
func pitch(kit: CampKitData, at: Vector2) -> bool:
	var land: Overworld = _land()
	var moved: bool = player.character.camp.has_tent()
	if land == null or not player.character.camp.pitch(player.character, kit, land.land, at):
		return false
	land.show_camp()
	Audio.play(&"camp_pitch")
	_say("Your old camp was packed up" if moved else "Your camp is up")
	EventBus.place_reached.emit(&"own_%s" % kit.id)
	SaveManager.save_game()
	return true


func _land() -> Overworld:
	return player.owner as Overworld if player.owner is Overworld else null


func _say(text: String) -> void:
	Fx.float_text(player.get_parent(), player.global_position + Vector2(0, -14), text, SAY_COLOR)
