class_name Interactable
extends Area2D

const COIN_DROP_SCENE = preload("res://scenes/CoinDrop.tscn")

enum InteractionType{
	NPC,
	OBJECT
}

@export var interaction_type: InteractionType = InteractionType.NPC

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

var player_in_range: bool = false
var player: Player = null

@export_group("Object Settings")

@export var requires_small_key: bool = false
@export var loot_table: Dictionary[Item, int]
@export var key_item: Item

var object_opened: bool = false

@export_group("Money Drop")
@export_range(1, 10) var min_money_drops: int = 2
@export_range(1, 10) var max_money_drops: int = 3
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

func interact(interacting_player: Player) -> void:
	if interaction_type != InteractionType.OBJECT:
		return

	if object_opened:
		return

	if requires_small_key:
		if not interacting_player.use_small_key():
			print("You don't have any small keys!")
			return
	elif key_item != null and not interacting_player.inventory.has_item(key_item):
		print("Get a key first")
		return

	interacting_player.get_items_from_chest(loot_table, key_item)
	object_opened = true
	play_chest_animation()
	spawn_chest_money()
	print("Chest opened!")

func spawn_chest_money() -> void:
	print("Spawning chest money!")

	var coin_count := randi_range(min_money_drops, max_money_drops)
	print("Coin count: ", coin_count)

	var room: Node = self

	while room != null and not room.has_node("tilemap"):
		room = room.get_parent()

	if room == null:
		push_error("Could not find the room's tilemap!")
		return

	var tilemap: TileMapLayer = room.get_node("tilemap")

	var walkable_tiles: Array[Vector2i] = []

	for y in range(6):
		for x in range(6):
			walkable_tiles.append(Vector2i(x, y))

	for y in range(3):
		for x in range(7, 10):
			walkable_tiles.append(Vector2i(x, y))

	for i in range(coin_count):
		var coin = COIN_DROP_SCENE.instantiate()
		get_tree().current_scene.add_child(coin)
		coin.global_position = global_position

		var spread_per_drop := randf_range(18.0, 28.0)
		var spread := spread_per_drop * sqrt(float(min_money_drops))

		var offset := Vector2.ZERO
		var valid_position := false

		for attempt in range(30):
			var angle := randf_range(0.0, TAU)
			var direction := Vector2.RIGHT.rotated(angle)
			var distance := randf_range(spread * 0.4, spread)

			var candidate_position := global_position + direction * distance
			var local_position := tilemap.to_local(candidate_position)
			var cell := tilemap.local_to_map(local_position)

			if tilemap.get_cell_atlas_coords(cell) not in walkable_tiles:
				continue

			offset = candidate_position - global_position
			valid_position = true
			break

		if not valid_position:
			print("No valid coin landing position found. Using chest position.")

		coin.play_animation(offset)

func play_chest_animation() -> void:
	var chest_sprite: Sprite2D = get_parent().get_node_or_null("Sprite2D")

	if chest_sprite == null:
		return

	chest_sprite.frame = 0

	await get_tree().create_timer(0.06).timeout
	chest_sprite.frame = 1

	await get_tree().create_timer(0.06).timeout
	chest_sprite.frame = 2

	await get_tree().create_timer(0.06).timeout
	chest_sprite.frame = 3
