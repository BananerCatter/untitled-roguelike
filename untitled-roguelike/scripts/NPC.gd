
extends Node2D
class_name NPC

enum NPCType {
	VILLAGER,
	BUYER
}

@export var npc_type: NPCType = NPCType.VILLAGER:
	set(value):
		npc_type = value
		if is_node_ready():
			setup_npc()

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
