extends MultiMeshInstance3D

const FENCE_PATH := "res://level/models/fence/fence.glb"
const GROUND_SIZE := Vector2(60.0, 60.0)
const FENCE_STEP := 2.0
const Y_OFFSET := -0.4

func _ready() -> void:
	var inst := (load(FENCE_PATH) as PackedScene).instantiate()
	var mesh: Mesh = inst.find_children("*", "MeshInstance3D", true)[0].mesh
	inst.free()

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh

	var half := GROUND_SIZE * 0.5
	var transforms: Array[Transform3D] = []

	var x := -half.x
	while x <= half.x:
		_add_instance(transforms, Vector3(x, 0.0, -half.y), 0.0)
		_add_instance(transforms, Vector3(x, 0.0, half.y), PI)
		x += FENCE_STEP

	var z := -half.y
	while z <= half.y:
		_add_instance(transforms, Vector3(-half.x, 0.0, z), PI * 0.5)
		_add_instance(transforms, Vector3(half.x, 0.0, z), -PI * 0.5)
		z += FENCE_STEP

	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
	multimesh = mm

func _add_instance(list: Array[Transform3D], pos: Vector3, yaw: float) -> void:
	var query := PhysicsRayQueryParameters3D.create(
		Vector3(pos.x, 20.0, pos.z),
		Vector3(pos.x, -5.0, pos.z)
	)
	query.collision_mask = 1
	query.exclude = [$StaticBody3D.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var y := Y_OFFSET
	if not hit.is_empty():
		y = hit.position.y + Y_OFFSET
	list.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(pos.x, y, pos.z)))
