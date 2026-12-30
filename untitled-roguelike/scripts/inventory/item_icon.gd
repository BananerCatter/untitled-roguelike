class_name HotbarIcon extends PanelContainer

signal item_clicked(item: Item, index: int)

var displayed_item: Item
var index: int = 0
var count: int

signal hovered(icon: HotbarIcon)
signal unhovered(icon: HotbarIcon)

@onready var amount_label: Label = $Label
@onready var texture_rect: TextureRect = $TextureRect

func display(slot: ItemSlot):
	if slot.item:
		texture_rect.texture = slot.item.icon
		displayed_item = slot.item
		count = slot.amount
		amount_label.text = str(count)

		if amount_label.text.to_int() > slot.amount:
			amount_label.text = str(count)

		if count > 1:
			amount_label.show()
		else:
			amount_label.hide()

	if !slot.item:
		displayed_item = null
		amount_label.hide()

func _on_button_pressed() -> void:
	item_clicked.emit(displayed_item, index)

func _on_button_mouse_entered() -> void:
	hovered.emit(self)

func _on_button_mouse_exited() -> void:
	unhovered.emit(self)
