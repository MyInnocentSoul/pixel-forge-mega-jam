extends Node


func _ready() -> void:
	for node in find_children("*", "Node3D", true, false):
		var _tree := node as Node3D

		_tree.rotate_object_local(Vector3.UP, randf_range(0.0, TAU))

		_tree.scale *= randf_range(0.8, 1.2)
