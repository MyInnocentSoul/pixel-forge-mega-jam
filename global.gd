extends Node

enum GAMEMODE {
	WALK,
	DIALOGUE,
	PAUSE,
}

var gamemode = GAMEMODE.WALK:
    set(value):
        match value:
            GAMEMODE.WALK:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            GAMEMODE.DIALOGUE:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
            GAMEMODE.PAUSE:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        gamemode = value
        print(["gamemode changed to: ",gamemode])

var mouse_sens : float = 1.0

var event_system = null
var dialogue_system = null

func _ready() -> void:
    gamemode = GAMEMODE.WALK