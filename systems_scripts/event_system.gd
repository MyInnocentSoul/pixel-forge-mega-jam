extends Node

signal objective_changed

var checking : bool = false
var event_current : int = 0
var facts_done: Dictionary[StringName, bool] = {}

@onready var timer: Timer = $EventsCheckTimer
@onready var debug_label: Label = %DebugLabel

class StoryEvent:
	var id: StringName
	var objective: String
	var on_complete: Callable

	func _init(
		step_id: StringName,
		step_objective: String,
		completion_action: Callable = Callable(),
	) -> void:
		id = step_id
		objective = step_objective
		on_complete = completion_action

var events: Array[StoryEvent] = [
	#пока просто примеры как заполнять
	#StoryEvent.new(
	#	&"door_intro", # id ивента в текстовом виде, начинается с &
	#	"Поговорить с NPC за дверью", # текст для отображения игроку
	#	has_fact.bind(&"door_intro"), # привязываем вызов функции с аргументом
	#	some_function.bind(argument), # привязываем вызов функции с аргументом
	#),
	StoryEvent.new(
		&"test",
		"Потрогай сферу круглую прикольную",
	),
	StoryEvent.new(
		&"test2",
		"Найти лопату",
	),
]


func report_fact(id: StringName) -> void:
	facts_done[id] = true
	check_current_step()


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

		if _event.on_complete.is_valid():
			_event.on_complete.call()

		event_current += 1

	checking = false

	if event_current != _previous_index:
		objective_changed.emit()
	
	debug_label.text = "event_current: "+str(event_current)+"\nobjective: "+events[event_current].objective

func _ready() -> void:
	Global.event_system = self
	timer.timeout.connect(check_current_step)
	timer.start(1.0)
