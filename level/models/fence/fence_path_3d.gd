extends Path3D

@export var section_scene: PackedScene
@export var section_length := 2.0


func _ready() -> void:
	if curve == null or section_scene == null or section_length <= 0.0:
		return

	var path_length := curve.get_baked_length()
	if is_zero_approx(path_length):
		return

	var section_count := maxi(3, roundi(path_length / section_length))
	var spacing := path_length / section_count

	for i in range(section_count):
		var start := curve.sample_baked(i * spacing)
		var end := curve.sample_baked((i + 1) * spacing)
		var direction := end - start
		var span := Vector2(direction.x, direction.z).length()

		if is_zero_approx(span):
			continue

		var section := section_scene.instantiate() as Node3D
		section.position = start.lerp(end, 0.5)
		section.rotation.y = atan2(-direction.z, direction.x)
		section.scale.x *= span / section_length
		add_child(section)