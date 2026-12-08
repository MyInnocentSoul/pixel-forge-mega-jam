extends Node3D

@export var player: Node3D
@export var поворот_поправка: float = -90.0

func _process(_delta: float) -> void:
	if player == null:
		return
	if not is_instance_valid(player):
		return
	look_at(player.global_position)
	if поворот_поправка != 0.0:
		rotate_y(deg_to_rad(поворот_поправка))
