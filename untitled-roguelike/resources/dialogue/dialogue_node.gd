class_name DialogueNode
extends Resource

@export var node_id: String = ""

@export_multiline var dialogue_text: String = ""
@export var next_node_id: String = ""
@export var choices: Array[DialogueChoice] = []
