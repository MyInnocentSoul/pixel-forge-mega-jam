extends StaticBody3D

@onready var gen_work_sound: AudioStreamPlayer3D = %GenWorkSound

@export var lanterns_controller: LanternsController

var working : bool = false

#func can_interact() -> bool:
#	return Global.event_system.has_fact(&"shack_1")

func interact(player : Player) -> void:
	if working:
		gen_work_sound.stop()
		working = false
	else:
		gen_work_sound.play()
		working = true
	if !Global.event_system.has_fact(&"lights_on"):
		Global.event_system.report_fact(&"lights_on")
		if lanterns_controller != null:
			lanterns_controller.lanterns_toggle()