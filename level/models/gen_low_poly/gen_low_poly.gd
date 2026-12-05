extends StaticBody3D

@export var lanterns_controller: LanternsController

var working : bool = false

#func can_interact() -> bool:
#	return Global.event_system.has_fact(&"shack_1")

func interact(player : Player) -> void:
	if !Global.event_system.has_fact(&"lights_on"):
		Global.event_system.report_fact(&"lights_on")
		if lanterns_controller != null:
			lanterns_controller.lanterns_toggle()