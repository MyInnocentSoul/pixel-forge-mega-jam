extends Node

@export var dialogues: Array[DialogueData] = []
@export var text_speed: float = 1

@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var dialogue_timer: Timer = $DialogueTimer
@onready var gauge_panel: ProgressBar = %GaugePanel
@onready var emotion_button: Button = %EmotionButton

var current_dialogue_id : StringName = &""
var current_dialogue_num : int = 0
var dialogue_ongonig : bool = false
var show_char : float = 0.0
var show_line : int = 0
var emotion_submitted = false
var current_text : String = ""
var time_skip : bool = false
var time : float = 0.0
var expected_emotion: String = &""

var emotion_tag := RegEx.create_from_string(
	r"\{([a-zA-Z0-9_]*),\s*([0-9]+(?:\.[0-9]+)?)\}\s*$"
)


signal end_of_dialogue(key : StringName)


func timer_end() -> void:
	time_skip = true


func dialogue_click() -> void:
	if (expected_emotion == &""):
		submit_emotion()

func submit_emotion() -> void:
	emotion_submitted = true

func start_dialogue(id : StringName) -> bool:
	if (dialogue_ongonig):
		return false
	
	current_dialogue_id = id
	for i in range(dialogues.size()):
		if dialogues[i].id == current_dialogue_id:
			current_dialogue_num = i
			break

	Global.gamemode = Global.GAMEMODE.DIALOGUE
	dialogue_ongonig = true
	dialogue_panel.visible = true
	dialogue_set_line(0)
	return true


func dialogue_set_line(line) -> void:
	show_char = 0
	show_line = line
	dialogue_text.visible_characters = 0
	var _raw_line : = dialogues[current_dialogue_num].lines[show_line]
	var _tag := emotion_tag.search(_raw_line)
	if _tag == null:
		current_text = _raw_line
		expected_emotion = &""
		time = 0.0
		dialogue_timer.stop()
	else:
		current_text = _raw_line.left(_tag.get_start()).strip_edges(false, true)
		expected_emotion = _tag.get_string(1)
		time = _tag.get_string(2).to_float()
		dialogue_timer.wait_time = time
		dialogue_timer.start()
	dialogue_text.text = current_text


func dialogue_end() -> void:
	dialogue_ongonig = false
	show_line = 0
	show_char = 0
	dialogue_text.visible_characters = 0
	dialogue_panel.visible = false
	Global.gamemode = Global.GAMEMODE.WALK
	#Global.event_system.report_fact(current_dialogue_id) #вместо этого сделал сигнал - хз зачем
	end_of_dialogue.emit(current_dialogue_id)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.dialogue_system = self
	dialogue_panel.visible = false
	end_of_dialogue.connect(Global.event_system.report_fact)
	dialogue_timer.timeout.connect(timer_end)
	emotion_button.pressed.connect(submit_emotion)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var _current_dialogue := dialogues[current_dialogue_num]
	var _current_line := _current_dialogue.lines[show_line]
	var _do_next := false
	
	if dialogue_ongonig:
		show_char = clamp( show_char+text_speed*delta, 0, _current_line.length() )
		dialogue_text.visible_characters = floori(show_char)
		#print(["show_char",show_char,"dialogue_text.visible_characters",dialogue_text.visible_characters,"_current_line",_current_line])
	else:
		dialogue_text.visible_characters = 0
	
	if time_skip:
		time_skip = false
		_do_next = true
	elif emotion_submitted:
		emotion_submitted = false
		if dialogue_text.visible_ratio < 1:
			dialogue_text.visible_ratio = 1
		else:
			_do_next = true
			
	if _do_next:
		print("show_line",show_line,"_current_dialogue.lines.size()",_current_dialogue.lines.size())
		if show_line >= _current_dialogue.lines.size()-1:
			dialogue_end()
		else:
			dialogue_set_line(show_line+1)

	if (expected_emotion != &""):
		emotion_button.visible = true
		gauge_panel.visible = true
		gauge_panel.max_value = time
		gauge_panel.value = dialogue_timer.time_left
	else:
		emotion_button.visible = false
		gauge_panel.visible = false
