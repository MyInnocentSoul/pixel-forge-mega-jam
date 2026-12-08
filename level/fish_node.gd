extends Node3D

@export var bob_height: float = 0.25
@export var side_drift: float = 0.10
@export var wave_frequency: float = 0.32
@export var pitch_degrees: float = 4.0
@export var roll_degrees: float = 6.0

var _rest_transforms: Dictionary[Node3D, Transform3D] = {}
var _elapsed: float = 0.0


func _ready() -> void:
	for child in get_children():
		var fish := child as Node3D
		if fish == null:
			continue

		_rest_transforms[fish] = fish.transform


func _process(delta: float) -> void:
	_elapsed += delta
	var wave_time := _elapsed * TAU * wave_frequency

	for fish in _rest_transforms:
		if not is_instance_valid(fish):
			continue

		var rest: Transform3D = _rest_transforms[fish]
		var phase := wave_time + rest.origin.x * 0.22 + rest.origin.z * 0.14

		var offset := Vector3(
			cos(phase) * side_drift,
			sin(phase) * bob_height,
			0.0
		)
		var tilt := Basis.from_euler(Vector3(
			cos(phase) * deg_to_rad(pitch_degrees),
			0.0,
			sin(phase) * deg_to_rad(roll_degrees)
		))

		fish.transform = Transform3D(tilt * rest.basis, rest.origin + offset)
