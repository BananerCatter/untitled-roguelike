extends Node

signal quest_updated(quest: Quest)
signal objective_updated(quest: Quest, objective_index: int, progress: int)
signal quest_completed(quest: Quest)

var active_quests: Dictionary = {}
var completed_quests: Dictionary = {}
var claimed_quests: Dictionary = {}

func _ready() -> void:
	SaveManager.data_loaded.connect(load_quest_data)
	load_quest_data()

func accept_quest(quest: Quest) -> bool:
	if quest == null:
		return false

	if quest.quest_id == &"":
		push_warning("Cannot accept a quest without a quest ID.")
		return false

	if active_quests.has(quest.quest_id) or completed_quests.has(quest.quest_id) or claimed_quests.has(quest.quest_id):
		return false

	if quest.objectives.is_empty():
		push_warning("Cannot accept a quest without objectives: " + quest.title)
		return false

	var progress: Array[int] = []
	var completed: Array[bool] = []

	for objective in quest.objectives:
		if objective == null:
			push_warning("Quest contains a null objective: " + quest.title)
			return false

		progress.append(0)
		completed.append(false)

	active_quests[quest.quest_id] = {
		"quest": quest,
		"progress": progress,
		"completed": completed
	}
	
	_save_quest_data()
	quest_updated.emit(quest)

	return true

func get_quest_progress(quest_id: StringName, objective_index: int) -> int:
	if not active_quests.has(quest_id):
		return 0

	var quest_state: Dictionary = active_quests[quest_id]
	var progress: Array = quest_state["progress"]

	if objective_index < 0 or objective_index >= progress.size():
		return 0

	return progress[objective_index]

func deliver_item(
	quest_id: StringName,
	objective_index: int,
	player: Player
) -> bool:
	if not active_quests.has(quest_id):
		return false

	if player == null or player.inventory == null:
		return false

	var quest_state: Dictionary = active_quests[quest_id]
	var quest: Quest = quest_state["quest"]

	if objective_index < 0 or objective_index >= quest.objectives.size():
		return false

	var objective: QuestObjective = quest.objectives[objective_index]

	if objective.objective_type != QuestObjective.ObjectiveType.DELIVER_ITEM:
		return false

	if objective.target_item == null:
		return false

	var progress: Array = quest_state["progress"]
	var completed: Array = quest_state["completed"]

	if completed[objective_index]:
		return false

	var remaining: int = objective.required_amount - progress[objective_index]
	var item_slot: ItemSlot = player.inventory.get_item_slot(objective.target_item)

	if item_slot == null or item_slot.amount < remaining:
		return false

	for i in range(remaining):
		player.inventory.remove_item(objective.target_item)

	_update_objective_progress(quest_id, objective_index, remaining)
	return true

func record_enemy_defeated(enemy_id: StringName) -> void:
	_advance_matching_objectives(
		QuestObjective.ObjectiveType.DEFEAT_ENEMY,
		enemy_id
	)

func record_object_found(object_id: StringName) -> void:
	_advance_matching_objectives(
		QuestObjective.ObjectiveType.FIND_OBJECT,
		object_id
	)

func record_location_reached(location_id: StringName) -> void:
	_advance_matching_objectives(
		QuestObjective.ObjectiveType.REACH_LOCATION,
		location_id
	)

func _advance_matching_objectives(
	objective_type: QuestObjective.ObjectiveType,
	target_id: StringName
) -> void:
	for quest_id in active_quests.keys():
		var quest_state: Dictionary = active_quests[quest_id]
		var quest: Quest = quest_state["quest"]

		for i in range(quest.objectives.size()):
			var objective: QuestObjective = quest.objectives[i]

			if objective.objective_type != objective_type:
				continue

			if objective.target_id != target_id:
				continue

			_update_objective_progress(quest_id, i, 1)

func _update_objective_progress(
	quest_id: StringName,
	objective_index: int,
	amount: int
) -> void:
	if not active_quests.has(quest_id):
		return

	var quest_state: Dictionary = active_quests[quest_id]
	var quest: Quest = quest_state["quest"]

	var progress: Array = quest_state["progress"]
	var completed: Array = quest_state["completed"]

	if completed[objective_index]:
		return

	var objective: QuestObjective = quest.objectives[objective_index]

	progress[objective_index] = mini(
		progress[objective_index] + amount,
		objective.required_amount
	)

	if progress[objective_index] >= objective.required_amount:
		completed[objective_index] = true

	objective_updated.emit(
		quest,
		objective_index,
		progress[objective_index]
	)

	quest_updated.emit(quest)

	_check_quest_completion(quest_id)
	_save_quest_data()

func _check_quest_completion(quest_id: StringName) -> void:
	if not active_quests.has(quest_id):
		return

	var quest_state: Dictionary = active_quests[quest_id]
	var completed: Array = quest_state["completed"]

	for objective_completed in completed:
		if not objective_completed:
			return

	var quest: Quest = quest_state["quest"]

	completed_quests[quest_id] = quest_state
	active_quests.erase(quest_id)
	
	_save_quest_data()
	quest_completed.emit(quest)

func is_quest_active(quest_id: StringName) -> bool:
	return active_quests.has(quest_id)

func is_quest_completed(quest_id: StringName) -> bool:
	return completed_quests.has(quest_id)

func is_quest_claimed(quest_id: StringName) -> bool:
	return claimed_quests.has(quest_id)

func _save_quest_data() -> void:
	SaveManager.save_file.quest_data = {
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"claimed_quests": claimed_quests
	}

	SaveManager.save_resource_data(SaveManager.SAVE_DIR + SaveManager.SAVE_FILE_NAME)

func load_quest_data() -> void:
	var data: Dictionary = SaveManager.save_file.quest_data

	active_quests = data.get("active_quests", {})
	completed_quests = data.get("completed_quests", {})
	claimed_quests = data.get("claimed_quests", {})

	for quest_state in active_quests.values():
		var quest: Quest = quest_state["quest"]
		quest_updated.emit(quest)

	for quest_state in completed_quests.values():
		var quest: Quest = quest_state["quest"]
		quest_updated.emit(quest)

func test_quest_system() -> void:
	var threat_quest: Quest = preload("res://resources/quests/dangerous_threat.tres")

	accept_quest(threat_quest)

	print("Initial progress: ", get_quest_progress(&"dangerous_threat", 0))

	record_enemy_defeated(&"skeleton")
	print("After 1 skeleton: ", get_quest_progress(&"dangerous_threat", 0))

	record_enemy_defeated(&"skeleton")
	print("After 2 skeletons: ", get_quest_progress(&"dangerous_threat", 0))

	record_enemy_defeated(&"skeleton")
	print("After 3 skeletons: ", get_quest_progress(&"dangerous_threat", 0))

	record_enemy_defeated(&"skeleton")
	print("After 4 skeletons: ", get_quest_progress(&"dangerous_threat", 0))

	record_enemy_defeated(&"skeleton")
	print("After 5 skeletons: ", get_quest_progress(&"dangerous_threat", 0))

	print("Active quests: ", active_quests.size())
	print("Completed quests: ", completed_quests.size())
