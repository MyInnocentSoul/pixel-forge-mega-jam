extends Node2D

const FACE_SIZE := Vector2(213.0, 360.0)
const BROW_CENTER := Vector2(122.0, 149.0)
const FOREHEAD_TOP := 111.0
const BROW_GRAB_RADIUS := 55.0
const JAW_CENTER := Vector2(108.0, 265.0)
const JAW_GRAB_RADIUS := 38.0
const UPPER_LIP_PIVOT := Vector2(101.0, 224.0)
const UPPER_LIP_LEFT := Vector2(72.0, 224.0)
const UPPER_LIP_RIGHT := Vector2(130.0, 224.0)
const UPPER_LIP_PINNED_HALF_WIDTH := 9.0
const JAW_LIP_CORNER_BLEND_WIDTH := 8.0
const LOWER_LIP_PIVOT := Vector2(101.0, 239.0)
const LOWER_LIP_GRID_TOP := 230.0
const LOWER_LIP_GRID_BOTTOM := 300.0
const LIP_GRAB_RADIUS := 20.0
const LIP_GRID_LEFT := 50.0
const LIP_GRID_RIGHT := 160.0
const LIP_GRID_TOP := 212.0
const LIP_GRID_BOTTOM := 236.0
const LIP_GRID_STEP := 2.0
const BROW_LIMIT_UP := 15.0
const BROW_LIMIT_DOWN := 10.0
const JAW_LIMIT_UP := 7.0
const JAW_LIMIT_DOWN := 15.0
const LIP_X_LIMIT := 10.0
const LIP_Y_LIMIT := 12.0
const STATE_THRESHOLD := 3.0
const IDLE_FACE_STEP := 1.0 / 10.0

@export var sway_amplitude: float = 3.0
@export var sway_frequency: float = 0.3
@export var sway_noise_amplitude: float = 1.2
var _sway_center: Vector2
var _sway_offset_x: float = 0.0
var _sway_time: float = 0.0
var _sway_noise := FastNoiseLite.new()
var _idle_face_time := 0.0
var _idle_face_accumulator := 0.0

@onready var brow_rig: Node2D = $BrowRig
@onready var jaw: Sprite2D = $Jaw
@onready var chin: Sprite2D = $Chin
@onready var upper_lip_mesh: MeshInstance2D = $UpperLipMesh
@onready var lower_lip_mesh: MeshInstance2D = $LowerLipMesh
@onready var red_eyes: Node2D = $RedEyes

const UPPER_LIP_TEXTURE: Texture2D = preload("uid://4t1wneje1qhx")
const LOWER_LIP_TEXTURE: Texture2D = preload("uid://jc0oge0icywj")
const LIP_SHADER_CODE := "shader_type canvas_item;\nuniform sampler2D lip_texture : source_color;\nvoid fragment() {\n\tCOLOR = texture(lip_texture, UV);\n}\n"

var _brow_offset := Vector2.ZERO
var _jaw_offset := Vector2.ZERO
var _upper_left_offset := Vector2.ZERO
var _upper_right_offset := Vector2.ZERO
var _drag_feature := ""
var _drag_start := Vector2.ZERO
var _drag_origin := Vector2.ZERO
var _upper_lip_data: Dictionary = {}
var _lower_lip_data: Dictionary = {}


func _ready() -> void:
	_sway_center = position
	_sway_noise.frequency = 0.65
	_sway_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	#scale = Vector2(1.8, 1.8)
	get_viewport().size_changed.connect(_center_face)
	#_center_face()
	_upper_lip_data = _build_lip_mesh(upper_lip_mesh, UPPER_LIP_TEXTURE, LIP_GRID_TOP, LIP_GRID_BOTTOM)
	_lower_lip_data = _build_lip_mesh(lower_lip_mesh, LOWER_LIP_TEXTURE, LOWER_LIP_GRID_TOP, LOWER_LIP_GRID_BOTTOM)
	Global.gamemode_changed.connect(_update_red_eyes)
	_update_red_eyes()
	_apply_offsets()


func _center_face() -> void:
	_sway_center = (get_viewport_rect().size - FACE_SIZE * scale) * 0.5
	position = _sway_center + Vector2(_sway_offset_x, 0.0)

func _update_red_eyes() -> void:
	red_eyes.visible = Global.gamemode == Global.GAMEMODE.CUTSCENE

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drag_feature = _pick_feature(to_local(get_global_mouse_position()))
			if not _drag_feature.is_empty():
				_drag_start = to_local(get_global_mouse_position())
				_drag_origin = _get_feature_offset(_drag_feature)
				get_viewport().set_input_as_handled()
		elif not _drag_feature.is_empty():
			_drag_feature = ""
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and not _drag_feature.is_empty():
		var delta := to_local(get_global_mouse_position()) - _drag_start
		var target := _drag_origin + delta
		match _drag_feature:
			"brows":
				_brow_offset.y = clampf(target.y, -BROW_LIMIT_UP, BROW_LIMIT_DOWN)
			"jaw":
				_jaw_offset.y = clampf(target.y, -JAW_LIMIT_UP, JAW_LIMIT_DOWN)
			"upper_left":
				#_upper_left_offset.x = clampf(target.x, -LIP_X_LIMIT, 0.0)
				_upper_left_offset.y = clampf(target.y, -LIP_Y_LIMIT, LIP_Y_LIMIT)
			"upper_right":
				#_upper_right_offset.x = clampf(target.x, 0.0, LIP_X_LIMIT)
				_upper_right_offset.y = clampf(target.y, -LIP_Y_LIMIT, LIP_Y_LIMIT)
		_apply_offsets()
		get_viewport().set_input_as_handled()


func _get_feature_offset(feature: String) -> Vector2:
	match feature:
		"brows":
			return _brow_offset
		"jaw":
			return _jaw_offset
		"upper_left":
			return _upper_left_offset
		"upper_right":
			return _upper_right_offset
	return Vector2.ZERO


func _pick_feature(point: Vector2) -> String:
	var best_feature := ""
	var best_distance := INF
	var brow_distance := point.distance_to(BROW_CENTER + _brow_offset)
	if brow_distance <= BROW_GRAB_RADIUS:
		best_feature = "brows"
		best_distance = brow_distance
	var jaw_distance := point.distance_to(JAW_CENTER + _jaw_offset)
	if jaw_distance <= JAW_GRAB_RADIUS and jaw_distance < best_distance:
		best_feature = "jaw"
		best_distance = jaw_distance
	var left_distance := point.distance_to(UPPER_LIP_LEFT + _upper_left_offset)
	if left_distance <= LIP_GRAB_RADIUS and left_distance < best_distance:
		best_feature = "upper_left"
		best_distance = left_distance
	var right_distance := point.distance_to(UPPER_LIP_RIGHT + _upper_right_offset)
	if right_distance <= LIP_GRAB_RADIUS and right_distance < best_distance:
		best_feature = "upper_right"
	return best_feature


func _idle_y(feature: String, noise_channel: float, amplitude: float) -> float:
	if _drag_feature == feature:
		return 0.0

	return _sway_noise.get_noise_1d(_idle_face_time + noise_channel) * amplitude


func _apply_offsets() -> void:
	var brow_y := _brow_offset.y + _idle_y("brows", 10.0, 1.4)
	var jaw_y := _jaw_offset.y + _idle_y("jaw", 20.0, 0.8)

	var left := _upper_left_offset
	left.y += _idle_y("upper_left", 30.0, 1.0)

	var right := _upper_right_offset
	right.y += _idle_y("upper_right", 40.0, 1.0)

	var forehead_scale := 1.0 + brow_y / (BROW_CENTER.y - FOREHEAD_TOP)
	brow_rig.scale = Vector2(1.0, forehead_scale)
	brow_rig.position = Vector2(0, FOREHEAD_TOP * (1.0 - forehead_scale))
	jaw.position = Vector2(_jaw_offset.x, jaw_y)
	chin.position = Vector2(_jaw_offset.x, jaw_y)
	_update_lip_mesh(upper_lip_mesh, _upper_lip_data, UPPER_LIP_PIVOT, left, right, 0.0, true)
	_update_lip_mesh(lower_lip_mesh, _lower_lip_data, LOWER_LIP_PIVOT, left, right, jaw_y)


func _build_lip_mesh(mesh_instance: MeshInstance2D, texture: Texture2D, grid_top: float, grid_bottom: float) -> Dictionary:
	var columns := int((LIP_GRID_RIGHT - LIP_GRID_LEFT) / LIP_GRID_STEP)
	var rows := int((grid_bottom - grid_top) / LIP_GRID_STEP)
	var base_vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for y in range(rows + 1):
		for x in range(columns + 1):
			var px := LIP_GRID_LEFT + x * LIP_GRID_STEP
			var py := grid_top + y * LIP_GRID_STEP
			base_vertices.append(Vector2(px, py))
			uvs.append(Vector2(px / FACE_SIZE.x, py / FACE_SIZE.y))
	for y in range(rows):
		for x in range(columns):
			var top_left := y * (columns + 1) + x
			var top_right := top_left + 1
			var bottom_left := top_left + columns + 1
			var bottom_right := bottom_left + 1
			indices.append_array(PackedInt32Array([top_left, top_right, bottom_left, top_right, bottom_right, bottom_left]))

	var shader := Shader.new()
	shader.code = LIP_SHADER_CODE
	var _material := ShaderMaterial.new()
	_material.shader = shader
	_material.set_shader_parameter("lip_texture", texture)
	mesh_instance.material = _material
	return {
		"columns": columns,
		"rows": rows,
		"base_vertices": base_vertices,
		"uvs": uvs,
		"indices": indices,
	}


func _update_lip_mesh(mesh_instance: MeshInstance2D, data: Dictionary, pivot: Vector2, left_offset: Vector2, right_offset: Vector2, center_y_offset: float = 0.0, pin_upper_center: bool = false) -> void:
	var columns: int = data["columns"]
	var rows: int = data["rows"]
	var base_vertices: PackedVector2Array = data["base_vertices"]
	var vertices := PackedVector2Array()
	vertices.resize(base_vertices.size())
	for y in range(rows + 1):
		for x in range(columns + 1):
			var index := y * (columns + 1) + x
			var px := LIP_GRID_LEFT + x * LIP_GRID_STEP
			var left_weight := 0.0
			var right_weight := 0.0
			if px < pivot.x:
				var left_limit := pivot.x - UPPER_LIP_PINNED_HALF_WIDTH if pin_upper_center else pivot.x
				var left_t := clampf((left_limit - px) / (left_limit - UPPER_LIP_LEFT.x), 0.0, 1.0)
				left_weight = left_t * left_t * (3.0 - 2.0 * left_t)
			elif px > pivot.x:
				var right_limit := pivot.x + UPPER_LIP_PINNED_HALF_WIDTH if pin_upper_center else pivot.x
				var right_t := clampf((px - right_limit) / (UPPER_LIP_RIGHT.x - right_limit), 0.0, 1.0)
				right_weight = right_t * right_t * (3.0 - 2.0 * right_t)
			var jaw_t := clampf(minf(px - UPPER_LIP_LEFT.x, UPPER_LIP_RIGHT.x - px) / JAW_LIP_CORNER_BLEND_WIDTH, 0.0, 1.0)
			var jaw_weight := jaw_t * jaw_t * (3.0 - 2.0 * jaw_t)
			var displacement := left_offset * left_weight + right_offset * right_weight + Vector2(0, center_y_offset * jaw_weight)
			vertices[index] = base_vertices[index] + displacement

	var array_mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = data["uvs"]
	arrays[Mesh.ARRAY_INDEX] = data["indices"]
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh_instance.mesh = array_mesh


func get_current_expression() -> StringName:
	var brow_up := _brow_offset.y <= -STATE_THRESHOLD
	#var brow_down := _brow_offset.y >= STATE_THRESHOLD
	var jaw_open := _jaw_offset.y >= STATE_THRESHOLD*3
	var mouth_corners_y := (_upper_left_offset.y + _upper_right_offset.y) * 0.5
	var mouth_corners_down := mouth_corners_y >= STATE_THRESHOLD
	var mouth_corners_up := mouth_corners_y <= -STATE_THRESHOLD
	if jaw_open:
		if brow_up:
			return &"scared"
		else:
			return &"surprised"
	else:
		if mouth_corners_up:
			return &"happy"
		elif mouth_corners_down:
			return &"sad"
		else:
			return &"neutral"


func get_expression_values() -> Dictionary:
	return {
		"state": get_current_expression(),
		"brows_y": _brow_offset.y,
		"jaw_y": _jaw_offset.y,
		"upper_lip_left": _upper_left_offset,
		"upper_lip_right": _upper_right_offset,
	}

func _process(delta: float) -> void:
	_idle_face_time += delta
	_idle_face_accumulator += delta
	if _idle_face_accumulator >= IDLE_FACE_STEP:
		_idle_face_accumulator = fmod(_idle_face_accumulator, IDLE_FACE_STEP)
		_apply_offsets()

	if not _drag_feature.is_empty():
		return

	_sway_time += delta
	var wave := sin(_sway_time * TAU * sway_frequency) * sway_amplitude
	var noise_offset := _sway_noise.get_noise_1d(_sway_time) * sway_noise_amplitude

	_sway_offset_x = wave + noise_offset
	position.x = _sway_center.x + _sway_offset_x
