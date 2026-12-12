
extends Node

var current_interactable: Interactable = null
var active_interactable: Interactable = null

var dialogue_box: DialogueBox = null

var current_conversation: DialogueConversation = null
var current_node: DialogueNode = null

var dialogue_open: bool = false
var waiting_for_choice: bool = false

func setup(box: DialogueBox) -> void:
	dialogue_box = box
	dialogue_box.hide()

	if not dialogue_box.choice_selected.is_connected(_on_choice_selected):
		dialogue_box.choice_selected.connect(_on_choice_selected)

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("dialogue_interact") or event.is_echo():
		return

	if dialogue_open:
		if dialogue_box.is_typing:
			dialogue_box.finish_typing()
			return

		if not waiting_for_choice:
			advance_dialogue()

		return

	if current_interactable == null:
		return

	if not is_instance_valid(current_interactable):
		current_interactable = null
		return

	if current_interactable.is_player_facing_object():
		start_dialogue(current_interactable)

func set_interactable(interactable: Area2D) -> void:
	if interactable is Interactable:
		current_interactable = interactable

func clear_interactable(interactable: Area2D) -> void:
	if current_interactable == interactable:
		current_interactable = null

func start_dialogue(interactable: Interactable) -> void:
	if dialogue_box == null:
		push_warning("DialogueBox has not been initialized!")
		return

	active_interactable = interactable
	current_conversation = active_interactable.get_current_conversation()

	if current_conversation == null:
		push_warning("This interactable has no conversation assigned for its current state.")
		return

	dialogue_open = true
	waiting_for_choice = false

	var start_id := current_conversation.start_node_id
	if start_id.is_empty():
		push_warning("The conversation has no start node ID.")
		close_dialogue()
		return

	go_to_node(start_id)

func find_node(node_id: String) -> DialogueNode:
	if current_conversation == null:
		return null
	
	for node in current_conversation.nodes:
		if node != null and node.node_id == node_id:
			return node
	
	return null

func go_to_node(node_id: String) -> void:
	var visited_node_ids: Array[String] = []
	var found_node: DialogueNode = null

	while true:
		found_node = find_node(node_id)

		if found_node == null:
			push_warning("Dialogue node not found: " + node_id)
			close_dialogue()
			return

		var condition := found_node.condition_type

		if condition == DialogueNode.ConditionType.NONE and found_node.use_item_condition:
			condition = DialogueNode.ConditionType.ITEM

		if condition == DialogueNode.ConditionType.NONE:
			break

		if not is_instance_valid(active_interactable):
			close_dialogue()
			return

		if not is_instance_valid(active_interactable.player):
			push_warning("Player is unavailable for dialogue condition.")
			close_dialogue()
			return

		if visited_node_ids.has(node_id):
			push_warning("Circular conditional dialogue routing detected: " + node_id)
			close_dialogue()
			return

		visited_node_ids.append(node_id)

		var condition_met := false

		match condition:
			DialogueNode.ConditionType.ITEM:
				if found_node.required_item == null:
					push_warning("Dialogue node has an item condition but no required item assigned: " + node_id)
					close_dialogue()
					return

				condition_met = active_interactable.player.inventory.has_item(found_node.required_item)

				if found_node.invert_item_condition:
					condition_met = not condition_met

			DialogueNode.ConditionType.SMALL_KEYS:
				condition_met = active_interactable.player.small_keys >= found_node.required_small_keys

		if condition_met:
			node_id = found_node.condition_pass_node_id
		else:
			node_id = found_node.condition_fail_node_id

		if node_id.is_empty():
			push_warning("Conditional dialogue node has no destination assigned.")
			close_dialogue()
			return

	current_node = found_node
	waiting_for_choice = false
	display_current_node()


func display_current_node() -> void:
	if current_node == null or not is_instance_valid(active_interactable):
		close_dialogue()
		return

	var displayed_node := current_node

	dialogue_box.display_dialogue(
		active_interactable.character_name,
		current_node.dialogue_text,
		current_node.typing_speed
	)

	if current_node.choices.is_empty():
		return

	var choice_labels: Array[String] = []

	for choice in current_node.choices:
		if choice != null:
			choice_labels.append(choice.choice_text)

	if choice_labels.is_empty():
		return

	waiting_for_choice = true

	if dialogue_box.is_typing:
		await dialogue_box.typing_completed

	if current_node != displayed_node or not dialogue_open:
		return

	dialogue_box.display_choices(choice_labels)

func advance_dialogue() -> void:
	if waiting_for_choice or current_node == null:
		return

	if current_node.next_node_id.is_empty():
		close_dialogue()
		return

	go_to_node(current_node.next_node_id)

func _on_choice_selected(index: int) -> void:
	if not waiting_for_choice:
		return
	if current_node == null:
		return
	if index < 0 or index >= current_node.choices.size():
		return

	var selected_choice: DialogueChoice = current_node.choices[index]
	if selected_choice == null:
		return

	waiting_for_choice = false

	match selected_choice.destination_type:
		DialogueChoice.DestinationType.NODE:
			if selected_choice.target_node_id.is_empty():
				close_dialogue()
			else:
				go_to_node(selected_choice.target_node_id)

		DialogueChoice.DestinationType.CHANGE_STATE:
			change_dialogue_state(selected_choice)

		DialogueChoice.DestinationType.INTERACT:
			if is_instance_valid(active_interactable):
				if active_interactable.player != null:
					active_interactable.interact(active_interactable.player)
					active_interactable.set_dialogue_state(Interactable.DialogueState.QUEST_COMPLETED)
			close_dialogue()

		DialogueChoice.DestinationType.END:
			close_dialogue()

func change_dialogue_state(choice: DialogueChoice) -> void:
	if not is_instance_valid(active_interactable):
		close_dialogue()
		return

	active_interactable.set_dialogue_state(choice.target_state)

	current_conversation = active_interactable.get_current_conversation()

	if current_conversation == null:
		push_warning("The target dialogue state has no conversation assigned.")
		close_dialogue()
		return

	var destination_id := choice.target_state_node_id

	if destination_id.is_empty():
		destination_id = current_conversation.start_node_id

	if destination_id.is_empty():
		push_warning("The target conversation has no start node ID.")
		close_dialogue()
		return

	go_to_node(destination_id)

func close_dialogue() -> void:
	var interactable := active_interactable

	if is_instance_valid(interactable):
		if interactable.dialogue_state == Interactable.DialogueState.FIRST_MEETING:
			interactable.set_dialogue_state(Interactable.DialogueState.NORMAL)

	dialogue_open = false
	waiting_for_choice = false
	current_conversation = null
	current_node = null
	active_interactable = null

	if dialogue_box != null:
		dialogue_box.close_dialogue()
