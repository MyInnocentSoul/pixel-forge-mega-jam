extends Node3D

@export var generator_path: NodePath
@export var lamp_path: NodePath

# Высота лампочки
const LAMP_LIGHT_OFFSET := Vector3(0.0, 2.5, 0.0)

const INTERACTABLE_SCRIPT := "res://systems_scripts/interactable.gd"


func _ready() -> void:
	_setup_generator()


# Включение Гены
func _setup_generator() -> void:
	var inter := Node3D.new()
	inter.set_script(load(INTERACTABLE_SCRIPT))
	get_node(generator_path).add_child(inter)
	inter.toggled.connect(_on_generator_toggled)


func _on_generator_toggled(on: bool) -> void:
	var lamp := get_node(lamp_path) as Node3D

	var light := lamp.get_node("BulbLight") as OmniLight3D
	if light == null:
		light = OmniLight3D.new()
		light.name = "BulbLight"
		light.position = LAMP_LIGHT_OFFSET
		light.light_color = Color(1.0, 0.82, 0.55)
		light.omni_range = 12.0
		light.light_energy = 0.0
		light.shadow_enabled = false
		lamp.add_child(light)
	light.light_energy = 3.0 if on else 0.0
