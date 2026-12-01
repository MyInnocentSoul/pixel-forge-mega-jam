class_name MainController
extends Node2D

@onready var face: FaceController = $Face
@onready var emotion_text: Label = $EmotionText
@onready var hint_text: Label = $HintText

var _emotion_names := {
	"joy": "радость",
	"sadness": "грусть",
	"neutral": "нейтрально"
}

func _ready() -> void:
	face.face_changed.connect(_on_face_changed)
	face.emotion_read.connect(_on_emotion_read)
	_on_face_changed()

func _on_face_changed() -> void:
	face.read_emotion()

func _on_emotion_read(emotion: String, confidence: float) -> void:
	var name: String = _emotion_names.get(emotion, emotion)
	emotion_text.text = "Эмоция: %s   Уверенность: %d%%" % [name, int(confidence * 100.0)]
