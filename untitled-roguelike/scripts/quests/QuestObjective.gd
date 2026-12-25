class_name QuestObjective
extends Resource

enum ObjectiveType {
	DELIVER_ITEM,
	DEFEAT_ENEMY,
	FIND_OBJECT,
	REACH_LOCATION
}

@export var objective_type: ObjectiveType = ObjectiveType.DELIVER_ITEM

@export_multiline var description: String = ""

@export_group("Objective Target")
@export var target_item: Item
@export var target_id: StringName = &""
@export_range(1, 999) var required_amount: int = 1
