extends Area2D

var activated: bool = false

@onready var room = get_parent()
@onready var tilemap: TileMapLayer = room.get_node("tilemap")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if activated:
		return

	if body is Player:
		activated = true
		print("Pressure plate activated!")

		var cell := tilemap.local_to_map(tilemap.to_local(global_position))
		var source_id := tilemap.get_cell_source_id(cell)

		tilemap.set_cell(cell, source_id, Vector2i(7, 8))

		room.open_doors()
