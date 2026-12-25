extends Node2D
class_name NPC

enum NPCType {
	VILLAGER,
	BUYER
}

enum PurchaseResult {
	SUCCESS,
	OUT_OF_STOCK,
	NOT_ENOUGH_MONEY,
	INVENTORY_FULL,
	FAILED
}

@export var npc_type: NPCType = NPCType.VILLAGER:
	set(value):
		npc_type = value
		if is_node_ready():
			setup_npc()

@export_group("Merchant Settings")
@export var merchant_stock: MerchantStock

var current_merchant_stock: Array[Dictionary] = []
var sales_completed: int = 0
const MAX_SALES: int = 3

@export_group("Conversation Sets")
@export var villager_conversations: NPCConversationSet
@export var buyer_conversations: NPCConversationSet

const VILLAGER_TEXTURE: Texture2D = preload("res://assets/img/interactable/villager.png")
const BUYER_TEXTURE: Texture2D = preload("res://assets/img/interactable/buyer.png")

@onready var sprite: Sprite2D = $Sprite2D
@onready var body: Polygon2D = $Body
@onready var head: Polygon2D = $Head
@onready var face: Polygon2D = $Face
@onready var interactable: Interactable = $Interactable

var current_direction: Vector2 = Vector2.DOWN

func _ready() -> void:
	setup_npc()
	
	if npc_type == NPCType.BUYER:
		generate_merchant_stock()

func setup_npc() -> void:
	var conversation_set: NPCConversationSet

	match npc_type:
		NPCType.VILLAGER:
			sprite.texture = VILLAGER_TEXTURE
			conversation_set = villager_conversations

		NPCType.BUYER:
			sprite.texture = BUYER_TEXTURE
			conversation_set = buyer_conversations

	interactable.character_name = NPCType.keys()[npc_type]

	if conversation_set != null:
		interactable.default_conversation = conversation_set.default_conversation
		interactable.first_meeting_conversation = conversation_set.first_meeting_conversation
		interactable.normal_conversation = conversation_set.normal_conversation
		interactable.quest_accepted_conversation = conversation_set.quest_accepted_conversation
		interactable.quest_completed_conversation = conversation_set.quest_completed_conversation

	body.hide()
	head.hide()
	face.hide()

	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, 32, 32)

func _process(_delta: float) -> void:
	if not interactable.player_in_range or interactable.player == null:
		return

	var direction := interactable.player.global_position - global_position
	set_direction(direction)

func set_direction(direction: Vector2) -> void:
	if absf(direction.x) > absf(direction.y):
		current_direction = Vector2.RIGHT if direction.x > 0 else Vector2.LEFT
	else:
		current_direction = Vector2.DOWN if direction.y > 0 else Vector2.UP

	var frame := 0

	match current_direction:
		Vector2.DOWN:
			frame = 0
		Vector2.UP:
			frame = 1
		Vector2.RIGHT:
			frame = 2
		Vector2.LEFT:
			frame = 3

	sprite.region_rect = Rect2(frame * 32, 0, 32, 32)

func generate_merchant_stock() -> void:
	current_merchant_stock.clear()

	if merchant_stock == null:
		push_warning("Buyer has no MerchantStock assigned!")
		return

	var available_items: Array[MerchantItemEntry] = []

	for entry in merchant_stock.possible_items:
		if entry == null or entry.item == null:
			continue

		available_items.append(entry)

	if available_items.is_empty():
		push_warning("MerchantStock contains no valid items!")
		return

	available_items.shuffle()

	var unique_count := randi_range(
		mini(merchant_stock.min_unique_items, merchant_stock.max_unique_items),
		maxi(merchant_stock.min_unique_items, merchant_stock.max_unique_items)
	)

	unique_count = mini(unique_count, available_items.size())

	for i in range(unique_count):
		var entry := available_items[i]

		current_merchant_stock.append({
			"entry": entry,
			"quantity": randi_range(
				mini(entry.min_stock, entry.max_stock),
				maxi(entry.min_stock, entry.max_stock)
			)
		})

	print("Generated merchant stock: ", current_merchant_stock.size(), " unique items")

func buy_item(item: Item, player: Player) -> PurchaseResult:
	if npc_type != NPCType.BUYER:
		return PurchaseResult.FAILED

	if item == null or player == null or player.inventory == null:
		return PurchaseResult.FAILED

	for i in range(current_merchant_stock.size()):
		var stock_entry: Dictionary = current_merchant_stock[i]
		var entry: MerchantItemEntry = stock_entry["entry"]

		if entry.item != item:
			continue

		var quantity: int = stock_entry["quantity"]

		if quantity <= 0:
			return PurchaseResult.OUT_OF_STOCK

		if player.currency < entry.buy_price:
			return PurchaseResult.NOT_ENOUGH_MONEY

		if not player.inventory.add_item(item):
			return PurchaseResult.INVENTORY_FULL

		if entry.buy_price > 0 and not player.spend_currency(entry.buy_price):
			player.inventory.remove_item(item)
			return PurchaseResult.FAILED

		stock_entry["quantity"] = quantity - 1
		current_merchant_stock[i] = stock_entry

		return PurchaseResult.SUCCESS

	return PurchaseResult.FAILED

func sell_item(item: Item, player: Player) -> bool:
	if npc_type != NPCType.BUYER:
		return false

	if sales_completed >= MAX_SALES:
		return false

	if item == null or player == null or player.inventory == null:
		return false

	if merchant_stock == null or not player.inventory.has_item(item):
		return false

	for entry in merchant_stock.possible_items:
		if entry == null or entry.item != item:
			continue

		if entry.sell_price <= 0:
			return false

		player.inventory.remove_item(item)
		player.add_currency(entry.sell_price)

		sales_completed += 1

		print("Buyer purchases completed: ", sales_completed, "/", MAX_SALES)

		return true

	return false

func can_sell_to() -> bool:
	return npc_type == NPCType.BUYER and sales_completed < MAX_SALES
