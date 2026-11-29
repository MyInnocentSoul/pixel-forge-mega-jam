class_name StoryEvent
extends Resource

enum CompletionAction {
	NONE = 0,
	TURN_ON_LIGHTS = 1,
}

@export var id: StringName
@export_multiline var objective: String
@export var completion_action: CompletionAction = CompletionAction.NONE
