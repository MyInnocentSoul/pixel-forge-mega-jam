extends Node

@export var wrong_emotion_replies: WrongEmotionReplies
@export var dialogues: Array[DialogueData] = []
@export var text_speed: float = 1

@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var dialogue_timer: Timer = $DialogueTimer
@onready var gauge_panel: ProgressBar = %GaugePanel
@onready var emotion_button: Button = %EmotionButton
@onready var dialogue_sound: AudioStreamPlayer = %DialogueSound
@onready var click_sound: AudioStreamPlayer = %ClickSound
@onready var click_sound_2: AudioStreamPlayer = %ClickSound2
@onready var wrong_answer: AudioStreamPlayer = %WrongAnswer

const SILENT_CHARS := " \t\r\n.,!?…:;—–-«»"
var chars_to_speak : int = 0

var current_dialogue_id : StringName = &""
var current_dialogue_num : int = 0
var dialogue_ongonig : bool = false
var show_char : float = 0.0
var show_line : int = 0
var emotion_submitted = false
var current_text : String = ""
var time : float = 0.0
var expected_emotion : StringName = &""
var wrong_reply_key : StringName = &""
var current_emotion : StringName = &"Scary"

var emotion_tag := RegEx.create_from_string(
	r"\{\s*([a-zA-Z0-9_]+)\s*,\s*([0-9]+(?:\.[0-9]+)?)\s*,\s*([a-zA-Z0-9_]+)\s*\}\s*$"
)


signal end_of_dialogue(key : StringName)

func dialogue_click() -> void:
	if (expected_emotion == &""):
		submit_emotion()
		click_sound_2.play()

func emotion_button_click() -> void:
	submit_emotion()
	click_sound.play()

func submit_emotion() -> void:
	var _do_next := false
	var _current_dialogue := dialogues[current_dialogue_num]
	var _current_line := _current_dialogue.lines[show_line]
	
	if dialogue_text.visible_ratio < 1:
		dialogue_text.visible_ratio = 1
		show_char = float(dialogue_text.get_total_character_count())
	else:
		_do_next = true
	
	print(["current_emotion",current_emotion,"expected_emotion",expected_emotion])

	if _do_next:
		if (expected_emotion == &"") or (current_emotion == expected_emotion):
			print("show_line",show_line,"_current_dialogue.lines.size()",_current_dialogue.lines.size())
			if show_line >= _current_dialogue.lines.size()-1:
				dialogue_end()
			else:
				dialogue_set_line(show_line+1)
		else:
			dialogue_set_wrong()
			wrong_answer.play()
	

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
	dialogue_params_reset()
	show_line = line
	var _raw_line : = dialogues[current_dialogue_num].lines[show_line]
	var _tag := emotion_tag.search(_raw_line)
	if _tag == null:
		current_text = _raw_line
		expected_emotion = &""
		time = 0.0
		wrong_reply_key = &""
		dialogue_timer.stop()
	else:
		current_text = _raw_line.left(_tag.get_start()).strip_edges(false, true)
		expected_emotion = _tag.get_string(1)
		time = _tag.get_string(2).to_float()
		wrong_reply_key = _tag.get_string(3)
		dialogue_timer.wait_time = time
		dialogue_timer.start()
	dialogue_text.text = current_text


func dialogue_set_wrong() -> void:
	dialogue_params_reset()
	current_text = "[shake rate=10 level=10]"+wrong_emotion_replies.replies[wrong_reply_key]+"[/shake]"
	dialogue_text.text = current_text
	expected_emotion = &""
	time = 0.0
	wrong_reply_key = &""
	dialogue_timer.stop()

func dialogue_params_reset() -> void:
	show_char = 0
	chars_to_speak = 0
	dialogue_text.visible_characters = 0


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
	dialogue_timer.timeout.connect(emotion_button_click)
	emotion_button.pressed.connect(emotion_button_click)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var _current_dialogue := dialogues[current_dialogue_num]
	var _current_line := _current_dialogue.lines[show_line]
	
	if dialogue_ongonig:
		var _show_char_was := show_char
		var _length := dialogue_text.get_total_character_count()
		var _plain_text := dialogue_text.get_parsed_text()
		show_char = clamp( show_char+text_speed*delta, 0, _length )
		dialogue_text.visible_characters = floori(show_char)
		if (show_char > _show_char_was) and (show_char < _length):
			if !(_plain_text[show_char] in SILENT_CHARS):
				chars_to_speak += 1
				if ((chars_to_speak+4) % 5 == 0):
					dialogue_sound.play()

		#print(["show_char",show_char,"dialogue_text.visible_characters",dialogue_text.visible_characters,"_current_line",_current_line])
	else:
		dialogue_text.visible_characters = 0

	if (expected_emotion != &""):
		emotion_button.visible = true
		emotion_button.text = current_emotion
		gauge_panel.visible = true
		gauge_panel.max_value = time
		gauge_panel.value = dialogue_timer.time_left
	else:
		emotion_button.visible = false
		gauge_panel.visible = false
