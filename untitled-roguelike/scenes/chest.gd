extends Node2D

@export var closed_sprite: Texture2D
@export var open_sprite: Texture2D
@export var loot_table: Dictionary[Item, int]
@export var key_item: Item

<<<<<<< Updated upstream
=======
@onready var sprite: Sprite2D = $Sprite2D

<<<<<<< Updated upstream
var player_in_range: bool = false
var dialogue_open: bool = false

>>>>>>> Stashed changes
signal give_items(item_dict: Dictionary[Item,int], key_iem:Item)
=======
var open: bool = false
>>>>>>> Stashed changes

func _ready() -> void:
	sprite.texture = closed_sprite

func interact(player: Player) -> void:
	if open:
		return

	if player.inventory.has_item(key_item):
		player.get_items_from_chest(loot_table, key_item)
		sprite.texture = open_sprite
		open = true
	else:
		print("Get a key first")
<<<<<<< Updated upstream


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.has_signal("open_chest") and not open:
		body.open_chest.connect(_on_chest_opened)
	if open :
		if body.has_method("get_items_from_chest"):
			give_items.disconnect(body.get_items_from_chest)
		if body.has_signal("open_chest") and not open:
			body.open_chest.disconnect(_on_chest_opened)
	
	if body.has_method("get_items_from_chest"):
		give_items.connect(body.get_items_from_chest)


func _on_area_2d_body_exited(body: Node2D) -> void:

	if open:
		return
	if body.has_method("get_items_from_chest"):
		give_items.disconnect(body.get_items_from_chest)
	if body.has_signal("open_chest") and not open:
			body.open_chest.disconnect(_on_chest_opened)
=======
>>>>>>> Stashed changes
