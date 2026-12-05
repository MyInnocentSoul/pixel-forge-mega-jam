extends Node3D

func can_interact() -> bool:
	return (Global.event_system.has_fact(&"dog_food_picked") and !Global.event_system.has_fact(&"dog_food_given"))

func interact(player : Player) -> void:
	Global.event_system.report_fact(&"dog_food_given")
	player.throw_dog_food()