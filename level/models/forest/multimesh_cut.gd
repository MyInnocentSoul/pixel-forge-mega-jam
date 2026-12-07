@tool
extends EditorScript

@export var node_name : String

const CELL_SIZE := 10.0

func _run() -> void:
	var scene := EditorInterface.get_edited_scene_root()
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.size() != 1 or not selected[0] is MultiMeshInstance3D:
		push_warning("Выдели один MultiMeshInstance3D с травой.")
		return

	var source := selected[0] as MultiMeshInstance3D
	var original := source.multimesh
	var parent := source.get_parent()
	if original == null or parent == null or parent.has_node(node_name):
		return

	var cells := {}
	for i in range(original.instance_count):
		var placement := original.get_instance_transform(i)
		var cell := Vector2i(
			floori(placement.origin.x / CELL_SIZE),
			floori(placement.origin.z / CELL_SIZE)
		)
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(placement)

	var chunks := Node3D.new()
	chunks.name = node_name
	parent.add_child(chunks)
	chunks.owner = scene
	chunks.global_transform = source.global_transform

	for cell: Vector2i in cells:
		var placements: Array = cells[cell]
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.mesh = original.mesh
		mesh.instance_count = placements.size()
		for i in range(placements.size()):
			mesh.set_instance_transform(i, placements[i])

		var chunk := MultiMeshInstance3D.new()
		chunk.name = "Grass_%d_%d" % [cell.x, cell.y]
		chunk.multimesh = mesh
		chunk.material_override = source.material_override
		chunk.cast_shadow = source.cast_shadow
		chunks.add_child(chunk)
		chunk.owner = scene

	source.hide()
	EditorInterface.mark_scene_as_unsaved()