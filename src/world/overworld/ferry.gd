class_name Ferry
extends TravelGate
## A ship at a pier: using it opens the sea chart (SeaChartScreen), where you pick one of
## the lands this harbor sails to (Lands.routes).


func _ready() -> void:
	super._ready()
	unlock()  # it has no scene of its own to lead to


func travel() -> void:
	var chart: SeaChartScreen = (
		get_tree().get_first_node_in_group(SeaChartScreen.GROUP) as SeaChartScreen
	)
	if chart != null:
		chart.open()
