extends StaticBody3D

func can_interact() -> bool:
	#return (Global.event_system.has_fact(&"shack_3") and !Global.event_system.has_fact(&"logs_picked"))
	return !Global.event_system.has_fact(&"logs_picked")

func interact(player : Player) -> void:
	player.pick_logs()
	Global.event_system.report_fact(&"logs_picked")
	queue_free()
