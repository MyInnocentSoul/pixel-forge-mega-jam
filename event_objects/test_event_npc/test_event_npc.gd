extends StaticBody3D

@export var fact_id : StringName = &"test"

@onready var knock_sound_player: AudioStreamPlayer3D = $KnockSoundPlayer
@onready var dialogue_focus: Marker3D = $DialogueFocus

# Called when the node enters the scene tree for the first time.
func interact(player : Player) -> void:
	if !Global.event_system.has_fact(&"shack_1"):
		Global.dialogue_system.start_dialogue(&"shack_1")
		player.set_dialogue_focus(dialogue_focus)
	elif !Global.event_system.has_fact(&"shack_2") and Global.event_system.has_fact(&"lights_on"):
		Global.dialogue_system.start_dialogue(&"shack_2")
		player.set_dialogue_focus(dialogue_focus)
	elif !Global.event_system.has_fact(&"shack_3") and Global.event_system.has_fact(&"dog_food_given"):
		Global.dialogue_system.start_dialogue(&"shack_3")
		player.set_dialogue_focus(dialogue_focus)
	elif !Global.event_system.has_fact(&"shack_4") and Global.event_system.has_fact(&"logs_picked"):
		Global.dialogue_system.start_dialogue(&"shack_4")
		player.set_dialogue_focus(dialogue_focus)
	knock_sound_player.play()