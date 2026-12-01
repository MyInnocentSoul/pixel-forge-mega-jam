extends StaticBody3D

@export var fact_id : StringName = &"test_touch_ball"

# Called when the node enters the scene tree for the first time.
func interact() -> void:
	Global.event_system.report_fact(fact_id)