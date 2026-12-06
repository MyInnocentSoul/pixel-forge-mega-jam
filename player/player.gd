class_name Player
extends CharacterBody3D

@onready var head: Node3D = %Head
@onready var camera: Camera3D = %Camera3D
@onready var camera_raycast: RayCast3D = %CameraRaycast
@onready var interact_with: Label = %AimCross
@onready var player_bob: MeshInstance3D = %PlayerBob
@onready var dog_food_hold: Node3D = %DogFoodHold
@onready var logs_hold: Node3D = %LogsHold

@export var SPEED : float = 5.0
@export var JUMP_VELOCITY : float = 4.5
@export var CAN_JUMP : bool = false
@export var AIM_X := 0.70
const move_lerp : float = 10


var speed_current : float = 0.0
var direction : Vector3 = Vector3.ZERO
var raycast_target : Node3D = null
var can_interact : bool = false

func _ready() -> void:
	player_bob.visible = false
	get_viewport().size_changed.connect(_update_camera_framing)
	_update_camera_framing()
	dog_food_hold.visible = false
	logs_hold.visible = false


#input до интерфейса, unhandled_input после интерфейса
func _input(event: InputEvent) -> void:
	#перемещение камеры мышкой
	if event is InputEventMouseMotion:
		if Global.gamemode == Global.GAMEMODE.WALK:
			var _mouse_sens = Global.mouse_sens * -0.005
			rotate_y(event.relative.x * _mouse_sens)
			head.rotate_x(event.relative.y * _mouse_sens)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80),deg_to_rad(80))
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
		else:
			Global.dialogue_system.dialogue_click()

		

func _physics_process(delta: float) -> void:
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

	#чек скорости
	if (_input_dir.length() > 0):
		speed_current = lerp(speed_current,SPEED,move_lerp*delta)
	else:
		speed_current = lerp(speed_current,0.0,move_lerp*delta*2)
	if direction:
		velocity.x = direction.x * speed_current
		velocity.z = direction.z * speed_current
	else:
		velocity.x = 0
		velocity.z = 0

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
	logs_hold.visible = true

func throw_logs() -> void:
	logs_hold.visible = false


func pick_dog_food() -> void:
	dog_food_hold.visible = true

func throw_dog_food() -> void:
	dog_food_hold.visible = false
