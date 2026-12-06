extends Node

var checking : bool = false
var event_current : int = 0
var facts_done: Dictionary[StringName, bool] = {}

@onready var timer: Timer = $EventsCheckTimer
@onready var goal: Label = %Goal

@export var events: Array[StoryEvent] = []



func report_fact(id: StringName) -> void:
	facts_done[id] = true
	check_current_step()
	print(["fact reported: ",id])


func has_fact(id: StringName) -> bool:
	return facts_done.has(id)


func check_current_step() -> void:
	if checking:
		return

	checking = true
	var _previous_index := event_current

	while event_current < events.size():
		var _event := events[event_current]
		if !has_fact(_event.id):
			break

		match _event.completion_action:
				_event.CompletionAction.TURN_ON_LIGHTS:
					print("lights function does not exist yet")

		event_current += 1

	checking = false
	
	if event_current < events.size():
		goal.text = "to do: "+events[event_current].objective
	else:
		goal.text = "to do: no objectives left"

func _ready() -> void:
	Global.event_system = self
	timer.timeout.connect(check_current_step)
	timer.start(1.0)
