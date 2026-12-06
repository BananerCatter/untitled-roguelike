extends Area2D
@export var item: Item

var collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if collected or not body is Player:
		return

	if item == null:
		push_warning("KeyPickup has no item assigned!")
		return

	if not body.inventory.add_item(item):
		print("Inventory is full!")
		return

	collected = true
	print("Picked up: ", item.name)
	queue_free()
