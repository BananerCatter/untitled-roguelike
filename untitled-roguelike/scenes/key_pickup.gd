extends Area2D
class_name KeyPickup

@export var key_amount: int = 1

var collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if collected or not body is Player:
		return

	collected = true
	body.add_small_key(key_amount)

	print("Picked up a small key!")
	queue_free()
