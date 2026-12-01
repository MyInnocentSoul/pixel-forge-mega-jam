extends Node

@export var dialogues: Array[DialogueData] = []
@export var text_speed: float = 1

@onready var dialogue_text: RichTextLabel = %DialogueText
@onready var dialogue_panel: PanelContainer = %DialoguePanel

var current_dialogue_id : StringName = &""
var current_dialogue_num : int = 0
var dialogue_ongonig : bool = false
var show_char : float = 0.0
var show_line : int = 0
var just_clicked = false

signal end_of_dialogue(key : StringName)

func dialogue_click() -> void:
	just_clicked = true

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
	dialogue_text.text = dialogues[current_dialogue_num].lines[show_line]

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


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var _current_dialogue = dialogues[current_dialogue_num]
	var _current_line = _current_dialogue.lines[show_line]
	if dialogue_ongonig:
		show_char = clamp( show_char+text_speed*delta, 0, _current_line.length() )
		dialogue_text.visible_characters = floori(show_char)
		#print(["show_char",show_char,"dialogue_text.visible_characters",dialogue_text.visible_characters,"_current_line",_current_line])
	else:
		dialogue_text.visible_characters = 0
	if just_clicked:
		just_clicked = false
		if dialogue_text.visible_ratio < 1:
			dialogue_text.visible_ratio = 1
		else:
			print("show_line",show_line,"_current_dialogue.lines.size()",_current_dialogue.lines.size())
			if show_line >= _current_dialogue.lines.size()-1:
				dialogue_end()
			else:
				dialogue_set_line(show_line+1)
