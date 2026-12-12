
class_name DialogueNode
extends Resource

enum ConditionType {
	NONE,
	ITEM,
	SMALL_KEYS
}

@export var node_id: String = ""

@export_multiline var dialogue_text: String = ""
@export var next_node_id: String = ""
@export var choices: Array[DialogueChoice] = []

@export_range(1.0, 150.0, 1.0) var typing_speed: float = 35.0

@export_group("Conditions")

@export var condition_type: ConditionType = ConditionType.NONE

@export_subgroup("Item Condition")
@export var required_item: Item
@export var invert_item_condition: bool = false

@export_subgroup("Small Key Condition")
@export_range(1, 99, 1) var required_small_keys: int = 1

@export_subgroup("Condition Routing")
@export var condition_pass_node_id: String = ""
@export var condition_fail_node_id: String = ""

@export_group("Legacy Item Condition")
@export var use_item_condition: bool = false
