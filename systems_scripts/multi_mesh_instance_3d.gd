@tool
extends MultiMeshInstance3D

@export var tree_scene: PackedScene
@export var radius: float = 15.0
@export var count: int = 12
@export var random_offset: float = 1.5
@export var random_scale: float = 0.3
@export var trunk_radius: float = 0.25
@export var trunk_height: float = 10.0

@export var rebuild: bool = false : set = _set_rebuild

var _base_offset := Vector3.ZERO

func _set_rebuild(_v: bool) -> void:
	if tree_scene:
		_build()

func _ready() -> void:
	_build()

func _build() -> void:
	if not tree_scene:
		return
	var tree_mesh := _find_mesh(tree_scene)
	if not tree_mesh:
		return

	#убираем старые коллизии
	for child in get_children():
		if child is StaticBody3D:
			child.queue_free()

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = tree_mesh
	mm.instance_count = count

	for i in count:
		var angle := TAU * i / count
		var pos := Vector3(cos(angle), 0.0, sin(angle)) * radius
		pos.x += randf_range(-random_offset, random_offset)
		pos.z += randf_range(-random_offset, random_offset)

		var t := Transform3D(Basis.IDENTITY, pos)
		t = t.rotated(Vector3.UP, randf() * TAU)
		var scl := 1.0 + randf_range(-random_scale, random_scale)
		t = t.scaled(Vector3.ONE * scl)
		mm.set_instance_transform(i, t)

		#коллизия ствола
		var body := StaticBody3D.new()
		body.position = t * _base_offset

		var col := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = trunk_radius * scl
		cyl.height = trunk_height * scl
		col.shape = cyl
		col.position.y = cyl.height * 0.5 - 1.0
		body.add_child(col)
		add_child(body)

	multimesh = mm

func _find_mesh(scene: PackedScene) -> Mesh:
	var inst := scene.instantiate()
	var by_material := {}


	var stack: Array = [[inst, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]

		if n is MeshInstance3D and n.mesh:
			var mi := n as MeshInstance3D
			for s in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(s)
				if not by_material.has(mat):
					var st := SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					by_material[mat] = st
				by_material[mat].append_from(mi.mesh, s, xf * mi.transform)

		for c in n.get_children():
			stack.append([c, xf * (c as Node3D).transform if c is Node3D else xf])

	var merged := ArrayMesh.new()
	for mat in by_material:
		var st: SurfaceTool = by_material[mat]
		st.commit(merged)
		merged.surface_set_material(merged.get_surface_count() - 1, mat)

	#смещение ствола относительно origin модели
	var aabb := merged.get_aabb()
	_base_offset = Vector3(aabb.get_center().x, 0.0, aabb.get_center().z)

	inst.free()
	return merged
