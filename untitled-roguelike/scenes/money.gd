
extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var pickup_area: Area2D = $PickupArea

var collected: bool = false

const MONEY_TEXTURE: Texture2D = preload("res://assets/img/interactable/money.png")
const FLOATING_TEXT_SCENE = preload("res://scenes/FloatingText.tscn")

@export_group("Currency Values")

@export_subgroup("Sprite 0")
@export var sprite_0_min: int = 1
@export var sprite_0_max: int = 3

@export_subgroup("Sprite 1")
@export var sprite_1_min: int = 2
@export var sprite_1_max: int = 5

@export_subgroup("Sprite 2")
@export var sprite_2_min: int = 5
@export var sprite_2_max: int = 10

@export_subgroup("Sprite 3")
@export var sprite_3_min: int = 10
@export var sprite_3_max: int = 20

@export_subgroup("Sprite 4")
@export var sprite_4_min: int = 20
@export var sprite_4_max: int = 35

var currency_value: int = 0

func _ready() -> void:
	pickup_area.monitoring = false
	pickup_area.body_entered.connect(_on_body_entered)
	sprite.texture = MONEY_TEXTURE
	sprite.hframes = 5
	sprite.vframes = 1
	sprite.frame = randi_range(0, 4)

	var value_range: Vector2i

	match sprite.frame:
		0:
			value_range = Vector2i(sprite_0_min, sprite_0_max)
		1:
			value_range = Vector2i(sprite_1_min, sprite_1_max)
		2:
			value_range = Vector2i(sprite_2_min, sprite_2_max)
		3:
			value_range = Vector2i(sprite_3_min, sprite_3_max)
		4:
			value_range = Vector2i(sprite_4_min, sprite_4_max)

	currency_value = randi_range(
		mini(value_range.x, value_range.y),
		maxi(value_range.x, value_range.y)
	)

func play_animation(offset: Vector2) -> void:
	var start_position := global_position
	var landing_position := start_position + offset

	var duration := randf_range(0.55, 0.8)
	var arc_height := randf_range(32.0, 52.0)

	var tween := create_tween()

	tween.tween_method(
		func(progress: float):
			var x: float = lerpf(start_position.x, landing_position.x, progress)
			var y: float = lerpf(start_position.y, landing_position.y, progress)
			y -= 4.0 * arc_height * progress * (1.0 - progress)

			global_position = Vector2(x, y),
		0.0,
		1.0,
		duration
	).set_trans(Tween.TRANS_LINEAR)

	tween.tween_property(self, "global_position:y", landing_position.y - 5.0, 0.1)
	tween.tween_property(self, "global_position:y", landing_position.y, 0.12)

	tween.tween_property(self, "global_position:y", landing_position.y - 2.0, 0.07)
	tween.tween_property(self, "global_position:y", landing_position.y, 0.09)

	tween.tween_callback(func():
		pickup_area.monitoring = true
	)

func _on_body_entered(body: Node2D) -> void:
	if collected or not body is Player:
		return

	collected = true

	body.add_currency(currency_value)

	var floating_text = FLOATING_TEXT_SCENE.instantiate()
	get_tree().current_scene.add_child(floating_text)

	floating_text.global_position = global_position
	floating_text.show_amount(currency_value)

	queue_free()
