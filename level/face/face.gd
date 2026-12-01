class_name FaceController
extends Node2D

signal face_changed
signal emotion_read(emotion: String, confidence: float)

@export var limits: Dictionary = {
	"BrowL":   Vector2(4, 20),
	"BrowR":   Vector2(4, 20),
	"CornerL": Vector2(10, 18),
	"CornerR": Vector2(10, 18),
	"LidL":    Vector2(2, 3),
	"LidR":    Vector2(2, 3),
	"MouthUp": Vector2(8, 8),
	"MouthDown": Vector2(8, 8),
}

@export var limits_down: Dictionary = {
	"BrowL":   Vector2(2, 12),
	"BrowR":   Vector2(2, 12),
	"CornerL": Vector2(4, 12),
	"CornerR": Vector2(4, 12),
	"LidL":    Vector2(2, 16),
	"LidR":    Vector2(2, 16),
	"MouthUp": Vector2(8, 8),
	"MouthDown": Vector2(8, 8),
}

@export var smile_threshold := 5.0
@export var frown_threshold := 5.0
@export var brow_sad_weight := 0.5
@export var dead_zone := 2.0

var _rest_poses: Dictionary = {}
var _dragging: Area2D = null
var _drag_offset := Vector2.ZERO

enum Emotion { NEUTRAL, JOY, SADNESS }

var joy_score := 0.0
var sad_score := 0.0

var _parts: Array[Area2D] = []

func _ready() -> void:
	for child in get_children():
		if child is Area2D:
			var zone := child as Area2D
			var sprite := zone.get_child(0) as Sprite2D
			if sprite == null:
				push_warning("У зоны %s нет Sprite2D-ребёнка" % zone.name)
				continue
			_parts.append(zone)
			_rest_poses[zone.name] = sprite.position
			zone.input_event.connect(_on_zone_input_event.bind(zone))

func _on_zone_input_event(_viewport: Node, event: InputEvent, _shape_idx: int, zone: Area2D) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_dragging = zone
			var sprite := zone.get_child(0) as Sprite2D
			_drag_offset = sprite.global_position - get_global_mouse_position()
			face_changed.emit()
		else:
			_dragging = null

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed and _dragging != null:
			_dragging = null
			face_changed.emit()

func _process(_delta: float) -> void:
	if _dragging == null:
		return
	var sprite := _dragging.get_child(0) as Sprite2D
	var target := get_global_mouse_position() + _drag_offset
	var local := _dragging.to_local(target)
	var rest := _rest_poses[_dragging.name] as Vector2
	var up := limits.get(_dragging.name, Vector2.ZERO) as Vector2
	var down := limits_down.get(_dragging.name, Vector2.ZERO) as Vector2
	var offset := local - rest
	offset.x = clampf(offset.x, -down.x, up.x)
	offset.y = clampf(offset.y, -up.y, down.y)
	sprite.position = rest + offset
	face_changed.emit()

func _part_pos(part_name: String) -> Vector2:
	for zone in _parts:
		if zone.name == part_name:
			var sprite := zone.get_child(0) as Sprite2D
			return sprite.position
	return _rest_poses.get(part_name, Vector2.ZERO) as Vector2

func classify() -> Emotion:
	joy_score = 0.0
	sad_score = 0.0

	var cl := _part_pos("CornerL") - (_rest_poses.get("CornerL", Vector2.ZERO) as Vector2)
	var cr := _part_pos("CornerR") - (_rest_poses.get("CornerR", Vector2.ZERO) as Vector2)
	var corners_up := -(cl.y + cr.y) * 0.5
	var corners_down := (cl.y + cr.y) * 0.5

	if corners_up > smile_threshold:
		joy_score += corners_up * 2.0
	if corners_down > frown_threshold:
		sad_score += corners_down * 2.0

	var width := absf((_part_pos("CornerL") - _part_pos("CornerR")).x)
	var rest_width := absf(((_rest_poses.get("CornerL", Vector2.ZERO) as Vector2) - (_rest_poses.get("CornerR", Vector2.ZERO) as Vector2)).x)
	if width > rest_width + 4.0:
		joy_score += (width - rest_width)

	var bl := _part_pos("BrowL") - (_rest_poses.get("BrowL", Vector2.ZERO) as Vector2)
	var br := _part_pos("BrowR") - (_rest_poses.get("BrowR", Vector2.ZERO) as Vector2)
	var brows_up := -(bl.y + br.y) * 0.5
	if brows_up > 3.0:
		sad_score += brows_up * brow_sad_weight

	if joy_score > sad_score + dead_zone:
		return Emotion.JOY
	elif sad_score > joy_score + dead_zone:
		return Emotion.SADNESS
	return Emotion.NEUTRAL

func read_emotion() -> void:
	var emotion := classify()
	var confidence := 0.0
	var total := joy_score + sad_score
	if total > 0.0:
		confidence = absf(joy_score - sad_score) / total
	match emotion:
		Emotion.JOY:
			emotion_read.emit("joy", confidence)
		Emotion.SADNESS:
			emotion_read.emit("sadness", confidence)
		_:
			emotion_read.emit("neutral", confidence)

func reset_face() -> void:
	for zone in _parts:
		var sprite := zone.get_child(0) as Sprite2D
		sprite.position = _rest_poses[zone.name] as Vector2
