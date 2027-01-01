
extends Node

var current_interactable: Interactable = null
var active_interactable: Interactable = null

var dialogue_box: DialogueBox = null

var current_conversation: DialogueConversation = null
var current_node: DialogueNode = null

var dialogue_open: bool = false
var waiting_for_choice: bool = false

var displayed_choices: Array[DialogueChoice] = []

var merchant_menu_type: int = -1
var merchant_page: int = 0

const MERCHANT_ITEMS_PER_PAGE: int = 4

var merchant_menu_generation: int = 0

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
	displayed_choices.clear()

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
			displayed_choices.append(choice)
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

	if index < 0 or index >= displayed_choices.size():
		return

	var selected_choice := displayed_choices[index]

	if selected_choice == null:
		return

	waiting_for_choice = false

	if selected_choice.destination_type == DialogueChoice.DestinationType.MERCHANT_ACTION:
		handle_merchant_action(selected_choice)
		return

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
			close_dialogue()

		DialogueChoice.DestinationType.END:
			close_dialogue()

		DialogueChoice.DestinationType.ACCEPT_QUEST:
			if selected_choice.quest == null:
				push_warning("Quest choice has no quest assigned.")
				close_dialogue()
				return

			if QuestManager.accept_quest(selected_choice.quest):
				change_dialogue_state(selected_choice)
			else:
				push_warning("Could not accept quest: " + selected_choice.quest.title)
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

	merchant_menu_generation += 1
	dialogue_open = false
	waiting_for_choice = false
	current_conversation = null
	current_node = null
	active_interactable = null
	displayed_choices.clear()
	merchant_menu_type = -1
	merchant_page = 0

	if dialogue_box != null:
		dialogue_box.close_dialogue()

func handle_merchant_action(choice: DialogueChoice) -> void:
	if not is_instance_valid(active_interactable):
		close_dialogue()
		return

	if not is_instance_valid(active_interactable.player):
		close_dialogue()
		return

	var buyer := get_active_buyer()

	if buyer == null:
		close_dialogue()
		return

	match choice.merchant_action:
		DialogueChoice.MerchantAction.OPEN_BUY:
			merchant_menu_type = DialogueChoice.MerchantAction.OPEN_BUY
			merchant_page = 0
			display_merchant_menu("Take a look at my wares.")

		DialogueChoice.MerchantAction.OPEN_SELL:
			merchant_menu_type = DialogueChoice.MerchantAction.OPEN_SELL
			merchant_page = 0

			if buyer.sales_completed >= buyer.MAX_SALES:
				display_merchant_refusal()
			else:
				display_merchant_menu("What have you got for me?")

		DialogueChoice.MerchantAction.BUY_ITEM:
			match buyer.buy_item(choice.merchant_item, active_interactable.player):
				NPC.PurchaseResult.SUCCESS:
					display_merchant_menu("Pleasure doing business!")

				NPC.PurchaseResult.OUT_OF_STOCK:
					display_merchant_menu("Sorry, I'm all out of that item.")

				NPC.PurchaseResult.NOT_ENOUGH_MONEY:
					display_merchant_menu("You don't have enough money.")

				NPC.PurchaseResult.INVENTORY_FULL:
					display_merchant_menu("Make some room in your inventory first.")

				_:
					display_merchant_menu("Something went wrong with that purchase.")

		DialogueChoice.MerchantAction.SELL_ITEM:
			if buyer.sell_item(choice.merchant_item, active_interactable.player):
				if buyer.sales_completed >= buyer.MAX_SALES:
					display_merchant_refusal()
				else:
					display_merchant_menu("Pleasure doing business!")
			else:
				display_merchant_menu("I can't make that trade.")

		DialogueChoice.MerchantAction.NEXT_PAGE:
			merchant_page += 1
			display_merchant_menu("Take your time.")

		DialogueChoice.MerchantAction.PREVIOUS_PAGE:
			merchant_page = maxi(merchant_page - 1, 0)
			display_merchant_menu("Take your time.")

		DialogueChoice.MerchantAction.BACK:
			merchant_menu_type = -1
			merchant_page = 0
			display_current_node()

func get_active_buyer() -> NPC:
	if not is_instance_valid(active_interactable):
		return null

	return active_interactable.get_parent() as NPC

func create_merchant_choice(
	text: String,
	action: int,
	item: Item = null
) -> DialogueChoice:
	var choice := DialogueChoice.new()
	choice.choice_text = text
	choice.destination_type = DialogueChoice.DestinationType.MERCHANT_ACTION
	choice.merchant_action = action
	choice.merchant_item = item

	return choice

func display_merchant_menu(message: String) -> void:
	var buyer := get_active_buyer()

	if buyer == null or not is_instance_valid(active_interactable.player):
		close_dialogue()
		return

	var player := active_interactable.player

	if player.inventory == null:
		close_dialogue()
		return

	displayed_choices.clear()

	var available_items: Array[Dictionary] = []

	if merchant_menu_type == DialogueChoice.MerchantAction.OPEN_BUY:
		for stock_entry in buyer.current_merchant_stock:
			available_items.append(stock_entry)

	elif merchant_menu_type == DialogueChoice.MerchantAction.OPEN_SELL:
		if buyer.merchant_stock != null:
			var seen_items: Array[Item] = []

			for slot in player.inventory.get_slots():
				if slot.item == null or seen_items.has(slot.item):
					continue

				var sell_price := get_merchant_sell_price(buyer, slot.item)

				if sell_price <= 0:
					continue

				seen_items.append(slot.item)

				available_items.append({
					"item": slot.item,
					"quantity": slot.amount,
					"sell_price": sell_price
				})

	var total_pages := maxi(
		1,
		int(ceil(float(available_items.size()) / MERCHANT_ITEMS_PER_PAGE))
	)

	merchant_page = clampi(merchant_page, 0, total_pages - 1)

	var start_index := merchant_page * MERCHANT_ITEMS_PER_PAGE
	var end_index := mini(
		start_index + MERCHANT_ITEMS_PER_PAGE,
		available_items.size()
	)

	for i in range(start_index, end_index):
		var data: Dictionary = available_items[i]
		var item: Item
		var price: int
		var quantity: int

		if merchant_menu_type == DialogueChoice.MerchantAction.OPEN_BUY:
			var entry: MerchantItemEntry = data["entry"]
			item = entry.item
			price = entry.buy_price
			quantity = data["quantity"]
		else:
			item = data["item"]
			price = data["sell_price"]
			quantity = data["quantity"]

		var action: int

		if merchant_menu_type == DialogueChoice.MerchantAction.OPEN_BUY:
			action = DialogueChoice.MerchantAction.BUY_ITEM
		else:
			action = DialogueChoice.MerchantAction.SELL_ITEM

		var choice_text := item.name + " - " + str(price) + " coins"

		if merchant_menu_type == DialogueChoice.MerchantAction.OPEN_BUY:
			if quantity > 0:
				choice_text += " (Stock: " + str(quantity) + ")"
			else:
				choice_text += " (Out of stock)"
		else:
			choice_text += " (Owned: " + str(quantity) + ")"

		displayed_choices.append(
			create_merchant_choice(choice_text, action, item)
		)

	if merchant_page > 0:
		displayed_choices.append(
			create_merchant_choice(
				"Previous page",
				DialogueChoice.MerchantAction.PREVIOUS_PAGE
			)
		)

	if end_index < available_items.size():
		displayed_choices.append(
			create_merchant_choice(
				"Next page",
				DialogueChoice.MerchantAction.NEXT_PAGE
			)
		)

	displayed_choices.append(
		create_merchant_choice(
			"Back",
			DialogueChoice.MerchantAction.BACK
		)
	)

	display_merchant_choices(message)

func get_merchant_sell_price(buyer: NPC, item: Item) -> int:
	if buyer == null or buyer.merchant_stock == null:
		return -1

	for entry in buyer.merchant_stock.possible_items:
		if entry != null and entry.item == item:
			return entry.sell_price

	return -1

func display_merchant_refusal() -> void:
	displayed_choices.clear()

	displayed_choices.append(
		create_merchant_choice(
			"Back",
			DialogueChoice.MerchantAction.BACK
		)
	)

	display_merchant_choices(
		"I've done enough business for today. I need to keep some money for myself. No more trading!"
	)

func display_merchant_choices(message: String) -> void:
	if not is_instance_valid(active_interactable):
		close_dialogue()
		return

	merchant_menu_generation += 1
	var current_generation := merchant_menu_generation

	dialogue_box.display_dialogue(
		active_interactable.character_name,
		message,
		35.0
	)

	waiting_for_choice = true

	await dialogue_box.typing_completed

	if current_generation != merchant_menu_generation:
		return

	if not dialogue_open or not is_instance_valid(active_interactable):
		return

	var choice_labels: Array[String] = []

	for choice in displayed_choices:
		choice_labels.append(choice.choice_text)

	dialogue_box.display_choices(choice_labels)
