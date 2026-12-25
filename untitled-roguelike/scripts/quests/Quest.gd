class_name Quest
extends Resource

@export var quest_id: StringName = &""

@export_group("Quest Information")
@export var title: String = ""
@export_multiline var description: String = ""

@export_group("Objectives")
@export var objectives: Array[QuestObjective] = []

@export_group("Rewards")
@export_range(0, 999999) var reward_currency: int = 0
@export var reward_items: Dictionary[Item, int] = {}
