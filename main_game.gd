extends Node

const LEVEL_PATH := "res://level/game_level.tscn"
const START_VIEW_DIRECTIONS := 8

@onready var level_loader: Node = $LevelLoader
@onready var boot_screen: CanvasLayer = $BootScreen
@onready var boot_status: Label = %BootStatus
@onready var continue_button: Button = %ContinueButton
@onready var dialogue_system = %DialogueSystem
@onready var ambient_sound: AudioStreamPlayer = $AmbientSound


func _ready() -> void:
	boot_screen.show()
	var has_renderer := DisplayServer.get_name() != "headless"
	if has_renderer:
		await RenderingServer.frame_post_draw
		await get_tree().process_frame

	var level_scene := ResourceLoader.load(LEVEL_PATH, "PackedScene") as PackedScene
	var level := level_scene.instantiate()

	if OS.has_feature("web"):
		boot_status.text = "Preparing audio..."
		await _prepare_audio_samples(level)
	ambient_sound.play()
	level_loader.add_child(level)

	if has_renderer:
		boot_status.text = "Preparing graphics..."
		await _warm_up_graphics(level)

	continue_button.disabled = false
	boot_screen.hide()


func _prepare_audio_samples(level: Node) -> void:
	# The project setting uses 1 for Sample, independently of the player enum.
	var default_is_sample: bool = ProjectSettings.get_setting_with_override(
		"audio/general/default_playback_type"
	) == 1
	for player_type in [&"AudioStreamPlayer", &"AudioStreamPlayer2D", &"AudioStreamPlayer3D"]:
		var audio_players := find_children("*", player_type, true, false)
		audio_players.append_array(level.find_children("*", player_type, true, false))
		for audio_player in audio_players:
			var playback_type: int = audio_player.get("playback_type")
			if playback_type == AudioServer.PLAYBACK_TYPE_DEFAULT and default_is_sample:
				playback_type = AudioServer.PLAYBACK_TYPE_SAMPLE
			if playback_type != AudioServer.PLAYBACK_TYPE_SAMPLE:
				continue

			var stream := audio_player.get("stream") as AudioStream
			if stream != null and stream.can_be_sampled() and not AudioServer.is_stream_registered_as_sample(stream):
				await get_tree().process_frame
				AudioServer.register_stream_as_sample(stream)


func _warm_up_graphics(level: Node) -> void:
	var particles := level.get_node("Player/GPUParticles3D") as GPUParticles3D
	var particle_process_mode := particles.process_mode
	particles.process_mode = Node.PROCESS_MODE_ALWAYS
	await dialogue_system.warm_up_display()
	particles.process_mode = particle_process_mode

	var camera := get_viewport().get_camera_3d()
	var start_view := camera.transform
	for direction in range(1, START_VIEW_DIRECTIONS):
		var yaw := TAU * direction / START_VIEW_DIRECTIONS
		camera.transform = start_view.rotated_local(Vector3.UP, yaw)
		camera.reset_physics_interpolation()
		await RenderingServer.frame_post_draw
	camera.transform = start_view
	camera.reset_physics_interpolation()

	var lanterns := level.get_node("TempTestWorld/LanternsController") as LanternsController
	await lanterns.warm_up_display(camera)
	await RenderingServer.frame_post_draw
