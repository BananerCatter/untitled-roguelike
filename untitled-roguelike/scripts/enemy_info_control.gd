extends Control
@export var character:CharacterBody2D
@export var status_effects: StatusDialogue


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
		character.status_handler.update.connect(_on_status_update)




func _on_status_update(dict:Dictionary) ->void:
	status_effects._update_icons(dict)
	for child:StatusIcon in status_effects.status_container.get_children():
		child.custom_minimum_size = Vector2 (4,4)

		


		
