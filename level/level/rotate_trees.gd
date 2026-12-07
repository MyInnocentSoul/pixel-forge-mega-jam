extends Node


func _ready() -> void:
	for node in find_children("*", "StaticBody3D", true, false):
		var _tree := node as StaticBody3D

		_tree.rotate_object_local(Vector3.UP, randf_range(0.0, TAU))
		_tree.global_position.y -= 0.5+randf()

		_tree.scale *= randf_range(0.8, 1.2)
