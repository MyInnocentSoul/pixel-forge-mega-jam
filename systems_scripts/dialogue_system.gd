extends Node

@export var wrong_emotion_replies: WrongEmotionReplies
@export var dialogues: Array[DialogueData] = []
@export var text_speed: float = 1.0
@export var face_controller_path: NodePath

@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var dialogue_panel: PanelContainer = %DialoguePanel
@onready var dialogue_timer: Timer = $DialogueTimer
@onready var gauge_panel: ProgressBar = %GaugePanel
@onready var emotion_button: Button = %EmotionButton
@onready var dialogue_sound: AudioStreamPlayer = %DialogueSound
@onready var click_sound: AudioStreamPlayer = %ClickSound
@onready var click_sound_2: AudioStreamPlayer = %ClickSound2
@onready var wrong_answer: AudioStreamPlayer = %WrongAnswer
@onready var face_controller: Node = get_node_or_null(face_controller_path)
@onready var emotion_current: Label = %EmotionCurrent
@onready var tip: TextureRect = %Tip

const SILENT_CHARS := " \t\r\n.,!?…:;—–-«»"

var chars_to_speak: int = 0
var current_dialogue_id: StringName = &""
var current_dialogue_num: int = 0
var dialogue_ongonig: bool = false
var show_char: float = 0.0
var show_line: int = 0
var emotion_submitted := false
var current_text: String = ""
var time: float = 0.0
var expected_emotion: StringName = &""
var wrong_reply_key: StringName = &""
var current_emotion: StringName = &"neutral"

var emotion_tag := RegEx.create_from_string(
	r"\{\s*([a-zA-Z0-9_]+)\s*,\s*([0-9]+(?:\.[0-9]+)?)\s*,\s*([a-zA-Z0-9_]+)\s*\}\s*$"
)

signal end_of_dialogue(key: StringName)


func dialogue_click() -> void:
	if expected_emotion == &"":
		submit_emotion()
		click_sound_2.play()


func emotion_button_click() -> void:
	submit_emotion()
	click_sound.play()


func submit_emotion() -> void:
	var do_next := false
	var current_dialogue := dialogues[current_dialogue_num]

	if dialogue_text.visible_ratio < 1.0:
		dialogue_text.visible_ratio = 1.0
		show_char = float(dialogue_text.get_total_character_count())
	else:
		do_next = true

	if do_next and expected_emotion != &"":
		if face_controller == null:
			push_error("DialogueSystem: назначь Face Controller Path.")
			return
		current_emotion = StringName(face_controller.call("get_current_expression"))

	if do_next:
		if expected_emotion == &"" or current_emotion == expected_emotion:
			if show_line >= current_dialogue.lines.size() - 1:
				dialogue_end()
			else:
				dialogue_set_line(show_line + 1)
		else:
			dialogue_set_wrong()
			wrong_answer.play()


func start_dialogue(id: StringName) -> bool:
	if dialogue_ongonig:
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


func dialogue_set_line(line: int) -> void:
	dialogue_params_reset()
	show_line = line

	var raw_line: String = dialogues[current_dialogue_num].lines[show_line]
	var tag := emotion_tag.search(raw_line)

	if tag == null:
		current_text = raw_line
		expected_emotion = &""
		time = 0.0
		wrong_reply_key = &""
		dialogue_timer.stop()
	else:
		current_text = raw_line.left(tag.get_start()).strip_edges(false, true)
		expected_emotion = StringName(tag.get_string(1))
		time = tag.get_string(2).to_float()
		wrong_reply_key = StringName(tag.get_string(3))
		dialogue_timer.wait_time = time
		dialogue_timer.start()

	dialogue_text.text = current_text


func dialogue_set_wrong() -> void:
	dialogue_params_reset()
	current_text = "[shake rate=10 level=10]" + wrong_emotion_replies.replies[wrong_reply_key] + "[/shake]"
	dialogue_text.text = current_text
	expected_emotion = &""
	time = 0.0
	wrong_reply_key = &""
	dialogue_timer.stop()


func dialogue_params_reset() -> void:
	show_char = 0.0
	chars_to_speak = 0
	dialogue_text.visible_characters = 0


func dialogue_end() -> void:
	dialogue_ongonig = false
	show_line = 0
	show_char = 0.0
	dialogue_text.visible_characters = 0
	dialogue_panel.visible = false
	gauge_panel.visible = false
	dialogue_timer.stop()
	end_of_dialogue.emit(current_dialogue_id)
	if Global.gamemode == Global.GAMEMODE.DIALOGUE:
		Global.gamemode = Global.GAMEMODE.WALK


func _ready() -> void:
	Global.dialogue_system = self
	dialogue_panel.visible = false
	end_of_dialogue.connect(Global.event_system.report_fact)
	dialogue_timer.timeout.connect(emotion_button_click)
	emotion_button.pressed.connect(emotion_button_click)


func warm_up_display() -> void:
	if dialogues.is_empty() or dialogues[0].lines.is_empty():
		return

	var previous_text := dialogue_text.text
	var previous_visible_characters := dialogue_text.visible_characters
	var was_visible := dialogue_panel.visible
	var was_processing := is_physics_processing()
	set_physics_process(false)
	dialogue_text.text = dialogues[0].lines[0]
	dialogue_text.visible_characters = -1
	dialogue_panel.show()

	await get_tree().process_frame
	await RenderingServer.frame_post_draw

	dialogue_text.text = previous_text
	dialogue_text.visible_characters = previous_visible_characters
	dialogue_panel.visible = was_visible
	set_physics_process(was_processing)


func _physics_process(delta: float) -> void:
	if face_controller != null:
		current_emotion = StringName(face_controller.call("get_current_expression"))
		emotion_current.text = current_emotion

	if dialogue_ongonig:

		var show_char_was := show_char
		var length := dialogue_text.get_total_character_count()
		var plain_text := dialogue_text.get_parsed_text()

		show_char = clampf(show_char + text_speed * delta, 0.0, float(length))
		dialogue_text.visible_characters = floori(show_char)

		if show_char > show_char_was and show_char < length:
			if not (plain_text[floori(show_char)] in SILENT_CHARS):
				chars_to_speak += 1
				if (chars_to_speak + 4) % 5 == 0:
					dialogue_sound.play()
		
		if expected_emotion != &"":
			tip.visible = true
			emotion_button.visible = true
			emotion_button.text = String(current_emotion)
			gauge_panel.visible = true
			gauge_panel.max_value = time
			gauge_panel.value = dialogue_timer.time_left
		else:
			tip.visible = false
			emotion_button.visible = false
			gauge_panel.visible = false
	else:
		dialogue_text.visible_characters = 0
		tip.visible = false
		emotion_button.visible = false
		gauge_panel.visible = false
