extends Node3D

const CACHE_PATH := "res://level/models/forest/forest_cache.bin"

@export_group("Common")
@export var area_center: Vector3 = Vector3.ZERO
@export var seed_value: int = 13576
@export var ray_top: float = 300.0
@export var ground_collision_mask: int = 1

@export var regenerate: bool = false

@export_group("Grass")
@export var grass_scenes: Array[PackedScene] = []
@export var grass_counts: Array[int] = [2000, 2000]
@export var grass_area: Vector2 = Vector2(50, 50)
@export var grass_min_scale: float = 0.8
@export var grass_max_scale: float = 1.3
@export var grass_y_offset: float = -0.05
@export var grass_max_slope: float = 45.0

@export_group("Bushes")
@export var bush_scenes: Array[PackedScene] = []
@export var bush_counts: Array[int] = [50, 50, 50]
@export var bush_area: Vector2 = Vector2(50, 50)
@export var bush_min_scale: float = 0.9
@export var bush_max_scale: float = 1.6
@export var bush_y_offset: float = -0.5
@export var bush_max_slope: float = 35.0

@export_group("Trees")
@export var tree_scenes: Array[PackedScene] = []
@export var tree_counts: Array[int] = [5, 20, 50, 50, 50, 10]
@export var tree_area: Vector2 = Vector2(100, 100)
@export var tree_min_scale: float = 0.8
@export var tree_max_scale: float = 1.8
@export var tree_y_offset: float = -0.5
@export var tree_max_slope: float = 30.0
@export var create_collision: bool = true
@export var trunk_radius: float = 0.35
@export var trunk_height: float = 3.0
@export var trunk_layer: int = 1

func _ready() -> void:
	var data := {}
	if not regenerate and FileAccess.file_exists(CACHE_PATH):
		var f := FileAccess.open(CACHE_PATH, FileAccess.READ)
		if f:
			data = f.get_var()
	if data.is_empty():
		data = _generate()
		var f := FileAccess.open(CACHE_PATH, FileAccess.WRITE)
		if f:
			f.store_var(data)
	_build(data, "grass", grass_scenes, grass_area, false)
	_build(data, "bush", bush_scenes, bush_area, false)
	_build(data, "tree", tree_scenes, tree_area, true)

func _generate() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var data := {}
	_collect(data, "grass", grass_scenes, grass_counts, grass_area, grass_min_scale, grass_max_scale, grass_y_offset, grass_max_slope, rng)
	_collect(data, "bush", bush_scenes, bush_counts, bush_area, bush_min_scale, bush_max_scale, bush_y_offset, bush_max_slope, rng)
	_collect(data, "tree", tree_scenes, tree_counts, tree_area, tree_min_scale, tree_max_scale, tree_y_offset, tree_max_slope, rng)
	return data

func _collect(data: Dictionary, group: String, scenes: Array[PackedScene], counts: Array[int],
		a: Vector2, s_min: float, s_max: float, y_off: float, slope_deg: float, rng: RandomNumberGenerator) -> void:
	assert(scenes.size() == counts.size())
	var group_data := {}
	for i in scenes.size():
		var p := _prepare(scenes[i])
		if p.is_empty() or counts[i] <= 0:
			continue
		var space := get_world_3d().direct_space_state
		var max_cos := cos(deg_to_rad(slope_deg))
		var ts := []
		for j in counts[i]:
			var x := area_center.x + rng.randf_range(-a.x * 0.5, a.x * 0.5)
			var z := area_center.z + rng.randf_range(-a.y * 0.5, a.y * 0.5)
			var ground := _hit_ground(space, x, z)
			if ground.is_empty() or ground.get("covered", false) or ground["normal"].y < max_cos:
				continue
			var s := rng.randf_range(s_min, s_max)
			ts.append(Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * s),
				Vector3(x, ground["position"].y - p[1] * s + y_off, z)))
		if ts:
			group_data[scenes[i].resource_path] = ts
	if group_data:
		data[group] = group_data

func _build(data: Dictionary, group: String, scenes: Array[PackedScene], a: Vector2, with_collision: bool) -> void:
	var group_data: Dictionary = data.get(group, {})
	for scene in scenes:
		var path := scene.resource_path
		if not group_data.has(path):
			continue
		var p := _prepare(scene)
		if p.is_empty():
			continue
		var ts: Array = group_data[path]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = p[0]
		mm.instance_count = ts.size()
		for i in ts.size():
			mm.set_instance_transform(i, ts[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.name = group.capitalize() + "_" + path.get_file().get_basename()
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if with_collision else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var half := Vector3(a.x, 400.0, a.y) * 0.5
		mmi.custom_aabb = AABB(area_center - half, half * 2.0)
		add_child(mmi)
		if not with_collision or not create_collision:
			continue
		var body := StaticBody3D.new()
		body.name = mmi.name + "_Col"
		body.collision_layer = trunk_layer
		add_child(body)
		for t in ts:
			var cyl := CylinderShape3D.new()
			cyl.radius = trunk_radius * t.basis.get_scale().y
			cyl.height = trunk_height * t.basis.get_scale().y
			var cs := CollisionShape3D.new()
			cs.shape = cyl
			cs.position = t.origin + Vector3(0.0, cyl.height * 0.5, 0.0)
			body.add_child(cs)

func _prepare(scene: PackedScene) -> Array:
	if scene == null:
		return []
	var inst := scene.instantiate()
	var mi := _find_mesh(inst)
	if mi == null:
		inst.free()
		return []
	var xf := Transform3D.IDENTITY
	var cur: Node = mi
	while cur is Node3D:
		xf = cur.transform * xf
		cur = cur.get_parent()
	var out := [mi.mesh, (xf * mi.mesh.get_aabb()).position.y]
	inst.free()
	return out

func _hit_ground(space: PhysicsDirectSpaceState3D, x: float, z: float) -> Dictionary:
	var to := Vector3(x, ray_top - 1000.0, z)
	var first := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, ray_top, z), to, ground_collision_mask))
	if first.is_empty():
		return {}
	var below := space.intersect_ray(PhysicsRayQueryParameters3D.create(first["position"] - Vector3.UP * 0.1, to, ground_collision_mask))
	if below:
		return {"covered": true}
	return first

func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D and node.mesh:
		return node
	for child in node.get_children():
		var found := _find_mesh(child)
		if found:
			return found
	return null
