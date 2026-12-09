class_name LanternsController
extends Node3D


var lanterns: Array[Node3D] = []
var lantern_path : = preload("uid://dxpreblh4pdmv").resource_path
var lanterns_enabled : = false
var toggled : = false

@export var blink_durations: Array[float] = [0.6, 0.15, 0.25, 0.1, 0.3]
@export var sound_play: AudioStreamPlayer
@export var animation_play: AnimationPlayer
var blink_tween: Tween


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		if child.scene_file_path == lantern_path:
			lanterns.append(child as Node3D)
	lanterns_disable()


func lanterns_toggle() -> void:
	if toggled:
		return
	toggled = true
	
	if (sound_play != null):
		sound_play.play()

	#if blink_tween != null and blink_tween.is_valid():
	#	blink_tween.kill()
	#	blink_tween = null
	#	lanterns_disable()

	blink_tween = create_tween()
	var _array_size = blink_durations.size()
	for i in range(_array_size):
		var set_phase: Callable
		if (i == _array_size-3):
			set_phase = lantern_effect
		elif i % 2 != 0:
			set_phase = lanterns_enable
		else:
			set_phase = lanterns_disable
		blink_tween.tween_callback(set_phase)
		blink_tween.tween_interval(blink_durations[i])
	blink_tween.tween_callback(lanterns_disable)


func lanterns_enable() -> void:
	for lantern in lanterns:
		var lights := lantern.get_node("LightsOnGroup") as Node3D
		lights.visible = true	
	lanterns_enabled = true


func lanterns_disable() -> void:
	for lantern in lanterns:
		var lights := lantern.get_node("LightsOnGroup") as Node3D
		lights.visible = false
	lanterns_enabled = false


func warm_up_display(camera: Camera3D) -> void:
	if camera == null or lanterns.is_empty():
		return

	var start_view := camera.transform
	var was_enabled := lanterns_enabled
	var bulb := lanterns[0].get_node("LightsOnGroup/LightBulb") as OmniLight3D
	var target := bulb.global_position
	camera.look_at_from_position(target + Vector3(3.0, 0.6, 4.0), target)
	camera.reset_physics_interpolation()
	lanterns_enable()

	await get_tree().process_frame
	await RenderingServer.frame_post_draw

	if not was_enabled:
		lanterns_disable()
	camera.transform = start_view
	camera.reset_physics_interpolation()


func lantern_effect() -> void:
	animation_play.play("color_effect")
	lanterns_disable()
