extends StaticBody3D

@export var fact_id : StringName = &"test"

# Called when the node enters the scene tree for the first time.
func interact() -> void:
	if !Global.event_system.has_fact(&"test_dialogue_1"):
		Global.dialogue_system.start_dialogue(&"test_dialogue_1")
	elif !Global.event_system.has_fact(&"test_dialogue_2") and Global.event_system.has_fact(&"test_touch_ball"):
		Global.dialogue_system.start_dialogue(&"test_dialogue_2")