extends Node

@onready var level_loader: Node = $LevelLoader

const LEVEL_UID := "uid://c03c6xyp21v02"
var loaded_level : Node3D = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_level()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func load_level() -> void:
	if loaded_level != null:
		loaded_level.queue_free()
		loaded_level = null
		await get_tree().process_frame

	var _level_scene : PackedScene = ResourceLoader.load(LEVEL_UID) as PackedScene
	if _level_scene == null:
		push_error("Could not find level scene: " + LEVEL_UID)
		return
	
	loaded_level = _level_scene.instantiate()
	if loaded_level == null:
		push_error("Level loading error idk why, script main_game.gd")
		return

	level_loader.add_child(loaded_level)
	
