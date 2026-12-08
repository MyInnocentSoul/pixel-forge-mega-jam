extends StaticBody3D

@onready var door_open_player: AnimationPlayer = $DoorOpenPlayer
@onready var cutscene_camera: Camera3D = $CutsceneCamera

var _door_open_started := false
var cutscene_start: Transform3D

func _ready() -> void:
	if is_instance_valid(Global.dialogue_system):
		Global.dialogue_system.end_of_dialogue.connect(_on_dialogue_ended)

func _switch_to_cutscene_camera() -> void:
	var player_camera := cutscene_camera.get_viewport().get_camera_3d()
	if player_camera == null or player_camera == cutscene_camera:
		return

	cutscene_start = player_camera.global_transform
	cutscene_camera.global_transform = cutscene_start

	cutscene_camera.keep_aspect = player_camera.keep_aspect
	cutscene_camera.h_offset = player_camera.h_offset
	cutscene_camera.v_offset = player_camera.v_offset
	cutscene_camera.set_frustum(
		player_camera.size,
		player_camera.frustum_offset,
		player_camera.near,
		player_camera.far
	)
	cutscene_camera.make_current()



func _on_dialogue_ended(dialogue_id: StringName) -> void:
	if dialogue_id != &"shack_1" or _door_open_started:
		return

	_door_open_started = true
	Global.gamemode = Global.GAMEMODE.CUTSCENE

	_switch_to_cutscene_camera()
	door_open_player.play(&"DoorOpen")
	door_open_player.advance(0.0)
	