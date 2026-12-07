extends Node2D

const FACE_SIZE := Vector2(213.0, 360.0)
const BROW_CENTER := Vector2(122.0, 149.0)
const BROW_GRAB_RADIUS := 55.0
const JAW_CENTER := Vector2(108.0, 265.0)
const JAW_GRAB_RADIUS := 38.0
#максимальное смещение
const BROW_LIMIT := 15.0
const JAW_LIMIT := 16.0
#засчитывает смещение после этого значения
const STATE_THRESHOLD := 3.0

@onready var brow_rig: Node2D = $BrowRig
@onready var jaw: Sprite2D = $Jaw

var _brow_offset := Vector2.ZERO
var _jaw_offset := Vector2.ZERO
var _drag_feature := ""
var _drag_start := Vector2.ZERO
var _drag_origin := Vector2.ZERO


func _ready() -> void:
	scale = Vector2(1.45, 1.45)
	position = (get_viewport_rect().size - FACE_SIZE * scale) * 0.5
	_apply_offsets()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_feature = _pick_feature(to_local(get_global_mouse_position()))
			if not _drag_feature.is_empty():
				_drag_start = to_local(get_global_mouse_position())
				_drag_origin = _brow_offset if _drag_feature == "brows" else _jaw_offset
				get_viewport().set_input_as_handled()
		elif not _drag_feature.is_empty():
			_drag_feature = ""
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and not _drag_feature.is_empty():
		var delta := to_local(get_global_mouse_position()) - _drag_start
		if _drag_feature == "brows":
			_brow_offset = Vector2(0, clampf(_drag_origin.y + delta.y, -BROW_LIMIT, BROW_LIMIT))
		else:
			_jaw_offset = Vector2(0, clampf(_drag_origin.y + delta.y, -JAW_LIMIT, JAW_LIMIT))
		_apply_offsets()
		get_viewport().set_input_as_handled()


func _pick_feature(point: Vector2) -> String:
	var brow_distance := point.distance_to(BROW_CENTER + _brow_offset)
	var jaw_distance := point.distance_to(JAW_CENTER + _jaw_offset)
	if brow_distance <= BROW_GRAB_RADIUS and brow_distance < jaw_distance:
		return "brows"
	if jaw_distance <= JAW_GRAB_RADIUS:
		return "jaw"
	return ""


func _apply_offsets() -> void:
	brow_rig.position = Vector2(0, _brow_offset.y)
	jaw.position = _jaw_offset


func get_current_expression() -> StringName:
	var brow_up := _brow_offset.y <= -STATE_THRESHOLD
	var brow_down := _brow_offset.y >= STATE_THRESHOLD
	var jaw_open := _jaw_offset.y >= STATE_THRESHOLD
	var jaw_closed := _jaw_offset.y <= -STATE_THRESHOLD
	if brow_up and jaw_open:
		return &"scared"
	if brow_down or jaw_closed:
		return &"sad"
	if jaw_open:
		return &"surprised"
	return &"happy"


func get_expression_values() -> Dictionary:
	return {
		"state": get_current_expression(),
		"brows_y": _brow_offset.y,
		"jaw_y": _jaw_offset.y,
	}
