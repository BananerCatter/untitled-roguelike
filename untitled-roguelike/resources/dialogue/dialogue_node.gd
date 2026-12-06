class_name DialogueNode
extends Resource

@export var node_id: String = ""

@export_multiline var dialogue_text: String = ""
@export var next_node_id: String = ""
@export var choices: Array[DialogueChoice] = []

@export_range(1.0, 150.0, 1.0) var typing_speed: float = 35.0

@export_group("Item Condition")

@export var use_item_condition: bool = false
@export var required_item: Item
@export var invert_item_condition: bool = false
@export var condition_pass_node_id: String = ""
@export var condition_fail_node_id: String = ""
