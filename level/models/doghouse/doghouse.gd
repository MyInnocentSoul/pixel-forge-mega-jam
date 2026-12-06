extends Node3D

@onready var dog_food: MultiMeshInstance3D = $bowl_fixed/DogFood

func can_interact() -> bool:
	return (Global.event_system.has_fact(&"dog_food_picked") and !Global.event_system.has_fact(&"dog_food_given"))

func interact(player : Player) -> void:
	Global.event_system.report_fact(&"dog_food_given")
	dog_food.visible = true
	player.throw_dog_food()