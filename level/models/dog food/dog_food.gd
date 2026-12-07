extends StaticBody3D

func can_interact() -> bool:
	return Global.event_system.has_fact(&"shack_2")

func interact(player : Player) -> void:
	player.pick_dog_food()
	Global.event_system.report_fact(&"dog_food_picked")
	queue_free()
