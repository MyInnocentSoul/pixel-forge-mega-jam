class_name LanternsController
extends Node3D


var lanterns: Array[Node3D] = []
var lantern_path : = preload("uid://dxpreblh4pdmv").resource_path
var lanterns_enabled : = false
var toggled : = false

@export var blink_durations: Array[float] = [0.6, 0.15, 0.25, 0.1, 0.3]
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

	if blink_tween != null and blink_tween.is_valid():
		blink_tween.kill()
		blink_tween = null
		lanterns_disable()

	blink_tween = create_tween()
	for i in range(blink_durations.size()):
		var set_phase: Callable
		if i % 2 == 0:
			set_phase = lanterns_enable
		else:
			set_phase = lanterns_disable
		blink_tween.tween_callback(set_phase)
		blink_tween.tween_interval(blink_durations[i])
	blink_tween.tween_callback(lanterns_disable)

	#if lanterns_enabled:
	#	lanterns_disable()
	#else:
	#	lanterns_enable()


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