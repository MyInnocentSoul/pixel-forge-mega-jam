extends StaticBody3D

func interact(player : Player) -> void:
	player.pick_dog_food()
	Global.event_system.report_fact(&"dog_food_picked")
	queue_free()
