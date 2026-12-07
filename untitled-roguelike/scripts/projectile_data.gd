class_name ProjectileData extends Resource

@export var sprite: Texture2D
@export var lifetime: float
@export var base_speed: float
@export var acceleration: float
@export var base_damage: float

func _init(_sprite:Texture2D, _lifetime:float, _base_speed:float, _acceleration:float) -> void:
	sprite = _sprite
	lifetime = _lifetime
	base_speed = _base_speed
	acceleration = _acceleration
	
