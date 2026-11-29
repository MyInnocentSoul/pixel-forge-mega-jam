extends Node

signal objective_changed

var checking : bool = false
var event_current : int = 0
var things_done: Dictionary[StringName, bool] = {}

@onready var timer: Timer = $EventsCheckTimer
@onready var debug_label: Label = %DebugLabel

class StoryEvent:
	var id: StringName
	var objective: String
	var condition: Callable
	var on_complete: Callable

	func _init(
		step_id: StringName,
		step_objective: String,
		completion_condition: Callable,
		completion_action: Callable = Callable(),
	) -> void:
		id = step_id
		objective = step_objective
		condition = completion_condition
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
		&"door_intro",
		"Поговорить с NPC за дверью",
		has_fact.bind(&"door_intro"),
	),
	StoryEvent.new(
		&"find_shovel",
		"Найти лопату",
		has_fact.bind(&"shovel_picked_up"),
	),
]


func report_thing(id: StringName) -> void:
	things_done[id] = true
	check_current_step()


func has_fact(id: StringName) -> bool:
	return things_done.has(id)


func check_current_step() -> void:
	if checking:
		return

	checking = true
	var previous_index := event_current

	while event_current < events.size():
		var step := events[event_current]
		if not step.condition.call():
			break

		if step.on_complete.is_valid():
			step.on_complete.call()

		event_current += 1

	checking = false

	if event_current != previous_index:
		objective_changed.emit()
	
	debug_label.text = "event_current: "+str(event_current)+"\nobjective: "+events[event_current].objective

func _ready() -> void:
	timer.timeout.connect(check_current_step)
	timer.start(1.0)