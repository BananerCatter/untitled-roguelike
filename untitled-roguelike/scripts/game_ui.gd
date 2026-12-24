extends CanvasLayer

@onready var player: CharacterBody2D 
@onready var inventory_dialogue: InventoryDialogue = %InventoryDialogue
@onready var status_effects: StatusDialogue =%StatusEffects
@onready var label: Label = $Label
@onready var currency_label: Label = $CurrencyLabel
@onready var small_keys_label: Label = $SmallKeysLabel
@export var item_info_panel: ItemInfoPanel
@export var player_stats: StatPanel

var displayed_currency: float = 0.0
var currency_tween: Tween

func init_player(current_player:Player) -> void:
	player = current_player
	player.inventory.update_inventory.connect(_on_update_inventory)
	player.status_handler.update.connect(status_effects._update_icons)
	player.currency_changed.connect(_on_currency_changed)
	player.update_stats.connect(player_stats._update_stats)
	displayed_currency = player.currency
	_on_currency_changed(player.currency)
	player.small_keys_changed.connect(_on_small_keys_changed)
	_on_small_keys_changed(player.small_keys)

func _on_hp_changed(hp_value:float, max_hp_value:float) -> void:
	%ProgressBar._set_health((hp_value/max_hp_value)*100)
	
	
func _on_stamina_changed(new_stamina:float, max_stamina:float) ->void:
	%StaminaBar._set_health((new_stamina/max_stamina)*100)
	
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("inventory"):
		inventory_dialogue.toggle(player.inventory)
	if event.is_action_pressed("show_stats"):
		player_stats.toggle()


func _on_update_inventory():
	
	inventory_dialogue._on_update_inventory(player.inventory)

func _process(_delta: float) -> void:
	label.text = ("current damage: " +  str(player.stats.current_damage))

func _on_currency_changed(amount: int) -> void:
	if currency_tween and currency_tween.is_running():
		currency_tween.kill()

	var difference := absf(float(amount) - displayed_currency)
	var duration := clampf(difference * 0.035, 0.25, 0.8)

	currency_tween = create_tween()

	currency_tween.tween_method(
		_update_currency_display,
		displayed_currency,
		float(amount),
		duration
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _update_currency_display(value: float) -> void:
	displayed_currency = value
	currency_label.text = "Coins: " + str(roundi(value))

func _on_small_keys_changed(amount: int) -> void:
	small_keys_label.text = str(amount)
	
func _on_inventory_dialogue_icon_selected(item:Item, icon: HotbarIcon) -> void:
	
	item_info_panel.global_position.y = icon.global_position.y 
	if icon.displayed_item:
		item_info_panel.add_text(item,icon)
		item_info_panel.show()
	
func _on_inventory_dialogue_icon_unselected(item:Item,icon: HotbarIcon) -> void:
	item_info_panel.refresh_text()
	item_info_panel.hide()
