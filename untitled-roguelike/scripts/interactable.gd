class_name Interactable
extends Area2D

enum DialogueState{
	DEFAULT,
	FIRST_MEETING,
	NORMAL,
	QUEST_ACCEPTED,
	QUEST_COMPLETED
}

@export var character_name: String = "Object"

@export_group("Dialogue Conversations")

@export var default_conversation: DialogueConversation
@export var first_meeting_conversation: DialogueConversation
@export var normal_conversation: DialogueConversation
@export var quest_accepted_conversation: DialogueConversation
@export var quest_completed_conversation: DialogueConversation

@export var dialogue_state: DialogueState= DialogueState.DEFAULT

@export var dialogue_choices: Array[String] = []
@export_multiline var choice_responses: Array[String] = []

var player_in_range: bool = false
var player: Player = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	print("Interactable initialized: ", character_name)

func _on_body_entered(body: Node2D) -> void:
	print("Somebody entered: ", body.name)
	if body is Player:
		print("Player Detected!")
		player = body
		player_in_range = true
		DialogueManager.set_interactable(self)

func _on_body_exited(body: Node2D) -> void:
	print("Somebody exited: ", body.name)
	if body == player:
		print("Player Left!")
		DialogueManager.clear_interactable(self)
		player = null
		player_in_range = false
		
func is_player_facing_object() -> bool:
	if not player_in_range or player == null:
		return false
	
	var direction_to_object := (global_position - player.global_position).normalized()
	var facing := player.facing_direction.normalized()
	
	return facing.dot(direction_to_object) > 0.5

func get_current_conversation() -> DialogueConversation:
	match dialogue_state:
		DialogueState.FIRST_MEETING:
			return first_meeting_conversation
		DialogueState.NORMAL:
			return normal_conversation
		DialogueState.QUEST_ACCEPTED:
			return quest_accepted_conversation
		DialogueState.QUEST_COMPLETED:
			return quest_completed_conversation
		DialogueState.DEFAULT:
			return default_conversation

	return default_conversation

func set_dialogue_state(new_state: int) -> void:
	dialogue_state = new_state as DialogueState
