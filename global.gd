extends Node

enum GAMEMODE {
	WALK,
	DIALOGUE,
	PAUSE,
	CUTSCENE,
}

var mouse_sens : float = 1.0

var volume_master : float = 50:
    set(value):
        var _master_bus := AudioServer.get_bus_index(&"Master")
        AudioServer.set_bus_volume_linear(_master_bus, value/100)
        volume_master = value
var volume_sound : float = 50:
    set(value):
        var _sound_bus := AudioServer.get_bus_index(&"SFX")
        AudioServer.set_bus_volume_linear(_sound_bus, value/100)
        volume_sound = value
var volume_music : float = 50:
    set(value):
        var _music_bus := AudioServer.get_bus_index(&"Music")
        AudioServer.set_bus_volume_linear(_music_bus, value/100)
        volume_music = value
var volume_speech : float = 50:
    set(value):
        var _speech_bus := AudioServer.get_bus_index(&"Speech")
        AudioServer.set_bus_volume_linear(_speech_bus, value/100)
        volume_speech = value

signal gamemode_changed
var gamemode = GAMEMODE.WALK:
    set(value):
        match value:
            GAMEMODE.WALK:
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
                get_tree().paused = false
            GAMEMODE.DIALOGUE:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
                get_tree().paused = false
            GAMEMODE.PAUSE:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
                get_tree().paused = true
        gamemode = value
        gamemode_changed.emit()
        print(["gamemode changed to: ",gamemode])

var event_system = null
var dialogue_system = null

func _ready() -> void:
    gamemode = GAMEMODE.WALK
