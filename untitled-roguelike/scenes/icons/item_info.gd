class_name  ItemInfoPanel extends PanelContainer

var item: Item
var count: int
@export var rich_text_label: RichTextLabel
@export var item_data: RichTextLabel


func add_text(item:Item,item_slot:HotbarIcon) ->void:
	match item.item_type:
		Item.TYPE.consumable_item:
			rich_text_label.text = "[img]res://addons/at-icons/node/heart.svg[/img] "
		Item.TYPE.weapon_item:
			rich_text_label.text = "[img]res://addons/at-icons/node/dagger.svg[/img] "
	rich_text_label.append_text('''[color=#f8e223]'''+item.name.to_pascal_case()+"[/color]" + "   X"+ str(item_slot.count))  
	item_data.text = item.description
	await  item_slot.ready

func refresh_text() ->void:
	item_data.text = ''
	rich_text_label.text = ''
	size = Vector2.ZERO
	
