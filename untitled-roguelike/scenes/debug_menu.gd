extends Control

@onready var debug_panel: PanelContainer = $DebugPanel
@onready var debug_button: Button = $DebugButton
@onready var give_keys_button: Button = $DebugPanel/VBoxContainer/GiveKeysButton
@onready var give_money_button: Button = $DebugPanel/VBoxContainer/GiveMoneyButton
@onready var close_button: Button = $DebugPanel/VBoxContainer/CloseButton

func _ready() -> void:
	debug_panel.hide()

	debug_button.pressed.connect(_on_debug_button_pressed)
	give_keys_button.pressed.connect(_on_give_keys_pressed)
	give_money_button.pressed.connect(_on_give_money_pressed)
	close_button.pressed.connect(_on_close_button_pressed)

func _on_debug_button_pressed() -> void:
	debug_panel.visible = not debug_panel.visible

func _on_give_keys_pressed() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player

	if player == null:
		return

	player.small_keys += 5
	print("DEBUG: Added 5 small keys. Total: ", player.small_keys)

func _on_give_money_pressed() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player

	if player == null:
		return

	player.add_currency(500)

func _on_close_button_pressed() -> void:
	debug_panel.hide()
