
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
	print("NPC type: ", npc_type)
	print("NPC type name: ", NPCType.keys()[npc_type])

	match npc_type:
		NPCType.VILLAGER:
			sprite.texture = VILLAGER_TEXTURE
		NPCType.BUYER:
			sprite.texture = BUYER_TEXTURE

	print("Assigned texture: ", sprite.texture.resource_path)

	interactable.character_name = NPCType.keys()[npc_type]
	
	body.hide()
	head.hide()
	face.hide()

	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, 32, 32)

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


func _process(_delta: float) -> void:
	if not interactable.player_in_range or interactable.player == null:
		return

	var direction := interactable.player.global_position - global_position
	set_direction(direction)
