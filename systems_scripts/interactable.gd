extends Node3D

## Зона взаимодействия: показывает подсказку, когда игрок рядом,
## и переключает состояние по нажатию действия "action" (клавиша E).

@export var prompt_text := "Нажми E"
@export var radius := 2.5
signal toggled(on: bool)


var _player_near := false
var _on := false
var _label: Label3D


func _ready() -> void:
	# Радиус обнаружения игрока
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	area.add_child(shape)
	add_child(area)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

	# Всплывающая надпись над объектом
	_label = Label3D.new()
	_label.text = prompt_text
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.pixel_size = 0.004
	_label.font_size = 48
	_label.outline_size = 12
	_label.position.y = 1.8
	_label.visible = false
	add_child(_label)


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		_player_near = true
		_label.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D:
		_player_near = false
	_label.visible = _player_near


func _unhandled_input(event: InputEvent) -> void:
	if _player_near and event.is_action_pressed("action"):
		_toggle()


func _toggle() -> void:
	_on = not _on
	toggled.emit(_on)
	if _on:
		_label.text = "Работает"
	else:
		_label.text = prompt_text
