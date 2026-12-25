class_name MerchantItemEntry
extends Resource

@export var item: Item
@export_range(0, 9999) var buy_price: int = 0
@export_range(0, 9999) var sell_price: int = 0
@export_range(1, 99) var min_stock: int = 1
@export_range(1, 99) var max_stock: int = 5
