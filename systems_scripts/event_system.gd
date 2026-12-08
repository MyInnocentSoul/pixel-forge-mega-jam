extends Node

var checking : bool = false
var event_current : int = 0
var facts_done: Dictionary[StringName, bool] = {}
var target_db : float = -10
var music_fade: Tween

@onready var timer: Timer = $EventsCheckTimer
@onready var goal: Label = %Goal
@onready var music: AudioStreamPlayer = %Music

@export var events: Array[StoryEvent] = []



func report_fact(id: StringName) -> void:
	facts_done[id] = true
	check_current_step()
	target_db = -10.0
	var _db_add = 5
	if has_fact(&"shack_1"):
		target_db += _db_add;
	if has_fact(&"shack_2"):
		target_db += _db_add;
	if has_fact(&"shack_3"):
		target_db += _db_add;
	if has_fact(&"shack_4"):
		target_db += _db_add;
	fade_second_track()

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
					print("lights funЫction does not exist yet")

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


func fade_second_track() -> void:
	var tracks := music.stream as AudioStreamSynchronized
	if tracks == null:
		return

	if music_fade != null and music_fade.is_valid():
		music_fade.kill()

	var current_db := tracks.get_sync_stream_volume(1)
	var set_volume := func(db: float) -> void:
		tracks.set_sync_stream_volume(1, db)

	music_fade = create_tween()
	music_fade.tween_method(set_volume, current_db, target_db, 1.0)
