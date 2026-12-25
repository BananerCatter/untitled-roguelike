class_name MerchantStock
extends Resource

@export var possible_items: Array[MerchantItemEntry] = []
@export_range(1, 20) var min_unique_items: int = 2
@export_range(1, 20) var max_unique_items: int = 5
