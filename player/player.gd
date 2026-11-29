extends CharacterBody3D

@onready var head: Node3D = %Head
@onready var camera: Camera3D = %Camera3D
@onready var camera_raycast: RayCast3D = %CameraRaycast
@onready var interact_with: TextureRect = $PlayerGUI/InteractWith

@export var SPEED : float = 5.0
@export var JUMP_VELOCITY : float = 4.5
@export var CAN_JUMP : bool = false
const move_lerp : float = 10

var speed_current : float = 0.0
var direction : Vector3 = Vector3.ZERO
var raycast_target : Node3D = null

func _ready() -> void:
	#захватить мышь в начале
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

#input до интерфейса, unhandled_input после интерфейса
func _input(event: InputEvent) -> void:
	#перемещение камеры мышкой
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			var _mouse_sens = Global.mouse_sens * -0.005
			rotate_y(event.relative.x * _mouse_sens)
			head.rotate_x(event.relative.y * _mouse_sens)
			head.rotation.x = clamp(head.rotation.x, deg_to_rad(-80),deg_to_rad(80))
	#сделать кнопку паузы, чтобы поймать/вернуть курсор
	if event.is_action_pressed("Pause"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

#func _unhandled_input(event: InputEvent) -> void:
#	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
#		return
		

func _physics_process(delta: float) -> void:
	#гравитация
	if not is_on_floor():
		velocity += get_gravity() * delta

	#кнопка прыжка
	if CAN_JUMP and Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	#чек направления
	var _input_dir := Input.get_vector("left", "right", "up", "down")
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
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
	if (raycast_target != null):
		print("Игрок смотрит на ", raycast_target.name)
		if raycast_target.has_method(&"interact"):
			if Input.is_action_just_pressed("action"):
				raycast_target.call(&"interact")
			interact_with.visible = true
		else:
			interact_with.visible = false
	else:
		print("Игрок смотрит ни на что")
		interact_with.visible = false
