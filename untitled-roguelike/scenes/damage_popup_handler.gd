class_name  DamagePopupHandler extends Node2D

@export var scene: PackedScene  #The damage popup scene: scenes/ui/damage_popup.tscn
@export var pool_size : int = 3
var _free : Array[DamagePopup] = []

func _ready() -> void:
	for i in pool_size:
		var popup:DamagePopup = scene.instantiate()
		popup.hide()
		popup.finished.connect(_reclaim)
		add_child(popup)
		_free.append(popup)

func spawn(value:int, at:Vector2, crit: bool = false) -> void:
	var p: DamagePopup = _free.pop_back() if _free else _steal_oldest()
	p.show()
	p.show_value(value, crit)
	p.play(at)	

func _reclaim(popup:DamagePopup) -> void:
	popup.hide()
	_free.append(popup)
	
func _steal_oldest() -> DamagePopup:
	var p: DamagePopup = get_child(0)
	move_child(p, get_child_count() -1)
	return p
