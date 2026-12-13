class_name  ItemInfoPanel extends PanelContainer

var item: Item
var count: int
@export var rich_text_label: RichTextLabel


func add_text(item:Item,item_slot:HotbarIcon) ->void:
	rich_text_label.text =  '''[color=#f8e2ss23]'''+item.name.to_pascal_case()+"[/color]"
	await  item_slot.ready
	
