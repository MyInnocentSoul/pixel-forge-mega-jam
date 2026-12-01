class_name StoryEvent
extends Resource

enum CompletionAction {
	NONE,
	TURN_ON_LIGHTS,
}

@export var id: StringName
@export_multiline var objective: String
@export var completion_action: CompletionAction = CompletionAction.NONE
