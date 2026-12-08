class_name Player
extends CharacterBody3D

@onready var head: Node3D = %Head
@onready var camera: Camera3D = %Camera3D
@onready var camera_raycast: RayCast3D = %CameraRaycast
@onready var interact_with: Label = %AimCross
@onready var player_bob: MeshInstance3D = %PlayerBob
@onready var dog_food_hold: Node3D = %DogFoodHold
@onready var logs_hold: Node3D = %LogsHold
@onready var eyes: Node3D = %Eyes
@onready var step_sound_player: AudioStreamPlayer = %StepSoundPlayer
@onready var pick_item_player: AudioStreamPlayer = %PickItemPlayer
@onready var trhow_item_player: AudioStreamPlayer = %TrhowItemPlayer

@export var SPEED : float = 5.0
@export var JUMP_VELOCITY : float = 4.5
@export var CAN_JUMP : bool = false
@export var AIM_X := 0.70
const move_lerp : float = 10

@export var head_bob_lerp : float = 10
@export var head_bob_speed : float = 14.0
@export var head_bob_intencity_x : float = 0.1
@export var head_bob_intencity_y : float = 0.1
var head_bob_vector : Vector2 = Vector2.ZERO
var head_bob_ind : float = 0.0
var head_bob_noise := FastNoiseLite.new()
var head_bob_dir : int = 1

var speed_current : float = 0.0
var direction : Vector3 = Vector3.ZERO
var raycast_target : Node3D = null
var can_interact : bool = false

var dialogue_focus: Node3D

func _ready() -> void:
	player_bob.visible = false
	get_viewport().size_changed.connect(_update_camera_framing)
	_update_camera_framing()
	dog_food_hold.visible = false
	logs_hold.visible = false
	head_bob_noise.frequency = 0.06
	floor_max_angle = deg_to_rad(55.0)


#input до интерфейса, unhandled_input после интерфейса
func _input(event: InputEvent) -> void:
	#перемещение камеры мышкой
	if event is InputEventMouseMotion:
		if Global.gamemode == Global.GAMEMODE.WALK:
			var _mouse_sens = Global.mouse_sens * -0.005
			rotate_y(event.relative.x * _mouse_sens)
			head.rotate_x(event.relative.y * _mouse_sens)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-35),deg_to_rad(40))
	#сделать кнопку паузы, чтобы поймать/вернуть курсор
	if event.is_action_pressed("Pause"):
		if Global.gamemode == Global.GAMEMODE.WALK:
			Global.gamemode = Global.GAMEMODE.PAUSE
			get_viewport().set_input_as_handled()
		elif Global.gamemode == Global.GAMEMODE.PAUSE:
			Global.gamemode = Global.GAMEMODE.WALK
			get_viewport().set_input_as_handled()
	#клик действия
	if event.is_action_pressed("action"):
		if Global.gamemode == Global.GAMEMODE.WALK:
			if can_interact:
				raycast_target.interact(self)
				get_viewport().set_input_as_handled()
		elif Global.gamemode == Global.GAMEMODE.DIALOGUE:
			Global.dialogue_system.dialogue_click()

		

func _physics_process(delta: float) -> void:
	#камера при диалоге
	_update_dialogue_focus(delta)

	#гравитация
	if not is_on_floor():
		velocity += get_gravity() * delta

	#кнопка прыжка
	if CAN_JUMP and Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	#чек направления
	var _input_dir := Input.get_vector("left", "right", "up", "down")
	if Global.gamemode != Global.GAMEMODE.WALK:
		_input_dir = Vector2.ZERO
	var _check_direction = (transform.basis * Vector3(_input_dir.x, 0, _input_dir.y)).normalized()
	if (_check_direction.length() > 0.0):
		direction = _check_direction
	var _tries_to_walk = (_input_dir.length() > 0)

	#чек скорости
	if _tries_to_walk:
		speed_current = lerp(speed_current,SPEED,move_lerp*delta)
	else:
		speed_current = lerp(speed_current,0.0,move_lerp*delta*2)
	if direction:
		velocity.x = direction.x * speed_current
		velocity.z = direction.z * speed_current
	else:
		velocity.x = 0
		velocity.z = 0

	#шаги
	if _tries_to_walk:
		head_bob_ind += head_bob_speed * delta
	else:
		head_bob_ind = 0.0
	var _strength_noise := head_bob_noise.get_noise_1d(head_bob_ind)
	var _timing_noise := head_bob_noise.get_noise_1d(head_bob_ind + 100.0)
	var _strength := 1.0 + _strength_noise * 0.5
	var _phase := head_bob_ind + _timing_noise * 0.2
	head_bob_vector.x = sin(_phase*0.5+0.5) * _strength
	var _head_bob_y_was = head_bob_vector.y
	head_bob_vector.y = sin(_phase) * _strength
	if _tries_to_walk:
		eyes.position.y = lerp(eyes.position.y, head_bob_vector.y*head_bob_intencity_y, delta*head_bob_lerp)
		eyes.position.x = lerp(eyes.position.x, head_bob_vector.x*head_bob_intencity_x, delta*head_bob_lerp)
		if (head_bob_dir < 0) and (head_bob_vector.y > _head_bob_y_was) and (_head_bob_y_was < 0):
			step_sound_player.play()
	else:
		eyes.position.y = lerp(eyes.position.y, 0.0, delta*head_bob_lerp)
		eyes.position.x = lerp(eyes.position.x, 0.0, delta*head_bob_lerp)
	head_bob_dir = sign(head_bob_vector.y - _head_bob_y_was)

	#реальное движение
	move_and_slide()

	#чек рейкаста
	raycast_target = camera_raycast.get_collider() as Node3D
	can_interact = false
	if (raycast_target != null):
		if raycast_target.has_method(&"interact"):
			if raycast_target.has_method(&"can_interact"):
				can_interact = raycast_target.can_interact()
			else:
				can_interact = true
	
	if Global.gamemode == Global.GAMEMODE.WALK:
		interact_with.visible = can_interact
	else:
		interact_with.visible = false


func set_dialogue_focus(target: Node3D) -> void:
	dialogue_focus = target

func _update_dialogue_focus(delta: float) -> void:
	if Global.gamemode == Global.GAMEMODE.WALK:
		dialogue_focus = null
		return

	if Global.gamemode != Global.GAMEMODE.DIALOGUE or not is_instance_valid(dialogue_focus):
		return

	var to_target := dialogue_focus.global_position - camera.global_position
	var horizontal_distance := Vector2(to_target.x, to_target.z).length()
	var weight := 1.0 - exp(-10.0 * delta)

	if horizontal_distance > 0.001:
		var target_yaw := atan2(-to_target.x, -to_target.z)
		global_rotation.y = lerp_angle(global_rotation.y, target_yaw, weight)

	var target_pitch := atan2(to_target.y, horizontal_distance)
	target_pitch = clampf(target_pitch, deg_to_rad(-35.0), deg_to_rad(40.0))
	head.rotation.x = lerp_angle(head.rotation.x, target_pitch, weight)


#перенастроить положение камеры, чтобы сместить её центр
func _update_camera_framing() -> void:
	var _viewport_size := get_viewport().get_visible_rect().size
	var _near_height := 2.0 * camera.near * tan(deg_to_rad(camera.fov) / 2.0)
	var _near_width := _near_height * _viewport_size.aspect()
	var _offset := Vector2((0.5 - AIM_X) * _near_width, 0.0)
	camera.set_frustum(_near_height, _offset, camera.near, camera.far)
	interact_with.anchor_left = AIM_X
	interact_with.anchor_right = AIM_X


func pick_logs() -> void:
	pick_item_player.play()
	logs_hold.visible = true

func throw_logs() -> void:
	logs_hold.visible = false
	trhow_item_player.play()


func pick_dog_food() -> void:
	pick_item_player.play()
	dog_food_hold.visible = true

func throw_dog_food() -> void:
	dog_food_hold.visible = false
	trhow_item_player.play()
